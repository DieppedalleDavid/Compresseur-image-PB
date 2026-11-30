; ClaudeImg2C.pbi : ClaudeImg2 (le codeur sans perte de « l'autre Claude ») réécrit en C, plusieurs fois plus rapide, pour
; PB-SuperImageCompressor (bêta 6.6). Fabriqué par outils/fait_ci2c.py à partir de ci2c/ci2fast.c (ne pas modifier à
; la main). Backend C de PureBasic obligatoire.
; Les mêmes calculs que sa version PureBasic (ClaudeImg2.pbi), dans le même ordre : mêmes fichiers, octet pour octet.
; Quatre calculs dépendent de la façon dont le compilateur compte les nombres à virgule écrits dans le code : le
; programme les fait faire une fois par ClaudeImg2::Sonde() et les donne à l'appel 0 (voir ci2_appel, à la fin).
; Plusieurs appels en même temps sur des fils différents : oui (ses 12 essais en parallèle), après l'appel 0.
; (bêta 10.4) Modifié par outils/fait_ci2c_104.py (à partir de celui de la 10.3) : l'esclave du Trio (appels 8 et 9)
; mesure le temps qu'il passe à attendre notre codeur, et l'écrit à la fin dans le bloc du Duo (octets 136 et 144
; après l'alignement sur 64). Aucun calcul ne change : mêmes fichiers.
; (bêta 10.5) Modifié par outils/fait_ci2c_105.py : ses grosses tables (16 Mo et plus) en grandes pages de 2 Mo quand le
; programme le permet (appel 0 : b[1], b[2], b[3]), sinon comme avant ; appel 12 : combien de blocs les ont eues. Aucun
; calcul ne change : mêmes fichiers.
; (bêta 10.6) Modifié par outils/fait_ci2c_106.py : il mesure l'attente de ses fils d'aide et compte ses attentes
; longues du maître (octet 184 du bloc du Duo). Aucun calcul ne change : mêmes fichiers.
; (bêta 10.7) Modifié par outils/fait_ci2c_107.py : attentes actives plus longues quand le programme les demande
; (octet 8 du bloc du Duo) ; temps de ses attentes longues du maître (octet 88). Mêmes fichiers.
; (bêta 10.8) Modifié par outils/fait_ci2c_108.py : temps et nombre de ses attentes longues de ses fils d'aide (octets
; 104 et 112). Mêmes fichiers.
; Fichier en UTF-8 avec BOM, fins de ligne LF.

Procedure.q ClaudeImg2C(op.q, *b)
  Protected r.q
  r = -1
! /* ci2fast.c : (11 nov. 2026, P13) ClaudeImg2 (le codeur de l'autre Claude) réécrit en C, rapide, MÊMES OCTETS que sa
!    version PureBasic (ClaudeImg2.pbi), calcul pour calcul.
!    - tout l'état dans une structure (plusieurs codages en même temps : ses 12 essais en parallèle) ;
!    - tables fixes calculées une fois ; tables de départ remplies par motifs (au lieu de 16 millions d'exponentielles) ;
!    - mélangeur : les 8 sommes partielles de sa version (même ordre, mêmes arrondis) faites par 8 voies à la fois ;
!    - contextes : adresses calculées au début de chaque bit, mémoire demandée d'avance (même ordre de mise à jour) ;
!    - histogrammes : mêmes calculs, sans appels de fonction.
!    Quatre calculs dépendent de la façon dont PureBasic compte les nombres à virgule écrits dans le code (simple ou
!    double précision) : drapeaux CI2_SEM_* (voir ci2_semantique). */
! /* (pour le .pbi : aucun fichier d'en-tête inclus ; la mémoire par les fonctions intégrées de GCC) */
! #define CI2_MALLOC(n) ci2_mem((unsigned long long)(n), 0)
! #define CI2_CALLOC(n) ci2_mem((unsigned long long)(n), 1)
! #define CI2_FREE(p) ci2_libre(p)
! /* (bêta 10.5) la mémoire : chaque bloc commence par 64 octets (sa marque : 1 = malloc, 2 = grandes pages de Windows) ;
!    les blocs d'au moins 16 Mo en grandes pages de 2 Mo si l'appel 0 l'a permis (le programme a obtenu le droit
!    « Verrouiller les pages en mémoire » et donné les adresses de VirtualAlloc et VirtualFree), sinon comme avant. Rien ne
!    change dans les calculs : seulement la façon de ranger les tables (le processeur retrouve plus vite chaque page). */
! static int ci2_gp = 0;
! static void *(*ci2_va)(void *, unsigned long long, unsigned int, unsigned int) = 0;
! static int (*ci2_vf)(void *, unsigned long long, unsigned int) = 0;
! static volatile long long ci2_gp_servis = 0, ci2_gp_refuses = 0;
! void *ci2_mem(unsigned long long n, int zero) {
!   unsigned char *b;
!   if (ci2_gp && ci2_va && n >= (16ull << 20)) {
!     unsigned long long t = (n + 64 + 0x1FFFFFull) & ~0x1FFFFFull;
!     b = (unsigned char *)ci2_va(0, t, 0x3000u | 0x20000000u, 4u);   /* MEM_COMMIT | MEM_RESERVE | MEM_LARGE_PAGES, PAGE_READWRITE : à zéro */
!     if (b) { *(long long *)b = 2; __atomic_fetch_add(&ci2_gp_servis, 1, __ATOMIC_RELAXED); return b + 64; }
!     __atomic_fetch_add(&ci2_gp_refuses, 1, __ATOMIC_RELAXED);   /* pas assez de mémoire d'un seul tenant : pages ordinaires */
!   }
!   b = (unsigned char *)(zero ? __builtin_calloc(1, n + 64) : __builtin_malloc(n + 64));
!   if (!b) return 0;
!   *(long long *)b = 1;
!   return b + 64;
! }
! void ci2_libre(void *p) {
!   unsigned char *b;
!   if (!p) return;
!   b = (unsigned char *)p - 64;
!   if (*(long long *)b == 2 && ci2_vf) { ci2_vf(b, 0, 0x8000u); return; }   /* MEM_RELEASE */
!   __builtin_free(b);
! }
!
! typedef long long i64;
! typedef unsigned long long u64;
! typedef float v8f __attribute__((vector_size(32)));
! typedef unsigned short v16u __attribute__((vector_size(32)));
!
! #define CI2_NRM1 122
! #define CI2_NPMAX 255
! #define CI2_NLSM 40
! #define CI2_NCM 31
! #define CI2_NS 23
! #define CI2_OMAX 33
! #define CI2_FMAX 16       /* (rapide) fils au plus pour une image */
! #define CI2_RBITS 23
! #define CI2_NNI 40
! #define CI2_NNH 16
!
! #define CI2_SEM_BIAS 1     /* biasS = biasS * 0.97 + ev : 1 = en float, 0 = en double */
! #define CI2_SEM_NN 2       /* poids de départ du réseau : NnRand() * 0.3 en float (1) ou en double (0) */
! #define CI2_SEM_APM 4      /* (stp(pr) + 8.0) / 16.0 * 23 et (stp(pr) + 8.0) * 2.0 : float (1) ou double (0) */
! #define CI2_SEM_CMP 8      /* p > 0.98 : comparé en float (1) ou en double (0) */
!
! /* ------------------------------------------------------------------ tables fixes (communes, en lecture seule) */
! static float ci2_SQT[4097], ci2_STRT[4096], ci2_DT[1024], ci2_RUNS[256], ci2_STR16[65536];
! static unsigned char ci2_LOSST[4096];
! static double ci2_SAP24[24], ci2_SBP33[33];
! static float ci2_NNW1F[3 * CI2_NNH * (CI2_NNI + 1)], ci2_NNW1D[3 * CI2_NNH * (CI2_NNI + 1)];
! static volatile int ci2_tables_pretes = 0;
! static int ci2_avx2 = -1;   /* 1 : le processeur a l'AVX2 (mélangeur 8 voies) */
!
! double ci2_dexp(double x) {
!   double LN2 = 0.693147180559945, r, t = 1, s = 1; i64 k, i;
!   if (x >= 0) k = (i64)(x / LN2 + 0.5); else k = (i64)(x / LN2 - 0.5);
!   r = x - k * LN2;
!   for (i = 1; i <= 29; i++) { t = t * r / i; s = s + t; }
!   if (k > 0) { for (i = 1; i <= k; i++) s = s * 2; } else { for (i = 1; i <= -k; i++) s = s * 0.5; }
!   return s;
! }
! double ci2_dlog(double x) {
!   double LN2 = 0.693147180559945, z, z2, t, s = 0; i64 e = 0, i;
!   while (x >= 2) { x = x * 0.5; e = e + 1; }
!   while (x < 1) { x = x * 2; e = e - 1; }
!   z = (x - 1) / (x + 1); z2 = z * z; t = z;
!   i = 1;
!   while (i < 80) { s = s + t / i; t = t * z2; i = i + 2; }
!   return 2 * s + e * LN2;
! }
! void ci2_preparer_tables(void) {
!   i64 i, k; double p, l, st; float fa, fb;
!   if (ci2_tables_pretes) return;
!   for (i = 0; i <= 4096; i++) { p = (i - 2048) / 128.0; ci2_SQT[i] = 1.0 / (1.0 + ci2_dexp(-p)); }
!   for (i = 0; i <= 4095; i++) {
!     p = (i + 0.5) / 4096.0; ci2_STRT[i] = ci2_dlog(p / (1 - p));
!     l = -ci2_dlog(p) / ci2_dlog(2.0) * 16;
!     if (l > 127) ci2_LOSST[i] = 127; else ci2_LOSST[i] = (unsigned char)(i64)l;
!   }
!   for (i = 0; i <= 255; i++) ci2_RUNS[i] = 0.6 * ci2_dlog(1.0 + i);
!   for (i = 0; i <= 1023; i++) { fa = i; fb = 1.6; fa = fa + fb; ci2_DT[i] = 1.0 / fa; }
!   for (i = 0; i <= 65535; i++) { p = (i + 0.5) / 65536.0; ci2_STR16[i] = ci2_dlog(p / (1 - p)); }
!   for (k = 0; k < 24; k++) { st = ((k * 2 + 1) * 4096.0 / 48 - 2048) / 256.0; ci2_SAP24[k] = 1.0 / (1.0 + ci2_dexp(-st)); }
!   for (k = 0; k < 33; k++) { st = (k - 16) * 0.5; ci2_SBP33[k] = 1.0 / (1.0 + ci2_dexp(-st)); }
!   { /* NnInit : graine 12345, NnRand() * 0.3 (les deux façons) */
!     u64 seed = 12345; i64 c, h, j, v; float r;
!     for (c = 0; c <= 2; c++) for (h = 0; h < CI2_NNH; h++) for (j = 0; j <= CI2_NNI; j++) {
!       seed = (seed * 1103515245 + 12345) & 0xFFFFFFFFull;
!       v = (seed >> 8) & 0xFFFF;
!       r = v / 65536.0 - 0.5;
!       ci2_NNW1F[(c * CI2_NNH + h) * (CI2_NNI + 1) + j] = r * (float)0.3;
!       ci2_NNW1D[(c * CI2_NNH + h) * (CI2_NNI + 1) + j] = r * 0.3;
!     }
!   }
! #ifndef CI2_SANS_AVX2
!   {
!     unsigned a, b, c, d, ok = 0;
!     __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(0), "c"(0));
!     if (a >= 7) {
!       __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(1), "c"(0));
!       if ((c & (1u << 27)) && (c & (1u << 28))) {   /* OSXSAVE et AVX */
!         unsigned lo, hi; __asm__ volatile ("xgetbv" : "=a"(lo), "=d"(hi) : "c"(0));
!         if ((lo & 6) == 6) { __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(7), "c"(0)); if (b & (1u << 5)) ok = 1; }
!       }
!     }
!     ci2_avx2 = ok;
!   }
! #ifdef CI2_ESSAI_SSE2
!   ci2_avx2 = 0;
! #endif
! #endif
!   __atomic_store_n(&ci2_tables_pretes, 1, __ATOMIC_RELEASE);
! }
!
! /* ------------------------------------------------------------------ état d'un codage */
! typedef struct CI2 {
!   /* réglages par image (en-tête) */
!   i64 TF, O1, O2, ROT, NVX, V0, CMB, V1, V2, R4, XOLS, SSE, FC, NN, TCB, TLB;
!   float LRI, LRI0;
!   /* (v9) ses réglages fins (sa version finale du 11 nov.) : dans l'en-tête s'ils diffèrent de leur valeur par défaut */
!   float RMP, LRM, LRC, LDEC; i64 CML, LSML, RMLIM, FR, LDECI;
!   int sem;
!   /* tailles qui en découlent */
!   i64 NRM, NOLS, NXP, NPR, NCMT;
!   /* état */
!   i64 mode, WP, HP, PSH;
!   unsigned char *B, *BV0, *BV1, *BV2;
!   i64 pos, x, line, w, color, ring;
!   unsigned char *out; i64 outpos, outsize;
!   const unsigned char *in; i64 inpos, inlen;
!   i64 X1, X2, XX;
!   i64 total;
!   volatile i64 *lignes, *octets, *arret; i64 hautprog; int stop, erreur;
!   /* tampons de l'image (anneau) */
!   unsigned char *LOSSB, *ERRB; signed char *ERRS; unsigned short *BESTB;
!   /* tables de contextes */
!   u64 *TQ; u64 *RQ; i64 TLMask, TCMask, TCBase;
!   /* histogrammes */
!   unsigned short *RMS; short *RMPred; i64 *RMBase; i64 RMn[8], RMh[8], RMoff[8], RMp[8];
!   /* OLS */
!   double OX[24 * CI2_OMAX + 1], OW[24 * CI2_OMAX + 1], OB[24 * CI2_OMAX + 1], OZ[CI2_OMAX + 1];
!   double *OC, *OL; i64 ONb[24]; double OLam[24];
!   /* mélangeur */
!   float *XI; i64 NIn, NP; float *Wi, *Wm; float Wc[2 * CI2_NS + 2];
!   /* (rapide) plusieurs fils : les entrées du mélangeur d'un bit et du bit d'avant (XIb), les lignes de poids choisies
!      (Wrow), le pas d'apprentissage du dernier bit (lri) ; fils, parts des histogrammes (E), réserve */
!   float *XIb[2]; float *Wrow[CI2_NS + 1]; float lri; i64 NE, E[17]; int nf; struct CI2Pool *pool;
!   /* (rapide, plusieurs fils) les OLS faits par les fils d'aide : leurs devinettes OPR, un brouillon par fil OZt ; les
!      recherches des contextes d'un bit partagées entre les fils quand leurs seaux sont tous différents (lkpar), leurs
!      parts LK ; rmprech : RmSet demande les histogrammes d'avance (un seul fil) */
!   double OPR[24], OZt[CI2_FMAX * (CI2_OMAX + 1)]; i64 olsKc, olsP1, LK[CI2_FMAX + 1], NLK; int lkpar, rmprech;
!   /* (rapide, plusieurs fils) les mises à jour des contextes du bit d'avant faites par les fils (updpend), les seaux de
!      ses recherches (SB) */
!   int updpend; i64 SB[2][CI2_NLSM + 4 * CI2_NCM + 1]; int sbc; u64 SBT[512], sbgen;
!   /* (Trio) esclave du Duo de notre codeur : le bloc commun (esc, 0 sinon), le numéro de la décision (dt), les 2e et 3e
!      couleurs codées en complément des nôtres (inv12) */
!   void *esc; i64 dt; int inv12; u64 escatt;   /* (bêta 10.4) escatt : cycles passés à attendre le maître */
!   u64 escaid; i64 esclg;   /* (bêta 10.6) cycles du fil principal à attendre ses fils d'aide ; attentes longues du maître */
!   u64 escspin, esclgt;   /* (bêta 10.7) attente active demandée par le programme (cycles, 0 : comme avant) ; cycles de ses attentes longues du maître */
!   u64 escalt, escaln;   /* (bêta 10.8) attentes longues de ses fils d'aide : temps, nombre */
!   /* (Trio) le profil de notre codeur (1 : ses décisions « égal à W / N »), les octets du pixel copié que l'esclave
!      traite sans rien échanger (muet) */
!   int escprof, muet;
!   /* (Trio) au codage : les bits de l'esclave (dans le sens du maître), pour vérifier qu'ils sont ceux que le maître a
!      codés (escb, 65536 derniers ; escchk : vérifiés jusque-là ; escmal : 1 s'ils diffèrent) */
!   unsigned char *escb; i64 escchk; int escmal;
!   i64 c0, bpos, kbit, bitprev, vbyte;
!   i64 Mrange[CI2_NS + 1], Moff[CI2_NS + 1], Msel[CI2_NS + 1];
!   float Mout[CI2_NS + 1], Mpin[CI2_NS + 1], Mmid[CI2_NS + 1], Mpmid[CI2_NS + 1], MZ[2 * CI2_NS + 2]; float Mpf; i64 Mt;
!   float biasS[3 * 4096 + 1], biasN[3 * 4096 + 1];
!   /* chaîne APM */
!   double *SAp; int *SAn; i64 SAo[9], SAidx[9]; double *SBp; i64 SBo[2], SBidx[2]; int *SPn0, *SPn1; i64 SPidx[3];
!   float FMW[96 * 12 + 1], FMX[12]; double CND[12]; i64 Fsl; float Fpm; i64 MISSES;
!   /* réseau */
!   float NNW1[3 * CI2_NNH * (CI2_NNI + 1) + 1], NNW2[3 * (CI2_NNH + 1) + 1], NNX[CI2_NNI + 1], NNHV[CI2_NNH + 1]; float NNOUT, NNLR;
!   /* contextes de l'octet */
!   i64 CMH[4 * CI2_NCM + 1], RUNI[4 * CI2_NCM + 1], CP[4 * CI2_NCM + 1], LP[CI2_NLSM + 1];
!   u64 HL[CI2_NLSM + 1], HC[4 * CI2_NCM + 1];
!   short PRED[CI2_NPMAX + 1]; unsigned char SPREAD[CI2_NPMAX + 1]; i64 Cidx;
!   short PEA[CI2_NPMAX + 1]; const signed char *sgnW, *sgnN;   /* PErrAvg(i) du pixel ; lignes de ErrSgn (1,0) et (0,1) */
!   int NA[4 * CI2_NPMAX + 64], NB[4 * CI2_NPMAX + 64];       /* comptes des histogrammes d'un bit (RmMix) */
!   /* (rapide) histogrammes : par devinette, l'intervalle des valeurs encore possibles de l'octet (début S, cumul au
!      début FS, compte CNT), le cumul au milieu FM et le compte de la 1re moitié N0 au dernier bit, le total TOT */
!   int HS_[4 * CI2_NPMAX + 64], HFS[4 * CI2_NPMAX + 64], HCNT[4 * CI2_NPMAX + 64], HFM[4 * CI2_NPMAX + 64], HN0[4 * CI2_NPMAX + 64], HTOT[4 * CI2_NPMAX + 64];
! } CI2;
!
! inline i64 ci2_imin(i64 a, i64 b) { return a < b ? a : b; }
! inline i64 ci2_imax(i64 a, i64 b) { return a > b ? a : b; }
! inline i64 ci2_iabs(i64 a) { return a < 0 ? -a : a; }
! inline i64 ci2_I8(i64 v) { return ((v & 255) ^ 128) - 128; }
! inline i64 ci2_rabs(i64 a, i64 b) { return ci2_iabs(ci2_I8(a - b)); }
! inline i64 ci2_avgi(i64 a, i64 b) { return (a + b + 1) >> 1; }
! inline i64 ci2_iround(double x) { if (x >= 0) return (i64)(x + 0.5); return -(i64)(-x + 0.5); }
! inline i64 ci2_DiffQt(i64 a, i64 b) {
!   i64 d = a > b ? a - b : b - a;
!   if (d <= 2) ; else if (d <= 5) d = 3; else if (d <= 9) d = 4; else if (d <= 14) d = 5; else if (d <= 23) d = 6; else d = 7;
!   if (a > b) d = d | 8;
!   return d;
! }
! inline i64 ci2_paeth(i64 W, i64 N, i64 NW) {
!   i64 p = W + N - NW, pW = ci2_iabs(p - W), pN = ci2_iabs(p - N), pNW = ci2_iabs(p - NW);
!   if (pW <= pN && pW <= pNW) return W;
!   if (pN <= pNW) return N;
!   return NW;
! }
! inline i64 ci2_gapf(i64 W, i64 N, i64 NW, i64 NE, i64 WW, i64 NNE, i64 NN) {
!   i64 dH = ci2_iabs(W - WW) + ci2_iabs(N - NW) + ci2_iabs(NE - N), dV = ci2_iabs(W - NW) + ci2_iabs(N - NN) + ci2_iabs(NE - NNE);
!   if (dH > dV) return N;
!   if (dV > dH) return W;
!   return N + W - NW;
! }
! inline i64 ci2_clamp4(i64 x, i64 a, i64 b, i64 c, i64 d) {
!   i64 lo = ci2_imin(ci2_imin(a, b), ci2_imin(c, d)), hi = ci2_imax(ci2_imax(a, b), ci2_imax(c, d));
!   if (x < lo) return lo;
!   if (x > hi) return hi;
!   return x;
! }
! inline float ci2_stp(float p) { i64 i = (i64)(p * 4096.0); if (i < 0) i = 0; if (i > 4095) i = 4095; return ci2_STRT[i]; }
! inline float ci2_squashf(float x) {
!   float f, r; i64 i;
!   if (x >= 15.99) x = 15.99;
!   if (x <= -15.99) x = -15.99;
!   f = (x + 16.0) * 128.0; i = (i64)f; r = f - i;
!   return ci2_SQT[i] + (ci2_SQT[i + 1] - ci2_SQT[i]) * r;
! }
! /* hachage : mêmes bits que ses décalages logiques émulés */
! #define CI2_K1 0xFF51AFD7ED558CCDull
! #define CI2_K2 0xC4CEB9FE1A85EC53ull
! #define CI2_K3 0x9E3779B97F4A7C15ull
! #define CI2_K4 0x632BE59BD9B4E019ull
! inline u64 ci2_H64(u64 a) { a ^= a >> 33; a *= CI2_K1; a ^= a >> 33; a *= CI2_K2; a ^= a >> 33; return a; }
! inline u64 ci2_HS(u64 a, u64 b) { return ci2_H64(a * CI2_K3 + b + CI2_K4); }
! inline u64 ci2_HA2(u64 a, u64 b) { return ci2_HS(ci2_HS(0x1234567, a), b); }
! inline u64 ci2_HA3(u64 a, u64 b, u64 c) { return ci2_HS(ci2_HA2(a, b), c); }
! inline u64 ci2_HA4(u64 a, u64 b, u64 c, u64 d) { return ci2_HS(ci2_HA3(a, b, c), d); }
! inline u64 ci2_HA5(u64 a, u64 b, u64 c, u64 d, u64 e) { return ci2_HS(ci2_HA4(a, b, c, d), e); }
! inline u64 ci2_HA6(u64 a, u64 b, u64 c, u64 d, u64 e, u64 f) { return ci2_HS(ci2_HA5(a, b, c, d, e), f); }
! inline u64 ci2_HA7(u64 a, u64 b, u64 c, u64 d, u64 e, u64 f, u64 g) { return ci2_HS(ci2_HA6(a, b, c, d, e, f), g); }
!
! /* ------------------------------------------------------------------ codeur arithmétique */
! inline void ci2_PutByte(CI2 *g, i64 v) {
!   if (g->outpos >= g->outsize) { g->erreur = 2; return; }
!   g->out[g->outpos] = (unsigned char)(v & 255);
!   g->outpos = g->outpos + 1;
! }
! inline i64 ci2_GetByte(CI2 *g) {
!   i64 v = 0;
!   if (g->inpos < g->inlen) v = g->in[g->inpos];
!   g->inpos = g->inpos + 1;
!   return v;
! }
! inline i64 ci2_ACode(CI2 *g, i64 y, i64 p1) {
!   i64 xmid;
!   if (p1 < 1) p1 = 1;
!   if (p1 > 65535) p1 = 65535;
!   xmid = g->X1 + (((g->X2 - g->X1) * p1) >> 16);
!   if (g->mode == 1) y = g->XX <= xmid;
!   if (y) g->X2 = xmid; else g->X1 = xmid + 1;
!   while (((g->X1 ^ g->X2) & 0xFF000000) == 0) {
!     if (g->mode == 0) ci2_PutByte(g, g->X2 >> 24);
!     g->X1 = (g->X1 << 8) & 0xFFFFFFFF;
!     g->X2 = ((g->X2 << 8) & 0xFFFFFFFF) | 255;
!     if (g->mode == 1) g->XX = ((g->XX << 8) & 0xFFFFFFFF) | ci2_GetByte(g);
!   }
!   return y;
! }
!
! /* ------------------------------------------------------------------ OLS */
! void ci2_OlsInit(CI2 *g, i64 k, i64 n, double lambda) {
!   i64 i;
!   g->ONb[k] = n; g->OLam[k] = lambda;
!   for (i = 0; i < CI2_OMAX; i++) { g->OX[k * CI2_OMAX + i] = 0; g->OW[k * CI2_OMAX + i] = 0; g->OB[k * CI2_OMAX + i] = 0; }
!   for (i = 0; i < CI2_OMAX * CI2_OMAX; i++) { g->OC[k * CI2_OMAX * CI2_OMAX + i] = 0; g->OL[k * CI2_OMAX * CI2_OMAX + i] = 0; }
! }
! inline double ci2_OlsPred(CI2 *g, i64 k) {
!   double s = 0; i64 i, bx = k * CI2_OMAX;
!   for (i = 0; i < g->ONb[k]; i++) s = s + g->OW[bx + i] * g->OX[bx + i];
!   return s;
! }
! void ci2_OlsUpdate(CI2 *g, i64 k, double y, double *OZ) {
!   i64 n = g->ONb[k], i, j, kk; double lam = g->OLam[k], a = 1 - lam, s, xj;
!   i64 bx = k * CI2_OMAX, bm = k * CI2_OMAX * CI2_OMAX;
!   double *OX = g->OX + bx, *OB = g->OB + bx, *OW = g->OW + bx, *OC = g->OC + bm, *OL = g->OL + bm;
!   for (j = 0; j < n; j++) {
!     xj = OX[j] * a;
!     for (i = 0; i <= j; i++) OC[j * CI2_OMAX + i] = lam * OC[j * CI2_OMAX + i] + xj * OX[i];
!     OB[j] = lam * OB[j] + xj * y;
!   }
!   for (i = 0; i < n; i++) {
!     for (j = 0; j <= i; j++) {
!       s = OC[i * CI2_OMAX + j];
!       if (i == j) s = s + 0.001;
!       for (kk = 0; kk < j; kk++) s = s - OL[i * CI2_OMAX + kk] * OL[j * CI2_OMAX + kk];
!       if (i == j) {
!         if (s <= 0.00000001) return;
!         OL[i * CI2_OMAX + i] = __builtin_sqrt(s);
!       } else {
!         OL[i * CI2_OMAX + j] = s / OL[j * CI2_OMAX + j];
!       }
!     }
!   }
!   for (i = 0; i < n; i++) {
!     s = OB[i];
!     for (kk = 0; kk < i; kk++) s = s - OL[i * CI2_OMAX + kk] * OZ[kk];
!     OZ[i] = s / OL[i * CI2_OMAX + i];
!   }
!   for (i = n - 1; i >= 0; i--) {
!     s = OZ[i];
!     for (kk = i + 1; kk < n; kk++) s = s - OL[kk * CI2_OMAX + i] * OW[kk];
!     OW[i] = s / OL[i * CI2_OMAX + i];
!   }
! }
!
! /* ------------------------------------------------------------------ histogrammes */
! inline void ci2_RmSet(CI2 *g, i64 m, i64 i, i64 prediction, i64 hid) {
!   i64 s = g->RMoff[m] + (i * g->RMh[m] + hid) * 256;
!   g->RMPred[g->RMp[m] + i] = (short)prediction;
!   g->RMBase[g->RMp[m] + i] = s;
! #ifndef CI2_SANS_PRECH
!   if (g->rmprech) { const char *q = (const char *)(g->RMS + s); for (int l = 0; l < 512; l += 64) __builtin_prefetch(q + l); }
! #endif
! }
! /* gRS4 = 1.16 (réglage fixe) ; (v9) gRMP : g->RMP (0,4 par défaut ; ses profils 2 et 4) */
! #define CI2_RMP_DEF ((float)0.4)
! #define CI2_RS4 ((float)1.16)
! typedef int v4i __attribute__((vector_size(16)));
! typedef float v4s __attribute__((vector_size(16)));
! /* (rapide) Au bit b, sa version compte, dans l'histogramme cumulé de chaque devinette, les valeurs des deux moitiés de
!    l'intervalle encore possible (n0 : le bit suivant vaut 0, n1 : il vaut 1). Les deux moitiés partagent leurs bords
!    avec celles du bit d'avant : on garde le début de l'intervalle, son cumul et son compte, et on ne lit plus que le
!    cumul du milieu (1 lecture au lieu de 2 à 6). Comptes entiers : exactement les mêmes. Puis le calcul à virgule par 4,
!    mêmes opérations : p = (n1 + 0,4) / (n0 + n1 + 0,8) en float ; XI = stp(p) * 1,16 et (p - 0,5) * 2. */
! inline void ci2_rm_plage(CI2 *g, i64 e0, i64 e1, i64 c0, i64 bpos, float *XI) {
!   int range = 1 << (7 - bpos);
!   i64 i;
!   const short *pred = g->RMPred; const i64 *base = g->RMBase;
!   const unsigned short *RMS = g->RMS;
!   int *NA = g->NA, *NB = g->NB;
!   int *S = g->HS_, *FS = g->HFS, *CNT = g->HCNT, *FM = g->HFM, *N0 = g->HN0, *TOT = g->HTOT;
!   const float rmp = g->RMP, rmp2 = 2 * g->RMP, rs4 = CI2_RS4;   /* (v9) 2 * gRMP en float, comme sa version */
!   if (bpos == 0) {
!     for (i = e0; i < e1; i++) {
!       const unsigned short *r = RMS + base[i];
!       int s0 = (192 - pred[i]) & 255, tot = r[255], fs = s0 ? r[s0 - 1] : 0, mid = s0 + 128;
!       int fm = ((mid - 1) >> 8) * tot + r[(mid - 1) & 255], n0 = fm - fs;
!       S[i] = s0; FS[i] = fs; CNT[i] = tot; TOT[i] = tot; FM[i] = fm; N0[i] = n0;
!       NA[i] = tot - n0; NB[i] = tot;
!     }
!   } else {
!     int dernier = c0 & 1, demi = range * 2;
!     for (i = e0; i < e1; i++) {
!       const unsigned short *r = RMS + base[i];
!       int s0 = S[i], fs = FS[i], cnt = CNT[i], n0p = N0[i], tot = TOT[i], mid, fm, n0;
!       if (dernier) { s0 += demi; fs = FM[i]; cnt = cnt - n0p; } else cnt = n0p;
!       mid = s0 + range;
!       fm = ((mid - 1) >> 8) * tot + r[(mid - 1) & 255]; n0 = fm - fs;
!       S[i] = s0; FS[i] = fs; CNT[i] = cnt; FM[i] = fm; N0[i] = n0;
!       NA[i] = cnt - n0; NB[i] = cnt;
!     }
!   }
!   {
!     const v4s vrmp = {rmp, rmp, rmp, rmp}, vrmp2 = {rmp2, rmp2, rmp2, rmp2}, vrs4 = {rs4, rs4, rs4, rs4};
!     const v4s vdemi = {0.5f, 0.5f, 0.5f, 0.5f}, vdeux = {2.0f, 2.0f, 2.0f, 2.0f}, v4096 = {4096.0f, 4096.0f, 4096.0f, 4096.0f};
!     for (i = e0; i + 4 <= e1; i += 4) {
!       v4i a, b, q; v4s P, ST, A, Bv, lo, hi;
!       __builtin_memcpy(&a, NA + i, 16); __builtin_memcpy(&b, NB + i, 16);
!       P = (__builtin_ia32_cvtdq2ps(a) + vrmp) / (__builtin_ia32_cvtdq2ps(b) + vrmp2);
!       q = __builtin_ia32_cvttps2dq(P * v4096);
!       ST = (v4s){ci2_STRT[q[0] & 4095], ci2_STRT[q[1] & 4095], ci2_STRT[q[2] & 4095], ci2_STRT[q[3] & 4095]};
!       A = ST * vrs4; Bv = (P - vdemi) * vdeux;
!       lo = __builtin_ia32_unpcklps(A, Bv); hi = __builtin_ia32_unpckhps(A, Bv);
!       __builtin_memcpy(XI + 2 * i, &lo, 16); __builtin_memcpy(XI + 2 * i + 4, &hi, 16);
!     }
!     for (; i < e1; i++) {
!       float p = (NA[i] + rmp) / (NB[i] + rmp2);
!       XI[2 * i] = ci2_stp(p) * rs4; XI[2 * i + 1] = (p - 0.5) * 2;
!     }
!   }
! }
! /* RmUpdate pour les entrées [e0, e1) (numéros globaux : les cartes à la suite) */
! inline void ci2_rmupd_plage(CI2 *g, i64 e0, i64 e1, i64 c1) {
!   i64 i;
!   const short *pred = g->RMPred; const i64 *base = g->RMBase;
!   for (i = e0; i < e1; i++) {
!     unsigned short *r = g->RMS + base[i];
!     i64 bk = (192 + c1 - pred[i]) & 255, k;
!     /* +1 sur les cases bk à 255 (par blocs de 16 cases alignés sur la carte : mêmes résultats) */
!     i64 k0 = bk & ~15;
!     if (k0 < bk) { for (k = bk; k < k0 + 16; k++) r[k] = r[k] + 1; k0 += 16; }
!     for (k = k0; k < 256; k += 16) {
!       v16u v; __builtin_memcpy(&v, r + k, 32); v = v + (unsigned short)1; __builtin_memcpy(r + k, &v, 32);
!     }
!     if (r[255] >= g->RMLIM) {   /* (v9) gRMLIM (65535 par défaut ; ses profils 16384) */
!       for (k = 0; k < 256; k += 16) {
!         v16u v; __builtin_memcpy(&v, r + k, 32); v = v >> 1; __builtin_memcpy(r + k, &v, 32);
!       }
!     }
!   }
! }
!
! /* ------------------------------------------------------------------ tables de contextes */
! inline i64 ci2_HFind(CI2 *g, i64 base, i64 msk, u64 h) {
!   i64 b = base + ((i64)((h >> 20) & 0xFFFFFFFFFFFull) & msk), k, best = 0, bn = 1 << 30, n;
!   u64 ck = (h & 0xFFFF) | 1;
!   u64 *T = g->TQ + b;
!   for (k = 0; k < 4; k++) if (((T[k] >> 32) & 0xFFFF) == ck) return b + k;
!   for (k = 0; k < 4; k++) { n = T[k] & 1023; if (n < bn) { bn = n; best = k; } }
!   T[best] = (32768ull << 48) | (ck << 32) | (2097152ull << 10);
!   return b + best;
! }
! inline void ci2_StUpdate(CI2 *g, i64 c, i64 y, i64 lim) {
!   u64 v = g->TQ[c]; i64 n = v & 1023, p = (v >> 10) & 0x3FFFFF, tg = 0;
!   if (y) tg = 4194303;
!   p = p + (i64)((tg - p) * ci2_DT[n]);
!   if (p < 64) p = 64;
!   if (p > 4194240) p = 4194240;
!   if (n < lim) n = n + 1;
!   g->TQ[c] = ((v >> 32) << 32) | ((u64)p << 10) | (u64)n;
! }
! inline void ci2_FastUpdate(CI2 *g, i64 c, i64 y) {
!   u64 v = g->TQ[c]; i64 f = (v >> 48) & 0xFFFF, tg = 0;
!   if (y) tg = 65535;
!   f = f + ((tg - f) >> g->FR);   /* (v9) gFR (3 par défaut ; ses profils 4) */
!   g->TQ[c] = (v & 0xFFFFFFFFFFFFull) | ((u64)f << 48);
! }
! inline i64 ci2_RFind(CI2 *g, u64 h) {
!   i64 msk = ((1 << CI2_RBITS) - 1) & ~3, b = (i64)((h >> 20) & 0xFFFFFFFFFFFull) & msk, k, best = 0, bn = 1 << 30, n;
!   u64 ck = (h & 0xFFFF) | 1;
!   for (k = 0; k < 4; k++) if (((g->RQ[b + k] >> 32) & 0xFFFF) == ck) return b + k;
!   for (k = 0; k < 4; k++) { n = g->RQ[b + k] & 1023; if (n < bn) { bn = n; best = k; } }
!   g->RQ[b + best] = ck << 32;
!   return b + best;
! }
!
! /* ------------------------------------------------------------------ mélangeur à 3 couches */
! /* (v9) gLRM, gLRC : g->LRM, g->LRC (0,0006 et 0,0002 par défaut) */
! #define CI2_LRM_DEF ((float)0.0006)
! #define CI2_LRC_DEF ((float)0.0002)
! typedef float v4f __attribute__((vector_size(16)));
! /* les 8 sommes partielles de sa version (voie j : les termes i = j mod 8, dans l'ordre), pour 4 jeux de poids à la
!    fois : 8 chaînes d'additions indépendantes par jeu, 32 en tout (sinon on attend chaque addition) */
! inline void ci2_dot4(const float *XI, const float *W0, const float *W1, const float *W2, const float *W3, i64 NP, float *res) {
!   v4f a0 = {0, 0, 0, 0}, a1 = a0, b0 = a0, b1 = a0, c0 = a0, c1 = a0, d0 = a0, d1 = a0;
!   for (i64 i = 0; i < NP; i += 8) {
!     v4f x0, x1, w, t;
!     __builtin_memcpy(&x0, XI + i, 16); __builtin_memcpy(&x1, XI + i + 4, 16);
!     __builtin_memcpy(&w, W0 + i, 16); t = x0 * w; a0 = a0 + t; __builtin_memcpy(&w, W0 + i + 4, 16); t = x1 * w; a1 = a1 + t;
!     __builtin_memcpy(&w, W1 + i, 16); t = x0 * w; b0 = b0 + t; __builtin_memcpy(&w, W1 + i + 4, 16); t = x1 * w; b1 = b1 + t;
!     __builtin_memcpy(&w, W2 + i, 16); t = x0 * w; c0 = c0 + t; __builtin_memcpy(&w, W2 + i + 4, 16); t = x1 * w; c1 = c1 + t;
!     __builtin_memcpy(&w, W3 + i, 16); t = x0 * w; d0 = d0 + t; __builtin_memcpy(&w, W3 + i + 4, 16); t = x1 * w; d1 = d1 + t;
!   }
!   res[0] = ((a0[0] + a0[1]) + (a0[2] + a0[3])) + ((a1[0] + a1[1]) + (a1[2] + a1[3]));
!   res[1] = ((b0[0] + b0[1]) + (b0[2] + b0[3])) + ((b1[0] + b1[1]) + (b1[2] + b1[3]));
!   res[2] = ((c0[0] + c0[1]) + (c0[2] + c0[3])) + ((c1[0] + c1[1]) + (c1[2] + c1[3]));
!   res[3] = ((d0[0] + d0[1]) + (d0[2] + d0[3])) + ((d1[0] + d1[1]) + (d1[2] + d1[3]));
! }
! /* (rapide) la même chose en AVX2 (8 voies par jeu ; pas de multiplication-addition fusionnée : mêmes arrondis) */
! #ifndef CI2_SANS_AVX2
! __attribute__((target("avx2"), noinline)) void ci2_dot4_avx2(const float *XI, const float *W0, const float *W1, const float *W2, const float *W3, i64 NP, float *res) {
!   v8f a = {0, 0, 0, 0, 0, 0, 0, 0}, b = a, c = a, d = a;
!   for (i64 i = 0; i < NP; i += 8) {
!     v8f x, w, t;
!     __builtin_memcpy(&x, XI + i, 32);
!     __builtin_memcpy(&w, W0 + i, 32); t = x * w; a = a + t;
!     __builtin_memcpy(&w, W1 + i, 32); t = x * w; b = b + t;
!     __builtin_memcpy(&w, W2 + i, 32); t = x * w; c = c + t;
!     __builtin_memcpy(&w, W3 + i, 32); t = x * w; d = d + t;
!   }
!   res[0] = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
!   res[1] = ((b[0] + b[1]) + (b[2] + b[3])) + ((b[4] + b[5]) + (b[6] + b[7]));
!   res[2] = ((c[0] + c[1]) + (c[2] + c[3])) + ((c[4] + c[5]) + (c[6] + c[7]));
!   res[3] = ((d[0] + d[1]) + (d[2] + d[3])) + ((d[4] + d[5]) + (d[6] + d[7]));
! }
! __attribute__((target("avx2"), noinline)) void ci2_axpy_avx2(float *W, const float *XI, float e, i64 NP) {
!   v8f ev = {e, e, e, e, e, e, e, e};
!   for (i64 i = 0; i < NP; i += 8) {
!     v8f a, w, t; __builtin_memcpy(&a, XI + i, 32); __builtin_memcpy(&w, W + i, 32);
!     t = ev * a; w = w + t; __builtin_memcpy(W + i, &w, 32);
!   }
! }
! #endif
! /* couche 1 : les jeux s = t, t + nf, ... (chaque fil les siens) ; garde la ligne de poids de chacun pour sa mise à jour */
! inline void ci2_mix_jeux(CI2 *g, int t, int nf, const float *XI) {
!   i64 s, n = 0, NP = g->NP; float v, res[CI2_NS + 4]; const float *Wr[CI2_NS + 4]; int js[CI2_NS + 4];
!   for (s = t; s < CI2_NS; s += nf) { Wr[n] = g->Wi + (g->Moff[s] + g->Msel[s]) * NP; g->Wrow[s] = (float *)Wr[n]; js[n] = (int)s; n++; }
!   if (n == 0) return;
!   { i64 k; for (k = n; k < n + 4; k++) Wr[k] = Wr[0]; }
! #ifndef CI2_SANS_AVX2
!   if (ci2_avx2 > 0) { for (s = 0; s < n; s += 4) ci2_dot4_avx2(XI, Wr[s], Wr[s + 1], Wr[s + 2], Wr[s + 3], NP, res + s); } else
! #endif
!   for (s = 0; s < n; s += 4) ci2_dot4(XI, Wr[s], Wr[s + 1], Wr[s + 2], Wr[s + 3], NP, res + s);
!   for (s = 0; s < n; s++) {
!     v = res[s];
!     if (v > 20) v = 20;
!     if (v < -20) v = -20;
!     g->Mout[js[s]] = v; g->Mpin[js[s]] = ci2_squashf(v);
!   }
! }
! /* couches 2 et 3 (fil principal, après la couche 1 de tous les jeux) */
! inline float ci2_mix_fin(CI2 *g) {
!   i64 s, k, b; float v;
!   for (s = 0; s < CI2_NS; s++) {
!     b = (g->Moff[s] + g->Msel[s]) * CI2_NS; v = 0;
!     for (k = 0; k < CI2_NS; k++) v = v + g->Wm[b + k] * g->Mout[k];
!     if (v > 20) v = 20;
!     if (v < -20) v = -20;
!     g->Mmid[s] = v; g->Mpmid[s] = ci2_squashf(v);
!   }
!   for (s = 0; s < CI2_NS; s++) { g->MZ[s] = g->Mmid[s]; g->MZ[CI2_NS + s] = g->Mout[s] - g->Mmid[s]; }
!   g->MZ[2 * CI2_NS] = 0.3;
!   v = 0;
!   for (k = 0; k <= 2 * CI2_NS; k++) v = v + g->Wc[k] * g->MZ[k];
!   g->Mpf = ci2_squashf(v);
!   return v;
! }
! /* MixUpdate : son pas (g->lri), puis les couches 2 et 3 (fil principal) ; la couche 1 se fait ensuite, jeu par jeu,
!    par le fil de chaque jeu (ci2_maj_jeux), avant la prochaine lecture de ses poids : mêmes résultats */
! inline void ci2_maj_fin(CI2 *g, i64 y) {
!   i64 s, k, b, den; float e, dec;
!   g->Mt = g->Mt + 1;
!   den = g->LDECI + g->Mt;                 /* (v9) calcul entier d'abord (comme sa version) */
!   dec = g->LDEC / den; g->lri = g->LRI + g->LRI0 * dec;
!   for (s = 0; s < CI2_NS; s++) {
!     e = (y - g->Mpmid[s]) * g->LRM; b = (g->Moff[s] + g->Msel[s]) * CI2_NS;
!     for (k = 0; k < CI2_NS; k++) g->Wm[b + k] = g->Wm[b + k] + e * g->Mout[k];
!   }
!   e = (y - g->Mpf) * g->LRC;
!   for (k = 0; k <= 2 * CI2_NS; k++) g->Wc[k] = g->Wc[k] + e * g->MZ[k];
! }
! inline void ci2_maj_jeux(CI2 *g, int t, int nf, const float *XI, i64 y) {
!   i64 s, NP = g->NP; float e, lri = g->lri, seuil = 0.0005;
!   for (s = t; s < CI2_NS; s += nf) {
!     e = y - g->Mpin[s];
!     if (e >= seuil || e <= -seuil) {
!       float *W = g->Wrow[s];
!       e = e * lri;
! #ifndef CI2_SANS_AVX2
!       if (ci2_avx2 > 0) { ci2_axpy_avx2(W, XI, e, NP); continue; }
! #endif
!       v4f ev = {e, e, e, e};
!       for (i64 i = 0; i < NP; i += 8) {
!         v4f a0, a1, w0, w1, t0, t1;
!         __builtin_memcpy(&a0, XI + i, 16); __builtin_memcpy(&w0, W + i, 16); __builtin_memcpy(&a1, XI + i + 4, 16); __builtin_memcpy(&w1, W + i + 4, 16);
!         t0 = ev * a0; t1 = ev * a1; w0 = w0 + t0; w1 = w1 + t1;
!         __builtin_memcpy(W + i, &w0, 16); __builtin_memcpy(W + i + 4, &w1, 16);
!       }
!     }
!   }
! }
!
! /* ------------------------------------------------------------------ (rapide) plusieurs fils pour une image : le fil
!    principal publie une étape (go), chacun fait sa part (les mêmes calculs, partagés sans recouvrement), le principal
!    attend que tous aient fini. Mêmes octets avec 1 ou 16 fils. */
! #define CI2_JOB_BIT 1      /* (mise à jour de la couche 1 du bit d'avant) + histogrammes de ce bit */
! #define CI2_JOB_MIX 2      /* couche 1 du mélangeur */
! #define CI2_JOB_OCTET 3    /* mise à jour de la couche 1 du dernier bit + histogrammes de l'octet */
! #define CI2_JOB_FIN 4
! #define CI2_JOB_OLS 5      /* (fils d'aide) les OLS du pixel, pendant que le fil principal fait les devinettes */
! #define CI2_JOB_PRECH 6    /* les histogrammes de l'octet demandés d'avance à la mémoire, chacun les siens */
! #ifndef CI2_SPIN
! #define CI2_SPIN 256      /* tours d'attente active avant de céder le cœur */
! #endif
! #ifndef CI2_LONG
! #define CI2_LONG 2097152ull   /* (bêta 10.6) une attente « longue » du maître : plus de 2^21 cycles de l'horloge (environ 0,6 ms) */
! #endif
! typedef struct CI2Pool {
!   volatile i64 go __attribute__((aligned(64)));
!   volatile int job;
!   char pad1[52];
!   struct { volatile i64 v; char pad[56]; } fait[CI2_FMAX];
!   volatile int pret __attribute__((aligned(64)));
!   volatile int roles, nf;
!   CI2 *g;
!   u64 spin;   /* (bêta 10.7) l'attente active de ses fils d'aide (cycles, 0 : comme avant), mise avant pret */
! } CI2Pool;
! u64 ci2_horloge(void) {   /* (bêta 10.4) l'horloge du processeur (pour mesurer les attentes de l'esclave) */
! #if defined(__x86_64__) || defined(__i386__)
!   return __builtin_ia32_rdtsc();
! #else
!   return 0;
! #endif
! }
! void ci2_attente(int *n) {
! #ifdef _WIN32
!   extern int __attribute__((stdcall)) SwitchToThread(void);
! #else
!   extern int sched_yield(void);
! #endif
!   if (++*n < CI2_SPIN) {
! #ifndef CI2_SANS_PAUSE
!     __builtin_ia32_pause();
! #endif
!   } else {
! #ifdef _WIN32
!     SwitchToThread();
! #else
!     sched_yield();
! #endif
!   }
! }
! void ci2_attente_t(int *n, u64 h0, u64 lim) {   /* (bêta 10.7) attente active pendant lim cycles depuis h0 (si lim), puis comme ci2_attente */
! #if defined(__x86_64__) || defined(__i386__)
!   if (lim && *n == 0 && ci2_horloge() - h0 < lim) { __builtin_ia32_pause(); return; }
! #endif
!   ci2_attente(n);
! }
! inline void ci2_publier(CI2Pool *P, int job) {
!   P->job = job;
!   __atomic_store_n(&P->go, P->go + 1, __ATOMIC_RELEASE);
! }
! #if 1
! #define CI2_TRAV0(job) ci2_travail(g, 0, job);
! #endif
! inline void ci2_attendre(CI2Pool *P) {
!   i64 go = P->go; int t, q = 0, at = 0; u64 h0 = 0;
!   for (t = 1; t < P->nf; t++) if (__atomic_load_n(&P->fait[t].v, __ATOMIC_ACQUIRE) != go) {   /* (bêta 10.6) mesurée */
!     if (!at) { h0 = ci2_horloge(); at = 1; }
!     while (__atomic_load_n(&P->fait[t].v, __ATOMIC_ACQUIRE) != go) ci2_attente_t(&q, h0, P->spin); }   /* (bêta 10.7) */
!   if (at) { u64 h1 = ci2_horloge() - h0; P->g->escaid += h1; if (h1 >= CI2_LONG) { P->g->escaln++; P->g->escalt += h1; } }   /* (bêta 10.8) les longues aussi */
! }
! /* (rapide, plusieurs fils) les OLS du fil d'aide t (1 à nf - 1) : la mise à jour de l'OLS de la couleur d'avant, puis la
!    devinette de celle-ci. Chaque OLS a son propre état ; le brouillon de la mise à jour est celui du fil : les mêmes
!    calculs que dans le fil principal. */
! void ci2_ols_fil(CI2 *g, int t, int nf) {
!   i64 j, kc = g->olsKc;
!   for (j = t - 1; j < g->NOLS; j += nf - 1) {
!     if (g->pos > 0) ci2_OlsUpdate(g, j * 3 + kc, g->olsP1, g->OZt + t * (CI2_OMAX + 1));
!     g->OPR[j] = ci2_OlsPred(g, j * 3 + g->color);
!   }
! }
! /* (rapide, plusieurs fils) les histogrammes des devinettes e0 à e1 - 1 de l'octet, demandés d'avance à la mémoire */
! inline void ci2_prech_plage(CI2 *g, i64 e0, i64 e1) {
! #ifndef CI2_SANS_PRECH
!   i64 e; int l;
!   for (e = e0; e < e1; e++) { const char *q = (const char *)(g->RMS + g->RMBase[e]); for (l = 0; l < 512; l += 64) __builtin_prefetch(q + l); }
! #else
!   (void)g; (void)e0; (void)e1;
! #endif
! }
! /* (rapide, plusieurs fils) le seau (4 cases) de la recherche numéro it d'un bit : 0 à NLSM - 1, les contextes
!    stationnaires ; puis les adaptatifs (comme dans ci2_HFind) */
! inline i64 ci2_seau(CI2 *g, i64 it) {
!   if (it < CI2_NLSM) return (i64)((g->HL[it] >> 20) & 0xFFFFFFFFFFFull) & g->TLMask;
!   return g->TCBase + ((i64)((g->HC[it - CI2_NLSM] >> 20) & 0xFFFFFFFFFFFull) & g->TCMask);
! }
! /* (rapide, plusieurs fils) les seaux de ce bit : 1 s'ils sont tous différents (et alors ils sont gardés dans SB), + 2
!    s'ils sont aussi tous différents de ceux du bit d'avant (avant : l'autre SB, eux-mêmes tous différents). Les mises à
!    jour du bit d'avant ne touchent que leurs seaux : si aucun n'est cherché à ce bit, les fils peuvent les faire pendant
!    les recherches de ce bit, chacun les siennes. Recherches dans l'ordre (un seau en double) : 0, le fil principal les
!    fait. Table SBT : une marque (sbgen) par bit, sans tout effacer à chaque fois. */
! int ci2_seaux(CI2 *g, int avant) {
!   i64 it, n = CI2_NLSM + g->NCMT, *cour = g->SB[g->sbc], *prec = g->SB[g->sbc ^ 1]; int r = 3; u64 gen, e, b, h;
!   g->sbgen = (g->sbgen + 1) & 0xFFFFFF;
!   if (g->sbgen == 0) { __builtin_memset(g->SBT, 0, sizeof g->SBT); g->sbgen = 1; }
!   gen = g->sbgen << 40;
!   for (it = 0; it < n; it++) {
!     b = (u64)ci2_seau(g, it) + 1; h = (b * 0x9E3779B97F4A7C15ull) >> 55;
!     cour[it] = (i64)b;
!     while (((e = g->SBT[h]) & ~0xFFFFFFFFFFull) == gen) { if ((e & 0xFFFFFFFFFFull) == b) return 0; h = (h + 1) & 511; }
!     g->SBT[h] = gen | b;
!   }
!   if (avant) {
!     for (it = 0; it < n && r == 3; it++) {
!       b = (u64)prec[it]; h = (b * 0x9E3779B97F4A7C15ull) >> 55;
!       while (((e = g->SBT[h]) & ~0xFFFFFFFFFFull) == gen) { if ((e & 0xFFFFFFFFFFull) == b) { r = 1; break; } h = (h + 1) & 511; }
!     }
!   }
!   g->sbc ^= 1;   /* ceux de ce bit deviennent ceux du bit d'avant */
!   return r;
! }
! /* (rapide) les mises à jour des contextes a à z - 1 du bit d'avant (y : son bit), comme dans le fil principal */
! inline void ci2_upd_plage(CI2 *g, i64 a, i64 z, i64 y) {
!   i64 it;
!   for (it = a; it < z; it++) {
!     if (it < CI2_NLSM) ci2_StUpdate(g, g->LP[it], y, g->LSML);   /* (v9) gLSML, gCML */
!     else { ci2_StUpdate(g, g->CP[it - CI2_NLSM], y, g->CML); if (g->FC) ci2_FastUpdate(g, g->CP[it - CI2_NLSM], y); }
!   }
! }
! inline void ci2_prech_cherche(CI2 *g, i64 a, i64 z) {
!   i64 it;
!   for (it = a; it < z; it++) __builtin_prefetch(g->TQ + ci2_seau(g, it));
! }
! /* (rapide, plusieurs fils) les recherches a à z - 1 de ce bit et leurs entrées du mélangeur : les mêmes calculs que
!    dans le fil principal (ci2_Coder, « contextes stationnaires » et « contextes adaptatifs ») */
! inline void ci2_cherche_plage(CI2 *g, i64 a, i64 z, float *XI) {
!   i64 it, nx, cnt, fpv, rc, rb, rn, eb, cell, base2 = 2 * g->NE + 3 * CI2_NLSM, pas = 3 + (g->FC != 0);
!   u64 v; float p, st, rin;
!   for (it = a; it < z; it++) {
!     if (it < CI2_NLSM) {
!       cell = g->LP[it] = ci2_HFind(g, 0, g->TLMask, g->HL[it]);
!       nx = 2 * g->NE + 3 * it;
!       v = g->TQ[cell]; cnt = v & 1023; v = (v >> 10) & 0x3FFFFF; p = v / 4194304.0; st = ci2_stp(p);
!       XI[nx] = st * CI2_RS4; XI[nx + 1] = (p - 0.5) * 2;
!       {
!         int haut = (g->sem & CI2_SEM_CMP) ? (p > (float)0.98) : ((double)p > 0.98);
!         if (cnt >= 2 && (p < 0.02 || haut)) XI[nx + 2] = st * CI2_RS4; else XI[nx + 2] = 0;
!       }
!     } else {
!       i64 i = it - CI2_NLSM;
!       cell = g->CP[i] = ci2_HFind(g, g->TCBase, g->TCMask, g->HC[i]);
!       nx = base2 + i * pas;
!       v = g->TQ[cell]; cnt = v & 1023; fpv = (v >> 48) & 0xFFFF; v = (v >> 10) & 0x3FFFFF; p = v / 4194304.0;
!       if (cnt) { XI[nx] = ci2_stp(p) * CI2_RS4; XI[nx + 1] = (p - 0.5) * 2; } else { XI[nx] = 0; XI[nx + 1] = 0; }
!       nx = nx + 2;
!       if (g->FC) {
!         if (cnt) { p = fpv / 65536.0; XI[nx] = ci2_stp(p) * CI2_RS4; } else XI[nx] = 0;
!         nx = nx + 1;
!       }
!       rc = g->RQ[g->RUNI[i]]; rb = rc & 255; rn = (rc >> 8) & 255; rin = 0;
!       if (rn > 0 && ((rb + 256) >> (8 - g->bpos)) == g->c0) {
!         eb = (rb >> (7 - g->bpos)) & 1;
!         if (eb) rin = ci2_RUNS[rn]; else rin = -ci2_RUNS[rn];
!       }
!       XI[nx] = rin;
!     }
!   }
! }
! /* la part du fil t dans une étape */
! inline void ci2_travail(CI2 *g, int t, int job) {
!   int nf = g->nf;
!   if (job == CI2_JOB_BIT) {
!     if (g->lkpar) ci2_prech_cherche(g, g->LK[t], g->LK[t + 1]);
!     if (g->updpend) ci2_upd_plage(g, g->LK[t], g->LK[t + 1], g->bitprev);   /* avant ses recherches : les mêmes cases */
!     if (g->bpos > 0) ci2_maj_jeux(g, t, nf, g->XIb[(g->kbit - 1) & 1], g->bitprev);
!     ci2_rm_plage(g, g->E[t], g->E[t + 1], g->c0, g->bpos, g->XIb[g->kbit & 1]);
!     if (g->lkpar) ci2_cherche_plage(g, g->LK[t], g->LK[t + 1], g->XIb[g->kbit & 1]);
!   } else if (job == CI2_JOB_MIX) {
!     ci2_mix_jeux(g, t, nf, g->XIb[g->kbit & 1]);
!   } else if (job == CI2_JOB_OCTET) {
!     if (g->updpend) ci2_upd_plage(g, g->LK[t], g->LK[t + 1], g->bitprev);
!     ci2_maj_jeux(g, t, nf, g->XIb[(g->kbit - 1) & 1], g->bitprev);
!     ci2_rmupd_plage(g, g->E[t], g->E[t + 1], g->vbyte);
!   } else if (job == CI2_JOB_OLS) {
!     if (t > 0) ci2_ols_fil(g, t, nf);
!   } else if (job == CI2_JOB_PRECH) {
!     ci2_prech_plage(g, g->E[t], g->E[t + 1]);
!   }
! }
! /* un fil d'aide (t = 1 ... nf - 1) : attend le fil principal (pret), puis fait sa part de chaque étape jusqu'à la fin */
! void ci2_aide(CI2Pool *P) {
!   int t = __atomic_fetch_add(&P->roles, 1, __ATOMIC_ACQ_REL) + 1, q = 0;
!   i64 vu;
!   while (__atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) == 0) ci2_attente(&q);
!   if (__atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) != 1 || t >= P->nf) return;   /* fini, ou fil de trop */
!   vu = 0; q = 0;   /* go part de 0 : même un fil arrivé en retard ne manque aucune étape */
!   { u64 h0 = ci2_horloge(), lim = P->spin;   /* (bêta 10.7) le début de l'attente de l'étape suivante ; l'attente active demandée */
!   for (;;) {
!     i64 go;
!     while ((go = __atomic_load_n(&P->go, __ATOMIC_ACQUIRE)) == vu) ci2_attente_t(&q, h0, lim);
!     q = 0; vu = go;
!     if (P->job == CI2_JOB_FIN) { __atomic_store_n(&P->fait[t].v, go, __ATOMIC_RELEASE); return; }
!     ci2_travail(P->g, t, P->job);
!     __atomic_store_n(&P->fait[t].v, go, __ATOMIC_RELEASE);
!     h0 = ci2_horloge();
!   } }
! }
!
! /* ------------------------------------------------------------------ (Trio) esclave du Duo de notre codeur
!    À chaque bit, il donne sa probabilité au maître (notre codeur), dans le bloc commun du Duo (même disposition que struct
!    icduo de ImageCM13) ; au décodage, il reçoit le bit du maître. Ses 2e et 3e couleurs sont le complément des nôtres
!    (inv12) : ses bits y sont inversés, sa probabilité aussi. */
! typedef struct CI2Duo { volatile i64 tp; char z0[56]; volatile i64 tc; char z1[56]; volatile i64 fin; char z2[56]; unsigned short pr[65536]; unsigned char bt[65536]; } CI2Duo;
! /* (Trio) au codage : compare les bits que le maître a déjà codés (jusqu'à tc) avec ceux de l'esclave ; 0 s'ils diffèrent
!    (l'esclave ne suit pas le maître : le fichier ne se relirait pas) : alors « fin » pour les deux. Le maître ne réécrit
!    la case d'un bit que 65536 bits plus loin, après que l'esclave a donné sa probabilité : appelé avant de la donner. */
! int ci2_esc_controle(CI2 *g, CI2Duo *d, i64 tc) {
!   while (g->escchk < tc) {
!     int rr = (int)(g->escchk & 65535);
!     if (d->bt[rr] != g->escb[rr]) { g->escmal = 1; __atomic_store_n(&d->fin, 1, __ATOMIC_RELEASE); return 0; }
!     g->escchk++;
!   }
!   return 1;
! }
! i64 ci2_esclave_inv(CI2 *g, i64 p, i64 bit, int inv) {
!   CI2Duo *d = (CI2Duo *)g->esc; i64 t = g->dt++, pq; int r = (int)(t & 65535), q = 0;
!   pq = inv ? 65536 - p : p;
!   if (pq < 1) pq = 1;
!   if (pq > 65535) pq = 65535;
!   if (t - __atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) >= 65536) { u64 h0 = ci2_horloge();   /* (bêta 10.4) mesurée */
!     while (t - __atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) >= 65536) {
!       if (__atomic_load_n(&d->fin, __ATOMIC_ACQUIRE) || (g->arret && *g->arret)) { g->stop = 1; return bit; }
!       ci2_attente_t(&q, h0, g->escspin);   /* (bêta 10.7) */
!     }
!     { u64 h1 = ci2_horloge() - h0; g->escatt += h1; if (h1 >= CI2_LONG) { g->esclg++; g->esclgt += h1; } } }   /* (bêta 10.6) les attentes longues comptées ; (bêta 10.7) et leur temps */
!   if (g->mode == 0 && g->escb) {   /* (Trio) au codage : les bits déjà codés par le maître, puis celui-ci */
!     if (!ci2_esc_controle(g, d, __atomic_load_n(&d->tc, __ATOMIC_ACQUIRE))) { g->stop = 1; return bit; }
!     g->escb[r] = (unsigned char)(inv ? !bit : bit);
!   }
!   d->pr[r] = (unsigned short)pq; __atomic_store_n(&d->tp, t + 1, __ATOMIC_RELEASE);
!   if (g->mode == 0) return bit;
!   q = 0;
!   if (__atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) <= t) { u64 h0 = ci2_horloge();   /* (bêta 10.4) mesurée */
!     while (__atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) <= t) {
!       if (__atomic_load_n(&d->fin, __ATOMIC_ACQUIRE) || (g->arret && *g->arret)) { g->stop = 1; return 0; }
!       ci2_attente_t(&q, h0, g->escspin);   /* (bêta 10.7) */
!     }
!     { u64 h1 = ci2_horloge() - h0; g->escatt += h1; if (h1 >= CI2_LONG) { g->esclg++; g->esclgt += h1; } } }   /* (bêta 10.6) les attentes longues comptées ; (bêta 10.7) et leur temps */
!   return inv ? !d->bt[r] : d->bt[r];
! }
! i64 ci2_esclave(CI2 *g, i64 p, i64 bit) { return ci2_esclave_inv(g, p, bit, g->inv12 && g->color > 0); }
! /* (Trio) avec le profil 1 de notre codeur : avant les couleurs d'un pixel, ses décisions « égal à W », puis « égal à N »
!    (mêmes conditions que dans ImageCM13, sur les pixels déjà codés ; les pixels égaux chez lui le sont chez nous) ;
!    l'esclave y donne une probabilité neutre. Rend 1 si le pixel est copié (de W ou de N) : ses 3 octets sont alors connus
!    (copiés ici au décodage) et l'esclave les traite sans rien échanger. */
! inline int ci2_esc_eqp(const unsigned char *B, i64 a, i64 b) { return B[a * 3] == B[b * 3] && B[a * 3 + 1] == B[b * 3 + 1] && B[a * 3 + 2] == B[b * 3 + 2]; }
! int ci2_esc_drapeau(CI2 *g, unsigned char *B) {
!   i64 Wp = g->w / 3, x = g->x / 3, y = g->line, pi = y * Wp + x, iW, iN, iNW, iNE, iWW, iNN, iref, b; int eq, dcs;
!   if (x <= 0 || y <= 0) return 0;
!   iW = pi - 1; iN = pi - Wp; iNW = pi - Wp - 1; iNE = x + 1 < Wp ? pi - Wp + 1 : iN; iWW = x > 1 ? pi - 2 : iW; iNN = y > 1 ? pi - 2 * Wp : iN;
!   eq = ci2_esc_eqp(B, iW, iNW) | ci2_esc_eqp(B, iN, iNW) << 1 | ci2_esc_eqp(B, iN, iNE) << 2 | ci2_esc_eqp(B, iW, iWW) << 3 | ci2_esc_eqp(B, iN, iNN) << 4 | ci2_esc_eqp(B, iW, iN) << 5;
!   if (!((eq & 7) == 7 || (eq & 33) == 33)) return 0;
!   for (dcs = 0; dcs < 2; dcs++) {
!     if (dcs == 1 && (eq & 32)) break;
!     iref = dcs == 0 ? iW : iN;
!     b = g->mode == 0 ? ci2_esc_eqp(B, pi, iref) : 0;
!     b = ci2_esclave_inv(g, 32768, b, 0);
!     if (g->stop) return 0;
!     if (b) {
!       if (g->mode == 1) { B[pi * 3] = B[iref * 3]; B[pi * 3 + 1] = B[iref * 3 + 1]; B[pi * 3 + 2] = B[iref * 3 + 2]; }
!       return 1;
!     }
!   }
!   return 0;
! }
!
! /* ------------------------------------------------------------------ voisins */
! inline i64 ci2_Px(CI2 *g, const unsigned char *bf, i64 relX, i64 relY, i64 cs) {
!   i64 x0, off;
!   relX = relX * 3 + cs;
!   x0 = g->x - relX;
!   while (x0 < 0) { relX = relX - 3; x0 = x0 + 3; }
!   while (x0 >= g->w) { relX = relX + 3; x0 = x0 - 3; }
!   if (g->line - relY < 0) relY = g->line;
!   off = relY * g->w + relX;
!   if (off <= 0) {
!     if (relY < g->line) off = off + g->w; else return 127;
!   }
!   return bf[g->pos - off];
! }
! inline i64 ci2_Ls(CI2 *g, i64 relX, i64 relY) {
!   i64 off;
!   if (g->line - relY < 0) return 255;
!   relX = relX * 3;
!   if (g->x - relX < 0 || g->x - relX >= g->w) return 255;
!   off = relY * g->w + relX;
!   return g->LOSSB[(g->pos - off) % g->ring];
! }
! inline i64 ci2_PErr(CI2 *g, i64 i, i64 relX, i64 relY) {
!   i64 off;
!   if (g->line - relY < 0) return 255;
!   relX = relX * 3;
!   if (g->x - relX < 0 || g->x - relX >= g->w) return 255;
!   off = relY * g->w + relX;
!   return g->ERRB[((g->pos - off) % g->ring) * g->NPR + i];
! }
! inline i64 ci2_PErrAvg(CI2 *g, i64 i) {
!   return (2 * ci2_PErr(g, i, 1, 0) + 2 * ci2_PErr(g, i, 0, 1) + ci2_PErr(g, i, -1, 1) + ci2_PErr(g, i, 1, 1) + ci2_PErr(g, i, 2, 0) + ci2_PErr(g, i, 0, 2)) >> 3;
! }
! inline i64 ci2_ErrSgn(CI2 *g, i64 i, i64 relX, i64 relY, i64 th) {
!   i64 off, e;
!   if (g->line - relY < 0) return 3;
!   relX = relX * 3;
!   if (g->x - relX < 0 || g->x - relX >= g->w) return 3;
!   off = relY * g->w + relX;
!   e = g->ERRS[((g->pos - off) % g->ring) * g->NPR + i];
!   if (e > th) return 2;
!   if (e < -th) return 0;
!   return 1;
! }
! /* (rapide) PErrAvg(i) pour toutes les devinettes du pixel : les 6 voisins une fois (au lieu de 6 restes de division
!    par devinette) ; mêmes valeurs */
! inline void ci2_prep_erreurs(CI2 *g) {
!   static const int rx[6] = {1, 0, -1, 1, 2, 0}, ry[6] = {0, 1, 1, 1, 0, 2};
!   const unsigned char *row[6]; static const unsigned char vide[CI2_NPMAX + 1] = {0};
!   unsigned char hors[CI2_NPMAX + 1];
!   i64 k, i, NPR = g->NPR;
!   int nhors = 0;
!   for (k = 0; k < 6; k++) {
!     i64 relX = rx[k] * 3, relY = ry[k];
!     if (g->line - relY < 0 || g->x - relX < 0 || g->x - relX >= g->w) { row[k] = 0; nhors++; }
!     else row[k] = g->ERRB + ((g->pos - (relY * g->w + relX)) % g->ring) * NPR;
!   }
!   (void)vide;
!   if (nhors) { __builtin_memset(hors, 255, sizeof(hors)); for (k = 0; k < 6; k++) if (!row[k]) row[k] = hors; }
!   for (i = 0; i < NPR; i++)
!     g->PEA[i] = (short)((2 * row[0][i] + 2 * row[1][i] + row[2][i] + row[3][i] + row[4][i] + row[5][i]) >> 3);
!   /* ErrSgn(i, 1, 0, 1) et ErrSgn(i, 0, 1, 1) */
!   if (g->line < 0 || g->x - 3 < 0 || g->x - 3 >= g->w) g->sgnW = 0; else g->sgnW = g->ERRS + ((g->pos - 3) % g->ring) * NPR;
!   if (g->line - 1 < 0 || g->x < 0 || g->x >= g->w) g->sgnN = 0; else g->sgnN = g->ERRS + ((g->pos - g->w) % g->ring) * NPR;
! }
! inline i64 ci2_sgn(const signed char *row, i64 i, i64 th) {
!   i64 e;
!   if (!row) return 3;
!   e = row[i];
!   if (e > th) return 2;
!   if (e < -th) return 0;
!   return 1;
! }
! inline i64 ci2_BestAt(CI2 *g, i64 off) {
!   if (g->pos - off < 0) return 0;
!   return g->BESTB[(g->pos - off) % g->ring];
! }
! inline i64 ci2_FView(i64 v, i64 c, i64 r0, i64 r1) {
!   if (c == 0 || v == 0) return 0;
!   if (v == 1) return r0;
!   if (v == 2) { if (c == 1) return r0; return r1; }
!   if (c == 1) return r0 >> 1;
!   return (r0 + r1) >> 1;
! }
! inline i64 ci2_ViewShift(CI2 *g, i64 v) {
!   i64 ps, r0, fa1 = 0, r1 = 0, fa = 0;
!   if (g->color == 0) return 0;
!   ps = g->pos - g->color; r0 = g->B[ps];
!   if (g->TF == 1) fa1 = r0; else if (g->TF == 8) fa1 = r0 - g->O1;
!   if (g->color == 2) r1 = (g->B[ps + 1] + fa1) & 255;
!   if (g->color == 1) fa = fa1;
!   else { if (g->TF == 1) fa = r0; else if (g->TF == 8) fa = r0 - g->O2; }
!   return fa - ci2_FView(v, g->color, r0, r1);
! }
!
! /* les 122 devinettes */
! #define CI2_MP(r1, r2, v) { g->SPREAD[g->Cidx] = (unsigned char)ci2_imin(ci2_rabs(r1, r2), 255); g->PRED[g->Cidx] = (short)((v) - g->PSH); g->Cidx++; }
! #define CI2_MPC(v) { i64 v_ = (v); g->SPREAD[g->Cidx] = 0; g->PRED[g->Cidx] = (short)(v_ - g->PSH); g->Cidx++; }
! #define CI2_MPT(q1, q2, org) { i64 a_ = (q1), b_ = (q2); g->SPREAD[g->Cidx] = (unsigned char)ci2_rabs(a_, b_); g->PRED[g->Cidx] = (short)((org) + a_ - b_ - g->PSH); g->Cidx++; }
! #define CI2_MPS(q1, q2, org) { i64 a_ = (q1), b_ = (q2), o_ = (org); g->SPREAD[g->Cidx] = (unsigned char)ci2_rabs(a_, b_); g->PRED[g->Cidx] = (short)(ci2_avgi(o_, o_ + a_ - b_) - g->PSH); g->Cidx++; }
! #define CI2_MPA(a, b) { i64 a_ = (a), b_ = (b); g->SPREAD[g->Cidx] = (unsigned char)ci2_rabs(a_, b_); g->PRED[g->Cidx] = (short)(ci2_avgi(a_, b_) - g->PSH); g->Cidx++; }
!
! void ci2_ListePred(CI2 *g, const unsigned char *bf) {
! #define CI2_PX(a, b, c) ci2_Px(g, bf, a, b, c)
!   i64 WWWWWW = CI2_PX(6, 0, 0), WWWWW = CI2_PX(5, 0, 0), WWWW = CI2_PX(4, 0, 0), WWW = CI2_PX(3, 0, 0), WW = CI2_PX(2, 0, 0), W = CI2_PX(1, 0, 0);
!   i64 NWWWW = CI2_PX(4, 1, 0), NWWW = CI2_PX(3, 1, 0), NWW = CI2_PX(2, 1, 0), NW = CI2_PX(1, 1, 0), N = CI2_PX(0, 1, 0);
!   i64 NE = CI2_PX(-1, 1, 0), NEE = CI2_PX(-2, 1, 0), NEEE = CI2_PX(-3, 1, 0), NEEEE = CI2_PX(-4, 1, 0);
!   i64 NNNWWW = CI2_PX(3, 3, 0), NNWWW = CI2_PX(3, 2, 0), NNWW = CI2_PX(2, 2, 0), NNW = CI2_PX(1, 2, 0), NN = CI2_PX(0, 2, 0);
!   i64 NNE = CI2_PX(-1, 2, 0), NNEE = CI2_PX(-2, 2, 0), NNEEE = CI2_PX(-3, 2, 0);
!   i64 NNNWW = CI2_PX(2, 3, 0), NNNW = CI2_PX(1, 3, 0), NNN = CI2_PX(0, 3, 0), NNNE = CI2_PX(-1, 3, 0), NNNEE = CI2_PX(-2, 3, 0), NNNEEE = CI2_PX(-3, 3, 0);
!   i64 NNNNW = CI2_PX(1, 4, 0), NNNN = CI2_PX(0, 4, 0), NNNNE = CI2_PX(-1, 4, 0), NNNNN = CI2_PX(0, 5, 0), NNNNNN = CI2_PX(0, 6, 0);
!   i64 WWp1 = CI2_PX(2, 0, 1), Wp1 = CI2_PX(1, 0, 1), p1 = CI2_PX(0, 0, 1), NWp1 = CI2_PX(1, 1, 1), Np1 = CI2_PX(0, 1, 1), NEp1 = CI2_PX(-1, 1, 1), NNp1 = CI2_PX(0, 2, 1);
!   i64 NNNp1 = CI2_PX(0, 3, 1), WWWp1 = CI2_PX(3, 0, 1), NNWp1 = CI2_PX(1, 2, 1), NNEp1 = CI2_PX(-1, 2, 1), NWWp1 = CI2_PX(2, 1, 1), NEEp1 = CI2_PX(-2, 1, 1), NNEEp1 = CI2_PX(-2, 2, 1);
!   i64 WWp2 = CI2_PX(2, 0, 2), Wp2 = CI2_PX(1, 0, 2), p2 = CI2_PX(0, 0, 2), NWp2 = CI2_PX(1, 1, 2), Np2 = CI2_PX(0, 1, 2), NEp2 = CI2_PX(-1, 1, 2), NNp2 = CI2_PX(0, 2, 2);
!   i64 WWWp2 = CI2_PX(3, 0, 2), NNWp2 = CI2_PX(1, 2, 2), NNEp2 = CI2_PX(-1, 2, 2), NNWWp2 = CI2_PX(2, 2, 2), NNEEp2 = CI2_PX(-2, 2, 2);
!   i64 NNNNWW = CI2_PX(2, 4, 0), NNWWWW = CI2_PX(4, 2, 0), NNNNEE = CI2_PX(-2, 4, 0), NNEEEE = CI2_PX(-4, 2, 0), NNNNNNEE = CI2_PX(-2, 6, 0), NNNNWWWW = CI2_PX(4, 4, 0), NNNNEEEE = CI2_PX(-4, 4, 0);
!   i64 NEEEEEE = CI2_PX(-6, 1, 0), NNNWWWW = CI2_PX(4, 3, 0), NEEEEE = CI2_PX(-5, 1, 0), NEEEEEEE = CI2_PX(-7, 1, 0);
! #undef CI2_PX
!   (void)NNEEEE;
!   CI2_MPC(p1) CI2_MPT(p1, Np1, N) CI2_MPS(p1, Np1, N) CI2_MP(p1, Np1, N)
!   CI2_MPT(p1, Wp1, W) CI2_MPS(p1, Wp1, W) CI2_MP(p1, Wp1, W)
!   CI2_MPT(p1, NEp1, NE) CI2_MP(p1, NEp1, NE) CI2_MPT(p1, NNp1, NN) CI2_MP(p1, NNp1, NN)
!   CI2_MPT(p1, NWp1, NW) CI2_MPS(p1, NWp1, NW) CI2_MP(p1, NWp1, NW)
!   CI2_MPT(p1, WWp1, WW) CI2_MP(p1, WWp1, WW)
!   CI2_MPS(p1, NNEEp1, NE)
!   CI2_MPT(p1, (-3 * WWp1 + 8 * Wp1 + (NEEp1 * 2 - NNEEp1)) / 6, (-3 * WW + 8 * W + (NEE * 2 - NNEE)) / 6)
!   CI2_MPT(p1, ci2_avgi(WWp1, (NEEp1 * 2 - NNEEp1)), ci2_avgi(WW, (NEE * 2 - NNEE)))
!   CI2_MPT(p1, Wp1 + Np1 - NWp1, W + N - NW) CI2_MPT(p1, Np1 + NWp1 - NNWp1, N + NW - NNW) CI2_MPT(p1, Np1 + NEp1 - NNEp1, N + NE - NNE)
!   CI2_MPT(p1, Np1 + NNp1 - NNNp1, N + NN - NNN) CI2_MPT(p1, Wp1 + WWp1 - WWWp1, W + WW - WWW) CI2_MPT(p1, Wp1 + NEEp1 - NEp1, W + NEE - NE)
!   CI2_MPT(p1, Np1 * 2 - NNp1, N * 2 - NN) CI2_MPT(p1, Wp1 * 2 - WWp1, W * 2 - WW)
!   CI2_MPT(p1, Wp1 + NEp1 - Np1, W + NE - N) CI2_MPT(p1, NEp1 + NWp1 - NNp1, NE + NW - NN) CI2_MPT(p1, NWp1 + Wp1 - NWWp1, NW + W - NWW)
!   CI2_MPC(p2) CI2_MPT(p2, Np2, N) CI2_MPS(p2, Np2, N) CI2_MPT(p2, Wp2, W) CI2_MPS(p2, Wp2, W)
!   CI2_MPT(p2, NEp2, NE) CI2_MPT(p2, NNp2, NN) CI2_MPS(p2, NWp2, NW) CI2_MPT(p2, WWp2, WW) CI2_MPS(p2, NNEEp2, NE)
!   CI2_MPT(p2, Wp2 + Np2 - NWp2, W + N - NW) CI2_MPT(p2, Np2 + NWp2 - NNWp2, N + NW - NNW) CI2_MPT(p2, Np2 + NEp2 - NNEp2, N + NE - NNE) CI2_MPT(p2, Wp2 + WWp2 - WWWp2, W + WW - WWW)
!   CI2_MPT(p2, Np2 * 2 - NNp2, N * 2 - NN) CI2_MPT(p2, Wp2 * 2 - WWp2, W * 2 - WW)
!   CI2_MPT(p2, NWp2 * 2 - NNWWp2, NW * 2 - NNWW) CI2_MPT(p2, NEp2 * 2 - NNEEp2, NE * 2 - NNEE)
!   CI2_MPC((N * 3 + W * 3 - NN - WW + 2) >> 2) CI2_MPA(W, NEE)
!   CI2_MPT(W, NW, N) CI2_MPT(WW, NNWW, NN) CI2_MPT(WWW, NNNWWW, NNN) CI2_MPT(W, N, NE) CI2_MPT(N, NNW, NW) CI2_MPT(N, NNE, NE) CI2_MPT(NN, NNNNEE, NNEE)
!   CI2_MPT(N, NNN, NN) CI2_MPT(NN, NNNNNN, NNNN) CI2_MPT(W, WWW, WW) CI2_MPT(WW, WWWWWW, WWWW) CI2_MPT(W, NE, NEE) CI2_MPT(WW, NNEE, NNEEEE)
!   CI2_MPT(NW, NWW, W) CI2_MPT(NNWW, NNWWWW, WW) CI2_MPT(NN, NNW, W) CI2_MPT(NNNN, NNNNNNEE, NNEE) CI2_MPT(NE, NN, NW)
!   CI2_MPS(W, NNE, NE) CI2_MPT(NNE, NNNE, NE) CI2_MPT(NEE, NNEEE, NEE) CI2_MPT(NEEE, NNNEEE, NEEE) CI2_MPT(NNE, NN, W) CI2_MPT(NNW, NNWW, W)
!   CI2_MPC(N * 3 - NN * 3 + NNN) CI2_MPC(W * 3 - WW * 3 + WWW) CI2_MPC(ci2_clamp4(N * 3 - NN * 3 + NNN, N, W, NE, NW)) CI2_MPC(ci2_clamp4(W * 3 - WW * 3 + WWW, N, W, NE, NW))
!   CI2_MPC((15 * N - 20 * NN + 15 * NNN - 6 * NNNN + NNNNN + ci2_clamp4(4 * W - 6 * NWW + 4 * NNWWW - NNNWWWW, W, NW, N, NN)) / 6)
!   CI2_MPC((6 * NE - 4 * NNEE + NNNEEE + (4 * W - 6 * NW + 4 * NNW - NNNW)) / 4)
!   CI2_MPC(((N + 3 * NW) / 4) * 3 - ci2_avgi(NNW, NNWW) * 3 + (NNNWW * 3 + NNNWWW) / 4)
!   CI2_MPC((W * 2 + NW) - (WW + 2 * NWW) + NWWW)
!   CI2_MPA(NEEEE, NEEEEEE) CI2_MPA(WWWW, WWWWWW) CI2_MPA(NNNN, NNNNNN) CI2_MPA(NNNNWW, NNWW) CI2_MPA(NNNNEE, NNEE) CI2_MPA(WWW, WWWWWW)
!   CI2_MPC(W) CI2_MPC(N) CI2_MPC(NN)
!   CI2_MPT(W, WW, W) CI2_MPT(WW, WWWW, WW) CI2_MPT(N, NN, N) CI2_MPT(NN, NNNN, NN) CI2_MPT(NW, NNWW, NW) CI2_MPT(NNWW, NNNNWWWW, NNWW) CI2_MPT(NE, NNEE, NE) CI2_MPT(NNEEE, NNNNEEEE, NNEEE)
!   CI2_MPT(W, NEE, NEEE) CI2_MPT(NWW, NWWWW, WW)
!   CI2_MPC((W + N + NEEEEE + NEEEEEEE) / 4) CI2_MPT(WW, N, NEE) CI2_MPT(N, NNWW, NWW)
!   CI2_MPA(2 * N - NN, 2 * W - WW) CI2_MPA(2 * W - WW, 2 * NW - NNWW)
!   CI2_MPC(ci2_paeth(W, N, NW)) CI2_MPC(ci2_gapf(W, N, NW, NE, WW, NNE, NN))
!   CI2_MPC((6 * W - 4 * WW + WWW + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 4)
!   CI2_MPC((10 * W - 10 * WW + 5 * WWW - WWWW + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 5)
!   CI2_MPC((15 * W - 4 * WW + 10 * (3 * NE - 3 * NNE + NNNE) - (3 * NEEE - 3 * NNEEE + NNNEEE)) / 20)
!   CI2_MPC((8 * W - 3 * WW + (3 * NEE - 3 * NNEE + NNNEE)) / 6)
!   CI2_MPC((2 * W - WW) + (2 * N - NN) - (2 * NW - NNWW))
!   CI2_MPC((6 * N - 4 * NN + NNN + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 4)
!   CI2_MPC(((10 * N - 10 * NN + 5 * NNN - NNNN) + (4 * NE - 6 * NNE + 4 * NNNE - NNNNE)) / 5)
!   CI2_MPC((6 * N - 4 * NN + NNN + 4 * NW - 6 * NNW + 4 * NNNW - NNNNW) / 4)
!   CI2_MPC(((10 * N - 10 * NN + 5 * NNN - NNNN) + (4 * NW - 6 * NNW + 4 * NNNW - NNNNW)) / 5)
!   CI2_MPC((6 * NE - 4 * NNEE + NNNEEE) / 3)
!   CI2_MPC(((6 * W - 4 * WW + WWW) + (6 * N - 4 * NN + NNN) - (6 * NW - 4 * NNWW + NNNWWW)) / 3)
!   CI2_MPC((15 * W - 20 * WW + 15 * WWW - 6 * WWWW + WWWWW) / 5)
!   CI2_MPC((2 * NE - NNEE) + (2 * NW - NNWW) - (2 * N - NN))
!   CI2_MPC(0)
! }
!
! /* les 31 contextes par octet */
! void ci2_HachesCM(CI2 *g, const unsigned char *bf, u64 i0, i64 dst) {
! #define CI2_PX(a, b, c) ci2_Px(g, bf, a, b, c)
!   i64 W = CI2_PX(1, 0, 0), WW = CI2_PX(2, 0, 0), WWW = CI2_PX(3, 0, 0), N = CI2_PX(0, 1, 0), NN = CI2_PX(0, 2, 0), NNN = CI2_PX(0, 3, 0);
!   i64 NW = CI2_PX(1, 1, 0), NE = CI2_PX(-1, 1, 0), NEE = CI2_PX(-2, 1, 0), NNW = CI2_PX(1, 2, 0), NWW = CI2_PX(2, 1, 0);
!   i64 p1 = CI2_PX(0, 0, 1), p2 = CI2_PX(0, 0, 2), Wp1 = CI2_PX(1, 0, 1), Wp2 = CI2_PX(1, 0, 2), Np1 = CI2_PX(0, 1, 1), Np2 = CI2_PX(0, 1, 2);
!   i64 NWp1 = CI2_PX(1, 1, 1), NWp2 = CI2_PX(1, 1, 2), NEp1 = CI2_PX(-1, 1, 1), NEp2 = CI2_PX(-1, 1, 2);
! #undef CI2_PX
!   i64 k = dst, xp, div7, div17, div29;
!   i64 *CMH = g->CMH;
!   i0++; CMH[k++] = ci2_HA3(i0, W, p1);
!   i0++; CMH[k++] = ci2_HA3(i0, W, p2);
!   i0++; CMH[k++] = ci2_HA3(i0, N, p1);
!   i0++; CMH[k++] = ci2_HA3(i0, N, p2);
!   i0++; CMH[k++] = ci2_HA3(i0, p1, p2);
!   i0++; CMH[k++] = ci2_HA4(i0, N, NN, p1);
!   i0++; CMH[k++] = ci2_HA4(i0, N, NN, p2);
!   i0++; CMH[k++] = ci2_HA4(i0, W, WW, p1);
!   i0++; CMH[k++] = ci2_HA4(i0, W, WW, p2);
!   i0++; CMH[k++] = ci2_HA5(i0, N, W, p1, p2);
!   i0++; CMH[k++] = ci2_HA4(i0, W, (p1 - Wp1) & 0xFFFF, (p2 - Wp2) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA4(i0, N, (p1 - Np1) & 0xFFFF, (p2 - Np2) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA4(i0, NW, (p1 - NWp1) & 0xFFFF, (p2 - NWp2) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA4(i0, NE, (p1 - NEp1) & 0xFFFF, (p2 - NEp2) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA5(i0, W, WW, N, NN);
!   i0++; CMH[k++] = ci2_HA5(i0, W, N, NE, NW);
!   i0++; CMH[k++] = ci2_HA3(i0, (NNN + N + 4) >> 3, ((N * 3 - NN * 3 + NNN) >> 1) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA6(i0, ((W + N - NW) >> 1) & 0xFFFF, ((W + p1 - Wp1) >> 3) & 0xFFFF, ((W + p2 - Wp2) >> 3) & 0xFFFF, ((N + p1 - Np1) >> 3) & 0xFFFF, ((N + p2 - Np2) >> 3) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA4(i0, W >> 2, ci2_DiffQt(W, p1), ci2_DiffQt(W, p2));
!   i0++; CMH[k++] = ci2_HA4(i0, N >> 2, ci2_DiffQt(N, p1), ci2_DiffQt(N, p2));
!   i0++; CMH[k++] = ci2_HA4(i0, (W + N + 4) >> 3, p1 >> 4, p2 >> 4);
!   i0++; CMH[k++] = ci2_HA3(i0, ((N * 2 - NN) >> 1) & 0xFFFF, ci2_DiffQt(N, NN * 2 - NNN));
!   i0++; CMH[k++] = ci2_HA3(i0, ((W * 2 - WW) >> 1) & 0xFFFF, ci2_DiffQt(W, WW * 2 - WWW));
!   i0++; CMH[k++] = ci2_HA3(i0, (N * 2 - NN) & 0xFFFF, ci2_DiffQt(W, NW * 2 - NNW));
!   i0++; CMH[k++] = ci2_HA3(i0, (W * 2 - WW) & 0xFFFF, ci2_DiffQt(N, NW * 2 - NWW));
!   i0++; CMH[k++] = ci2_HA3(i0, (W + NEE + 1) >> 1, ci2_DiffQt(W, (WW + NE + 1) >> 1));
!   i0++; CMH[k++] = ci2_HA3(i0, (W + NEE - NE) & 0xFFFF, ci2_DiffQt(W, WW + NE - N));
!   xp = g->x / 3; div7 = ci2_imax(xp >> 10, 7); div17 = ci2_imax(xp >> 9, 17); div29 = ci2_imax(xp >> 8, 29);
!   i0++; CMH[k++] = ci2_HA3(i0, g->w, xp / div7);
!   i0++; CMH[k++] = ci2_HA4(i0, g->w, xp / div17, g->line / 17);
!   i0++; CMH[k++] = ci2_HA4(i0, g->w, xp / div29, ((W + N - NW) >> 1) & 0xFFFF);
!   i0++; CMH[k++] = ci2_HA5(i0, g->w, xp / div29, W >> 2, NE >> 2);
! }
!
! /* ------------------------------------------------------------------ chaîne APM */
! inline double ci2_PapmP(CI2 *g, i64 a, double pr, i64 cx) {
!   double f, w; i64 j, c;
!   if (g->sem & CI2_SEM_APM) { float t = ci2_stp(pr); t = t + (float)8.0; t = t / (float)16.0; t = t * (float)23; f = t; }
!   else f = (ci2_stp(pr) + 8.0) / 16.0 * 23;
!   if (f < 0) f = 0;
!   if (f > 22.9999) f = 22.9999;
!   j = (i64)f; w = f - j; c = g->SAo[a] + cx * 24 + j;
!   if (w >= 0.5) g->SAidx[a] = c + 1; else g->SAidx[a] = c;
!   return g->SAp[c] * (1 - w) + g->SAp[c + 1] * w;
! }
! inline void ci2_PapmUpd(CI2 *g, i64 a, i64 y) {
!   i64 i = g->SAidx[a];
!   g->SAp[i] = g->SAp[i] + (y - g->SAp[i]) / (g->SAn[i] + 2.0);
!   if (g->SAn[i] < 1023) g->SAn[i] = g->SAn[i] + 1;
! }
! inline double ci2_Papm1P(CI2 *g, i64 a, double pr, i64 cx) {
!   double f, w; i64 j, i;
!   if (g->sem & CI2_SEM_APM) { float t = ci2_stp(pr); t = t + (float)8.0; t = t * (float)2.0; f = t; }
!   else f = (ci2_stp(pr) + 8.0) * 2.0;
!   if (f < 0) f = 0;
!   if (f > 31.9999) f = 31.9999;
!   j = (i64)f; w = f - j; i = g->SBo[a] + cx * 33 + j; g->SBidx[a] = i;
!   return g->SBp[i] * (1 - w) + g->SBp[i + 1] * w;
! }
! inline void ci2_Papm1Upd(CI2 *g, i64 a, i64 y) {
!   i64 i = g->SBidx[a];
!   g->SBp[i] = g->SBp[i] + (y - g->SBp[i]) / 128.0;
!   g->SBp[i + 1] = g->SBp[i + 1] + (y - g->SBp[i + 1]) / 128.0;
! }
! inline double ci2_PpostP(CI2 *g, i64 a, double pr, i64 cx) {
!   i64 q = (i64)(pr * 4096), i; double n0, n1;
!   if (q < 0) q = 0;
!   if (q > 4095) q = 4095;
!   i = a * 32768 + cx * 4096 + q; g->SPidx[a] = i;
!   n0 = g->SPn0[i] * 2.0 + 1; n1 = g->SPn1[i] * 2.0 + 1;
!   return n1 / (n0 + n1);
! }
! inline void ci2_PpostUpd(CI2 *g, i64 a, i64 y) {
!   i64 i = g->SPidx[a];
!   if (y) g->SPn1[i] = g->SPn1[i] + 1; else g->SPn0[i] = g->SPn0[i] + 1;
! }
!
! /* ------------------------------------------------------------------ réseau */
! inline float ci2_tanhr(float x) {
!   float x2;
!   if (x > 4.97) return 1;
!   if (x < -4.97) return -1;
!   x2 = x * x;
!   return x * (27 + x2) / (27 + 9 * x2);
! }
! inline float ci2_NnFwd(CI2 *g, i64 c) {
!   float o, a; i64 h, i, b;
!   o = g->NNW2[c * (CI2_NNH + 1) + CI2_NNH];
!   for (h = 0; h < CI2_NNH; h++) {
!     b = (c * CI2_NNH + h) * (CI2_NNI + 1);
!     a = g->NNW1[b + CI2_NNI];
!     for (i = 0; i < CI2_NNI; i++) a = a + g->NNW1[b + i] * g->NNX[i];
!     g->NNHV[h] = ci2_tanhr(a);
!     o = o + g->NNW2[c * (CI2_NNH + 1) + h] * g->NNHV[h];
!   }
!   g->NNOUT = o;
!   return o;
! }
! inline void ci2_NnLearn(CI2 *g, i64 c, float target) {
!   float e, gg, gh; i64 h, i, b;
!   e = target - g->NNOUT;
!   if (e > 1) e = 1;
!   if (e < -1) e = -1;
!   gg = e * g->NNLR;
!   for (h = 0; h < CI2_NNH; h++) {
!     b = (c * CI2_NNH + h) * (CI2_NNI + 1);
!     gh = gg * g->NNW2[c * (CI2_NNH + 1) + h] * (1 - g->NNHV[h] * g->NNHV[h]);
!     g->NNW2[c * (CI2_NNH + 1) + h] = g->NNW2[c * (CI2_NNH + 1) + h] + gg * g->NNHV[h];
!     for (i = 0; i < CI2_NNI; i++) g->NNW1[b + i] = g->NNW1[b + i] + gh * g->NNX[i];
!     g->NNW1[b + CI2_NNI] = g->NNW1[b + CI2_NNI] + gh;
!   }
!   g->NNW2[c * (CI2_NNH + 1) + CI2_NNH] = g->NNW2[c * (CI2_NNH + 1) + CI2_NNH] + gg;
! }
!
! void ci2_Progression(CI2 *g) {
!   if (g->lignes && g->total > 0) *g->lignes = g->pos * g->hautprog / g->total;
!   if (g->octets) *g->octets = g->outpos;
!   if (g->arret && *g->arret) g->stop = 1;
!   if (g->mode == 1 && g->inpos > g->inlen + 64) g->erreur = 1;   /* (rapide) flux tronqué : inutile de relire jusqu'au bout */
! }
!
! /* ------------------------------------------------------------------ mémoire d'un codage */
! void ci2_liberer(CI2 *g) {
!   CI2_FREE(g->LOSSB); CI2_FREE(g->ERRB); CI2_FREE(g->ERRS); CI2_FREE(g->BESTB); CI2_FREE(g->BV0); CI2_FREE(g->BV1); CI2_FREE(g->BV2);
!   CI2_FREE(g->TQ); CI2_FREE(g->RQ); CI2_FREE(g->RMS); CI2_FREE(g->RMPred); CI2_FREE(g->RMBase); CI2_FREE(g->XI); CI2_FREE(g->Wi); CI2_FREE(g->Wm);
!   CI2_FREE(g->SAp); CI2_FREE(g->SAn); CI2_FREE(g->SBp); CI2_FREE(g->SPn0); CI2_FREE(g->SPn1); CI2_FREE(g->OC); CI2_FREE(g->OL);
!   g->LOSSB = g->ERRB = 0; g->ERRS = 0; g->BESTB = 0; g->BV0 = g->BV1 = g->BV2 = 0; g->TQ = g->RQ = 0; g->RMS = 0; g->RMPred = 0;
!   g->RMBase = 0; g->XI = g->Wi = g->Wm = 0; g->SAp = g->SBp = 0; g->SAn = g->SPn0 = g->SPn1 = 0; g->OC = g->OL = 0;
! }
! void *ci2_alloc0(unsigned long long n) { return CI2_CALLOC(n); }
! #define ci2_alloc_al ci2_alloc0
!
! void ci2_InitModele(CI2 *g) {
!   i64 i, a, n, s, tot, off, pp;
!   static const double lam8[8] = {0.98, 0.87, 0.9, 0.8, 0.9, 0.7, 0.99, 0.9985};
!   static const i64 num8[8] = {32, 12, 15, 10, 14, 8, 18, 18};
!   static const i64 rgc[CI2_NS] = {9, 8, 64, 64, 16, 512, 256, 128, 32, 1024, 32, 256, -1, -1, 1024, 1024, 8, 512, 256, 256, 64, 64, 256};
!   g->NRM = CI2_NRM1 * (1 + g->NVX); g->NOLS = 6 + 2 * g->XOLS; g->NXP = 2 + g->NN; g->NPR = g->NRM + g->NOLS + g->NXP; g->NCMT = CI2_NCM * (1 + g->CMB);
!   g->w = g->WP * 3; g->ring = 3 * g->w + 8;
!   g->LOSSB = CI2_MALLOC(g->ring + 1); g->ERRB = CI2_MALLOC(g->ring * g->NPR + g->NPR + 1); g->ERRS = ci2_alloc0(g->ring * g->NPR + g->NPR + 1);
!   g->BESTB = ci2_alloc0((g->ring + 1) * 2);
!   g->BV0 = ci2_alloc0(g->WP * g->HP * 3 + 8); g->BV1 = ci2_alloc0(g->WP * g->HP * 3 + 8); g->BV2 = ci2_alloc0(g->WP * g->HP * 3 + 8);
!   if (!g->LOSSB || !g->ERRB || !g->ERRS || !g->BESTB || !g->BV0 || !g->BV1 || !g->BV2) { g->erreur = 3; return; }
!   __builtin_memset(g->LOSSB, 255, g->ring + 1); __builtin_memset(g->ERRB, 255, g->ring * g->NPR + g->NPR + 1);
!   /* tables de contextes */
!   g->TQ = ci2_alloc0((((u64)1 << g->TLB) + ((u64)1 << g->TCB) + 1) * 8);
!   g->TLMask = (((i64)1 << g->TLB) - 1) & ~3; g->TCMask = (((i64)1 << g->TCB) - 1) & ~3; g->TCBase = (i64)1 << g->TLB;
!   g->RQ = ci2_alloc0((((u64)1 << CI2_RBITS) + 1) * 8);
!   if (!g->TQ || !g->RQ) { g->erreur = 3; return; }
!   /* histogrammes */
!   g->RMn[0] = g->NRM; g->RMh[0] = 128; g->RMn[1] = g->NRM; g->RMh[1] = 32; g->RMn[2] = g->NRM; g->RMh[2] = 128;
!   g->RMn[3] = g->NOLS; g->RMh[3] = 128; g->RMn[4] = g->NOLS; g->RMh[4] = 32;
!   g->RMn[5] = g->NXP; g->RMh[5] = 128; g->RMn[6] = g->NXP; g->RMh[6] = 32;
!   g->RMn[7] = 0; g->RMh[7] = 512;
!   if (g->R4) g->RMn[7] = g->NPR;
!   off = 0; pp = 0;
!   for (i = 0; i <= 7; i++) { g->RMoff[i] = off; g->RMp[i] = pp; off = off + g->RMn[i] * g->RMh[i] * 256; pp = pp + g->RMn[i]; }
!   g->RMS = ci2_alloc_al((u64)(off + 16) * 2); g->RMPred = ci2_alloc0((pp + 1) * 2); g->RMBase = ci2_alloc0((pp + 1) * 8);
!   if (!g->RMS || !g->RMPred || !g->RMBase) { g->erreur = 3; return; }
!   /* OLS */
!   g->OC = ci2_alloc0(24 * CI2_OMAX * CI2_OMAX * 8 + 8); g->OL = ci2_alloc0(24 * CI2_OMAX * CI2_OMAX * 8 + 8);
!   if (!g->OC || !g->OL) { g->erreur = 3; return; }
!   for (i = 0; i <= 3 * g->NOLS - 1; i++) ci2_OlsInit(g, i, num8[i / 3], lam8[i / 3]);
!   /* mélangeur */
!   tot = 0;
!   for (s = 0; s < CI2_NS; s++) { i64 r = rgc[s] < 0 ? g->NPR : rgc[s]; g->Mrange[s] = r; g->Moff[s] = tot; tot = tot + r * 3; }
!   g->NIn = (g->NRM * 3 + g->NOLS * 2 + g->NXP * 2) * 2 + CI2_NLSM * 3 + g->NCMT * (3 + g->FC) + 1;
!   if (g->R4) g->NIn = g->NIn + g->NPR * 2;
!   g->NP = (g->NIn + 7) & ~7;
!   g->XI = ci2_alloc_al((g->NP + 9) * 4 * 2);
!   if (g->XI) { g->XIb[0] = g->XI; g->XIb[1] = g->XI + g->NP + 9; }
!   g->Wi = ci2_alloc_al(((u64)tot * g->NP + 1) * 4);
!   g->Wm = ci2_alloc0(((u64)tot * CI2_NS + 1) * 4);
!   if (!g->XI || !g->Wi || !g->Wm) { g->erreur = 3; return; }
!   for (i = 0; i <= tot * CI2_NS; i++) g->Wm[i] = 1.0 / CI2_NS;
!   __builtin_memset(g->Wc, 0, sizeof(g->Wc)); for (i = 0; i < CI2_NS; i++) g->Wc[i] = 1.0 / CI2_NS;
!   g->Mt = 0;
!   __builtin_memset(g->biasS, 0, sizeof(g->biasS)); __builtin_memset(g->biasN, 0, sizeof(g->biasN));
!   /* chaîne APM */
!   if (g->SSE) {
!     u64 nsa = (u64)24 * (128 + 8 * 65536);
!     g->SAp = CI2_MALLOC((nsa + 1) * 8); g->SAn = CI2_MALLOC((nsa + 1) * 4);
!     if (!g->SAp || !g->SAn) { g->erreur = 3; return; }
!     g->SAo[0] = 0; g->SAo[1] = 128 * 24; g->SAo[2] = g->SAo[1] + 65536 * 24; g->SAo[3] = g->SAo[2] + 65536 * 24;
!     for (a = 4; a <= 8; a++) g->SAo[a] = g->SAo[a - 1] + 65536 * 24;
!     for (i = 0; i < 24; i++) { g->SAp[i] = ci2_SAP24[i]; g->SAn[i] = 6; }
!     { u64 d = 24; while (d < nsa) { u64 c = d < nsa - d ? d : nsa - d; __builtin_memcpy(g->SAp + d, g->SAp, c * 8); __builtin_memcpy(g->SAn + d, g->SAn, c * 4); d += c; } }
!     g->SAp[nsa] = 0; g->SAn[nsa] = 0;
!     {
!       u64 nsb = (u64)33 * (32768 + 65536);
!       g->SBp = CI2_MALLOC((nsb + 1) * 8);
!       if (!g->SBp) { g->erreur = 3; return; }
!       for (i = 0; i < 33; i++) g->SBp[i] = ci2_SBP33[i];
!       { u64 d = 33; while (d < nsb) { u64 c = d < nsb - d ? d : nsb - d; __builtin_memcpy(g->SBp + d, g->SBp, c * 8); d += c; } }
!       g->SBp[nsb] = 0;
!     }
!     g->SBo[0] = 0; g->SBo[1] = 32768 * 33;
!     g->SPn0 = CI2_MALLOC((3 * 32768 + 1) * 4); g->SPn1 = CI2_MALLOC((3 * 32768 + 1) * 4);
!     if (!g->SPn0 || !g->SPn1) { g->erreur = 3; return; }
!     for (i = 0; i < 3 * 32768; i++) { i64 j = i & 4095; g->SPn0[i] = (4096 - j) >> 1; g->SPn1[i] = j >> 1; }
!     g->SPn0[3 * 32768] = 0; g->SPn1[3 * 32768] = 0;
!     g->MISSES = 0;
!     for (i = 0; i < 96 * 12; i++) { if (i % 12 >= 9) { float fa = 1, fb = 3; g->FMW[i] = fa / fb; } else g->FMW[i] = 0; }
!   }
!   /* NnInit */
!   __builtin_memcpy(g->NNW1, (g->sem & CI2_SEM_NN) ? ci2_NNW1F : ci2_NNW1D, sizeof(ci2_NNW1F));
!   __builtin_memset(g->NNW2, 0, sizeof(g->NNW2));
! }
!
! #if 1
! #define CI2_TP(k)
! #endif
! /* ------------------------------------------------------------------ cœur : compresse (mode 0) ou relit (mode 1) */
! void ci2_Coder(CI2 *g) {
!   i64 total = g->WP * g->HP * 3, i, j, k, s, c0, bpos, vb, bit, loss, nx, pfin;
!   float pm, sv;
!   i64 dirV, dirH, dirD1, dirD2, bdir, bsc, bres, lossQ, lossQ4, pea, kc, pr, ref, pbi, ea, eq, tx, bctx;
!   double sw, sp, e, wgt; float pbf, pcf;
!   i64 ctx0, ctx1, bestW, bestN, bestNE, bestNW, errWN, errNENW, t2N, t2W, t2NE, t2NW, tmin, tmax, xp, div3, div19;
!   i64 bp, pr1, pr2, pr3, pr4, agree, cnt, fpv, rc, rb, rn, eb, low, le, best, pb2;
!   u64 v, i0; float p, st, rin, ev;
!   i64 imgctx, ms, mb, cq, sw4, sn4, pa4, rf, sel;
!   double pfd, prd, pr0, prr1, prr2, prr3, prA, pr4d, pr5d, prB, pr6 = 0, pr7 = 0, pc1, pc2, pc3, sC, pAd, pBd, pCd;
!   float fdot, fprod, fe, flr = 0.0002, o;
!   i64 sels[CI2_NS + 1], cvs[8 * CI2_OMAX], nbv[10];
!   static const i64 nnsel[5] = {88, 89, 90, 106, 107};
!   i64 NRM = g->NRM, NOLS = g->NOLS, NXP = g->NXP, NPR = g->NPR, NCMT = g->NCMT;
!   unsigned char *B = g->B;
!
!   /* (rapide) plusieurs fils : les parts des histogrammes (entrées E[t] à E[t+1]) et des jeux du mélangeur */
!   CI2Pool *P = g->pool;
!   int nf = (P && g->nf > 1) ? g->nf : 1, tt;
!   g->nf = nf;
!   g->NE = g->RMp[7] + g->RMn[7];
!   for (tt = 0; tt <= nf; tt++) g->E[tt] = g->NE * tt / nf;
!   g->NLK = CI2_NLSM + NCMT; g->lkpar = 0; g->rmprech = nf <= 1; g->updpend = 0; g->sbc = 0; g->sbgen = 0; __builtin_memset(g->SBT, 0, sizeof g->SBT);
!   for (tt = 0; tt <= nf; tt++) g->LK[tt] = g->NLK * tt / nf;
!   g->kbit = 0; g->bitprev = 0;
!   if (nf > 1) {
!     P->g = g; P->nf = nf; P->go = 0; P->job = 0; P->spin = g->esc ? g->escspin : 0;   /* (bêta 10.7) */
!     for (tt = 0; tt < CI2_FMAX; tt++) P->fait[tt].v = 0;
!     __atomic_store_n(&P->pret, 1, __ATOMIC_RELEASE);
!   }
!   g->X1 = 0; g->X2 = 0xFFFFFFFF; g->XX = 0;
!   if (g->mode == 1) for (i = 1; i <= 4; i++) g->XX = (g->XX << 8) | ci2_GetByte(g);
!   g->x = 0; g->line = 0; g->total = total;
!   for (g->pos = 0; g->pos <= total - 1; g->pos++) {
!     g->color = g->x % 3;
!     if (g->esc && g->escprof && g->color == 0) { if (ci2_esc_drapeau(g, B)) g->muet = 3; if (g->stop) break; }   /* (Trio) */
! #define CI2_PX(a, b, c) ci2_Px(g, B, a, b, c)
!     i64 WWWWWW = CI2_PX(6, 0, 0), WWWWW = CI2_PX(5, 0, 0), WWWW = CI2_PX(4, 0, 0), WWW = CI2_PX(3, 0, 0), WW = CI2_PX(2, 0, 0), W = CI2_PX(1, 0, 0);
!     i64 NWWWW = CI2_PX(4, 1, 0), NWWW = CI2_PX(3, 1, 0), NWW = CI2_PX(2, 1, 0), NW = CI2_PX(1, 1, 0), N = CI2_PX(0, 1, 0);
!     i64 NE = CI2_PX(-1, 1, 0), NEE = CI2_PX(-2, 1, 0), NEEE = CI2_PX(-3, 1, 0), NEEEE = CI2_PX(-4, 1, 0);
!     i64 NNNWWW = CI2_PX(3, 3, 0), NNWWW = CI2_PX(3, 2, 0), NNWW = CI2_PX(2, 2, 0), NNW = CI2_PX(1, 2, 0), NN = CI2_PX(0, 2, 0);
!     i64 NNE = CI2_PX(-1, 2, 0), NNEE = CI2_PX(-2, 2, 0), NNEEE = CI2_PX(-3, 2, 0);
!     i64 NNNWW = CI2_PX(2, 3, 0), NNNW = CI2_PX(1, 3, 0), NNN = CI2_PX(0, 3, 0), NNNE = CI2_PX(-1, 3, 0), NNNEE = CI2_PX(-2, 3, 0), NNNEEE = CI2_PX(-3, 3, 0);
!     i64 NNNNW = CI2_PX(1, 4, 0), NNNN = CI2_PX(0, 4, 0), NNNNE = CI2_PX(-1, 4, 0), NNNNN = CI2_PX(0, 5, 0), NNNNNN = CI2_PX(0, 6, 0);
!     i64 WWp1 = CI2_PX(2, 0, 1), Wp1 = CI2_PX(1, 0, 1), p1 = CI2_PX(0, 0, 1), NWp1 = CI2_PX(1, 1, 1), Np1 = CI2_PX(0, 1, 1), NEp1 = CI2_PX(-1, 1, 1), NNp1 = CI2_PX(0, 2, 1);
!     i64 NNNp1 = CI2_PX(0, 3, 1), WWWp1 = CI2_PX(3, 0, 1), NNWp1 = CI2_PX(1, 2, 1), NNEp1 = CI2_PX(-1, 2, 1), NWWp1 = CI2_PX(2, 1, 1), NEEp1 = CI2_PX(-2, 1, 1), NNEEp1 = CI2_PX(-2, 2, 1);
!     i64 WWp2 = CI2_PX(2, 0, 2), Wp2 = CI2_PX(1, 0, 2), p2 = CI2_PX(0, 0, 2), NWp2 = CI2_PX(1, 1, 2), Np2 = CI2_PX(0, 1, 2), NEp2 = CI2_PX(-1, 1, 2), NNp2 = CI2_PX(0, 2, 2);
!     i64 WWWp2 = CI2_PX(3, 0, 2), NNWp2 = CI2_PX(1, 2, 2), NNEp2 = CI2_PX(-1, 2, 2), NNWWp2 = CI2_PX(2, 2, 2), NNEEp2 = CI2_PX(-2, 2, 2);
!     i64 NNNNWW = CI2_PX(2, 4, 0), NNWWWW = CI2_PX(4, 2, 0), NNNNEE = CI2_PX(-2, 4, 0), NNEEEE = CI2_PX(-4, 2, 0), NNNNNNEE = CI2_PX(-2, 6, 0), NNNNWWWW = CI2_PX(4, 4, 0), NNNNEEEE = CI2_PX(-4, 4, 0), NNNEEEE = CI2_PX(-4, 3, 0);
!     i64 NEEEEEE = CI2_PX(-6, 1, 0), NNNWWWW = CI2_PX(4, 3, 0), NEEEEE = CI2_PX(-5, 1, 0), NEEEEEEE = CI2_PX(-7, 1, 0);
! #undef CI2_PX
!     (void)WWWWW; (void)NWWWW; (void)NNWWW; (void)NEEEE; (void)NNNNW; (void)NNNNE; (void)NNNNN; (void)NNNNNN; (void)WWp1; (void)NNNp1;
!     (void)WWWp1; (void)NNWp1; (void)NWWp1; (void)NEEp1; (void)NNEEp1; (void)WWp2; (void)NNp2; (void)WWWp2; (void)NNWp2; (void)NNEp2;
!     (void)NNWWp2; (void)NNEEp2; (void)NNNNWW; (void)NNWWWW; (void)NNNNEE; (void)NNEEEE; (void)NNNNNNEE; (void)NNNNWWWW; (void)NNNNEEEE;
!     (void)NEEEEEE; (void)NNNWWWW; (void)NEEEEE; (void)NEEEEEEE; (void)NNp1; (void)WWWWWW; (void)NWWW;
!     /* direction */
!     dirV = (2 * ci2_rabs(N, NN * 2 - NNN) + ci2_rabs(W, NW * 2 - NNW) + ci2_rabs(NE, NNE * 2 - NNNE)) / 4;
!     dirH = (2 * ci2_rabs(W, WW * 2 - WWW) + ci2_rabs(N, NW * 2 - NWW)) / 3;
!     dirD1 = (2 * ci2_rabs(NW, NNWW * 2 - NNNWWW) + ci2_rabs(N, NNW * 2 - NNNWW) + ci2_rabs(W, NWW * 2 - NNWWW)) / 4;
!     dirD2 = (2 * ci2_rabs(NE, NNEE * 2 - NNNEEE) + ci2_rabs(N, NNE * 2 - NNNEE) + ci2_rabs(NEE, NNEEE * 2 - NNNEEEE)) / 4;
!     bdir = 0; bsc = dirV;
!     if (dirH < bsc) { bsc = dirH; bdir = 1; }
!     if (dirD1 < bsc) { bsc = dirD1; bdir = 2; }
!     if (dirD2 < bsc) { bsc = dirD2; bdir = 3; }
!     bres = ci2_DiffQt(0, bsc) & 7;
!     lossQ = ci2_imin(ci2_Ls(g, 1, 0) + ci2_Ls(g, 0, 1) + ci2_Ls(g, 2, 0) + ci2_Ls(g, 0, 2) + ci2_Ls(g, 1, 1) + ci2_Ls(g, -1, 1), 639);
!     ci2_prep_erreurs(g);
!     /* (rapide) les entrées des OLS de ce pixel, toutes d'avance (cv : celles de l'OLS j) */
!     for (j = 0; j < NOLS; j++) {
!       i64 *cv = cvs + j * CI2_OMAX;
!         switch (j) {
!           case 0:
!             cv[0] = WWWWWW; cv[1] = WWWWW; cv[2] = WWWW; cv[3] = WWW; cv[4] = WW; cv[5] = W; cv[6] = NWWWW; cv[7] = NWWW;
!             cv[8] = NWW; cv[9] = NW; cv[10] = N; cv[11] = NE; cv[12] = NEE; cv[13] = NEEE; cv[14] = NEEEE; cv[15] = NNWWW;
!             cv[16] = NNWW; cv[17] = NNW; cv[18] = NN; cv[19] = NNE; cv[20] = NNEE; cv[21] = NNEEE; cv[22] = NNNWW; cv[23] = NNNW;
!             cv[24] = NNN; cv[25] = NNNE; cv[26] = NNNEE; cv[27] = NNNNW; cv[28] = NNNN; cv[29] = NNNNE; cv[30] = NNNNN; cv[31] = NNNNNN;
!             break;
!           case 1:
!             cv[0] = WWW; cv[1] = WW; cv[2] = W; cv[3] = NWW; cv[4] = NW; cv[5] = N; cv[6] = NE; cv[7] = NEE; cv[8] = NNW; cv[9] = NN; cv[10] = NNE; cv[11] = NNN;
!             break;
!           case 2:
!             cv[0] = N; cv[1] = NE; cv[2] = NEE; cv[3] = NEEE; cv[4] = NEEEE; cv[5] = NN; cv[6] = NNE; cv[7] = NNEE; cv[8] = NNEEE; cv[9] = NNN;
!             cv[10] = NNNE; cv[11] = NNNEE; cv[12] = NNNN; cv[13] = NNNNE; cv[14] = NNNNN;
!             break;
!           case 3:
!             cv[0] = N; cv[1] = NE; cv[2] = NEE; cv[3] = NEEE; cv[4] = NN; cv[5] = NNE; cv[6] = NNEE; cv[7] = NNN; cv[8] = NNNE; cv[9] = NNNN;
!             break;
!           case 4:
!             cv[0] = WWWW; cv[1] = WWW; cv[2] = WW; cv[3] = W; cv[4] = NWWW; cv[5] = NWW; cv[6] = NW; cv[7] = N; cv[8] = NNWW; cv[9] = NNW;
!             cv[10] = NN; cv[11] = NNNW; cv[12] = NNN; cv[13] = NNNN;
!             break;
!           case 5:
!             cv[0] = WWW; cv[1] = WW; cv[2] = W; cv[3] = NNN; cv[4] = NN; cv[5] = N; cv[6] = p1; cv[7] = p2;
!             break;
!           case 6: case 7:
!             cv[0] = W; cv[1] = N; cv[2] = NW; cv[3] = NE; cv[4] = WW; cv[5] = NN; cv[6] = p1; cv[7] = Wp1; cv[8] = Np1;
!             cv[9] = NWp1; cv[10] = NEp1; cv[11] = WWp1; cv[12] = NNp1; cv[13] = p2; cv[14] = Wp2; cv[15] = Np2; cv[16] = NWp2; cv[17] = NEp2;
!             break;
!         }
!     }
!     if (nf > 1) {   /* (rapide) les OLS sur les fils d'aide, pendant les devinettes du fil principal */
!       if (g->color > 0) kc = g->color - 1; else kc = 2;
!       for (j = 0; j < NOLS; j++) {
!         k = j * 3 + g->color;
!         for (i = 0; i < g->ONb[k]; i++) g->OX[k * CI2_OMAX + i] = cvs[j * CI2_OMAX + i];
!       }
!       g->olsKc = kc; g->olsP1 = p1;
!       ci2_publier(P, CI2_JOB_OLS);
!     }
!
!     /* 122 devinettes, puis les mêmes dans le 2e espace */
!     g->Cidx = 0; g->PSH = 0;
!     ci2_ListePred(g, B);
!     if (g->NVX) {
!       g->PSH = ci2_ViewShift(g, g->V0);
!       ci2_ListePred(g, g->BV0);
!       g->PSH = 0;
!       if (g->CMB) ci2_HachesCM(g, g->BV0, (g->color + 4) * 1024, CI2_NCM);
!     }
!     if (g->Cidx != NRM) { g->erreur = 1; break; }
!
!     if (g->color == 2) {
!       if (lossQ < 1) lossQ4 = lossQ; else lossQ4 = ci2_imin(1 + (lossQ - 1) / 40, 7);
!     } else if (g->color == 1) {
!       if (lossQ < 8) lossQ4 = lossQ >> 2; else lossQ4 = ci2_imin(2 + (lossQ - 8) / 40, 7);
!     } else {
!       lossQ4 = ci2_imin(lossQ / 40, 7);
!     }
!     for (i = 0; i < NRM; i++) {
!       pea = g->PEA[i];
!       ci2_RmSet(g, 0, i, g->PRED[i], ci2_imin(pea, 31) << 2 | g->color);
!       ci2_RmSet(g, 1, i, g->PRED[i], lossQ4 << 2 | g->color);
!       ci2_RmSet(g, 2, i, g->PRED[i], ci2_imin(g->SPREAD[i], 31) << 2 | g->color);
!     }
!
!     /* OLS */
!     if (nf > 1) ci2_attendre(P);   /* (rapide) les OLS des fils d'aide */
!     if (g->color > 0) kc = g->color - 1; else kc = 2;
!     for (j = 0; j < NOLS; j++) {
!       double olsv;
!       if (nf > 1) olsv = g->OPR[j];
!       else {
!         if (g->pos > 0) ci2_OlsUpdate(g, j * 3 + kc, p1, g->OZ);
!         k = j * 3 + g->color;
!         for (i = 0; i < g->ONb[k]; i++) g->OX[k * CI2_OMAX + i] = cvs[j * CI2_OMAX + i];
!         olsv = ci2_OlsPred(g, k);
!       }
!       pr = ci2_iround(olsv);
!       if (pr < -32000) pr = -32000;
!       if (pr > 32000) pr = 32000;
!       CI2_MPC(pr)
!       pea = g->PEA[NRM + j];
!       ci2_RmSet(g, 3, j, pr, ci2_imin(pea, 31) << 2 | g->color); ci2_RmSet(g, 4, j, pr, lossQ4 << 2 | g->color);
!     }
!
!     /* devinette mélangée + correction de biais (+ réseau) */
!     ref = g->PRED[NRM]; sw = 0; sp = 0;
!     for (i = 0; i < NRM + NOLS; i++) {
!       e = g->PEA[i] + 0.4; wgt = 1.0 / (e * e); sw = sw + wgt; sp = sp + wgt * ci2_I8(g->PRED[i] - ref);
!     }
!     pbf = ref + sp / sw; pbi = ci2_iround(pbf);
!     ea = ci2_imin(g->PEA[NRM + NOLS], 63);
!     if (ea < 1) eq = 0; else if (ea < 2) eq = 1; else if (ea < 3) eq = 2; else if (ea < 5) eq = 3; else if (ea < 8) eq = 4; else if (ea < 12) eq = 5; else if (ea < 20) eq = 6; else eq = 7;
!     tx = (ci2_I8(W - pbi) > 0) | (ci2_I8(N - pbi) > 0) << 1 | (ci2_I8(NW - pbi) > 0) << 2 | (ci2_I8(NE - pbi) > 0) << 3 | (ci2_I8(WW - pbi) > 0) << 4 | (ci2_I8(NN - pbi) > 0) << 5;
!     bctx = (tx * 8 + eq) & 4095;
!     pcf = pbf;
!     if (g->biasN[g->color * 4096 + bctx] > 0) pcf = pbf + g->biasS[g->color * 4096 + bctx] / g->biasN[g->color * 4096 + bctx];
!     CI2_MPC(pbi) CI2_MPC(ci2_iround(pcf))
!     if (g->NN) {
!       k = 0; rf = pbi;
!       for (j = 0; j < NOLS; j++) {
!         g->NNX[k] = ci2_I8(g->PRED[NRM + j] - rf) / 16.0; g->NNX[k + 1] = g->PEA[NRM + j] / 32.0; k = k + 2;
!       }
!       g->NNX[k] = (pcf - rf) / 8.0; g->NNX[k + 1] = g->PEA[NRM + NOLS] / 32.0; k = k + 2;
!       nbv[0] = W; nbv[1] = N; nbv[2] = NW; nbv[3] = NE; nbv[4] = WW; nbv[5] = NN; nbv[6] = NNE; nbv[7] = NWW; nbv[8] = p1; nbv[9] = p2;
!       for (j = 0; j <= 9; j++) { g->NNX[k] = ci2_I8(nbv[j] - rf) / 32.0; k = k + 1; }
!       if (g->NVX) {
!         for (j = 0; j <= 4; j++) { g->NNX[k] = ci2_I8(g->PRED[CI2_NRM1 + nnsel[j]] - rf) / 32.0; k = k + 1; }
!       }
!       while (k < CI2_NNI) { g->NNX[k] = 0; k = k + 1; }
!       o = ci2_NnFwd(g, g->color);
!       if (o > 3.9) o = 3.9;
!       if (o < -3.9) o = -3.9;
!       CI2_MPC(rf + ci2_iround(o * 32.0))
!     }
!     for (j = 0; j < NXP; j++) {
!       pea = g->PEA[NRM + NOLS + j];
!       ci2_RmSet(g, 5, j, g->PRED[NRM + NOLS + j], ci2_imin(pea, 31) << 2 | g->color); ci2_RmSet(g, 6, j, g->PRED[NRM + NOLS + j], lossQ4 << 2 | g->color);
!     }
!
!     /* contextes dans un 3e espace ; histogrammes selon le sens des erreurs */
!     if (g->CMB >= 3) ci2_HachesCM(g, g->BV2, (g->color + 12) * 1024, 3 * CI2_NCM);
!     if (g->CMB >= 2) ci2_HachesCM(g, g->BV1, (g->color + 8) * 1024, 2 * CI2_NCM);
!     if (g->R4) {
!       for (i = 0; i < NPR; i++) {
!         pa4 = g->PEA[i]; sw4 = ci2_sgn(g->sgnW, i, 1); sn4 = ci2_sgn(g->sgnN, i, 1);
!         ci2_RmSet(g, 7, i, g->PRED[i], ((sw4 * 4 + sn4) * 8 + ci2_imin(pa4, 7)) << 2 | g->color);
!       }
!     }
!
!     if (nf > 1) { ci2_publier(P, CI2_JOB_PRECH); CI2_TRAV0(CI2_JOB_PRECH) }   /* (rapide) chaque fil les siens */
!     /* contextes adaptatifs (par octet) */
!     ci2_HachesCM(g, B, g->color * 1024, 0);
!     for (i = 0; i < NCMT; i++) g->RUNI[i] = ci2_RFind(g, ci2_HS(g->CMH[i], 0xABCDEF));
!
!     ctx0 = (ci2_rabs(W, NW) > 3) << 8 | (ci2_rabs(NW, N) > 3) << 7 | (ci2_rabs(N, NE) > 3) << 6 | (N > NW) << 5 | (N > NE) << 4 | (W > N) << 2 | (W > NW) << 1 | (W > WW);
!     ctx1 = ci2_DiffQt(p1, Np1 + NEp1 - NNEp1) << 4 | ci2_DiffQt(N + NE - NNE, N + NW - NNW);
!     imgctx = ((g->color << 9) | ctx0) >> 3;
!     if (g->color == 0) bestW = ci2_BestAt(g, 3); else bestW = ci2_BestAt(g, 1);
!     bestN = ci2_BestAt(g, g->w); bestNE = ci2_BestAt(g, g->w - 3); bestNW = ci2_BestAt(g, g->w + 3);
!     errWN = ci2_imin(31, g->PEA[bestW]) << 5 | ci2_imin(31, g->PEA[bestN]);
!     errNENW = ci2_imin(31, g->PEA[bestNE]) << 5 | ci2_imin(31, g->PEA[bestNW]);
!     t2N = 2 * N - NN; t2W = 2 * W - WW; t2NE = 2 * NE - NNEE; t2NW = 2 * NW - NNWW;
!     tmin = ci2_imin(ci2_imin(t2N, t2W), ci2_imin(t2NE, t2NW)); tmax = ci2_imax(ci2_imax(t2N, t2W), ci2_imax(t2NE, t2NW));
!     xp = g->x / 3; div3 = ci2_imax(xp >> 9, 3); div19 = ci2_imax(xp >> 8, 19);
!     agree = 0;
!     for (i = 0; i < NRM + NOLS; i++) agree = agree + (ci2_iabs(ci2_I8(g->PRED[i] - g->PRED[NRM + NOLS])) <= 1);
!
!     CI2_TP(0)
!     if (nf > 1) ci2_attendre(P);
!     /* codage des 8 bits */
!     if (g->mode == 0 || g->muet) vb = B[g->pos]; else vb = 0;   /* (Trio) muet : l'octet est connu */
!     c0 = 1; loss = 0;
!     for (bpos = 0; bpos <= 7; bpos++) {
!       float *XI = g->XIb[g->kbit & 1];
!       /* étape 1 (tous les fils) : la couche 1 du mélangeur du bit d'avant, puis les histogrammes de ce bit */
!       g->c0 = c0; g->bpos = bpos;
!       if (nf == 1) CI2_TRAV0(CI2_JOB_BIT)   /* un seul fil : dans l'ordre de sa version */
!       /* adresses des contextes de ce bit, demandées d'avance à la mémoire */
!       i0 = ((c0 << 2) | g->color) * 256;
!       {
!         u64 *H = g->HL; u64 q = i0;
!         q++; H[0] = ci2_HA2(q, p2);
!         q++; H[1] = ci2_HA3(q, p1, p2);
!         q++; H[2] = ci2_HA3(q, W, p2);
!         q++; H[3] = ci2_HA4(q, W, p1, p2);
!         q++; H[4] = ci2_HA4(q, N, Np1, Np2);
!         q++; H[5] = ci2_HA6(q, W, p1, p2, N, Np1);
!         q++; H[6] = ci2_HA7(q, W, p1, p2, N, Np1, Np2);
!         q++; H[7] = ci2_HA5(q, W, p1, p2, NE);
!         q++; H[8] = ci2_HA6(q, W, p1, p2, NE, NEp1);
!         q++; H[9] = ci2_HA7(q, W, p1, p2, NE, NEp1, NEp2);
!         q++; H[10] = ci2_HA4(q, N, NE, p1);
!         q++; H[11] = ci2_HA4(q, NW, NE, p1);
!         q++; H[12] = ci2_HA4(q, NW, NE, p2);
!         q++; H[13] = ci2_HA4(q, NW, NN, p1);
!         q++; H[14] = ci2_HA5(q, W, N, NE, p1);
!         q++; H[15] = ci2_HA5(q, W, N, NW, p1);
!         q++; H[16] = ci2_HA6(q, N, Np1, NE, NW, p1);
!         q++; H[17] = ci2_HA4(q, NE, NEE, p1);
!         q++; H[18] = ci2_HA4(q, NE, NEE, p2);
!         q++; H[19] = ci2_HA5(q, NE, NEp1, NEp2, NEE);
!         q++; H[20] = ci2_HA4(q, NN, NNN, p1);
!         q++; H[21] = ci2_HA4(q, NN, NNN, p2);
!         q++; H[22] = ci2_HA5(q, NN, NNp1, NNp2, NNN);
!         q++; H[23] = ci2_HA5(q, WW, WWp1, WWp2, WWW);
!         q++; H[24] = ci2_HA5(q, Np1, Np2, Wp1, Wp2);
!         q++; H[25] = ci2_HA5(q, NWp1, NWp2, NEp1, NEp2);
!         q++; H[26] = ci2_HA3(q, ((W + N - NW) >> 1) & 0xFFFF, p1);
!         q++; H[27] = ci2_HA4(q, ((W + N - NW) >> 1) & 0xFFFF, p1, p2);
!         q++; H[28] = ci2_HA3(q, ((N + NE - NNE) >> 1) & 0xFFFF, p1);
!         q++; H[29] = ci2_HA4(q, ((N + NE - NNE) >> 1) & 0xFFFF, p1, p2);
!         q++; H[30] = ci2_HA3(q, ((W * 2 - WW) >> 1) & 0xFFFF, p1);
!         q++; H[31] = ci2_HA3(q, ((N * 2 - NN) >> 1) & 0xFFFF, p1);
!         q++; H[32] = ci2_HA4(q, ((W * 2 - WW) >> 1) & 0xFFFF, p1, p2);
!         q++; H[33] = ci2_HA4(q, ((N * 2 - NN) >> 1) & 0xFFFF, p1, p2);
!         q++; H[34] = ci2_HA3(q, ((NW + W - NWW) >> 1) & 0xFFFF, p1);
!         q++; H[35] = ci2_HA4(q, ((NW + W - NWW) >> 1) & 0xFFFF, p1, p2);
!         q++; H[36] = ci2_HA3(q, ((NW + N - NNW) >> 1) & 0xFFFF, p1);
!         q++; H[37] = ci2_HA4(q, ((NW + N - NNW) >> 1) & 0xFFFF, p1, p2);
!         q++; H[38] = ci2_HA3(q, ci2_paeth(W, N, NW) >> 1, p1);
!         q++; H[39] = ci2_HA4(q, ci2_paeth(W, N, NW) >> 1, p1, p2);
!         for (i = 0; i < NCMT; i++) g->HC[i] = ci2_HS(g->CMH[i], c0);
!         /* (rapide) plusieurs fils : les recherches de ce bit partagées entre eux si leurs seaux sont tous différents */
!         if (nf > 1) {
!           int r = ci2_seaux(g, g->updpend);
!           g->lkpar = r & 1;
!           if (g->updpend && r != 3) {   /* les mises à jour du bit d'avant d'abord, ici, dans l'ordre */
!             for (i = 0; i < CI2_NLSM; i++) ci2_StUpdate(g, g->LP[i], g->bitprev, g->LSML);   /* (v9) */
!             for (i = 0; i < NCMT; i++) ci2_StUpdate(g, g->CP[i], g->bitprev, g->CML);
!             if (g->FC) for (i = 0; i < NCMT; i++) ci2_FastUpdate(g, g->CP[i], g->bitprev);
!             g->updpend = 0;
!           }
!         } else g->lkpar = 0;
!         if (!g->lkpar) {   /* demandées d'avance à la mémoire */
!           for (i = 0; i < CI2_NLSM; i++) __builtin_prefetch(g->TQ + (((i64)((H[i] >> 20) & 0xFFFFFFFFFFFull)) & g->TLMask));
!           for (i = 0; i < NCMT; i++) __builtin_prefetch(g->TQ + g->TCBase + (((i64)((g->HC[i] >> 20) & 0xFFFFFFFFFFFull)) & g->TCMask));
!         }
!       }
!       /* étape 1 (tous les fils) : la couche 1 du mélangeur du bit d'avant, les histogrammes de ce bit (et les recherches) */
!       if (nf > 1) { ci2_publier(P, CI2_JOB_BIT); CI2_TRAV0(CI2_JOB_BIT) }
!       CI2_TP(1)
!       nx = 2 * g->NE;   /* après les histogrammes (2 entrées chacun, faites par les fils) */
!       CI2_TP(2)
!       if (!g->lkpar) {
!         /* contextes stationnaires (par bit) */
!         for (k = 0; k < CI2_NLSM; k++) g->LP[k] = ci2_HFind(g, 0, g->TLMask, g->HL[k]);
!         for (i = 0; i < CI2_NLSM; i++) {
!           i64 cell = g->LP[i]; v = g->TQ[cell]; cnt = v & 1023; v = (v >> 10) & 0x3FFFFF; p = v / 4194304.0; st = ci2_stp(p);
!           XI[nx] = st * CI2_RS4; XI[nx + 1] = (p - 0.5) * 2;
!           {
!             int haut = (g->sem & CI2_SEM_CMP) ? (p > (float)0.98) : ((double)p > 0.98);
!             if (cnt >= 2 && (p < 0.02 || haut)) XI[nx + 2] = st * CI2_RS4; else XI[nx + 2] = 0;
!           }
!           nx = nx + 3;
!         }
!         CI2_TP(3)
!         /* contextes adaptatifs + compteur rapide + répétitions */
!         for (i = 0; i < NCMT; i++) {
!           i64 cell;
!           g->CP[i] = ci2_HFind(g, g->TCBase, g->TCMask, g->HC[i]);
!           cell = g->CP[i]; v = g->TQ[cell]; cnt = v & 1023; fpv = (v >> 48) & 0xFFFF; v = (v >> 10) & 0x3FFFFF; p = v / 4194304.0;
!           if (cnt) { XI[nx] = ci2_stp(p) * CI2_RS4; XI[nx + 1] = (p - 0.5) * 2; } else { XI[nx] = 0; XI[nx + 1] = 0; }
!           nx = nx + 2;
!           if (g->FC) {
!             if (cnt) { p = fpv / 65536.0; XI[nx] = ci2_stp(p) * CI2_RS4; } else XI[nx] = 0;
!             nx = nx + 1;
!           }
!           rc = g->RQ[g->RUNI[i]]; rb = rc & 255; rn = (rc >> 8) & 255; rin = 0;
!           if (rn > 0 && ((rb + 256) >> (8 - bpos)) == c0) {
!             eb = (rb >> (7 - bpos)) & 1;
!             if (eb) rin = ci2_RUNS[rn]; else rin = -ci2_RUNS[rn];
!           }
!           XI[nx] = rin;
!           nx = nx + 1;
!         }
!       } else nx = 2 * g->NE + 3 * CI2_NLSM + NCMT * (3 + (g->FC != 0));   /* (rapide) faites par les fils */
!       XI[nx] = 0.3; nx = nx + 1;
!       while (nx < g->NP) { XI[nx] = 0; nx = nx + 1; }
!
!       CI2_TP(4)
!       /* sélecteurs du mélangeur */
!       bp = (0x33322210 >> (bpos << 2)) & 0xF;
!       pr1 = 0x100 | ((N + W + 1) >> 1); pr2 = 0x100 | ((N + W - NW) & 255); pr3 = 0x100 | ((2 * N - NN) & 255); pr4 = 0x100 | ((2 * W - WW) & 255);
!       sels[0] = 1 + bpos; sels[1] = lossQ4; sels[2] = (g->line & 7) << 3 | bpos; sels[3] = (xp & 7) << 3 | (g->line & 7); sels[4] = xp & 15;
!       sels[5] = (xp / div3) & 511; sels[6] = (xp / div19) & 255;
!       sels[7] = (c0 == (pr1 >> (8 - bpos))) << 6 | (c0 == (pr2 >> (8 - bpos))) << 5 | (c0 == (pr3 >> (8 - bpos))) << 4 | (c0 == (pr4 >> (8 - bpos))) << 3 | bpos;
!       sels[8] = lossQ4 << 2 | bp; sels[9] = ctx1 << 2 | bp; sels[10] = bdir << 3 | bres; sels[11] = ((xp + g->line) >> 5) & 255;
!       sels[12] = bestW; sels[13] = bestN; sels[14] = errWN; sels[15] = errNENW;
!       sels[16] = ctx0 >> 6; sels[17] = (ctx0 & 0x3F) << 3 | lossQ4; sels[18] = (ci2_imin(tmax - tmin, 255) >> 2) << 2 | (bpos >> 1);
!       sels[19] = (p1 >> 5) << 5 | (p2 >> 5) << 2 | (bpos >> 1); sels[20] = ci2_imin(agree / 9, 15) << 2 | bp;
!       sels[21] = ci2_DiffQt(g->PRED[NRM] & 255, g->PRED[NRM + NOLS] & 255) << 2 | bp; sels[22] = ci2_imin(lossQ / 20, 31) << 3 | bpos;
!       for (s = 0; s < CI2_NS; s++) {
!         sel = sels[s];
!         if (sel < 0) sel = 0;
!         if (sel >= g->Mrange[s]) sel = g->Mrange[s] - 1;
!         g->Msel[s] = g->color * g->Mrange[s] + sel;
!       }
!       if (nf > 1) ci2_attendre(P);
!       g->updpend = 0;   /* (rapide) faites par les fils à l'étape 1 */
!       /* étape 2 (tous les fils) : la couche 1 du mélangeur ; puis les couches 2 et 3 (fil principal) */
!       if (nf > 1) ci2_publier(P, CI2_JOB_MIX);
!       CI2_TRAV0(CI2_JOB_MIX)
!       if (nf > 1) ci2_attendre(P);
!       sv = ci2_mix_fin(g);
!       pm = ci2_squashf(sv);
!       CI2_TP(5)
!       if (g->SSE) {
!         if (bpos == 0) ms = 0; else ms = (g->MISSES & 1) | ((((g->MISSES & ((1 << bpos) - 1)) >> 1) != 0) << 1);
!         prd = pm;
!         pr0 = ci2_PapmP(g, 0, prd, g->color << 5 | bpos << 2 | ms);
!         prr1 = ci2_PapmP(g, 1, prd, (ci2_HA3(c0, W, WW) >> 48) & 0xFFFF);
!         prr2 = ci2_PapmP(g, 2, prd, (ci2_HA3(c0, N, NN) >> 48) & 0xFFFF);
!         prr3 = ci2_PapmP(g, 3, prd, ((c0 << 8) | imgctx) & 0xFFFF);
!         prA = (prd + prr1 + prr2 + prr3) / 4;
!         pr4d = ci2_Papm1P(g, 0, pr0, (((lossQ >> 2) << 5) | g->color << 3 | bpos) & 0x7FFF);
!         pr5d = ci2_Papm1P(g, 1, pr0, (ci2_HA3(c0, ci2_imin(lossQ, 255), g->color) >> 48) & 0xFFFF);
!         prB = (pr0 * 2 + pr4d * 3 + pr5d * 3) / 8;
!         if (g->SSE >= 2) {
!           pr6 = ci2_PapmP(g, 4, prd, (ci2_HA4(c0, g->PRED[NRM + NOLS] & 255, g->color, 0x61) >> 48) & 0xFFFF);
!           pr7 = ci2_PapmP(g, 5, prd, (ci2_HA5(c0, g->PRED[NRM] & 255, (g->PRED[NRM + NOLS] & 255) >> 3, g->color, 0x62) >> 48) & 0xFFFF);
!           if (g->SSE == 2) prA = (prd + prr1 + prr2 + prr3 + pr6 + pr7) / 6;
!         }
!         if (g->SSE == 5) {
!           if (g->NN) cq = NRM + NOLS + 2; else cq = NRM + 1;
!           pc1 = ci2_PapmP(g, 6, prd, (ci2_HA4(c0, g->PRED[cq] & 255, g->color, 0x64) >> 48) & 0xFFFF);
!           pc2 = ci2_PapmP(g, 7, prd, (ci2_HA4(c0, g->PRED[NRM + NOLS - 2] & 255, g->color, 0x71) >> 48) & 0xFFFF);
!           pc3 = ci2_PapmP(g, 8, prd, (ci2_HA4(c0, g->PRED[NRM + NOLS - 1] & 255, g->color, 0x72) >> 48) & 0xFFFF);
!           sC = prd; sC = sC + pr6; sC = sC + pr7; sC = sC + pc1; sC = sC + pc2; sC = sC + pc3;
!           pAd = ci2_PpostP(g, 0, prA, bpos); pBd = ci2_PpostP(g, 1, prB, bpos); pCd = ci2_PpostP(g, 2, sC / 6, bpos);
!           pfd = (pAd + pBd + pCd) / 3;
!           g->CND[0] = prd; g->CND[1] = pr0; g->CND[2] = prr1; g->CND[3] = prr2; g->CND[4] = prr3; g->CND[5] = pr4d;
!           g->CND[6] = pr5d; g->CND[7] = pr6; g->CND[8] = pr7; g->CND[9] = pAd; g->CND[10] = pBd; g->CND[11] = pCd;
!           g->Fsl = ((g->color * 8 + bpos) * 4 + ms) * 12; fdot = 0;
!           for (j = 0; j <= 11; j++) {
!             cq = (i64)(g->CND[j] * 65536.0);
!             if (cq < 0) cq = 0;
!             if (cq > 65535) cq = 65535;
!             g->FMX[j] = ci2_STR16[cq];
!             fprod = g->FMW[g->Fsl + j] * g->FMX[j]; fdot = fdot + fprod;
!           }
!           g->Fpm = ci2_squashf(fdot);
!           pAd = g->Fpm; pfd = pfd * 0.15 + pAd * 0.85;
!         } else {
!           pfd = (ci2_PpostP(g, 0, prA, bpos) + ci2_PpostP(g, 1, prB, bpos)) / 2;
!         }
!       } else {
!         pfd = pm;
!       }
!       pfin = (i64)(pfd * 65535.0);
!       if (pfin < 1) pfin = 1;
!       if (pfin > 65535) pfin = 65535;
!       if (g->mode == 0) bit = (vb >> (7 - bpos)) & 1; else bit = 0;
!       if (g->muet) bit = (vb >> (7 - bpos)) & 1;   /* (Trio) octet d'un pixel copié : rien d'échangé */
!       else if (g->esc) bit = ci2_esclave(g, pfin, bit); else   /* (Trio) */
!       bit = ci2_ACode(g, bit, pfin);
!       if (bit) pb2 = pfin; else pb2 = 65536 - pfin;
!       if (pb2 > 65535) pb2 = 65535;
!       loss = loss + ci2_LOSST[pb2 >> 4];
!       CI2_TP(6)
!       ci2_maj_fin(g, bit);   /* la couche 1 : à l'étape 1 suivante (chaque fil ses jeux) */
!       CI2_TP(7)
!       if (g->SSE) {
!         for (j = 0; j <= 3 + 2 * (g->SSE >= 2) + 3 * (g->SSE >= 5); j++) ci2_PapmUpd(g, j, bit);
!         if (g->SSE == 5) {
!           ci2_PpostUpd(g, 2, bit);
!           fe = bit - g->Fpm; fe = fe * flr;
!           for (j = 0; j <= 11; j++) { fprod = fe * g->FMX[j]; g->FMW[g->Fsl + j] = g->FMW[g->Fsl + j] + fprod; }
!         }
!         ci2_Papm1Upd(g, 0, bit); ci2_Papm1Upd(g, 1, bit); ci2_PpostUpd(g, 0, bit); ci2_PpostUpd(g, 1, bit);
!         if (bpos == 0) g->MISSES = 0;
!         mb = pm >= 0.5;
!         g->MISSES = (g->MISSES << 1) | (mb != bit);
!       }
!       if (g->lkpar) g->updpend = 1;   /* (rapide) faites par les fils à l'étape suivante (seaux tous différents) */
!       else {
!         for (i = 0; i < CI2_NLSM; i++) ci2_StUpdate(g, g->LP[i], bit, g->LSML);   /* (v9) */
!         for (i = 0; i < NCMT; i++) ci2_StUpdate(g, g->CP[i], bit, g->CML);
!         if (g->FC) for (i = 0; i < NCMT; i++) ci2_FastUpdate(g, g->CP[i], bit);
!       }
!       c0 = (c0 << 1) | bit;
!       g->bitprev = bit; g->kbit = g->kbit + 1;
!       CI2_TP(8)
!     }
!     vb = c0 & 255;
!     if (g->muet) g->muet--;   /* (Trio) */
!     B[g->pos] = (unsigned char)vb;
!     if (g->NVX) g->BV0[g->pos] = (unsigned char)((vb + ci2_ViewShift(g, g->V0)) & 255);
!     if (g->CMB >= 2) g->BV1[g->pos] = (unsigned char)((vb + ci2_ViewShift(g, g->V1)) & 255);
!     if (g->CMB >= 3) g->BV2[g->pos] = (unsigned char)((vb + ci2_ViewShift(g, g->V2)) & 255);
!
!     /* mises à jour par octet : la couche 1 du dernier bit et les histogrammes (tous les fils), le reste (fil principal) */
!     g->vbyte = vb;
!     if (nf > 1) ci2_publier(P, CI2_JOB_OCTET);
!     CI2_TRAV0(CI2_JOB_OCTET)
!     if (g->NN) ci2_NnLearn(g, g->color, ci2_I8(vb - g->PRED[NRM + NOLS]) / 32.0);
!     ev = ci2_I8(vb - ci2_iround(pbf));
!     {
!       float *bs = &g->biasS[g->color * 4096 + bctx], *bn = &g->biasN[g->color * 4096 + bctx];
!       if (g->sem & CI2_SEM_BIAS) { float t = *bs * (float)0.97; *bs = t + ev; t = *bn * (float)0.97; *bn = t + (float)1; }
!       else { *bs = *bs * 0.97 + ev; *bn = *bn * 0.97 + 1; }
!     }
!     for (i = 0; i < NCMT; i++) {
!       rc = g->RQ[g->RUNI[i]]; rb = rc & 255; rn = (rc >> 8) & 255;
!       if (rn > 0 && rb == vb) {
!         if (rn < 255) rn = rn + 1;
!       } else {
!         rb = vb; rn = 1;
!       }
!       g->RQ[g->RUNI[i]] = (rc & 0xFFFF00000000ll) | (rn << 8) | rb | 0x10000;
!     }
!     k = g->pos % g->ring;
!     g->LOSSB[k] = (unsigned char)ci2_imin(loss >> 2, 255);
!     low = 1 << 30; best = 0;
!     for (i = 0; i < NPR; i++) {
!       g->ERRB[k * NPR + i] = (unsigned char)ci2_rabs(vb, g->PRED[i]);
!       g->ERRS[k * NPR + i] = (signed char)ci2_I8(vb - g->PRED[i]);
!       le = ci2_iabs(vb - g->PRED[i]);
!       if (le < low) { low = le; best = i; }
!     }
!     g->BESTB[k] = (unsigned short)best;
!     if (nf > 1) ci2_attendre(P);
!     g->updpend = 0;   /* (rapide) celles du dernier bit : faites par les fils à l'étape de l'octet */
!     g->x = g->x + 1;
!     if (g->x >= g->w) { g->x = 0; g->line = g->line + 1; }
!     CI2_TP(9)
!     if ((g->pos & 1023) == 1023) {
!       ci2_Progression(g);
!       if (g->stop || g->erreur) break;
!     }
!   }
!   if (nf > 1) { ci2_publier(P, CI2_JOB_FIN); ci2_attendre(P); }
! }
!
! /* ------------------------------------------------------------------ transformations, rotation */
! void ci2_Transformer(CI2 *g, unsigned char *m, i64 npix) {
!   i64 i, r, gg, b;
!   for (i = 0; i < npix; i++) {
!     unsigned char *p = m + i * 3; r = p[0]; gg = p[1]; b = p[2];
!     if (g->TF == 1) { p[0] = gg; p[1] = (b - gg) & 255; p[2] = (r - gg) & 255; }
!     else if (g->TF == 8) { p[0] = gg; p[1] = (b - gg + g->O1) & 255; p[2] = (r - gg + g->O2) & 255; }
!   }
! }
! void ci2_DeTransformer(CI2 *g, unsigned char *m, i64 npix) {
!   i64 i, a0, a1, a2, r, gg, b;
!   for (i = 0; i < npix; i++) {
!     unsigned char *p = m + i * 3; a0 = p[0]; a1 = p[1]; a2 = p[2];
!     r = a0; gg = a1; b = a2;
!     if (g->TF == 1) { gg = a0; b = (a1 + gg) & 255; r = (a2 + gg) & 255; }
!     else if (g->TF == 8) { gg = a0; b = (a1 + gg - g->O1) & 255; r = (a2 + gg - g->O2) & 255; }
!     p[0] = r; p[1] = gg; p[2] = b;
!   }
! }
! unsigned char *ci2_TournerGauche(const unsigned char *src, i64 larg, i64 haut) {
!   unsigned char *d = CI2_MALLOC(larg * haut * 3); i64 r, c;
!   if (!d) return 0;
!   for (r = 0; r < larg; r++) for (c = 0; c < haut; c++) __builtin_memcpy(d + (r * haut + c) * 3, src + (c * larg + (larg - 1 - r)) * 3, 3);
!   return d;
! }
! unsigned char *ci2_TournerDroite(const unsigned char *src, i64 larg, i64 haut) {
!   unsigned char *d = CI2_MALLOC(larg * haut * 3); i64 r, c, w0 = haut;
!   if (!d) return 0;
!   for (r = 0; r < haut; r++) for (c = 0; c < larg; c++) __builtin_memcpy(d + (c * w0 + (w0 - 1 - r)) * 3, src + (r * larg + c) * 3, 3);
!   return d;
! }
!
! /* ------------------------------------------------------------------ interface */
! /* (v9) ses réglages fins à leur valeur par défaut */
! void ci2_FinsDefaut(CI2 *g) {
!   g->RMP = CI2_RMP_DEF; g->CML = 60; g->LSML = 1023; g->LRM = CI2_LRM_DEF; g->LRC = CI2_LRC_DEF; g->RMLIM = 65535; g->FR = 3; g->LDECI = 30000; g->LDEC = 30000;
! }
! void ci2_Profil(CI2 *g, i64 p, i64 rot) {
!   g->ROT = rot;
!   ci2_FinsDefaut(g);
!   if (p == 0) {
!     g->TF = 8; g->O1 = 0; g->O2 = 160; g->NVX = 1; g->V0 = 0; g->CMB = 2; g->V1 = 3; g->R4 = 1; g->XOLS = 1; g->SSE = 5; g->FC = 1; g->NN = 1;
!     g->RMP = 2; g->CML = 1023; g->FR = 4; g->RMLIM = 16384;   /* (v9) son profil Dofus final */
!   } else {
!     g->TF = 0; g->O1 = 0; g->O2 = 0; g->NVX = 1; g->V0 = 2; g->CMB = 2; g->V1 = 3; g->V2 = 3; g->R4 = 0; g->XOLS = 1; g->SSE = 5; g->FC = 1; g->NN = 1;   /* (v9) cmb 2, v1 3 : l'espace « moitié » */
!     g->RMP = 4; g->CML = 1023; g->LRC = (float)0.0001; g->FR = 4; g->LDECI = 100000; g->LDEC = 100000; g->RMLIM = 16384;   /* (v9) son profil Sacred 2 final */
!   }
!   g->LRI = 0.0004; g->LRI0 = 0.0015;
! }
! void ci2_nouveau(CI2 *g, int sem) {
!   __builtin_memset(g, 0, sizeof(*g));
!   g->V2 = 3; g->TCB = 25; g->TLB = 25; g->LRI = 0.0009; g->LRI0 = 0.0025; g->NNLR = 0.002; g->sem = sem;
!   ci2_FinsDefaut(g);   /* (v9) */
! }
! /* (v9) ses PutL / PutF : 4 octets petit-boutistes (un float : ses 4 octets) */
! void ci2_PutL(CI2 *g, i64 v) { ci2_PutByte(g, v & 255); ci2_PutByte(g, (v >> 8) & 255); ci2_PutByte(g, (v >> 16) & 255); ci2_PutByte(g, (v >> 24) & 255); }
! void ci2_PutF(CI2 *g, float f) { unsigned int u; __builtin_memcpy(&u, &f, 4); ci2_PutL(g, (i64)u); }
! /* rend la taille du flux, ou -1 (erreur interne, place trop petite), -2 (arrêté), -3 (mémoire) */
! i64 ci2_CompresserRGB(CI2 *g, const unsigned char *source, i64 largeur, i64 hauteur, unsigned char *sortie, i64 tailleMax) {
!   i64 li, l0;
!   g->mode = 0; g->WP = largeur; g->HP = hauteur; g->erreur = 0; g->stop = 0;
!   g->B = CI2_MALLOC(largeur * hauteur * 3);
!   if (!g->B) return -3;
!   __builtin_memcpy(g->B, source, largeur * hauteur * 3);
!   if (g->ROT) {
!     unsigned char *t = ci2_TournerGauche(g->B, largeur, hauteur); CI2_FREE(g->B); g->B = t;
!     if (!g->B) return -3;
!     g->WP = hauteur; g->HP = largeur;
!   }
!   ci2_Transformer(g, g->B, g->WP * g->HP);
!   g->out = sortie; g->outsize = tailleMax; g->outpos = 0;
!   li = (i64)(g->LRI * 100000 + 0.5); l0 = (i64)(g->LRI0 * 100000 + 0.5);
!   g->LRI = li / 100000.0; g->LRI0 = l0 / 100000.0;
!   ci2_PutByte(g, g->WP >> 8); ci2_PutByte(g, g->WP); ci2_PutByte(g, g->HP >> 8); ci2_PutByte(g, g->HP);
!   ci2_PutByte(g, g->TF); ci2_PutByte(g, g->O1); ci2_PutByte(g, g->O2); ci2_PutByte(g, g->ROT); ci2_PutByte(g, g->NVX); ci2_PutByte(g, g->V0); ci2_PutByte(g, g->CMB); ci2_PutByte(g, g->V1);
!   ci2_PutByte(g, g->R4); ci2_PutByte(g, g->XOLS); ci2_PutByte(g, g->SSE); ci2_PutByte(g, g->FC); ci2_PutByte(g, li >> 8); ci2_PutByte(g, li); ci2_PutByte(g, l0 >> 8); ci2_PutByte(g, l0);
!   ci2_PutByte(g, g->TCB); ci2_PutByte(g, g->TLB); ci2_PutByte(g, 0); ci2_PutByte(g, g->NN);
!   ci2_PutByte(g, 0); ci2_PutByte(g, g->V2); ci2_PutByte(g, 0); ci2_PutByte(g, 0);
!   { /* (v9) ses réglages fins : seulement ceux qui diffèrent de la valeur par défaut (numéro + 4 octets, petit-boutiste ;
!        les float par leurs 4 octets), dans l'ordre de ses numéros */
!     i64 n = (g->RMP != CI2_RMP_DEF) + (g->CML != 60) + (g->LSML != 1023) + (g->LRM != CI2_LRM_DEF) + (g->LRC != CI2_LRC_DEF) + (g->LDECI != 30000) + (g->RMLIM != 65535) + (g->FR != 3);
!     ci2_PutByte(g, n);
!     if (g->RMP != CI2_RMP_DEF) { ci2_PutByte(g, 0); ci2_PutF(g, g->RMP); }
!     if (g->CML != 60) { ci2_PutByte(g, 1); ci2_PutL(g, g->CML); }
!     if (g->LSML != 1023) { ci2_PutByte(g, 2); ci2_PutL(g, g->LSML); }
!     if (g->LRM != CI2_LRM_DEF) { ci2_PutByte(g, 3); ci2_PutF(g, g->LRM); }
!     if (g->LRC != CI2_LRC_DEF) { ci2_PutByte(g, 4); ci2_PutF(g, g->LRC); }
!     if (g->LDECI != 30000) { ci2_PutByte(g, 7); ci2_PutL(g, g->LDECI); }
!     if (g->RMLIM != 65535) { ci2_PutByte(g, 8); ci2_PutL(g, g->RMLIM); }
!     if (g->FR != 3) { ci2_PutByte(g, 10); ci2_PutL(g, g->FR); }
!   }
!   ci2_InitModele(g);
!   if (g->erreur == 0) ci2_Coder(g);
!   ci2_PutByte(g, g->X1 >> 24); ci2_PutByte(g, g->X1 >> 16); ci2_PutByte(g, g->X1 >> 8); ci2_PutByte(g, g->X1);
!   CI2_FREE(g->B); g->B = 0; g->out = 0;
!   ci2_liberer(g);
!   if (g->stop) return -2;
!   if (g->erreur == 3) return -3;
!   if (g->erreur) return -1;
!   return g->outpos;
! }
! /* rend 1 (bon), 0 (flux abîmé, ou d'une autre image), -2 (arrêté), -3 (mémoire) */
! i64 ci2_DecompresserCIM(CI2 *g, const unsigned char *cim, i64 taille, unsigned char *dest, i64 largeur, i64 hauteur) {
!   i64 li, l0, opt;
!   g->mode = 1; g->in = cim; g->inlen = taille; g->inpos = 0; g->erreur = 0; g->stop = 0;
!   if (taille < 33) return 0;
!   g->WP = ci2_GetByte(g) << 8; g->WP = g->WP | ci2_GetByte(g);
!   g->HP = ci2_GetByte(g) << 8; g->HP = g->HP | ci2_GetByte(g);
!   g->TF = ci2_GetByte(g); g->O1 = ci2_GetByte(g); g->O2 = ci2_GetByte(g); g->ROT = ci2_GetByte(g); g->NVX = ci2_GetByte(g); g->V0 = ci2_GetByte(g); g->CMB = ci2_GetByte(g); g->V1 = ci2_GetByte(g);
!   g->R4 = ci2_GetByte(g); g->XOLS = ci2_GetByte(g); g->SSE = ci2_GetByte(g); g->FC = ci2_GetByte(g);
!   li = ci2_GetByte(g) << 8; li = li | ci2_GetByte(g); l0 = ci2_GetByte(g) << 8; l0 = l0 | ci2_GetByte(g);
!   g->LRI = li / 100000.0; g->LRI0 = l0 / 100000.0;
!   g->TCB = ci2_GetByte(g); g->TLB = ci2_GetByte(g); opt = ci2_GetByte(g); g->NN = ci2_GetByte(g);
!   opt = opt | ci2_GetByte(g); g->V2 = ci2_GetByte(g); opt = opt | ci2_GetByte(g); opt = opt | ci2_GetByte(g);
!   ci2_FinsDefaut(g);
!   { /* (v9) ses réglages fins (au plus ses 8 numéros connus) */
!     i64 nt = ci2_GetByte(g), k;
!     if (nt > 8 || 29 + 5 * nt + 4 > taille) return 0;
!     for (k = 0; k < nt; k++) {
!       i64 id = ci2_GetByte(g), v = ci2_GetByte(g); unsigned int u; float f;
!       v = v | (ci2_GetByte(g) << 8); v = v | (ci2_GetByte(g) << 16); v = v | (ci2_GetByte(g) << 24);
!       u = (unsigned int)v; __builtin_memcpy(&f, &u, 4);
!       switch (id) {
!         case 0: g->RMP = f; break;
!         case 1: g->CML = v; break;
!         case 2: g->LSML = v; break;
!         case 3: g->LRM = f; break;
!         case 4: g->LRC = f; break;
!         case 7: g->LDECI = v; g->LDEC = (float)v; break;
!         case 8: g->RMLIM = v; break;
!         case 10: g->FR = v; break;
!         default: opt = 1;
!       }
!     }
!   }
!   if (g->SSE == 3 || g->SSE == 4 || g->ROT > 1) opt = 1;
!   if (opt) return 0;
!   /* (v9) des réglages fins dans des bornes sûres (un flux abîmé ne doit rien casser), comme le module PureBasic */
!   if (g->CML < 1 || g->CML > 1023 || g->LSML < 1 || g->LSML > 1023 || g->RMLIM < 256 || g->RMLIM > 65535 || g->FR < 1 || g->FR > 15 || g->LDECI < 1 || g->LDECI > 100000000) return 0;
!   if (!(g->RMP > (float)0.0001 && g->RMP < 1000) || !(g->LRM > -1 && g->LRM < 1) || !(g->LRC > -1 && g->LRC < 1)) return 0;
!   if (g->TLB < 16 || g->TLB > 30 || g->TCB < 16 || g->TCB > 30 || g->ROT > 1 || g->NVX > 1 || g->CMB > 3 || g->V0 > 3 || g->V1 > 3 || g->V2 > 3) return 0;
!   if (g->R4 > 1 || g->XOLS > 1 || g->FC > 1 || g->NN > 1 || g->SSE > 5 || (g->TF != 0 && g->TF != 1 && g->TF != 8)) return 0;
!   if ((g->ROT == 0 && (g->WP != largeur || g->HP != hauteur)) || (g->ROT == 1 && (g->WP != hauteur || g->HP != largeur))) return 0;
!   g->B = ci2_alloc0(g->WP * g->HP * 3);
!   if (!g->B) return -3;
!   ci2_InitModele(g);
!   if (g->erreur == 0) ci2_Coder(g);
!   ci2_liberer(g);
!   if (g->stop || g->erreur) {
!     CI2_FREE(g->B); g->B = 0;
!     if (g->stop) return -2;
!     if (g->erreur == 3) return -3;
!     return 0;
!   }
!   ci2_DeTransformer(g, g->B, g->WP * g->HP);
!   if (g->ROT) {
!     unsigned char *t = ci2_TournerDroite(g->B, g->WP, g->HP); CI2_FREE(g->B); g->B = t;
!     if (!g->B) return -3;
!   }
!   __builtin_memcpy(dest, g->B, largeur * hauteur * 3);
!   CI2_FREE(g->B); g->B = 0;
!   return 1;
! }
!
! /* un de ses 12 essais : n = p * 6 + r * 3 + m (même ordre que ses boucles) ; rend la taille ou un code d'erreur */
! i64 ci2_essai(int sem, const unsigned char *src, i64 larg, i64 haut, int n, volatile i64 *arret) {
!   i64 sw = larg < 128 ? larg : 128, sh = haut < 96 ? haut : 96, ox, oy, y, place, t;
!   int p = n / 6, r = (n / 3) % 2, m = n % 3;
!   unsigned char *e, *o; CI2 *g;
!   if (m == 0) { ox = (larg - sw) / 2; oy = (haut - sh) / 2; } else if (m == 1) { ox = 0; oy = 0; } else { ox = larg - sw; oy = haut - sh; }
!   place = sw * sh * 6 + 65536;
!   g = CI2_MALLOC(sizeof(CI2)); o = CI2_MALLOC(place); e = CI2_MALLOC(sw * sh * 3);
!   if (!g || !o || !e) { CI2_FREE(g); CI2_FREE(o); CI2_FREE(e); return -3; }
!   for (y = 0; y < sh; y++) __builtin_memcpy(e + y * sw * 3, src + ((oy + y) * larg + ox) * 3, sw * 3);
!   ci2_nouveau(g, sem);
!   ci2_Profil(g, p, r); g->TLB = 22; g->TCB = 22;
!   g->arret = arret;
!   t = ci2_CompresserRGB(g, e, sw, sh, o, place);
!   CI2_FREE(e); CI2_FREE(o); CI2_FREE(g);
!   return t;
! }
! /* son choix : la plus petite somme des 3 morceaux (à égalité, la première) ; rend 0 et *pp, *rr ; ou un code d'erreur */
! i64 ci2_choisir(const i64 t[12], int *pp, int *rr) {
!   i64 meilleur = -1; int p, r, m, bp = 0, br = 0;
!   for (p = 0; p <= 1; p++) for (r = 0; r <= 1; r++) {
!     i64 tot = 0;
!     for (m = 0; m < 3; m++) { i64 x = t[p * 6 + r * 3 + m]; if (x < 0) return x; tot += x; }
!     if (meilleur < 0 || tot < meilleur) { meilleur = tot; bp = p; br = r; }
!   }
!   *pp = bp; *rr = br;
!   return 0;
! }
!
! /* ------------------------------------------------------------------ (bêta 6.6) la façon de compter de PureBasic */
! /* *res : ce que ClaudeImg2::Sonde() (sa version PureBasic, compilée avec le programme) a calculé, sur les mêmes valeurs.
!    Rend les drapeaux CI2_SEM_* qui donnent les mêmes résultats, ou -1 si aucune façon ne correspond. */
! i64 ci2_semantique(const unsigned char *res) {
!   static const int ba[4] = {1000014, 1000021, 1000021, 1000035}, bb[4] = {-1, -14, 12, -1}, bnv[4] = {1000003, 1000012, 1000036, 1000045};
!   i64 sem = 0; int i, okF, okD;
!   /* 1) le biais : biasS = biasS * 0.97 + ev ; biasN = biasN * 0.97 + 1 */
!   okF = okD = 1;
!   for (i = 0; i < 4; i++) {
!     float bs = ba[i] / 1048576.0, ev = bb[i] / 4.0, bn = bnv[i] / 1048576.0, t, ps, pn;
!     __builtin_memcpy(&ps, res + i * 8, 4); __builtin_memcpy(&pn, res + i * 8 + 4, 4);
!     t = bs * (float)0.97; t = t + ev; if (t != ps) okF = 0;
!     t = bs * 0.97 + ev; if (t != ps) okD = 0;
!     t = bn * (float)0.97; t = t + (float)1; if (t != pn) okF = 0;
!     t = bn * 0.97 + 1; if (t != pn) okD = 0;
!   }
!   if (okF) sem |= CI2_SEM_BIAS; else if (!okD) return -1;
!   /* 2) les poids de départ du réseau */
!   okF = okD = 1;
!   for (i = 0; i < 8; i++) {
!     float v; __builtin_memcpy(&v, res + 32 + i * 4, 4);
!     if (v != ci2_NNW1F[i * 211]) okF = 0;
!     if (v != ci2_NNW1D[i * 211]) okD = 0;
!   }
!   if (okF) sem |= CI2_SEM_NN; else if (!okD) return -1;
!   /* 3) la chaîne APM : (stp(pr) + 8.0) / 16.0 * 23 et (stp(pr) + 8.0) * 2.0, avec stp(0,5) = x */
!   okF = okD = 1;
!   for (i = 0; i < 4; i++) {
!     float x = (-318749 + i * 1994) / 131072.0, t; double a, pa, pb;
!     __builtin_memcpy(&pa, res + 64 + i * 16, 8); __builtin_memcpy(&pb, res + 64 + i * 16 + 8, 8);
!     t = x + (float)8.0; t = t / (float)16.0; t = t * (float)23; a = t; if (a != pa) okF = 0;
!     a = (x + 8.0) / 16.0 * 23; if (a != pa) okD = 0;
!     t = x + (float)8.0; t = t * (float)2.0; a = t; if (a != pb) okF = 0;
!     a = (x + 8.0) * 2.0; if (a != pb) okD = 0;
!   }
!   if (okF) sem |= CI2_SEM_APM; else if (!okD) return -1;
!   /* 4) p > 0.98 avec p = 0,98 en float : 0 si comparé en float, 1 en double */
!   { i64 r; __builtin_memcpy(&r, res + 128, 8); if (r == 0) sem |= CI2_SEM_CMP; else if (r != 1) return -1; }
!   /* 5) les sommes du mélangeur doivent se faire en float (une opération à la fois) */
!   for (i = 0; i < 4; i++) {
!     float x = (1048631 + i * 55) / 1048576.0, v = 0.75, w = 0.3, t, pv;
!     __builtin_memcpy(&pv, res + 136 + i * 4, 4);
!     t = x * w; v = v + t; if (v != pv) return -1;
!   }
!   return sem;
! }
!
! /* (bêta 6.6) un morceau de 16 x 16 pixels du centre (profil p, lecture par lignes, tables de 2^16) : le programme le
!    compare avec le même morceau fait par la version PureBasic (ClaudeImg2::Morceau) */
! i64 ci2_morceau(int sem, const unsigned char *src, i64 larg, i64 haut, unsigned char *sortie, i64 place, int p) {
!   i64 sw = larg < 16 ? larg : 16, sh = haut < 16 ? haut : 16, ox = (larg - sw) / 2, oy = (haut - sh) / 2, y, t;
!   unsigned char *e = CI2_MALLOC(sw * sh * 3); CI2 *g = CI2_MALLOC(sizeof(CI2));
!   if (!e || !g) { CI2_FREE(e); CI2_FREE(g); return -3; }
!   for (y = 0; y < sh; y++) __builtin_memcpy(e + y * sw * 3, src + ((oy + y) * larg + ox) * 3, sw * 3);
!   ci2_nouveau(g, sem); ci2_Profil(g, p, 0); g->TLB = 16; g->TCB = 16;
!   t = ci2_CompresserRGB(g, e, sw, sh, sortie, place);
!   CI2_FREE(e); CI2_FREE(g);
!   return t;
! }
!
! /* (bêta 6.6) l'appel du programme : b pointe sur des nombres de 8 octets
!    op 0 : préparer (une fois, avant les fils) ; b[0] = *res de ClaudeImg2::Sonde (ou 0) -> drapeaux, ou -1 (aucune façon
!           ne correspond : la version C ne fera pas les mêmes octets que la version PureBasic), ou 15 sans *res
!    op 1 : un des 12 essais ; b : pixels, W, H, n (0 à 11), drapeaux, *arret -> taille, ou -1, -2 (arrêté), -3 (mémoire)
!    op 2 : compresser ; b : pixels, W, H, sortie, tailleMax, tables, profil, sens, drapeaux, *lignes, *octets, *arret,
!           réserve (ou 0), fils (1 à 16) -> taille, ou -1, -2, -3
!    op 3 : relire ; b : flux, taille, pixels, W, H, drapeaux, *lignes, *arret, réserve (ou 0), fils -> 1, 0 (flux abîmé),
!           -2, -3
!    op 4 : morceau ; b : pixels, W, H, sortie, place, profil, drapeaux -> taille
!    op 5 : 1 si le mélangeur prend l'AVX2
!    op 6 : un fil d'aide de l'appel 2 ou 3 ; *b = la réserve (le même bloc, remis à zéro, lancé AVANT l'appel 2 ou 3)
!    op 7 : la taille du bloc de la réserve (octets)
!    op 8 : (Trio) esclave du Duo de notre codeur, codage ; b : pixels (dans l'ordre de ses couleurs), W, H, sortie (son
!           en-tête, au moins 64 octets), place, tables, profil (0 : TF=8, nos 2e et 3e couleurs en complément ; 1 : TF=0 ;
!           (v8) + 256 : par colonnes, l'image tournée d'un quart de tour à gauche, comme notre #BitQuartDeTour),
!           O1, O2, notre profil (1 : nos décisions « égal à W / N »), bloc du Duo, drapeaux, *lignes, *arret, réserve (ou
!           0), fils -> taille de son en-tête (33), ou -1, -2, -3
!    op 9 : (Trio) esclave, relecture ; b : son en-tête, sa taille, pixels (sortie, dans l'ordre de ses couleurs), W, H,
!           notre profil, bloc du Duo, drapeaux, *lignes, *arret, réserve (ou 0), fils -> 1, 0, -2, -3
!           Après une erreur de l'esclave, le bloc du Duo dit « fin » : le maître ne l'attend pas. Au codage, l'esclave
!           vérifie que ses bits sont ceux que le maître code (sinon -1, et « fin ») ; il attend à la fin que le maître ait
!           codé tous ses bits. Le programme met « fin » quand l'un des deux a fini (l'autre ne l'attend plus).
!    op 10 : (Trio) l'image de l'esclave ; b : pixels (R, G, B), W, H, tr (bits 22 à 25 de nos réglages), sortie (W x H x 3)
!           -> profil (0 : TF=8, nos 2e et 3e couleurs en complément, avec nos décalages d1, d2 : O1 = 255 - d1, O2 = 255 -
!           d2 ; 1 : TF=0, l'image dans notre ordre) | O1 << 8 | O2 << 16, ou -1
!    (bêta 10.5) op 0 : aussi b[1] = 1 (grandes pages permises), b[2] = adresse de VirtualAlloc, b[3] = adresse de
!           VirtualFree (de kernel32) : les tables de 16 Mo et plus en grandes pages de 2 Mo quand Windows les donne
!    (bêta 10.5) op 12 : blocs servis en grandes pages | blocs refusés << 32 (depuis le lancement du programme)
!    op 11 : (diagnostic) comment ce C a été compilé : 1 FMA permis (__FMA__), 2 calcul rapide (__FAST_MATH__), 4 AVX2
!           permis partout (__AVX2__), 8 optimisé, 32 un a*b+c contracté en FMA (vérifié en calculant) ; bits 8 à 15 : la
!           version de GCC, 16 à 23 : sa sous-version */
! i64 ci2_appel(i64 op, i64 *b) {
!   switch (op) {
!     case 0:
!       ci2_preparer_tables();
!       if (b && b[1] && b[2] && b[3]) {   /* (bêta 10.5) les grandes pages */
!         ci2_va = (void *(*)(void *, unsigned long long, unsigned int, unsigned int))b[2]; ci2_vf = (int (*)(void *, unsigned long long, unsigned int))b[3]; ci2_gp = 1; }
!       if (b && b[0]) return ci2_semantique((const unsigned char *)b[0]);
!       return 15;
!     case 1:
!       ci2_preparer_tables();
!       return ci2_essai((int)b[4], (const unsigned char *)b[0], b[1], b[2], (int)b[3], (volatile i64 *)b[5]);
!     case 2: {
!       i64 W = b[1], H = b[2], tables = b[5], r = -1; CI2 *g = 0;
!       CI2Pool *P = b[12] ? (CI2Pool *)((b[12] + 63) & ~(i64)63) : 0;
!       ci2_preparer_tables();
!       if (W < 1 || H < 1 || W > 65535 || H > 65535 || tables < 16 || tables > 30 || b[4] < 64) r = -1;
!       else if (!(g = CI2_MALLOC(sizeof(CI2)))) r = -3;
!       else {
!         ci2_nouveau(g, (int)b[8]); ci2_Profil(g, b[6], b[7]); g->TLB = tables; g->TCB = tables;
!         g->lignes = (volatile i64 *)b[9]; g->octets = (volatile i64 *)b[10]; g->arret = (volatile i64 *)b[11]; g->hautprog = H;
!         g->pool = P; g->nf = b[13] > CI2_FMAX ? CI2_FMAX : (int)b[13];
!         r = ci2_CompresserRGB(g, (const unsigned char *)b[0], W, H, (unsigned char *)b[3], b[4]);
!         if (r > 0 && g->lignes) *g->lignes = H;
!         CI2_FREE(g);
!       }
!       if (P) __atomic_store_n(&P->pret, 2, __ATOMIC_RELEASE);   /* les fils d'aide qui attendent encore : fini (même après une erreur) */
!       return r;
!     }
!     case 3: {
!       i64 r; CI2 *g;
!       CI2Pool *P = b[8] ? (CI2Pool *)((b[8] + 63) & ~(i64)63) : 0;
!       ci2_preparer_tables();
!       g = CI2_MALLOC(sizeof(CI2));
!       if (!g) r = -3;
!       else {
!         ci2_nouveau(g, (int)b[5]);
!         g->lignes = (volatile i64 *)b[6]; g->arret = (volatile i64 *)b[7]; g->hautprog = b[4];
!         g->pool = P; g->nf = b[9] > CI2_FMAX ? CI2_FMAX : (int)b[9];
!         r = ci2_DecompresserCIM(g, (const unsigned char *)b[0], b[1], (unsigned char *)b[2], b[3], b[4]);
!         CI2_FREE(g);
!       }
!       if (P) __atomic_store_n(&P->pret, 2, __ATOMIC_RELEASE);
!       return r;
!     }
!     case 4:
!       ci2_preparer_tables();
!       return ci2_morceau((int)b[6], (const unsigned char *)b[0], b[1], b[2], (unsigned char *)b[3], b[4], (int)b[5]);
!     case 5:
!       ci2_preparer_tables();
!       return ci2_avx2 > 0;
!     case 6:
!       ci2_aide((CI2Pool *)(((i64)b + 63) & ~(i64)63));
!       return 0;
!     case 7:
!       return (i64)sizeof(CI2Pool) + 64;
!     case 8: {
!       i64 W = b[1], H = b[2], tables = b[5], r = -1; CI2 *g = 0; u64 h0 = ci2_horloge();
!       CI2Pool *P = b[14] ? (CI2Pool *)((b[14] + 63) & ~(i64)63) : 0;
!       CI2Duo *D = b[10] ? (CI2Duo *)((b[10] + 63) & ~(i64)63) : 0;
!       ci2_preparer_tables();
!       if (!D || W < 1 || H < 1 || W > 65535 || H > 65535 || tables < 16 || tables > 30 || b[4] < 64 || (b[6] & ~(i64)0x1FF) || (b[6] & 255) > 1) r = -1;
!       else if (!(g = CI2_MALLOC(sizeof(CI2)))) r = -3;
!       else {
!         ci2_nouveau(g, (int)b[11]); ci2_Profil(g, b[6] & 255, (b[6] >> 8) & 1);   /* (v8) bit 8 : par colonnes (quart de tour, comme notre #BitQuartDeTour) */
!         if ((b[6] & 255) == 0) { g->O1 = b[7] & 255; g->O2 = b[8] & 255; }
!         g->TLB = tables; g->TCB = tables;
!         g->esc = D; g->inv12 = (b[6] & 255) == 0; g->escprof = (int)b[9];
!         g->lignes = (volatile i64 *)b[12]; g->arret = (volatile i64 *)b[13]; g->hautprog = H;
!         g->pool = P; g->nf = b[15] > CI2_FMAX ? CI2_FMAX : (int)b[15];
!         g->escb = CI2_MALLOC(65536); g->escchk = 0; g->escmal = 0; g->escatt = 0; g->escaid = 0; g->esclg = 0; g->esclgt = 0; g->escalt = 0; g->escaln = 0; g->escspin = *(volatile u64 *)((char *)D + 8); if (g->escspin > (1ull << 24)) g->escspin = 0;
!         if (!g->escb) r = -3;
!         else r = ci2_CompresserRGB(g, (const unsigned char *)b[0], W, H, (unsigned char *)b[3], b[4]);
!         if (r > 0) {   /* la fin : attendre que le maître ait codé tous les bits de l'esclave, et vérifier les derniers */
!           i64 n = g->dt; int q = 0;
!           while (__atomic_load_n(&D->tc, __ATOMIC_ACQUIRE) < n) {
!             if (__atomic_load_n(&D->fin, __ATOMIC_ACQUIRE) || (g->arret && *g->arret)) break;
!             ci2_attente(&q);
!           }
!           if (__atomic_load_n(&D->tc, __ATOMIC_ACQUIRE) < n || !ci2_esc_controle(g, D, n)) r = (g->arret && *g->arret) ? -2 : -1;
!         } else if (r == -2 && !(g->arret && *g->arret)) r = -1;   /* arrêté par « fin » : le maître a échoué, ou ne suit pas */
!         if (r > 0 && g->lignes) *g->lignes = H;
!         { volatile i64 *z = (volatile i64 *)((char *)D + 136); z[0] = (i64)g->escatt; z[1] = (i64)(ci2_horloge() - h0);   /* (bêta 10.4) */
!           z[6] = (i64)((g->escaid & 0xFFFFFFFFFFFFull) | ((u64)(g->esclg > 65535 ? 65535 : g->esclg) << 48)); }   /* (bêta 10.6) +184 : ses fils d'aide, ses attentes longues */
!         *(volatile i64 *)((char *)D + 88) = (i64)g->esclgt;   /* (bêta 10.7) le temps de ses attentes longues */
!         *(volatile i64 *)((char *)D + 104) = (i64)g->escalt; *(volatile i64 *)((char *)D + 112) = (i64)g->escaln;   /* (bêta 10.8) celles de ses fils d'aide */
!         CI2_FREE(g->escb); CI2_FREE(g);
!       }
!       if (r <= 0 && D) __atomic_store_n(&D->fin, 1, __ATOMIC_RELEASE);
!       if (P) __atomic_store_n(&P->pret, 2, __ATOMIC_RELEASE);
!       return r;
!     }
!     case 10: {   /* (Trio) l'image de l'esclave */
!       static const int PERM[6][3] = {{1, 0, 2}, {1, 2, 0}, {0, 1, 2}, {0, 2, 1}, {2, 1, 0}, {2, 0, 1}};
!       const unsigned char *src = (const unsigned char *)b[0]; unsigned char *dst = (unsigned char *)b[4];
!       i64 W = b[1], H = b[2], np, i; int tr = (int)(b[3] & 15), o = tr & 7, k, c2, oi, d, off[2] = {128, 128}, c0, c1, c2b;
!       if (!src || !dst || W < 1 || H < 1 || W > 65535 || H > 65535) return -1;
!       if (o > 5) o = 0;
!       np = W * H; c0 = PERM[o][0]; c1 = PERM[o][1]; c2b = PERM[o][2];
!       if (!(tr & 8)) {   /* sans soustraction : son profil 1 (TF=0), l'image dans notre ordre */
!         for (i = 0; i < np; i++) for (k = 0; k < 3; k++) dst[i * 3 + k] = src[i * 3 + PERM[o][k]];
!         return 1;
!       }
!       for (c2 = 0; c2 < 2; c2++) {   /* nos décalages (ImageCM13, OFFW 1024) */
!         i64 Hd[256], bc = -1, cc; int cx = c2 == 0 ? c1 : c2b;
!         for (d = 0; d < 256; d++) Hd[d] = 0;
!         for (i = 0; i < np; i++) Hd[(src[i * 3 + c0] - src[i * 3 + cx]) & 255]++;
!         for (oi = 0; oi < 257; oi++) {
!           int oo = oi == 0 ? 128 : oi - 1; cc = 0;
!           for (d = 0; d < 256; d++) {
!             i64 m = Hd[d] < Hd[(d + 1) & 255] ? Hd[d] : Hd[(d + 1) & 255]; int bb = (d + oo) & 255;
!             cc += m * (bb == 255 ? 1024 : (i64)1 << __builtin_ctz((unsigned)(bb + 1)));
!           }
!           if (bc < 0 || cc < bc) { bc = cc; off[c2] = oo; }
!         }
!       }
!       for (i = 0; i < np; i++) {   /* sa couleur 0 = notre 3e, sa 1 = notre base, sa 2 = notre 2e */
!         unsigned char a0 = src[i * 3 + c0], a1 = src[i * 3 + c1], a2 = src[i * 3 + c2b];
!         dst[i * 3] = a2; dst[i * 3 + 1] = a0; dst[i * 3 + 2] = a1;
!       }
!       return (i64)((255 - off[0]) << 8 | (255 - off[1]) << 16);
!     }
!     case 12:   /* (bêta 10.5) les grandes pages : blocs servis | refusés << 32 */
!       return (i64)(__atomic_load_n(&ci2_gp_servis, __ATOMIC_RELAXED) & 0xFFFFFFFFll) | (i64)(__atomic_load_n(&ci2_gp_refuses, __ATOMIC_RELAXED) << 32);
!     case 11: {   /* (diagnostic) comment ce C a été compilé ; voir la liste en tête de ci2_appel */
!       volatile float fa = 1.0f + 1.0f / 4096, fc = -(1.0f + 1.0f / 2048); float fr = fa * fa + fc;
!       i64 r = fr != 0 ? 32 : 0;   /* 32 : a*b+c contracté en FMA (le résultat garde le bit perdu par a*b arrondi) */
! #ifdef __FMA__
!       r |= 1;
! #endif
! #ifdef __FAST_MATH__
!       r |= 2;
! #endif
! #ifdef __AVX2__
!       r |= 4;
! #endif
! #ifdef __OPTIMIZE__
!       r |= 8;
! #endif
! #ifdef __GNUC__
!       r |= (i64)__GNUC__ << 8 | (i64)__GNUC_MINOR__ << 16;
! #endif
!       return r;
!     }
!     case 9: {
!       i64 r; CI2 *g; u64 h0 = ci2_horloge();
!       CI2Pool *P = b[10] ? (CI2Pool *)((b[10] + 63) & ~(i64)63) : 0;
!       CI2Duo *D = b[6] ? (CI2Duo *)((b[6] + 63) & ~(i64)63) : 0;
!       ci2_preparer_tables();
!       g = CI2_MALLOC(sizeof(CI2));
!       if (!g) r = -3;
!       else if (!D || b[1] < 33) { r = -1; CI2_FREE(g); }
!       else {
!         ci2_nouveau(g, (int)b[7]);
!         g->esc = D; g->escprof = (int)b[5]; g->inv12 = ((const unsigned char *)b[0])[4] == 8; g->escatt = 0; g->escaid = 0; g->esclg = 0; g->esclgt = 0; g->escalt = 0; g->escaln = 0; g->escspin = *(volatile u64 *)((char *)D + 8); if (g->escspin > (1ull << 24)) g->escspin = 0;   /* son TF : 8 = complément */
!         g->lignes = (volatile i64 *)b[8]; g->arret = (volatile i64 *)b[9]; g->hautprog = b[4];
!         g->pool = P; g->nf = b[11] > CI2_FMAX ? CI2_FMAX : (int)b[11];
!         r = ci2_DecompresserCIM(g, (const unsigned char *)b[0], b[1], (unsigned char *)b[2], b[3], b[4]);
!         if (r == -2 && !(g->arret && *g->arret)) r = 0;   /* arrêté par « fin » : le maître a échoué */
!         { volatile i64 *z = (volatile i64 *)((char *)D + 136); z[0] = (i64)g->escatt; z[1] = (i64)(ci2_horloge() - h0);   /* (bêta 10.4) */
!           z[6] = (i64)((g->escaid & 0xFFFFFFFFFFFFull) | ((u64)(g->esclg > 65535 ? 65535 : g->esclg) << 48)); }   /* (bêta 10.6) +184 : ses fils d'aide, ses attentes longues */
!         *(volatile i64 *)((char *)D + 88) = (i64)g->esclgt;   /* (bêta 10.7) le temps de ses attentes longues */
!         *(volatile i64 *)((char *)D + 104) = (i64)g->escalt; *(volatile i64 *)((char *)D + 112) = (i64)g->escaln;   /* (bêta 10.8) celles de ses fils d'aide */
!         CI2_FREE(g);
!       }
!       if (r != 1 && D) __atomic_store_n(&D->fin, 1, __ATOMIC_RELEASE);
!       if (P) __atomic_store_n(&P->pret, 2, __ATOMIC_RELEASE);
!       return r;
!     }
!   }
!   return -1;
! }
!
! v_r = ci2_appel(v_op, (long long *)p_b);
  ProcedureReturn r
EndProcedure
