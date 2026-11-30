; VoixQ.pbi (bêta 10.4) : la 4e voix du Quatuor. Le codeur d'essai pc5 de la plante (P24-P26), transformé en voix :
; il ne code rien ; pour chaque bit que code notre codeur maximum, il donne sa probabilité (et celle de son mélange de
; lois), par son bloc (comme ClaudeImg2 dans le Trio). Il suit le maître : ordre des couleurs, différences et
; décalages, décisions « égal à W / à N » du profil 1, sens de lecture.
; Bêta 10.2 : les mêmes calculs que la 10.1 (mêmes fichiers), mais le gros travail de chaque couleur (les sommes sur la
; fenêtre, les 15 devins et leurs lois) est partagé entre le fil de la voix et des fils d'aide (appels 4, 5, 6), et les
; sommes se font 4 nombres à la fois (AVX2, sinon 2 par 2). Chaque somme garde son ordre : mêmes nombres quel que soit
; le nombre de fils et le processeur.
; Bêta 10.3 : encore les mêmes calculs, plus vite : les sommes de la fenêtre 4 lignes et 64 positions à la fois (en
; registres), les deux cloches de chaque loi calculées côte à côte, le mélange des lois et les lois K partagés entre les fils ; au
; codage, chaque devin fait aussi ses mises à jour, les xi de ses lois et sa part du mélange aux seuls points utiles.
; Bêta 10.4 : encore les mêmes calculs : au codage, les lois des devins ne sont plus faites qu'aux points du chemin de la
; valeur (mêmes multiplications, mais une division seulement là où elle sert) ; les xi de 4 lois (ou de 4 bits) à la
; fois, avec exactement les opérations de qm_log.
; Bêta 10.9 (outils/fait_b109_c.py) : b[11] = 1 (appels 1 et 3) : la façon 1, des réglages refaits sur de vraies images
; (au lieu de ceux de la plante 80 x 71) ; b[11] = 0 : exactement les calculs d'avant.
; Calcul en nombres à virgule : relire avec le même programme. Fabriqué par outils/fait_voix9_pb.py.
; Fichier en UTF-8 avec BOM, fins de ligne LF.

Procedure.q VoixQ(op.q, *b)
  Protected r.q
  r = -1
! double qm_ldexp(double r, int n) { union { double d; unsigned long long u; } c; if (n < -1000) return 0; if (n > 1000) n = 1000; c.u = (unsigned long long)(n + 1023) << 52; return r * c.d; }
! double qm_exp(double x) {
!   double k, r, s; int n;
!   if (x != x) return x;
!   if (x > 700) x = 700; if (x < -700) x = -700;
!   k = x * 1.4426950408889634074; n = (int)(k >= 0 ? k + 0.5 : k - 0.5);
!   r = (x - n * 6.93147180369123816490e-01) - n * 1.90821492927058770002e-10;   /* ln 2 en deux morceaux ; |r| <= 0,347 */
!   r = r * 0.0625;                                                               /* |r| < 0,0217 */
!   s = 1 + r * (1 + r * (0.5 + r * (1.0 / 6 + r * (1.0 / 24 + r * (1.0 / 120 + r * (1.0 / 720 + r * (1.0 / 5040 + r * (1.0 / 40320))))))));
!   s = s * s; s = s * s; s = s * s; s = s * s;                                   /* puissance 16 */
!   return qm_ldexp(s, n);
! }
! double qm_log(double x) {
!   union { double d; unsigned long long u; } c; int e; double m, s, z;
!   if (!(x > 0)) return -745.0;
!   c.d = x; e = (int)((c.u >> 52) & 2047) - 1023;
!   if (e == -1023) { c.d = x * 4503599627370496.0; e = (int)((c.u >> 52) & 2047) - 1023 - 52; }   /* nombres sous-normaux */
!   c.u = (c.u & 0x000FFFFFFFFFFFFFull) | 0x3FF0000000000000ull; m = c.d;        /* 1 <= m < 2 */
!   if (m > 1.4142135623730951) { m = m * 0.5; e++; }
!   s = (m - 1) / (m + 1); z = s * s;                                             /* |s| <= 0,172 */
!   m = s * (2 + z * (2.0 / 3 + z * (2.0 / 5 + z * (2.0 / 7 + z * (2.0 / 9 + z * (2.0 / 11 + z * (2.0 / 13 + z * (2.0 / 15 + z * (2.0 / 17 + z * (2.0 / 19 + z * (2.0 / 21 + z * (2.0 / 23))))))))))));
!   return m + e * 6.93147180369123816490e-01 + e * 1.90821492927058770002e-10;
! }
! double qm_pow(double a, double b) { if (a <= 0) return 0; return qm_exp(b * qm_log(a)); }
! /* voix9.c (22 nov. 2026) : la 4e voix du Quatuor (voix7.c, bêta 10.1), mêmes calculs, plus rapide (plusieurs fils,
!    AVX2). Le codeur d'essai pc5 de la plante (claude/petite/pc5.c) en « voix » : il ne code rien, il donne pour chaque
!    bit que code notre codeur (même ordre des couleurs, mêmes différences, mêmes décisions du profil 1, même sens de
!    lecture) sa probabilité du bit 1 sur 16 bits, et celle de son mélange de lois. Calcul en nombres à virgule. */
! typedef unsigned char u8; typedef unsigned int u32; typedef unsigned long long u64;
! typedef double v4d __attribute__((vector_size(32)));   /* 4 nombres à la fois (AVX2, sinon 2 x 2) */
! enum { NPAR = 74, MAXN = 40, NG = 5, NS = 3, NM = NG * NS, NV = 2, NP = NM * NV, NK = 2, NE = NP + NK, NI = NE + 12, MAXR = 16, NOFF = 24, ND = 23, NF = 6, NAPM = 25 };
! typedef struct { const char *nom; double min, pas; int lg, def, max; } Par;
! static const Par PT[NPAR] = {
!   {"ori", 0, 1, 0, 7, 7}, {"perm", 0, 1, 0, 4, 5},
!   {"R0", 1, 1, 0, 2, 15}, {"rho0", 0.30, 0.02, 0, 20, 35}, {"R1", 1, 1, 0, 11, 15}, {"rho1", 0.30, 0.02, 0, 22, 35}, {"R2", 1, 1, 0, 15, 15}, {"rho2", 0.30, 0.02, 0, 31, 35},
!   {"R3", 1, 1, 0, 4, 15}, {"rho3", 0.30, 0.02, 0, 22, 35}, {"R4", 1, 1, 0, 9, 15}, {"rho4", 0.30, 0.02, 0, 28, 35},
!   {"n00", 1, 1, 0, 2, 22}, {"n01", 1, 1, 0, 5, 22}, {"n02", 1, 1, 0, 11, 22}, {"m00", 1, 1, 0, 1, 38}, {"m01", 1, 1, 0, 7, 38}, {"m02", 1, 1, 0, 15, 38},
!   {"n10", 1, 1, 0, 2, 22}, {"n11", 1, 1, 0, 5, 22}, {"n12", 1, 1, 0, 16, 22}, {"m10", 1, 1, 0, 1, 38}, {"m11", 1, 1, 0, 7, 38}, {"m12", 1, 1, 0, 26, 38},
!   {"n20", 1, 1, 0, 3, 22}, {"n21", 1, 1, 0, 7, 22}, {"n22", 1, 1, 0, 11, 22}, {"m20", 1, 1, 0, 3, 38}, {"m21", 1, 1, 0, 9, 38}, {"m22", 1, 1, 0, 15, 38},
!   {"d30", 1, 1, 0, 0, 22}, {"d31", 1, 1, 0, 2, 22}, {"d32", 1, 1, 0, 8, 22}, {"d40", 1, 1, 0, 1, 22}, {"d41", 1, 1, 0, 4, 22}, {"d42", 1, 1, 0, 12, 22},
!   {"nu", 0.01, 1.4142136, 1, 9, 40}, {"sim0", 0, 0.25, 0, 5, 60}, {"sim1", 0, 0.25, 0, 5, 60}, {"sim2", 0, 0.25, 0, 5, 60},
!   {"RSa", 1, 1, 0, 1, 15}, {"rhoSa", 0.30, 0.02, 0, 34, 35}, {"RSb", 1, 1, 0, 5, 15}, {"rhoSb", 0.30, 0.02, 0, 25, 35},
!   {"s0", 1, 1, 0, 0, 40}, {"w0", 0.05, 1.4142136, 1, 14, 30}, {"a", 0.20, 0.02, 0, 10, 100},
!   {"c2", 1.0, 0.25, 0, 12, 40}, {"pi2", 0, 0.01, 0, 12, 60}, {"gam", 0, 0.05, 0, 7, 40}, {"act", 0, 0.05, 0, 23, 40},
!   {"aR", 0.20, 0.04, 0, 20, 100}, {"lamR", 0.970, 0.001, 0, 28, 30}, {"dR", 0.001, 2, 1, 6, 15},
!   {"eta", 0, 0.05, 0, 4, 100}, {"RM", 1, 1, 0, 3, 15}, {"rhoM", 0.30, 0.02, 0, 23, 35}, {"eps", 1e-6, 1.4142136, 1, 12, 30},
!   {"lr1", 0.0002, 1.4142136, 1, 8, 24}, {"lr2", 0.0002, 1.4142136, 1, 6, 24}, {"bo", 0, 1, 0, 2, 31}, {"wi", 0.5, 0.05, 0, 10, 40}, {"wl", 0, 0.05, 0, 10, 40}, {"bn", 8, 1.4142136, 1, 6, 16},
!   {"ar", 0.002, 1.4142136, 1, 6, 15}, {"aw", 0, 0.0625, 0, 4, 16}, {"fx", 0, 1, 0, 7, 127}, {"fr", 0.002, 1.4142136, 1, 8, 15}, {"lrf", 0.0005, 1.4142136, 1, 8, 15},
!   {"RK", 1, 1, 0, 9, 15}, {"rhoK", 0.30, 0.02, 0, 30, 35}, {"Tk", 0.25, 0.25, 0, 5, 60}, {"hk1", 0.3, 0.1, 0, 7, 40}, {"hk2", 0.1, 0.05, 0, 8, 40}
! };
! enum { pORI, pPERM, pR, pSZ = 12, pSZD = 30, pNU = 36, pSIM, pRSA = 40, pRHOSA, pRSB, pRHOSB, pS0, pW0, pA, pC2, pPI2, pGAM, pACT, pAR, pLAMR, pDR, pETA, pRM, pRHOM, pEPS, pLR1, pLR2, pBO, pWI, pWL, pBN, pAPR, pAPW, pFX, pFR, pLRF, pRK, pRHOK, pTK, pHK1, pHK2 };
! static int IDX[NPAR]; static double V[NPAR];
! static int W, H; static u8 *im; static double *REG, *REGD[2]; static float *TV, *ERR, *LOS, *TVD[2];   /* (10.2) régresseurs en double : mêmes valeurs */
! #ifdef _WIN32
! extern int __attribute__((stdcall)) SwitchToThread(void);
! #define vcede() SwitchToThread()
! #else
! extern int sched_yield(void);
! #define vcede() sched_yield()
! #endif
! typedef struct { volatile long long tp; char z0[56]; volatile long long tc; char z1[56]; volatile long long fin; char z2[56]; unsigned short pr[65536]; unsigned char bt[65536]; unsigned short pr2[65536]; } VBlk;
! static int DIF = 0, OFF[2] = {0, 0}, PROF1 = 0; static double *SINK = 0;
! static VBlk *VB; static long long vt = 0; static int vdec = 0; static int vstop = 0;
! void vattente(int *n) { if (++*n < 200) __builtin_ia32_pause(); else vcede(); }
! static int g_p2 = 32768; static int vsec = 0; static unsigned int vhash = 0;
! static unsigned long long vt_att = 0, vt_deb = 0; static long long vt_pm = 0;   /* (10.2) le temps passé à attendre notre codeur */
! unsigned long long vtsc(void) { unsigned lo, hi; __asm__ volatile ("rdtsc" : "=a"(lo), "=d"(hi)); return (unsigned long long)hi << 32 | lo; }
! int code(int p16, int bit) {   /* la voix : donne sa probabilité ; à la relecture, attend le bit du maître */
!   long long t = vt++; int n = 0;
!   if (vsec) { vhash = (vhash ^ (unsigned int)p16) * 16777619u; vhash = (vhash ^ (unsigned int)g_p2) * 16777619u; g_p2 = 32768; return bit; }
!   if (vstop) return 0;
!   if (t - __atomic_load_n(&VB->tc, __ATOMIC_ACQUIRE) >= 65536) { unsigned long long a0 = vtsc();
!     while (t - __atomic_load_n(&VB->tc, __ATOMIC_ACQUIRE) >= 65536) { if (__atomic_load_n(&VB->fin, __ATOMIC_ACQUIRE)) { vstop = 1; return 0; } vattente(&n); }
!     vt_att += vtsc() - a0; }
!   VB->pr[t & 65535] = (unsigned short)p16; VB->pr2[t & 65535] = (unsigned short)g_p2; g_p2 = 32768; __atomic_store_n(&VB->tp, t + 1, __ATOMIC_RELEASE);
!   if (!vdec) return bit;
!   n = 0;
!   if (__atomic_load_n(&VB->tc, __ATOMIC_ACQUIRE) <= t) { unsigned long long a0 = vtsc();
!     while (__atomic_load_n(&VB->tc, __ATOMIC_ACQUIRE) <= t) { if (__atomic_load_n(&VB->fin, __ATOMIC_ACQUIRE)) { vstop = 1; return 0; } vattente(&n); }
!     vt_att += vtsc() - a0; }
!   return VB->bt[t & 65535];
! }
! int px(int x, int y, int k) { return im[(y * W + x) * 3 + k]; }
! int P(int x, int y, int dx, int dy, int k) {
!   int a = x - dx, b = y - dy;
!   if (dy == 0) { if (a < 0) return y > 0 ? px(0, y - 1, k) : 128; return px(a, y, k); }
!   if (b < 0) { if (y == 0) return x > 0 ? px(x - 1, 0, k) : 128; b = 0; }
!   if (a < 0) a = 0; if (a >= W) a = W - 1;
!   return px(a, b, k);
! }
! static const int OX[NOFF] = {1, 0, 1, -1, 2, 0, 2, -2, 1, -1, 3, 0, 2, -2, 3, -3, 1, -1, 4, 0, 3, -3, 2, -2}, OY[NOFF] = {0, 1, 1, 1, 0, 2, 1, 1, 2, 2, 0, 3, 2, 2, 1, 1, 3, 3, 0, 4, 2, 2, 3, 3};
! int regs(int x, int y, int k, double *r, double *base) {
!   int n = 0, j; double b = (P(x, y, 1, 0, k) + P(x, y, 0, 1, k)) * 0.5; *base = b;
! #define D(j, kk, bb) (float)(P(x, y, OX[j], OY[j], kk) - (bb))
!   if (k == 0) { r[n++] = D(0, 0, b); for (j = 2; j < NOFF; j++) r[n++] = D(j, 0, b); }
!   else {
!     double b1 = (P(x, y, 1, 0, k - 1) + P(x, y, 0, 1, k - 1)) * 0.5, b2 = 0;
!     r[n++] = (float)(px(x, y, k - 1) - b1);
!     if (k == 2) { b2 = (P(x, y, 1, 0, 0) + P(x, y, 0, 1, 0)) * 0.5; r[n++] = (float)(px(x, y, 0) - b2); }
!     r[n++] = D(0, k, b); r[n++] = D(2, k, b); r[n++] = D(3, k, b);
!     r[n++] = D(2, k - 1, b1); r[n++] = D(3, k - 1, b1); r[n++] = D(0, k - 1, b1);
!     r[n++] = D(4, k, b); r[n++] = D(5, k, b);
!     if (k == 2) { r[n++] = D(2, 0, b2); r[n++] = D(3, 0, b2); r[n++] = D(0, 0, b2); }
!     for (j = 6; j < NOFF; j++) r[n++] = D(j, k, b);
!     for (j = 4; j < 10; j++) r[n++] = D(j, k - 1, b1);
!     if (k == 2) { r[n++] = D(4, 0, b2); r[n++] = D(5, 0, b2); }
!   }
! #undef D
!   return n;
! }
! int chol(const double *A, const double *B, int n, double nu, double *w) {
!   double L[MAXN * MAXN], yv[MAXN]; int i, j, k;
!   for (j = 0; j < n; j++) {
!     double d = A[j * MAXN + j] + nu;
!     for (k = 0; k < j; k++) d -= L[j * MAXN + k] * L[j * MAXN + k];
!     if (d <= 1e-9) return 0;
!     d = __builtin_sqrt(d); L[j * MAXN + j] = d;
!     for (i = j + 1; i < n; i++) { double s = A[i * MAXN + j]; for (k = 0; k < j; k++) s -= L[i * MAXN + k] * L[j * MAXN + k]; L[i * MAXN + j] = s / d; }
!   }
!   for (i = 0; i < n; i++) { double s = B[i]; for (k = 0; k < i; k++) s -= L[i * MAXN + k] * yv[k]; yv[i] = s / L[i * MAXN + i]; }
!   for (i = n - 1; i >= 0; i--) { double s = yv[i]; for (k = i + 1; k < n; k++) s -= L[k * MAXN + i] * w[k]; w[i] = s / L[i * MAXN + i]; }
!   return 1;
! }
! static double CW = 40; static double PTMAX = 4.0;
! void cloche(double mu, double s, double wg, double *c) {
!   int v, a = (int)__builtin_floor(mu + 0.5 - CW * s), b = (int)__builtin_ceil(mu + 0.5 + CW * s); double t, q;
!   if (a < 0) a = 0; if (b > 256) b = 256;
!   for (v = b + 1 < 0 ? 0 : b + 1; v <= 256; v++) c[v] += wg;
!   if (a > b) return;
!   t = qm_exp(-(a - 0.5 - mu) / s); q = qm_exp(-1 / s);
!   for (v = a; v <= b; v++) { c[v] += wg / (1 + t); t *= q; }
! }
! void finloi(const double *t, double *c) { double a = t[0], d = t[256] - a; int v; if (d < 1e-200) { for (v = 0; v <= 256; v++) c[v] = v / 256.0; return; } for (v = 0; v <= 256; v++) c[v] = (t[v] - a) / d; }
! /* (10.3) la loi d'un devin : les deux cloches de voix7 (même suite de multiplications pour chacune, faites côte à côte), puis
!    les divisions 4 par 4 (mêmes opérations, valeur par valeur) */
! void loi(double mu, double sg, double c2, double pi2, double *c) {
!   double t[260] __attribute__((aligned(32))), T1[260], T2[260], s1 = sg, s2 = sg * c2, w1 = 1 - pi2, w2 = pi2, t1 = 0, q1 = 0, t2 = 0, q2 = 0, a, d;
!   int v, u, a1 = (int)__builtin_floor(mu + 0.5 - CW * s1), b1 = (int)__builtin_ceil(mu + 0.5 + CW * s1), a2 = (int)__builtin_floor(mu + 0.5 - CW * s2), b2 = (int)__builtin_ceil(mu + 0.5 + CW * s2), L1, L2;
!   if (a1 < 0) a1 = 0; if (b1 > 256) b1 = 256; if (a2 < 0) a2 = 0; if (b2 > 256) b2 = 256;
!   L1 = a1 <= b1 ? b1 - a1 + 1 : 0; L2 = a2 <= b2 ? b2 - a2 + 1 : 0;
!   if (L1) { t1 = qm_exp(-(a1 - 0.5 - mu) / s1); q1 = qm_exp(-1 / s1); }
!   if (L2) { t2 = qm_exp(-(a2 - 0.5 - mu) / s2); q2 = qm_exp(-1 / s2); }
!   for (u = 0; u < L1 && u < L2; u++) { T1[u] = t1; t1 *= q1; T2[u] = t2; t2 *= q2; }
!   for (; u < L1; u++) { T1[u] = t1; t1 *= q1; }
!   for (; u < L2; u++) { T2[u] = t2; t2 *= q2; }
!   for (v = 0; v <= 256; v++) t[v] = 0;
!   for (v = b1 + 1 < 0 ? 0 : b1 + 1; v <= 256; v++) t[v] = w1;   /* 1re cloche : 0 + w1 = w1 */
!   { v4d wv = {w1, w1, w1, w1}, un = {1, 1, 1, 1}; for (u = 0; u + 4 <= L1; u += 4) { v4d x; __builtin_memcpy(&x, T1 + u, 32); x = wv / (un + x); __builtin_memcpy(t + a1 + u, &x, 32); } for (; u < L1; u++) t[a1 + u] = w1 / (1 + T1[u]); }
!   for (v = b2 + 1 < 0 ? 0 : b2 + 1; v <= 256; v++) t[v] += w2;   /* 2e cloche, ajoutée à la 1re */
!   { v4d wv = {w2, w2, w2, w2}, un = {1, 1, 1, 1}; for (u = 0; u + 4 <= L2; u += 4) { v4d x, y; __builtin_memcpy(&x, T2 + u, 32); __builtin_memcpy(&y, t + a2 + u, 32); x = wv / (un + x); y = y + x; __builtin_memcpy(t + a2 + u, &y, 32); } for (; u < L2; u++) t[a2 + u] += w2 / (1 + T2[u]); }
!   a = t[0]; d = t[256] - a;
!   if (d < 1e-200) { for (v = 0; v <= 256; v++) c[v] = v / 256.0; return; }
!   { v4d av = {a, a, a, a}, dv = {d, d, d, d}; for (v = 0; v < 256; v += 4) { v4d x; __builtin_memcpy(&x, t + v, 32); x = (x - av) / dv; __builtin_memcpy(c + v, &x, 32); } c[256] = (t[256] - a) / d; }
! }
! typedef struct { double *w; int *n; int ni; } Mix;
! void mixnew(Mix *m, int ni, int nset) { m->ni = ni; m->w = __builtin_calloc((unsigned long long)ni * nset, sizeof(double)); m->n = __builtin_calloc(nset, sizeof(int)); }
! double sq(double d) { return 1 / (1 + qm_exp(-d)); }
! double st(double p) { if (p < 1e-6) p = 1e-6; if (p > 1 - 1e-6) p = 1 - 1e-6; return qm_log(p / (1 - p)); }
! /* (10.4) xi de 4 lois à la fois : den > 1e-12 ? st(num / den) : 0, avec exactement les opérations de st() et de log (qm_log :
!    pour x = p / (1 - p), p entre 1e-6 et 1 - 1e-6, x est toujours un nombre normal) ; les voies inutiles donnent 0 */
! typedef unsigned long long v4u __attribute__((vector_size(32)));
! #define VSEL(m, a, b) ((v4d)(((v4u)(a) & (m)) | ((v4u)(b) & ~(m))))   /* (10.4) a là où m est tout à 1, sinon b */
! #define V4(c) {c, c, c, c}
! inline __attribute__((always_inline)) void vst4p(const v4d *pn, const v4d *pd, v4d *pr) {   /* *pr = vst4(*pn, *pd) */
!   v4d num = *pn, den = *pd;
!   const v4d lo = V4(1e-6), hi = V4(1 - 1e-6), un = V4(1.0), rac = V4(1.4142135623730951), dm = V4(0.5), sk = V4(6755399441055744.0), deux = V4(2.0);
!   const v4d l2a = V4(6.93147180369123816490e-01), l2b = V4(1.90821492927058770002e-10), seuil = V4(1e-12), zero = V4(0.0);
!   const v4d c3 = V4(2.0 / 3), c5 = V4(2.0 / 5), c7 = V4(2.0 / 7), c9 = V4(2.0 / 9), c11 = V4(2.0 / 11), c13 = V4(2.0 / 13), c15 = V4(2.0 / 15), c17 = V4(2.0 / 17), c19 = V4(2.0 / 19), c21 = V4(2.0 / 21), c23 = V4(2.0 / 23);
!   const v4u k2047 = V4(2047ull), k1023 = V4(1023ull), kman = V4(0x000FFFFFFFFFFFFFull), kun = V4(0x3FF0000000000000ull), kmag = V4(0x4338000000000000ull);
!   v4d p = num / den, x, m, s, z, ed, q;
!   v4u u, e, gr, ok;
!   p = VSEL((v4u)(p < lo), lo, p); p = VSEL((v4u)(p > hi), hi, p);
!   x = p / (un - p);
!   u = (v4u)x; e = ((u >> 52) & k2047) - k1023;
!   u = (u & kman) | kun; m = (v4d)u;
!   gr = (v4u)(m > rac); m = VSEL(gr, m * dm, m); e = e - gr;   /* gr vaut -1 (tout à 1) là où m > racine de 2 : e + 1 */
!   s = (m - un) / (m + un); z = s * s;
!   q = c21 + z * c23; q = c19 + z * q; q = c17 + z * q; q = c15 + z * q; q = c13 + z * q; q = c11 + z * q;
!   q = c9 + z * q; q = c7 + z * q; q = c5 + z * q; q = c3 + z * q; q = deux + z * q;
!   m = s * q;
!   ed = (v4d)(e + kmag) - sk;   /* l'entier e en double, exactement */
!   m = m + ed * l2a + ed * l2b;
!   ok = (v4u)(den > seuil);
!   *pr = VSEL(ok, m, zero);
! }
! double mixp(const Mix *m, int set, const double *x) { const double *w = m->w + set * m->ni; double s = 0; int i; for (i = 0; i < m->ni; i++) s += w[i] * x[i]; return s < -14 ? -14 : s > 14 ? 14 : s; }
! void mixu(Mix *m, int set, const double *x, double err, double lr) {
!   double *w = m->w + set * m->ni, g = lr * err * (1 + V[pBO] * V[pBN] / (V[pBN] + m->n[set])); int i = 0;
!   { v4d gv = {g, g, g, g}; for (; i + 4 <= m->ni; i += 4) { v4d a, b; __builtin_memcpy(&a, w + i, 32); __builtin_memcpy(&b, x + i, 32); b = gv * b; a = a + b; __builtin_memcpy(w + i, &a, 32); } }   /* (10.3) 4 à la fois */
!   for (; i < m->ni; i++) w[i] += g * x[i];
!   m->n[set]++;
! }
! int regsD(int x, int y, int k, int ref, double *r, double *bD) {
!   int n = 0, j; double b = ((P(x, y, 1, 0, k) - P(x, y, 1, 0, ref)) + (P(x, y, 0, 1, k) - P(x, y, 0, 1, ref))) * 0.5; *bD = b;
!   r[n++] = (float)(P(x, y, 1, 0, k) - P(x, y, 1, 0, ref) - b);
!   for (j = 2; j < NOFF; j++) r[n++] = (float)(P(x, y, OX[j], OY[j], k) - P(x, y, OX[j], OY[j], ref) - b);
!   return n;
! }
! enum { NCOP = 4, NMIX = 5, NFL = 288 };
! #define HKB 22
! static int HK[1 << HKB], HC[1 << HKB], top[2] = {-1, -1}, topn[2] = {0, 0};
! static float *EMZ; static int NRR;
! /* ------------------------------------------------------------------------------------------------------------------
!    (voix9, 22 nov. 2026) le travail de chaque couleur partagé entre plusieurs fils, mêmes calculs que voix7 :
!    - étape 1 : les sommes de la fenêtre (les matrices des moindres carrés de chaque groupe, et les écarts récents) ;
!      chaque tâche fait des lignes entières d'une matrice : chaque somme garde l'ordre des positions de la fenêtre ;
!    - étape 2 : les 15 devins (moindres carrés, puis leurs deux lois), un devin par tâche.
!    Le fil de la voix fait le reste (le mélange des lois, les bits, les mises à jour) et travaille aussi aux deux étapes.
!    Les sommes de la fenêtre se font 4 nombres à la fois (AVX2 si le processeur l'a, sinon par 2) : mêmes opérations,
!    mêmes arrondis. Résultat : les mêmes nombres quel que soit le nombre de fils et le processeur. */
! typedef struct { volatile long long gen; char z0[56]; volatile long long cur; char z1[56]; volatile long long done; char z2[56]; volatile long long stop; char z3[56]; } VPool;
! static VPool *VP = 0; static int VNFIL = 1, vp_n = 0, vp_phase = 0, vavx2 = -1;
! static int cx, cy, ck, cn, cnd, cref[2], cngm[NG], cfam[NG], cszl[NG][NS];
! static const double *cr, *crd[2];
! static double cbase, cbD[2], cact, cgrad, czprev, cmd;
! static double MA[NG][MAXN * MAXN] __attribute__((aligned(64))), MB[NG][MAXN], C[NE + 1][257], cfe[NM][NF], cseA[NM], cseB[NM], cswA, cswB, clm[NE], cmu[NM], csg[NE];
! static double wt[NG][2 * MAXR + 1][MAXR + 1], wA[2 * MAXR + 1][MAXR + 1], wB[2 * MAXR + 1][MAXR + 1], wM[2 * MAXR + 1][MAXR + 1], wK[2 * MAXR + 1][MAXR + 1];
! static double TH[3][NM][NF], PM[3][NM][NF * NF], APM[NFL][NAPM];
! /* (10.3) les lois remappées (façon « différences »), les xi des 8 bits (codage : le chemin des bits est connu), le mélange */
! static double CR[NE + 1][257], XI[NP][8], com2[NE], cso, cmul, csgl; static int cdk, cbs, cvv, cxi;
! /* (10.3) codage, façon ordinaire : les tâches des devins font aussi leurs mises à jour et le mélange aux seuls points du chemin */
! static double PP[NP][24]; static int ccod, cr0, cvact, cpts[24];
! /* (10.4) codage ordinaire : les points distincts du chemin (croissants), et la place de chacun des 24 */
! static int cpu[24], cnpu, cpi[24];
! static int RG[NG], RSs, vt_n[3], vt_ngm[3][NG], vt_nfil[3]; static signed char vt_g[3][128]; static unsigned char vt_i0[3][128], vt_i1[3][128];
! #ifdef _WIN32
! extern void __attribute__((stdcall)) Sleep(unsigned long);
! #define vdort() Sleep(1)
! #else
! extern int usleep(unsigned int);
! #define vdort() usleep(1000)
! #endif
! /* attente d'un fil d'aide sans travail : d'abord tout près, puis en rendant la main, puis (après un long moment, quand
!    la voix attend notre codeur) en dormant 1 ms pour laisser les cœurs aux autres */
! void vattente_aide(int *n) { if (++*n < 2000) __builtin_ia32_pause(); else if (*n < 20000) vcede(); else vdort(); }
! int vcpu_avx2(void) {
!   unsigned a, b, c, d, ok = 0;
!   __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(0), "c"(0));
!   if (a >= 7) {
!     __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(1), "c"(0));
!     if ((c & (1u << 27)) && (c & (1u << 28))) {   /* OSXSAVE et AVX */
!       unsigned lo, hi; __asm__ volatile ("xgetbv" : "=a"(lo), "=d"(hi) : "c"(0));
!       if ((lo & 6) == 6) { __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(7), "c"(0)); if (b & (1u << 5)) ok = 1; }
!     }
!   }
!   return (int)ok;
! }
! /* étape 1, une tâche : les lignes [i0, i1) de la matrice du groupe g, sur toute la fenêtre (dans l'ordre des positions) */
! enum { VMAXP = 560 };   /* positions d'une fenêtre (demi-disque de rayon 16 au plus : 544) */
! inline __attribute__((always_inline)) void vfen_corps(int it) {
!   int g = vt_g[ck][it], i0 = vt_i0[ck][it], i1 = vt_i1[ck][it], R = RG[g], f = cfam[g], x = cx, y = cy, k = ck, ty, tx, txa, txb, i, j, m, np = 0, p;
!   double *Ag = MA[g], Bl[MAXN + 4] __attribute__((aligned(32))), sm = V[pSIM + (g < 3 ? g : g - 2)], WP[VMAXP], YP[VMAXP]; const double *RP[VMAXP], *rc = f ? crd[f - 1] : cr;
!   m = (f ? cnd : cn) < 6 ? (f ? cnd : cn) : 6;
!   for (i = 0; i < MAXN + 4; i++) Bl[i] = 0;
!   for (i = i0; i < i1; i++) { int nj = (i + 4) & ~3; for (j = 0; j < nj; j++) Ag[i * MAXN + j] = 0; }
!   for (ty = y - R < 0 ? 0 : y - R; ty <= y; ty++) {   /* 1re passe : le poids de chaque position, dans l'ordre */
!     int tb = (ty % NRR) * W;
!     txa = x - R < 0 ? 0 : x - R; txb = ty == y ? x - 1 : (x + R >= W ? W - 1 : x + R);
!     for (tx = txa; tx <= txb; tx++) {
!       int t = tb + tx; double w = wt[g][tx - x + MAXR][y - ty]; const double *rt;
!       if (!(w > 0)) continue;
!       if (f) { rt = REGD[f - 1] + (unsigned long long)(t * 3 + k) * ND; YP[np] = TVD[f - 1][t * 3 + k]; } else { rt = REG + (unsigned long long)(t * 3 + k) * MAXN; YP[np] = TV[t * 3 + k]; }
!       if (sm > 0) { double qq = 0, d2; for (i = 0; i < m; i++) { double d = rt[i] - rc[i]; qq += d * d; } d2 = qq / (m * 16.0); w /= 1 + d2 / (sm * sm); }
!       WP[np] = w; RP[np] = rt; np++;
!     }
!   }
!   /* 2e passe (10.3) : 4 lignes à la fois (alignées sur 4 : mêmes colonnes), 64 positions à la fois ; chaque somme reste dans
!      l'ordre des positions (les paquets de positions se suivent), les mêmes produits puis additions qu'avant */
!   for (p = 0; p < np; p += 64) {
!     int pb = p + 64 < np ? p + 64 : np, ia, q;
!     for (ia = i0; ia < i1; ia += 4) {
!       int nr = i1 - ia < 4 ? i1 - ia : 4, K = ia / 4 + 1, jv; double WIT[64][4] __attribute__((aligned(32))); v4d bacc;
!       __builtin_memcpy(&bacc, Bl + ia, 32);
!       for (q = p; q < pb; q++) { v4d wv = {WP[q], WP[q], WP[q], WP[q]}, yv = {YP[q], YP[q], YP[q], YP[q]}, r, wi; __builtin_memcpy(&r, RP[q] + ia, 32); wi = wv * r; __builtin_memcpy(WIT[q - p], &wi, 32); wi = wi * yv; bacc = bacc + wi; }
!       __builtin_memcpy(Bl + ia, &bacc, 32);
!       for (jv = 0; jv < K; jv++) {
!         double *a0 = Ag + ia * MAXN + 4 * jv; v4d s0, s1, s2, s3, r, t;
!         __builtin_memcpy(&s0, a0, 32);
!         if (nr == 4) { __builtin_memcpy(&s1, a0 + MAXN, 32); __builtin_memcpy(&s2, a0 + 2 * MAXN, 32); __builtin_memcpy(&s3, a0 + 3 * MAXN, 32);
!           for (q = p; q < pb; q++) { const double *w4 = WIT[q - p]; v4d w0 = {w4[0], w4[0], w4[0], w4[0]}, w1 = {w4[1], w4[1], w4[1], w4[1]}, w2 = {w4[2], w4[2], w4[2], w4[2]}, w3 = {w4[3], w4[3], w4[3], w4[3]};
!             __builtin_memcpy(&r, RP[q] + 4 * jv, 32); t = w0 * r; s0 = s0 + t; t = w1 * r; s1 = s1 + t; t = w2 * r; s2 = s2 + t; t = w3 * r; s3 = s3 + t; }
!           __builtin_memcpy(a0 + MAXN, &s1, 32); __builtin_memcpy(a0 + 2 * MAXN, &s2, 32); __builtin_memcpy(a0 + 3 * MAXN, &s3, 32);
!         } else if (nr == 3) { __builtin_memcpy(&s1, a0 + MAXN, 32); __builtin_memcpy(&s2, a0 + 2 * MAXN, 32);
!           for (q = p; q < pb; q++) { const double *w4 = WIT[q - p]; v4d w0 = {w4[0], w4[0], w4[0], w4[0]}, w1 = {w4[1], w4[1], w4[1], w4[1]}, w2 = {w4[2], w4[2], w4[2], w4[2]};
!             __builtin_memcpy(&r, RP[q] + 4 * jv, 32); t = w0 * r; s0 = s0 + t; t = w1 * r; s1 = s1 + t; t = w2 * r; s2 = s2 + t; }
!           __builtin_memcpy(a0 + MAXN, &s1, 32); __builtin_memcpy(a0 + 2 * MAXN, &s2, 32);
!         } else if (nr == 2) { __builtin_memcpy(&s1, a0 + MAXN, 32);
!           for (q = p; q < pb; q++) { const double *w4 = WIT[q - p]; v4d w0 = {w4[0], w4[0], w4[0], w4[0]}, w1 = {w4[1], w4[1], w4[1], w4[1]};
!             __builtin_memcpy(&r, RP[q] + 4 * jv, 32); t = w0 * r; s0 = s0 + t; t = w1 * r; s1 = s1 + t; }
!           __builtin_memcpy(a0 + MAXN, &s1, 32);
!         } else {
!           for (q = p; q < pb; q++) { const double *w4 = WIT[q - p]; v4d w0 = {w4[0], w4[0], w4[0], w4[0]};
!             __builtin_memcpy(&r, RP[q] + 4 * jv, 32); t = w0 * r; s0 = s0 + t; }
!         }
!         __builtin_memcpy(a0, &s0, 32);
!       }
!     }
!   }
!   for (i = i0; i < i1; i++) MB[g][i] = Bl[i];
! }
! __attribute__((target("avx2"), noinline)) void vfen_avx2(int it) { vfen_corps(it); }
! __attribute__((noinline)) void vfen_gen(int it) { vfen_corps(it); }
! /* étape 1, la tâche des écarts récents des devins (seA, seB) et des coûts récents des lois (lm) */
! void vecarts(void) {
!   int x = cx, y = cy, k = ck, R = RSs, ty, tx, txa, txb, i; double sA[NM], sB[NM], sl[NE], wa = 0, wb = 0, w;
!   for (i = 0; i < NM; i++) { sA[i] = 0; sB[i] = 0; } for (i = 0; i < NE; i++) sl[i] = 0;
!   for (ty = y - R < 0 ? 0 : y - R; ty <= y; ty++) {
!     txa = x - R < 0 ? 0 : x - R; txb = ty == y ? x - 1 : (x + R >= W ? W - 1 : x + R);
!     for (tx = txa; tx <= txb; tx++) {
!       int t = (ty % NRR) * W + tx, di = tx - x + MAXR, dj = y - ty;
!       if ((w = wA[di][dj]) > 0) { const float *e = ERR + (unsigned long long)(t * 3 + k) * NM; wa += w; for (i = 0; i < NM; i++) sA[i] += w * e[i] * e[i]; }
!       if ((w = wB[di][dj]) > 0) { const float *e = ERR + (unsigned long long)(t * 3 + k) * NM; wb += w; for (i = 0; i < NM; i++) sB[i] += w * e[i] * e[i]; }
!       if ((w = wM[di][dj]) > 0) { const float *l = LOS + (unsigned long long)(t * 3 + k) * NE; for (i = 0; i < NE; i++) sl[i] += w * l[i]; }
!     }
!   }
!   for (i = 0; i < NM; i++) { cseA[i] = sA[i]; cseB[i] = sB[i]; } for (i = 0; i < NE; i++) clm[i] = sl[i]; cswA = wa; cswB = wb;
! }
! /* (10.3) une loi remappée (façon « différences ») : les mêmes opérations que le remappage en place de voix7 */
! void vremap(const double *c, double *cr, int bs) {
!   double pm_[257]; int w2;
!   for (w2 = 0; w2 < 256; w2++) pm_[w2] = c[w2 + 1] - c[w2];
!   cr[0] = 0; for (w2 = 0; w2 < 256; w2++) cr[w2 + 1] = cr[w2] + pm_[(bs - w2) & 255];
! }
! /* (10.3) au codage : les xi d'une loi pour ses 8 bits, le long du chemin de la valeur codée (comme la boucle des bits) */
! void vxi(const double *cx, int vv, double *xo) {
!   int j, lo = 0, L[8]; double a[8], b[8], c[8];
!   for (j = 7; j >= 0; j--) { int rg = 1 << j; L[j] = lo; a[j] = cx[lo + 2 * rg]; b[j] = cx[lo]; c[j] = cx[lo + rg]; if ((vv >> j) & 1) lo += rg; }
!   { v4d va, vb, vc, r; int h; for (h = 0; h < 8; h += 4) { __builtin_memcpy(&va, a + h, 32); __builtin_memcpy(&vb, b + h, 32); __builtin_memcpy(&vc, c + h, 32); { v4d n_ = va - vc, d_ = va - vb; vst4p(&n_, &d_, &r); } __builtin_memcpy(xo + h, &r, 32); } }   /* (10.4) 4 bits à la fois */
! }
! /* (10.3) étape 3 : le mélange des lois, une tranche de 64 valeurs par tâche (chaque somme dans l'ordre des lois ; une loi de
!    poids nul n'ajoute rien : sautée) */
! void vmel(int b) {
!   int v0 = b * 64, v1 = b == 3 ? 256 : v0 + 64, v, i; double qa[64] __attribute__((aligned(32)));
!   v4d e1 = {1 - V[pEPS], 1 - V[pEPS], 1 - V[pEPS], 1 - V[pEPS]}, e2 = {V[pEPS], V[pEPS], V[pEPS], V[pEPS]}, sov = {cso, cso, cso, cso}, c256 = {256.0, 256.0, 256.0, 256.0};
!   double q256 = 0;
!   for (v = 0; v < 64; v++) qa[v] = 0;
!   for (i = 0; i < NE; i++) { double o = com2[i]; const double *ci = C[i]; v4d ov = {o, o, o, o}; if (o == 0) continue;
!     for (v = v0; v < v1; v += 4) { v4d a, c; __builtin_memcpy(&a, qa + v - v0, 32); __builtin_memcpy(&c, ci + v, 32); c = ov * c; a = a + c; __builtin_memcpy(qa + v - v0, &a, 32); }
!     if (b == 3) q256 += o * ci[256]; }
!   for (v = v0; v < v1; v += 4) { v4d a, vv = {v, v + 1, v + 2, v + 3}; __builtin_memcpy(&a, qa + v - v0, 32); a = e1 * a / sov + e2 * vv / c256; __builtin_memcpy(C[NE] + v, &a, 32); }
!   if (b == 3) C[NE][256] = (1 - V[pEPS]) * q256 / cso + V[pEPS] * 256 / 256.0;
! }
! /* (10.3) étape 3 : les deux lois K (les mêmes : leurs entrées « hz » sont toujours vides) ; elles ne servent qu'aux coûts */
! void vloiK(void) {
!   double t[257]; int v;
!   for (v = 0; v <= 256; v++) t[v] = 0;
!   cloche(cmul, 4 * csgl + 2, 0.05 * 0.0 + 1e-6, t); finloi(t, C[NP]);
!   for (v = 0; v <= 256; v++) C[NP + 1][v] = C[NP][v];
!   if (cdk) { vremap(C[NP], CR[NP], cbs); vremap(C[NP + 1], CR[NP + 1], cbs); }
! }
! /* la mise à jour du devin i après la couleur v (son écart ; sa largeur apprise, moindres carrés récursifs) : voix7 */
! void vrls(int i, int v, int k, float *e) {
!   double yv = qm_log(__builtin_fabs(v - cmu[i]) + 0.4), Pf[NF], den = V[pLAMR], er = yv, *Pq = PM[k][i], *th = TH[k][i]; int a, b;
!   e[i] = (float)(v - cmu[i]);
!   for (a = 0; a < NF; a++) { Pf[a] = 0; for (b = 0; b < NF; b++) Pf[a] += Pq[a * NF + b] * cfe[i][b]; den += cfe[i][a] * Pf[a]; er -= th[a] * cfe[i][a]; }
!   for (a = 0; a < NF; a++) th[a] += Pf[a] / den * er;
!   for (a = 0; a < NF; a++) for (b = 0; b < NF; b++) Pq[a * NF + b] = (Pq[a * NF + b] - Pf[a] * Pf[b] / den) / V[pLAMR];
!   { double tr = 0; for (a = 0; a < NF; a++) tr += Pq[a * NF + a]; if (!(tr < PTMAX)) { double sc = tr > 0 && tr < 1e300 ? PTMAX / tr : 0; for (a = 0; a < NF * NF; a++) Pq[a] *= sc; if (sc == 0) for (a = 0; a < NF; a++) Pq[a * NF + a] = V[pDR]; } }
! }
! /* (10.3) la loi K (vloiK) seulement aux points vi et vi + 1 : rend c[vi + 1] - c[vi] (mêmes opérations, aux seuls points utiles) */
! double vloiK_qq(double mu, double sg, int vi) {
!   double s = 4 * sg + 2, wg = 0.05 * 0.0 + 1e-6, t, q, T[4], c0, c1, a0, d; int a = (int)__builtin_floor(mu + 0.5 - CW * s), b = (int)__builtin_ceil(mu + 0.5 + CW * s), e0, pt[4], u, v;
!   if (a < 0) a = 0; if (b > 256) b = 256;
!   e0 = b + 1 < 0 ? 0 : b + 1; pt[0] = 0; pt[1] = 256; pt[2] = vi; pt[3] = vi + 1;
!   for (u = 0; u < 4; u++) T[u] = pt[u] >= e0 ? wg : 0;
!   if (a <= b) { int fin = -1; for (u = 0; u < 4; u++) if (pt[u] >= a && pt[u] <= b && pt[u] > fin) fin = pt[u];
!     t = qm_exp(-(a - 0.5 - mu) / s); q = qm_exp(-1 / s);
!     for (v = a; v <= fin; v++) { for (u = 0; u < 4; u++) if (pt[u] == v) T[u] = wg / (1 + t); t *= q; } }
!   a0 = T[0]; d = T[1] - a0;
!   if (d < 1e-200) { c0 = vi / 256.0; c1 = (vi + 1) / 256.0; } else { c0 = (T[2] - a0) / d; c1 = (T[3] - a0) / d; }
!   return c1 - c0;
! }
! /* (10.4) codage ordinaire : les deux lois d'un devin (écarts sA et sB) seulement aux points cpu[] du chemin (croissants ;
!    le premier est toujours 0 et le dernier 256). Mêmes valeurs que loi() en ces points : les 4 cloches font leur suite de
!    multiplications côte à côte (chaque voie s'arrête, multipliée par 1, une fois son dernier point utile atteint), et on ne
!    divise qu'aux points utiles. */
! void vlois_pts(double mu, double sA, double sB, double *vA, double *vB) {
!   v4d Tv[258], tcv, qv, lastv, uv, un = V4(1.0), wv, Xv[24];
!   double sgx[4], w[4], tc[4], qc[4], lastd[4]; int a[4], b[4], L[4], ea[4], K, j, u, umax = -1, np = cnpu;
!   sgx[0] = sA; sgx[1] = sA * V[pC2]; sgx[2] = sB; sgx[3] = sB * V[pC2]; w[0] = w[2] = 1 - V[pPI2]; w[1] = w[3] = V[pPI2];
!   for (K = 0; K < 4; K++) { double sg = sgx[K]; int last = -1;
!     a[K] = (int)__builtin_floor(mu + 0.5 - CW * sg); b[K] = (int)__builtin_ceil(mu + 0.5 + CW * sg); if (a[K] < 0) a[K] = 0; if (b[K] > 256) b[K] = 256;
!     L[K] = a[K] <= b[K] ? b[K] - a[K] + 1 : 0; ea[K] = b[K] + 1 < 0 ? 0 : b[K] + 1; tc[K] = 0; qc[K] = 0;
!     if (L[K]) { tc[K] = qm_exp(-(a[K] - 0.5 - mu) / sg); qc[K] = qm_exp(-1 / sg);
!       for (j = 0; j < np; j++) if (cpu[j] >= a[K] && cpu[j] <= b[K]) last = cpu[j] - a[K]; }
!     lastd[K] = last; if (last > umax) umax = last; }
!   __builtin_memcpy(&tcv, tc, 32); __builtin_memcpy(&qv, qc, 32); __builtin_memcpy(&lastv, lastd, 32); __builtin_memcpy(&wv, w, 32);
!   for (u = 0; u <= umax; u++) { double ud = u; uv = (v4d){ud, ud, ud, ud}; Tv[u] = tcv; qv = VSEL((v4u)(uv >= lastv), un, qv); tcv = tcv * qv; }
!   for (j = 0; j < np; j++) { double t4[4], x4[4]; v4d x;
!     for (K = 0; K < 4; K++) { int r = cpu[j] - a[K]; if (r < 0) r = 0; if (r > umax) r = umax < 0 ? 0 : umax; t4[K] = umax >= 0 ? ((double *)&Tv[r])[K] : 0; }
!     __builtin_memcpy(&x, t4, 32); x = wv / (un + x); __builtin_memcpy(x4, &x, 32);
!     for (K = 0; K < 4; K++) x4[K] = cpu[j] >= ea[K] ? w[K] : (L[K] && cpu[j] >= a[K]) ? x4[K] : 0;
!     __builtin_memcpy(&Xv[j], x4, 32); }
!   for (K = 0; K < 4; K += 2) { double *vo = K == 0 ? vA : vB, t[24], a0, d;
!     for (j = 0; j < np; j++) t[j] = ((double *)&Xv[j])[K] + ((double *)&Xv[j])[K + 1];   /* 1re cloche, puis la 2e ajoutée (0 + x = x) */
!     a0 = t[0]; d = t[np - 1] - a0;
!     for (j = 0; j < np; j++) vo[j] = d < 1e-200 ? cpu[j] / 256.0 : (t[j] - a0) / d; }
! }
! /* étape 2, une tâche : le devin e (ses moindres carrés, sa prévision, ses deux lois) */
! void vdev(int e) {
!   int g = e / NS, s = e % NS, ns = cszl[g][s], f = cfam[g], k = ck, i; const double *rc = f ? crd[f - 1] : cr;
!   double w[MAXN], m = f ? px(cx, cy, cref[f - 1]) + cbD[f - 1] : cbase, md = cmd, sc, rA, rB, ls = 0;
!   if (chol(MA[g], MB[g], ns, V[pNU], w)) for (i = 0; i < ns; i++) m += w[i] * rc[i];
!   if (m < -32) m = -32; if (m > 287) m = 287; cmu[e] = m;
!   rA = __builtin_sqrt((cseA[e] + V[pW0] * V[pS0] * V[pS0]) / (cswA + V[pW0])); rB = __builtin_sqrt((cseB[e] + V[pW0] * V[pS0] * V[pS0]) / (cswB + V[pW0]));
!   if (ccod) {   /* (10.4) codage ordinaire : les deux lois aux seuls points du chemin, puis xi, produits du mélange, coûts, mise à jour */
!     double sA, sB, vA[24], vB[24]; int h, q, j2; float *l = LOS + (unsigned long long)(cr0 * 3 + k) * NE;
!     sA = V[pA] * md * rA; if (sA < 0.15) sA = 0.15; csg[2 * e] = sA;
!     cfe[e][0] = 1; cfe[e][1] = qm_log(rA); cfe[e][2] = qm_log(rB); cfe[e][3] = qm_log(cact); cfe[e][4] = qm_log(0.25 + czprev); cfe[e][5] = qm_log(1 + cgrad);
!     for (i = 0; i < NF; i++) ls += TH[k][e][i] * cfe[e][i];
!     if (ls < -3) ls = -3; if (ls > 6) ls = 6; sB = V[pAR] * qm_exp(ls); if (sB < 0.15) sB = 0.15; csg[2 * e + 1] = sB;
!     vlois_pts(m, sA, sB, vA, vB);
!     for (h = 0; h < 2; h++) { int li = 2 * e + h; const double *vv = h ? vB : vA; double o = com2[li], qq, ta[8], tb[8], tc8[8]; v4d va, vb, vc, r;
!       for (j2 = 7; j2 >= 0; j2--) { int q0 = (7 - j2) * 3; ta[j2] = vv[cpi[q0 + 2]]; tb[j2] = vv[cpi[q0]]; tc8[j2] = vv[cpi[q0 + 1]]; }
!       for (q = 0; q < 8; q += 4) { __builtin_memcpy(&va, ta + q, 32); __builtin_memcpy(&vb, tb + q, 32); __builtin_memcpy(&vc, tc8 + q, 32); { v4d n_ = va - vc, d_ = va - vb; vst4p(&n_, &d_, &r); } __builtin_memcpy(XI[li] + q, &r, 32); }
!       if (o != 0) for (q = 0; q < 24; q++) PP[li][q] = o * vv[cpi[q]];
!       { int i0 = -1, i1 = -1; for (q = 0; q < cnpu; q++) { if (cpu[q] == cvv) i0 = q; if (cpu[q] == cvv + 1) i1 = q; }
!         qq = vv[i1] - vv[i0]; l[li] = (float)(qq < 1e-7 ? 16.1 : -qm_log(qq)); } }
!     vrls(e, cvact, k, ERR + (unsigned long long)(cr0 * 3 + k) * NM);
!     return; }
!   sc = V[pA] * md * rA; if (sc < 0.15) sc = 0.15; csg[2 * e] = sc; loi(m, sc, V[pC2], V[pPI2], C[2 * e]);
!   if (cdk) vremap(C[2 * e], CR[2 * e], cbs);
!   if (cxi) vxi(cdk ? CR[2 * e] : C[2 * e], cvv, XI[2 * e]);
!   cfe[e][0] = 1; cfe[e][1] = qm_log(rA); cfe[e][2] = qm_log(rB); cfe[e][3] = qm_log(cact); cfe[e][4] = qm_log(0.25 + czprev); cfe[e][5] = qm_log(1 + cgrad);
!   for (i = 0; i < NF; i++) ls += TH[k][e][i] * cfe[e][i];
!   if (ls < -3) ls = -3; if (ls > 6) ls = 6; sc = V[pAR] * qm_exp(ls); if (sc < 0.15) sc = 0.15; csg[2 * e + 1] = sc; loi(m, sc, V[pC2], V[pPI2], C[2 * e + 1]);
!   if (cdk) vremap(C[2 * e + 1], CR[2 * e + 1], cbs);
!   if (cxi) vxi(cdk ? CR[2 * e + 1] : C[2 * e + 1], cvv, XI[2 * e + 1]);
! }
! void vtache(int it) {
!   if (vp_phase == 2) { vdev(it); return; }
!   if (vp_phase == 3) { if (it < 4) vmel(it); else vloiK(); return; }
!   if (vt_g[ck][it] < 0) vecarts(); else if (vavx2 > 0) vfen_avx2(it); else vfen_gen(it);
! }
! /* prendre les tâches de l'étape g tant qu'il en reste (chacune une seule fois). « cur » porte ensemble le numéro de
!    l'étape, son nombre de tâches et la prochaine tâche : un fil en retard ne peut rien prendre d'une étape finie */
! void vp_travail(VPool *P, long long g) {
!   for (;;) {
!     long long c = __atomic_load_n(&P->cur, __ATOMIC_ACQUIRE);
!     if ((c >> 16) != g || (c & 255) >= ((c >> 8) & 255)) return;
!     if (!__atomic_compare_exchange_n(&P->cur, &c, c + 1, 0, __ATOMIC_ACQ_REL, __ATOMIC_ACQUIRE)) continue;
!     vtache((int)(c & 255));
!     __atomic_fetch_add(&P->done, 1, __ATOMIC_ACQ_REL);
!   }
! }
! /* le fil de la voix : une étape de n tâches, partagée avec les fils d'aide ; revient quand toutes sont faites */
! void vp_lance(int n) {
!   VPool *P = VP; int i;
!   if (!P || VNFIL <= 1) { for (i = 0; i < n; i++) vtache(i); return; }
!   { long long g = P->gen + 1; int a = 0;
!     vp_n = n; __atomic_store_n(&P->done, 0, __ATOMIC_RELAXED);
!     __atomic_store_n(&P->cur, g << 16 | (long long)n << 8, __ATOMIC_RELEASE);
!     __atomic_store_n(&P->gen, g, __ATOMIC_RELEASE);
!     vp_travail(P, g);
!     while (__atomic_load_n(&P->done, __ATOMIC_ACQUIRE) < n) vattente(&a); }
! }
! /* un fil d'aide : travaille aux étapes publiées par la voix, jusqu'à l'arrêt */
! void vaide(VPool *P) {
!   long long g = __atomic_load_n(&P->gen, __ATOMIC_ACQUIRE); int a = 0;
!   while (!__atomic_load_n(&P->stop, __ATOMIC_ACQUIRE)) {
!     long long g2 = __atomic_load_n(&P->gen, __ATOMIC_ACQUIRE);
!     if (g2 != g) { g = g2; vp_travail(P, g); a = 0; } else vattente_aide(&a);
!   }
! }
! /* les tâches de l'étape 1 pour la couleur k : chaque groupe coupé en paquets de lignes d'à peu près le même travail
!    (la coupe ne change pas les nombres, seulement le partage) ; les plus grosses d'abord */
! void vt_prepare(int k) {
!   int g, i, n = 0, nf = VNFIL < 1 ? 1 : VNFIL; double cg[NG + 1], tot = 0, cible, cl[MAXN], tc[128]; int ng, nch, a, b, ordre[128], u, v;
!   signed char tg[128]; unsigned char t0[128], t1[128];
!   for (g = 0; g < NG; g++) { int di, dj; double np = 0, sr = 0; ng = cngm[g]; cg[g] = 0; if (ng <= 0) continue;
!     for (dj = 0; dj <= RG[g]; dj++) for (di = MAXR - RG[g]; di <= MAXR + RG[g]; di++) if ((dj > 0 || di < MAXR) && wt[g][di][dj] > 0) np++;
!     for (i = 0; i < ng; i++) sr += ((i + 4) / 4) + 1.5;
!     cg[g] = np * (sr + 4 + ng / 4.0); tot += cg[g]; }
!   cg[NG] = 0; { int di, dj; for (dj = 0; dj <= RSs; dj++) for (di = MAXR - RSs; di <= MAXR + RSs; di++) if ((dj > 0 || di < MAXR) && (wA[di][dj] > 0 || wB[di][dj] > 0 || wM[di][dj] > 0)) cg[NG] += 2 * NM + NE / 2.0; }
!   tot += cg[NG]; cible = nf > 1 ? tot / (nf * 2.5) : tot + 1;
!   tg[n] = -1; t0[n] = 0; t1[n] = 0; tc[n] = cg[NG]; n++;
!   for (g = 0; g < NG; g++) { double s = 0, acc = 0; ng = cngm[g]; if (ng <= 0) continue;
!     { int nb4 = (ng + 3) / 4, ba, bb;   /* (10.3) des paquets de 4 lignes : les coupes tombent sur des multiples de 4 */
!       nch = (int)(cg[g] / cible + 0.5); if (nch < 1) nch = 1; if (nch > nb4) nch = nb4; if (n + nch > 128) nch = 128 - n; if (nch < 1) nch = 1;
!       for (i = 0; i < nb4; i++) { cl[i] = 4.0 * (i + 1) + 3; s += cl[i]; }
!       ba = 0; for (u = 0; u < nch; u++) { acc = 0; if (u == nch - 1) bb = nb4; else { double vis = s * (u + 1) / nch, deja = 0; for (i = 0; i < nb4; i++) { deja += cl[i]; if (deja >= vis - 1e-9) break; } bb = i + 1; if (bb <= ba) bb = ba + 1; if (bb > nb4 - (nch - 1 - u)) bb = nb4 - (nch - 1 - u); }
!         for (i = ba; i < bb; i++) acc += cl[i];
!         a = 4 * ba; b = 4 * bb < ng ? 4 * bb : ng;
!         tg[n] = (signed char)g; t0[n] = (unsigned char)a; t1[n] = (unsigned char)b; tc[n] = cg[g] * acc / s; n++; ba = bb; } }
!   }
!   for (i = 0; i < n; i++) ordre[i] = i;
!   for (u = 1; u < n; u++) { v = ordre[u]; for (i = u - 1; i >= 0 && tc[ordre[i]] < tc[v]; i--) ordre[i + 1] = ordre[i]; ordre[i + 1] = v; }
!   for (i = 0; i < n; i++) { vt_g[k][i] = tg[ordre[i]]; vt_i0[k][i] = t0[ordre[i]]; vt_i1[k][i] = t1[ordre[i]]; }
!   vt_n[k] = n; vt_nfil[k] = nf; for (g = 0; g < NG; g++) vt_ngm[k][g] = cngm[g];
! }
! void passe(void) {
!   int x, y, k, i, j, g, s, v, R[NG], Rm = 0, sz[3][2][NS], szd[2][NS], RSA = (int)V[pRSA], RSB = (int)V[pRSB], RM = (int)V[pRM], FX = IDX[pFX];
!   static short C1v[256], C1n[256], C2v[65536], C2n[65536], LN[3][4096]; static int LV[3][4096];
!   Mix mx[NMIX], mf; const int nsets[NMIX] = {24, 96, 72, 120, NFL};
!   for (g = 0; g < NG; g++) { R[g] = (int)V[pR + 2 * g]; if (R[g] > Rm) Rm = R[g]; RG[g] = R[g]; }
!   for (g = 0; g < 3; g++) for (j = 0; j < 2; j++) for (s = 0; s < NS; s++) sz[g][j][s] = (int)V[pSZ + g * 6 + j * 3 + s];
!   for (g = 0; g < 2; g++) for (s = 0; s < NS; s++) szd[g][s] = (int)V[pSZD + g * 3 + s];
!   if (RSA > Rm) Rm = RSA; if (RSB > Rm) Rm = RSB; if (RM > Rm) Rm = RM; if ((FX & 64) && (int)V[pRK] > Rm) Rm = (int)V[pRK];
!   RSs = RSA; if (RSB > RSs) RSs = RSB; if (RM > RSs) RSs = RM;
!   for (k = 0; k < 3; k++) vt_n[k] = 0;
!   if (vavx2 < 0) vavx2 = vcpu_avx2();
! #ifdef VSANSAVX2
!   vavx2 = 0;
! #endif
!   EMZ = __builtin_calloc((unsigned long long)W * NRR * 3, sizeof(float));
!   for (i = 0; i <= 2 * MAXR; i++) for (j = 0; j <= MAXR; j++) {
!     double d = __builtin_sqrt((double)(i - MAXR) * (i - MAXR) + (double)j * j);
!     for (g = 0; g < NG; g++) wt[g][i][j] = d <= R[g] + 0.01 ? qm_pow(V[pR + 2 * g + 1], d) : 0;
!     wA[i][j] = d <= RSA + 0.01 ? qm_pow(V[pRHOSA], d) : 0; wB[i][j] = d <= RSB + 0.01 ? qm_pow(V[pRHOSB], d) : 0; wM[i][j] = d <= RM + 0.01 ? qm_pow(V[pRHOM], d) : 0; wK[i][j] = (FX & 64) && d <= (int)V[pRK] + 0.01 ? qm_pow(V[pRHOK], d) : 0;
!   }
!   for (i = 0; i < NMIX; i++) { mixnew(&mx[i], NI, nsets[i]); for (s = 0; s < nsets[i]; s++) { double *w = mx[i].w + s * NI; for (j = 0; j < NE; j++) w[j] = V[pWI] / NE; w[NE] = V[pWL]; } }
!   mixnew(&mf, NMIX, 96); for (s = 0; s < 96; s++) for (i = 0; i < NMIX; i++) mf.w[s * NMIX + i] = 1.0 / NMIX;
!   for (k = 0; k < 3; k++) for (i = 0; i < NM; i++) { static const double T0[NF] = {-0.3, 0.5, 0.5, 0, 0, 0}; for (j = 0; j < NF; j++) TH[k][i][j] = T0[j]; for (j = 0; j < NF * NF; j++) PM[k][i][j] = (j % (NF + 1)) == 0 ? V[pDR] : 0; }
!   for (s = 0; s < NFL; s++) for (i = 0; i < NAPM; i++) APM[s][i] = sq((i - 12) * (2.0 / 3));
!   for (i = 0; i < 256; i++) C1n[i] = -1; for (i = 0; i < 65536; i++) C2n[i] = -1;
!   __builtin_memset(HK, 0, sizeof HK); __builtin_memset(HC, 0, sizeof HC);
!   for (i = 0; i < 3; i++) for (j = 0; j < 4096; j++) LN[i][j] = -1;
!   for (y = 0; y < H; y++) {
!    for (x = 0; x < W; x++) {
!     int t0 = y * W + x, r0 = (y % NRR) * W + x, fl, eqc, eq6; double zprev = 1;
!     { int c; eq6 = 0; { int kk, e1 = 1, e2 = 1, e3 = 1, e4 = 1, e5 = 1, e6 = 1; for (kk = 0; kk < 3; kk++) { if (P(x, y, 1, 0, kk) != P(x, y, 1, 1, kk)) e1 = 0; if (P(x, y, 0, 1, kk) != P(x, y, 1, 1, kk)) e2 = 0; if (P(x, y, 0, 1, kk) != P(x, y, -1, 1, kk)) e3 = 0; if (P(x, y, 1, 0, kk) != P(x, y, 2, 0, kk)) e4 = 0; if (P(x, y, 0, 1, kk) != P(x, y, 0, 2, kk)) e5 = 0; if (P(x, y, 1, 0, kk) != P(x, y, 0, 1, kk)) e6 = 0; } eq6 = e1 | e2 << 1 | e3 << 2 | e4 << 3 | e5 << 4 | e6 << 5; }
!       c = __builtin_popcount(eq6); fl = c == 0 ? 0 : c <= 2 ? 1 : c <= 5 ? 2 : 3; }
!     int copie = 0;
!     if (PROF1 && x > 0 && y > 0) {   /* les décisions « égal à W », puis « égal à N », comme ImageCM13 (profil 1) */
!       int iW = t0 - 1, iN = t0 - W, iNW = t0 - W - 1, iNE = x + 1 < W ? t0 - W + 1 : iN, iWW = x > 1 ? t0 - 2 : iW, iNN = y > 1 ? t0 - 2 * W : iN, eq, dcs;
! #define EQP(a, b) (im[(a) * 3] == im[(b) * 3] && im[(a) * 3 + 1] == im[(b) * 3 + 1] && im[(a) * 3 + 2] == im[(b) * 3 + 2])
!       eq = EQP(iW, iNW) | EQP(iN, iNW) << 1 | EQP(iN, iNE) << 2 | EQP(iW, iWW) << 3 | EQP(iN, iNN) << 4 | EQP(iW, iN) << 5;
!       if ((eq & 7) == 7 || (eq & 33) == 33) for (dcs = 0; dcs < 2; dcs++) {
!         int iref = dcs == 0 ? iW : iN, b;
!         if (dcs == 1 && (eq & 32)) break;
!         b = code(32768, vdec ? 0 : EQP(t0, iref)); if (vstop) return;
!         if (b) { copie = 1; if (vdec) { im[t0 * 3] = im[iref * 3]; im[t0 * 3 + 1] = im[iref * 3 + 1]; im[t0 * 3 + 2] = im[iref * 3 + 2]; } break; }
!       }
! #undef EQP
!     }
!     for (k = 0; k < 3; k++) {
!       double *r = REG + (unsigned long long)(r0 * 3 + k) * MAXN, *rd[2];
!       double base, bD[2] = {0, 0}, lmin, so, mul = 0, sgl = 0, sop = 0, xi[NI], om[NE];
!       int n = regs(x, y, k, r, &base), nd = 0, lo, kc = k > 0, qs, vm, bg = 0, cop[NCOP], cv = -1, cn2 = 0, ref[2], lk = 0, lv = -1, ln = -1;
!       ref[0] = k - 1; ref[1] = k == 2 ? 0 : k - 1;
!       for (g = 0; g < 2; g++) { rd[g] = REGD[g] + (unsigned long long)(r0 * 3 + k) * ND; if (k > 0) nd = regsD(x, y, k, ref[g], rd[g], &bD[g]); }
!       for (g = 0; g < NG; g++) { cngm[g] = 0; cfam[g] = (g >= 3 && k > 0) ? g - 2 : 0;
!         for (s = 0; s < NS; s++) { int qq = g < 3 ? sz[g][kc][s] : k > 0 ? szd[g - 3][s] : sz[g - 3][0][s], lim = cfam[g] ? nd : n; cszl[g][s] = qq > lim ? lim : qq; if (cszl[g][s] > cngm[g]) cngm[g] = cszl[g][s]; } }
!       cact = __builtin_fabs(r[k]) + 1; cgrad = __builtin_fabs(r[k] - r[k + 1]) + __builtin_fabs(-r[k] - r[k + 2]);
!       cop[0] = P(x, y, 1, 0, k); cop[1] = P(x, y, 0, 1, k); cop[2] = P(x, y, 1, 1, k); cop[3] = P(x, y, -1, 1, k);
!       eqc = 0; if (k > 0) { int eW = 1, eN = 1; for (i = 0; i < k; i++) { if (px(x, y, i) != P(x, y, 1, 0, i)) eW = 0; if (px(x, y, i) != P(x, y, 0, 1, i)) eN = 0; } eqc = eW ? 1 : eN ? 2 : 0; }
!       if (k == 1) { cv = C1v[px(x, y, 0)]; cn2 = C1n[px(x, y, 0)]; } else if (k == 2) { cv = C2v[px(x, y, 0) * 256 + px(x, y, 1)]; cn2 = C2n[px(x, y, 0) * 256 + px(x, y, 1)]; }
!       { u32 h = (u32)(P(x, y, 1, 0, 0) << 16 | P(x, y, 1, 0, 1) << 8 | P(x, y, 1, 0, 2)) * 2654435761u; if (k == 0) h ^= (u32)(P(x, y, 0, 1, 0) << 16 | P(x, y, 0, 1, 1) << 8 | P(x, y, 0, 1, 2)) * 0x85EBCA77u; else h ^= (u32)(k == 1 ? px(x, y, 0) + 1 : (px(x, y, 0) << 8 | px(x, y, 1)) + 77777) * 0xC2B2AE3Du;
!         h ^= h >> 15; h *= 0x27D4EB2Fu; lk = h >> 20; if (FX & 32) { lv = LV[k][lk]; ln = LN[k][lk]; } }
!       /* les deux étapes partagées */
!       cx = x; cy = y; ck = k; cn = n; cnd = nd; cref[0] = ref[0]; cref[1] = ref[1]; cr = r; crd[0] = rd[0]; crd[1] = rd[1]; cbase = base; cbD[0] = bD[0]; cbD[1] = bD[1]; czprev = zprev;
!       { int ok = vt_n[k] > 0 && vt_nfil[k] == (VNFIL < 1 ? 1 : VNFIL); for (g = 0; g < NG && ok; g++) if (vt_ngm[k][g] != cngm[g]) ok = 0; if (!ok) vt_prepare(k); }
!       vp_phase = 1; vp_lance(vt_n[k]);
!       cmd = (1 + V[pGAM] * (zprev - 1)) * qm_pow(cact / 4.0, V[pACT] * 0.25);
!       int dk = DIF && k > 0, bs = dk ? im[t0 * 3] + OFF[k - 1] : 0;
! #define VS(u) (dk ? (bs - (u)) & 255 : (u))
!       cdk = dk; cbs = bs; cxi = !vdec; cvv = vdec ? 0 : VS(im[t0 * 3 + k]);
!       /* (10.3) les poids du mélange des lois ne dépendent que des coûts (étape 1) : calculés avant l'étape 2 */
!       { double lmin2; lmin = clm[0]; for (i = 1; i < NP; i++) if (clm[i] < lmin) { lmin = clm[i]; bg = i; }
!         bg = (bg / NV) / NS;
!         lmin2 = lmin; for (i = NP; i < NE; i++) if (clm[i] < lmin2) lmin2 = clm[i];
!         so = 0; for (i = 0; i < NE; i++) { com2[i] = (FX & 64) || i < NP ? qm_exp(-V[pETA] * (clm[i] - lmin2)) : 0; so += com2[i]; } cso = so; }
!       ccod = !vdec && !dk && !(FX & 64); cr0 = r0; cvact = vdec ? 0 : im[t0 * 3 + k];
!       if (ccod) { int lo2 = 0, q = 0, q2; for (j = 7; j >= 0; j--) { int rg = 1 << j; cpts[q++] = lo2; cpts[q++] = lo2 + rg; cpts[q++] = lo2 + 2 * rg; if ((cvv >> j) & 1) lo2 += rg; }
!         { unsigned long long bm[5] = {0, 0, 0, 0, 0}; static short inv[257]; int w5;   /* (10.4) les points distincts, croissants (0 et 256 toujours) */
!           for (q = 0; q < 24; q++) bm[cpts[q] >> 6] |= 1ull << (cpts[q] & 63);
!           cnpu = 0; for (w5 = 0; w5 < 5; w5++) { unsigned long long b5 = bm[w5]; while (b5) { int p5 = w5 * 64 + __builtin_ctzll(b5); inv[p5] = (short)cnpu; cpu[cnpu++] = p5; b5 &= b5 - 1; } }
!           for (q = 0; q < 24; q++) cpi[q] = inv[cpts[q]]; } }
!       vp_phase = 2; vp_lance(NM);
!       for (i = 0; i < NP; i++) { om[i] = qm_exp(-V[pETA] * (clm[i] - lmin)); sop += om[i]; mul += om[i] * cmu[i >> 1]; sgl += om[i] * csg[i]; }
!       mul /= sop; sgl /= sop;
!       cmul = mul; csgl = sgl;
!       if (ccod) {   /* (10.3) codage ordinaire : le mélange aux seuls points du chemin (produits faits par les tâches), coûts des lois K */
!         double qa[24]; int q; float lk; for (q = 0; q < 24; q++) qa[q] = 0;
!         for (i = 0; i < NE; i++) { if (com2[i] == 0) continue; for (q = 0; q < 24; q++) qa[q] += PP[i][q]; }
!         for (q = 0; q < 24; q++) C[NE][cpts[q]] = (1 - V[pEPS]) * qa[q] / so + V[pEPS] * cpts[q] / 256.0;
!         CW = 14; { double qq = vloiK_qq(mul, sgl, cvv); lk = (float)(qq < 1e-7 ? 16.1 : -qm_log(qq)); } CW = 40;
!         LOS[(unsigned long long)(r0 * 3 + k) * NE + NP] = lk; LOS[(unsigned long long)(r0 * 3 + k) * NE + NP + 1] = lk;
!       } else {   /* étape 3 (10.3) : le mélange des lois par tranches, et les lois K (avant, si elles comptent dans le mélange) */
!         CW = 14; if (FX & 64) vloiK();
!         vp_phase = 3; vp_lance(FX & 64 ? 4 : 5); CW = 40;
!         if (dk) vremap(C[NE], CR[NE], bs);
!       }
!       qs = sgl < 1.5 ? 0 : sgl < 3 ? 1 : sgl < 6 ? 2 : 3; vm = (int)(mul + 0.5); if (vm < 0) vm = 0; if (vm > 255) vm = 255;
!       v = (vdec && !copie) ? 0 : VS(im[t0 * 3 + k]); lo = 0;
!       double (*CX)[257] = dk ? CR : C;   /* (10.3) les lois remappées sont à part */
!       if (dk) {
!         vm = VS(vm); for (i = 0; i < NCOP; i++) cop[i] = VS(cop[i]); if (cv >= 0) cv = VS(cv); if (lv >= 0) lv = VS(lv); }
!       for (j = 7; j >= 0; j--) {
!         int rg = 1 << j, bit, p16, sa = k * 8 + j, pf = lo >> (j + 1), pm = vm >> (j + 1), set[NMIX], ia; double xf[NMIX], pfin, pa, u, fr, *ap;
!         if (cxi) {   /* (10.3) au codage : les xi des lois des devins sont déjà faits (étape 2) */
!           for (i = 0; i < NP; i++) xi[i] = XI[i][j];
!           for (i = NP; i <= NE; i++) { if (i < NE && !(FX & 64)) { xi[i] = 0; continue; } { double den = CX[i][lo + 2 * rg] - CX[i][lo], num = CX[i][lo + 2 * rg] - CX[i][lo + rg]; xi[i] = den > 1e-12 ? st(num / den) : 0; } }
!         } else {
!           for (i = 0; i + 4 <= NE; i += 4) {   /* (10.4) 4 lois à la fois : mêmes opérations */
!             v4d va = {CX[i][lo + 2 * rg], CX[i + 1][lo + 2 * rg], CX[i + 2][lo + 2 * rg], CX[i + 3][lo + 2 * rg]}, vb = {CX[i][lo], CX[i + 1][lo], CX[i + 2][lo], CX[i + 3][lo]}, vc = {CX[i][lo + rg], CX[i + 1][lo + rg], CX[i + 2][lo + rg], CX[i + 3][lo + rg]}, r;
!             { v4d n_ = va - vc, d_ = va - vb; vst4p(&n_, &d_, &r); } __builtin_memcpy(xi + i, &r, 32); }
!           for (; i <= NE; i++) { double den = CX[i][lo + 2 * rg] - CX[i][lo], num = CX[i][lo + 2 * rg] - CX[i][lo + rg]; xi[i] = den > 1e-12 ? st(num / den) : 0; }
!           if (!(FX & 64)) { xi[NP] = 0; xi[NP + 1] = 0; } }
!         xi[NE + 1] = 0.3;
!         for (i = 0; i < NCOP; i++) xi[NE + 2 + i] = (FX & 1) && (cop[i] >> (j + 1)) == pf ? (((cop[i] >> j) & 1) ? 2.0 : -2.0) : 0;
!         { double a = (FX & 2) && cn2 >= 0 && (cv >> (j + 1)) == pf ? (((cv >> j) & 1) ? 1.0 : -1.0) : 0; xi[NE + 2 + NCOP] = 2 * a; xi[NE + 3 + NCOP] = a * (cn2 > 4 ? 4 : cn2) * 0.5; }
!         for (i = 0; i < 2; i++) { int ok = (FX & 4) && topn[i] >= 3, qq, tv = 0; if (ok) { for (qq = 0; qq < k; qq++) if (((top[i] >> (16 - 8 * qq)) & 255) != px(x, y, qq)) ok = 0; tv = VS((top[i] >> (16 - 8 * k)) & 255); }
!           xi[NE + 4 + NCOP + i] = ok && (tv >> (j + 1)) == pf ? (((tv >> j) & 1) ? 1.5 : -1.5) : 0; }
!         { double a = ln >= 0 && (lv >> (j + 1)) == pf ? (((lv >> j) & 1) ? 1.0 : -1.0) : 0; xi[NE + 6 + NCOP] = 2 * a; xi[NE + 7 + NCOP] = a * (ln > 4 ? 4 : ln) * 0.5; }
!         set[0] = sa; set[1] = sa * 4 + qs; set[2] = sa * 3 + (pf == pm ? 0 : pf < pm ? 1 : 2); set[3] = sa * 5 + bg; set[4] = (sa * 4 + fl) * 3 + eqc;
!         if (FX & 16) for (i = 1; i < NMIX; i++) if (mx[i].n[set[i]] == 0) __builtin_memcpy(mx[i].w + set[i] * NI, mx[0].w + set[0] * NI, NI * sizeof(double));
!         { const double *w0 = mx[0].w + set[0] * NI, *w1 = mx[1].w + set[1] * NI, *w2 = mx[2].w + set[2] * NI, *w3 = mx[3].w + set[3] * NI, *w4 = mx[4].w + set[4] * NI; double s0 = 0, s1 = 0, s2 = 0, s3 = 0, s4 = 0;
!           for (i = 0; i < NI; i++) { double xx = xi[i]; s0 += w0[i] * xx; s1 += w1[i] * xx; s2 += w2[i] * xx; s3 += w3[i] * xx; s4 += w4[i] * xx; }
!           xf[0] = s0 < -14 ? -14 : s0 > 14 ? 14 : s0; xf[1] = s1 < -14 ? -14 : s1 > 14 ? 14 : s1; xf[2] = s2 < -14 ? -14 : s2 > 14 ? 14 : s2; xf[3] = s3 < -14 ? -14 : s3 > 14 ? 14 : s3; xf[4] = s4 < -14 ? -14 : s4 > 14 ? 14 : s4; }
!         pfin = sq(mixp(&mf, sa * 4 + fl, xf));
!         u = (st(pfin) + 8) * 1.5; if (u < 0) u = 0; if (u > NAPM - 1.001) u = NAPM - 1.001; ia = (int)u; fr = u - ia; ap = APM[set[4]] + ia;
!         pa = ap[0] * (1 - fr) + ap[1] * fr; pa = pfin * (1 - V[pAPW]) + pa * V[pAPW];
!         p16 = (int)(pa * 65536 + 0.5); if (p16 < 1) p16 = 1; if (p16 > 65535) p16 = 65535;
!         if (!copie) { double den = CX[NE][lo + 2 * rg] - CX[NE][lo], num = CX[NE][lo + 2 * rg] - CX[NE][lo + rg], pm2 = den > 1e-12 ? num / den : 0.5; int q2 = (int)(pm2 * 65536 + 0.5); if (q2 < 1) q2 = 1; if (q2 > 65535) q2 = 65535; g_p2 = q2; }
!         bit = copie ? (v >> j) & 1 : code(p16, (v >> j) & 1);
!         ap[0] += V[pAPR] * (1 - fr) * (bit - ap[0]); ap[1] += V[pAPR] * fr * (bit - ap[1]);
!         mixu(&mf, sa * 4 + fl, xf, bit - pfin, V[pLR2]);
!         for (i = 0; i < NMIX; i++) mixu(&mx[i], set[i], xi, bit - sq(xf[i]), V[pLR1]);
!         if (bit) lo += rg;
!       }
!       v = VS(lo); im[t0 * 3 + k] = (u8)v; if (vstop) return;
! #undef VS
!       TV[r0 * 3 + k] = (float)(v - base);
!       for (g = 0; g < 2; g++) if (k > 0) TVD[g][r0 * 3 + k] = (float)(v - px(x, y, ref[g]) - bD[g]);
!       if (LN[k][lk] >= 0 && LV[k][lk] == v) { if (LN[k][lk] < 100) LN[k][lk]++; } else { LV[k][lk] = v; LN[k][lk] = 0; }
!       if (k == 1) { int qq = px(x, y, 0); if (C1n[qq] >= 0 && C1v[qq] == v) { if (C1n[qq] < 100) C1n[qq]++; } else { C1v[qq] = (short)v; C1n[qq] = 0; } }
!       else if (k == 2) { int qq = px(x, y, 0) * 256 + px(x, y, 1); if (C2n[qq] >= 0 && C2v[qq] == v) { if (C2n[qq] < 100) C2n[qq]++; } else { C2v[qq] = (short)v; C2n[qq] = 0; } }
!       if (k == 2) { int col = px(x, y, 0) << 16 | px(x, y, 1) << 8 | v; u32 h = ((u32)col * 2654435761u) >> (32 - HKB); while (HK[h] && HK[h] != col + 1) h = (h + 1) & ((1 << HKB) - 1); HK[h] = col + 1; HC[h]++;
!         if (col == top[0]) topn[0] = HC[h]; else if (HC[h] > topn[0]) { top[1] = top[0]; topn[1] = topn[0]; top[0] = col; topn[0] = HC[h]; } else if (col == top[1] || HC[h] > topn[1]) { top[1] = col; topn[1] = HC[h]; } }
!       { float *e = ERR + (unsigned long long)(r0 * 3 + k) * NM, *l = LOS + (unsigned long long)(r0 * 3 + k) * NE; double zz;
!         if (!ccod) {   /* (10.3) au codage ordinaire, les tâches des devins l'ont déjà fait */
!           for (i = 0; i < NM; i++) vrls(i, v, k, e);
!           { int vi = dk ? lo : v; for (i = 0; i < NE; i++) { double qq = CX[i][vi + 1] - CX[i][vi]; l[i] = (float)(qq < 1e-7 ? 16.1 : -qm_log(qq)); } } }
!         EMZ[r0 * 3 + k] = (float)((v - mul) / sgl > 8 ? 8 : (v - mul) / sgl < -8 ? -8 : (v - mul) / sgl);
!         zz = __builtin_fabs(v - mul) / sgl; if (zz > 6) zz = 6; zprev = k == 0 ? zz : 0.5 * (zprev + zz); }
!     }
!    }
!   }
!   for (i = 0; i < NMIX; i++) { __builtin_free(mx[i].w); __builtin_free(mx[i].n); } __builtin_free(mf.w); __builtin_free(mf.n);
! }
! /* la voix sur son fil : W x H, im = l'image dans l'ordre de nos couleurs (codage) ou 0 (relecture) */
! typedef struct { int W, H, dec; const unsigned char *im; VBlk *blk; int dif, off0, off1, prof1; void *pool; int nfil, var; } VArg;   /* (bêta 10.9) var : la façon */
! void *voix_fil(void *p) {
!   VArg *A = p; int i; unsigned long long np = (unsigned long long)A->W * A->H;
!   for (i = 0; i < NPAR; i++) IDX[i] = PT[i].def;
!   if (A->var == 1) { static const int V1[][2] = {{3, 19}, {4, 12}, {5, 20}, {7, 32}, {12, 3}, {13, 6}, {14, 10}, {16, 6}, {17, 14}, {20, 21}, {22, 5}, {23, 25}, {24, 4}, {27, 1}, {28, 8}, {33, 2}, {36, 8}, {37, 6}, {38, 4}, {39, 1}, {44, 1}, {45, 18}, {47, 5}, {48, 2}, {49, 5}, {50, 8}, {51, 16}, {52, 29}, {53, 5}, {54, 18}, {55, 4}, {57, 10}, {58, 11}, {59, 5}, {65, 3}, {66, 6}}; int z9; for (z9 = 0; z9 < (int)(sizeof(V1) / sizeof(V1[0])); z9++) IDX[V1[z9][0]] = V1[z9][1]; }   /* (bêta 10.9) façon 1 */
!   for (i = 0; i < NPAR; i++) V[i] = PT[i].lg ? PT[i].min * qm_pow(PT[i].pas, IDX[i]) : PT[i].min + PT[i].pas * IDX[i];
!   W = A->W; H = A->H; VB = A->blk; vdec = A->dec; vt = 0; vstop = 0; g_p2 = 32768; top[0] = top[1] = -1; topn[0] = topn[1] = 0; CW = 40; DIF = A->dif; OFF[0] = A->off0; OFF[1] = A->off1; PROF1 = A->prof1;
!   VP = (VPool *)A->pool; VNFIL = A->pool && A->nfil > 1 ? A->nfil : 1;
!   { int g, Rm = 0; for (g = 0; g < 5; g++) if ((int)V[pR + 2 * g] > Rm) Rm = (int)V[pR + 2 * g]; if ((int)V[pRSA] > Rm) Rm = (int)V[pRSA]; if ((int)V[pRSB] > Rm) Rm = (int)V[pRSB]; if ((int)V[pRM] > Rm) Rm = (int)V[pRM]; if ((int)V[pRK] > Rm) Rm = (int)V[pRK]; NRR = Rm + 2; }
!   { unsigned long long nr = (unsigned long long)W * NRR;
!   im = __builtin_calloc(np * 3, 1); REG = __builtin_calloc(nr * 3 * MAXN + 8, sizeof(double)); TV = __builtin_calloc(nr * 3, sizeof(float)); ERR = __builtin_calloc(nr * 3 * NM, sizeof(float)); LOS = __builtin_calloc(nr * 3 * NE, sizeof(float));
!   for (i = 0; i < 2; i++) { REGD[i] = __builtin_calloc(nr * 3 * ND + 8, sizeof(double)); TVD[i] = __builtin_calloc(nr * 3, sizeof(float)); } }
!   if (!vdec) __builtin_memcpy(im, A->im, np * 3);
!   vt_att = 0; vt_deb = vtsc();
!   passe();
!   { unsigned long long tt = vtsc() - vt_deb; vt_pm = tt > 0 ? (long long)(vt_att * 1000.0 / tt) : 0; }
!   __builtin_free(im); __builtin_free(REG); __builtin_free(TV); __builtin_free(ERR); __builtin_free(LOS); __builtin_free(EMZ);
!   for (i = 0; i < 2; i++) { __builtin_free(REGD[i]); __builtin_free(TVD[i]); }
!   return 0;
! }
!
! /* l'appel du programme : *b pointe sur 16 nombres de 8 octets
!    op 0 : taille du bloc de la voix (octets, + 64 pour l'aligner)
!    op 1 : la voix, sur le fil de l'appelant, jusqu'à la fin de l'image ; b : W, H, relecture (0/1), image (dans l'ordre
!           des couleurs du maître et dans son sens de lecture ; 0 à la relecture), bloc, différences (0/1), décalage 1,
!           décalage 2, profil 1 (0/1), réserve de fils d'aide (ou 0), nombre de fils en tout (la voix comprise) -> (10.2)
!           le temps passé à attendre notre codeur, en millièmes
!    op 3 : l'empreinte de sa façon de compter (sur une petite image fabriquée, un seul fil) -> un nombre de 32 bits ;
!           (10.2) la fait sans puis avec l'AVX2, et ne garde l'AVX2 pour la suite que si les deux comptent pareil
!    op 2 : l'image de la voix ; b : pixels R G B, W, H, façon (bits 22 à 25 des réglages), quart de tour (0/1), sortie
!           (W x H x 3) -> 1
!    op 6 : (10.2) taille de la réserve de fils d'aide (octets, + 64 pour l'aligner ; à mettre à zéro avant les fils)
!    op 4 : (10.2) un fil d'aide de la voix ; b : la réserve ; revient après l'appel 5 -> 0
!    op 5 : (10.2) arrêter les fils d'aide ; b : la réserve -> 0
!    Les nombres sont les mêmes quel que soit le nombre de fils d'aide (0 compris) et que le processeur ait l'AVX2 ou non. */
! { long long *b = (long long *)p_b; static const int PQ[6][3] = {{1, 0, 2}, {1, 2, 0}, {0, 1, 2}, {0, 2, 1}, {2, 1, 0}, {2, 0, 1}};
!   v_r = -1;
!   switch (v_op) {
!     case 0: v_r = (long long)sizeof(VBlk) + 64; break;
!     case 1: { VArg A; A.W = (int)b[0]; A.H = (int)b[1]; A.dec = (int)b[2]; A.im = (const unsigned char *)b[3]; A.blk = (VBlk *)((b[4] + 63) & ~(long long)63);
!       A.dif = (int)b[5]; A.off0 = (int)b[6]; A.off1 = (int)b[7]; A.prof1 = (int)b[8];
!       A.pool = b[9] ? (void *)((b[9] + 63) & ~(long long)63) : 0; A.nfil = (int)b[10]; A.var = (int)b[11]; voix_fil(&A); v_r = vt_pm; } break;
!     case 3: { VArg A; static unsigned char T[40 * 24 * 3]; unsigned int g = 12345u; int x, y, k;   /* (Quatuor) empreinte de la façon de compter de la voix */
!       for (y = 0; y < 24; y++) for (x = 0; x < 40; x++) { g = g * 1103515245u + 12345u;
!         for (k = 0; k < 3; k++) T[(y * 40 + x) * 3 + k] = (x > 30 && y > 12) ? (unsigned char)(60 + k) : (unsigned char)((x * (3 + k) + y * (5 - k) + ((g >> (16 + 3 * k)) & 15)) & 255); }
!       A.W = 40; A.H = 24; A.dec = 0; A.im = T; A.blk = 0; A.dif = 1; A.off0 = 100; A.off1 = 37; A.prof1 = 1; A.pool = 0; A.nfil = 1; A.var = (int)b[11];
!       { int a2 = vcpu_avx2(); unsigned int h0;   /* (10.2) sans l'AVX2, puis avec : l'AVX2 n'est gardé que s'il compte exactement pareil */
!         vavx2 = 0; vsec = 1; vhash = 2166136261u; voix_fil(&A); vsec = 0; h0 = vhash;
!         if (a2) { vavx2 = 1; vsec = 1; vhash = 2166136261u; voix_fil(&A); vsec = 0; if (vhash != h0) vavx2 = 0; }
!         v_r = (long long)h0; } } break;
!     case 2: { const unsigned char *s = (const unsigned char *)b[0]; unsigned char *d = (unsigned char *)b[5]; long long W2 = b[1], H2 = b[2], x, y; int o = (int)(b[3] & 7), k, qt = (int)b[4];
!       if (o > 5) o = 0;
!       for (y = 0; y < H2; y++) for (x = 0; x < W2; x++) for (k = 0; k < 3; k++) { long long dd = qt ? ((W2 - 1 - x) * H2 + y) : (y * W2 + x); d[dd * 3 + k] = s[(y * W2 + x) * 3 + PQ[o][k]]; }
!       v_r = 1; } break;
!     case 6: v_r = (long long)sizeof(VPool) + 64; break;
!     case 4: vaide((VPool *)((b[0] + 63) & ~(long long)63)); v_r = 0; break;
!     case 5: __atomic_store_n(&((VPool *)((b[0] + 63) & ~(long long)63))->stop, 1, __ATOMIC_RELEASE); v_r = 0; break;
!   }
! }
!
  ProcedureReturn r
EndProcedure
