; ImageTR.pbi : le codeur « Très rapide » et son niveau 1, « Rapide » (bêta 8.3 ; sans perte seulement). Backend C de PureBasic 6.41 obligatoire.
; Niveau 0 (« Très rapide ») : format 5 (1er octet du flux), les fichiers de la bêta 8 inchangés à l'octet près.
; Niveau 1 (« Rapide », bit 4 du 2e octet) : format 6, histogrammes des écarts en 128 octets ; 16 grands mélangeurs au lieu de 8 et les
; prédicteurs du codeur maximum que le niveau 0 n'a pas ; dans les deux modes (« 3 cœurs » ou « taux maxi », bit 3).
; Les flux de niveau 1 du format 5 (bêta 8.2) se relisent toujours.
; Ne pas modifier à la main : un seul octet changé et ses fichiers ne se reliraient plus.
; Interface : *b pointe sur 16 nombres .q : b[0] mémoire de travail (à zéro), b[1] sa taille, b[2] largeur, b[3] hauteur,
; b[4] canaux, b[5] les pixels (R, V, B (, A)), b[6] le flux, b[7] sa place (compression) ou sa taille (relecture),
; b[8] adresse du compteur de lignes faites, b[9] adresse de la demande d'arrêt, b[10] adresse du bloc du « suivi »
; (relecture pendant la compression : le même bloc, à zéro, pour les deux) ou 0, b[13] (relecture) le nombre de fils
; qui appelleront op 3, b[14] (compression, essai) ordre des canaux (0 à 5), plus 8 pour le mode « taux maxi », plus 16
; pour le niveau 1 (« Rapide »).
; op 0 : taille de la mémoire de travail ; op 1 : prépare la compression (1 bon) ; op 2 : prépare la relecture (1 bon ;
; 0 : flux inconnu ou abîmé) ; op 3 : un fil de travail (compression : il prend les flux libres l'un après l'autre,
; depuis 1 à 5 fils ; relecture : il prend UN groupe de canaux, et il faut exactement les b[13] fils annoncés, car
; chaque groupe attend le précédent) ; op 4 : la fin (compression : taille du flux assemblé ; relecture : 1 bon ;
; -1 ou 0 échec ; -2 arrêté) ; op 5 : essai d'un ordre et d'un mode sur un échantillon (sa taille ; -1 échec) ; op 6 :
; taille de la mémoire d'un essai (0 : image trop petite, pas d'essai).

Procedure.q ImageTR(op.q, *b)
  Protected r.q
  r = -1
! typedef long long icq; typedef unsigned long long icu; typedef int ici; typedef unsigned int icw; typedef unsigned short ich; typedef unsigned char icb;
! enum { ICDMAX = 4095, ICNPMAX = 160, ICNH = 256, ICNCTX = 11, ICNIN = 320, ICNLN = 20, ICNLM = 3, ICBBITS = 21, ICBESSAI = 16, ICTBITS = 20, ICNMX = 8, ICNFL = 5, ICVER = 6, ICVER5 = 5, ICMTB = 20 };
! typedef struct { ich p; icb n; icb c; } icslot;
! typedef struct { ich chk; ich pad; icw s[15]; } icbucket;   /* une case : p | n << 16 | (dernier bit << 7 | série) << 24 */
! typedef struct { ici *w; short *ws; icw *cnt; ici n, nsets, sh; } icmixer;
! typedef struct { ich *t; } icapm;
! /* un flux : son codeur arithmétique (32 bits, p sur 16 bits = probabilité que le bit vaille 1) */
! struct iccod {
!   icw x1, x2, x; icb *out; icq nout, maxout; const icb *in; icq nin, pin, nvu; volatile icq *pub; volatile icq *stop; ici dec, err;
! };
! /* l'étage « pixel » : les décisions « égal à W », « égal à N » */
! struct icpixs {
!   struct iccod cd; icslot *T; icmixer mfl, mfp; icapm afl, afp;
!   unsigned short gs[3 * 64 * 5][2]; ici gval, gex[3], gcl[3]; icq gref[3];   /* par classe de candidat : essais, réussites */
!   icw *MT2, ph; icq mpos; ici mlen, mact;   /* correspondances : la place qui a suivi le même voisinage la dernière fois */
!   ici runW; icq refW, refWW;       /* refW : un pixel des lignes du dessus égal à W en entier, ou -1 si W n'est pas connu en entier */
! } __attribute__((aligned(64)));
! /* un canal (dans l'ordre de codage) */
! struct iccanal {
!   struct iccod cd; ici k;
!   icbucket *BK; ich *rm; icb *perr; ich *ploss;
!   icmixer mx[ICNMX], mf, mf2, mf3, mx2[8], nf, nf2, nf3;
!   icq nlw[ICNLM][ICNLN];
! } __attribute__((aligned(64)));
! /* le suivi : la relecture lit chaque flux pendant que le codage l'écrit (pub : octets écrits, ou la fin) */
! struct icsuivi { volatile icq pub[ICNFL]; const icb *buf[ICNFL]; icq ordre; };
! struct icetat {
!   /* image */
!   ici W, H, NC, kA, kG, ord[4], ordre, plein, niv, anc; icb *px, *upx;   /* anc : flux du format 5 (histogrammes à 256 cases) */ ich HT[256];     /* px : copie dans l'ordre de codage ; upx : pixels du programme */
!   /* tables */
!   ici SQ[2 * ICDMAX + 1], STR[4096], COUT[4097], RATE[64], LR[1024]; icq INV2[256]; icb R32[ICNPMAX], R48[ICNPMAX]; ici RUN[128];
!   ici bbits, tbits, mtb, avx2, dec, nfl, nroles, ng, gdeb[5];   /* ng, gdeb : (relecture) les groupes de canaux, un fil par groupe */
!   icb *pflag, *pmlen; icw *pmatch;                                             /* par pixel, de l'étage « pixel » pour les canaux */
!   icq *prog; volatile icq *stop; struct icsuivi *suivi;
!   icb *sbuf[ICNFL]; icq scap[ICNFL];
!   volatile icq role __attribute__((aligned(64))); volatile icq nlig; volatile icq echec; volatile icq finis;
!   volatile icq plig __attribute__((aligned(64)));
!   struct { volatile icq v; char pad[56]; } pos[4] __attribute__((aligned(64)));   /* (relecture) pixels finis par chaque groupe */
!   struct icpixs ps; struct iccanal ca[4];
! };
! /* ---------- tables (entières, depuis deux petites tables constantes) ---------- */
! static const ici ICSQA[257] = {
!   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
!   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
!   0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3,
!   3, 3, 4, 4, 5, 6, 6, 7, 8, 9, 10, 12, 13, 15, 17, 19,
!   22, 25, 28, 32, 36, 41, 47, 53, 60, 68, 77, 87, 98, 111, 126, 143,
!   162, 184, 208, 236, 267, 302, 342, 387, 439, 497, 562, 636, 720, 815, 922, 1042,
!   1179, 1333, 1506, 1701, 1921, 2168, 2446, 2758, 3108, 3500, 3938, 4427, 4971, 5577, 6249, 6992,
!   7812, 8714, 9702, 10782, 11955, 13226, 14595, 16062, 17625, 19282, 21025, 22849, 24743, 26695, 28693, 30723,
!   32768, 34813, 36843, 38841, 40793, 42687, 44511, 46254, 47911, 49474, 50941, 52310, 53581, 54754, 55834, 56822,
!   57724, 58544, 59287, 59959, 60565, 61109, 61598, 62036, 62428, 62778, 63090, 63368, 63615, 63835, 64030, 64203,
!   64357, 64494, 64614, 64721, 64816, 64900, 64974, 65039, 65097, 65149, 65194, 65234, 65269, 65300, 65328, 65352,
!   65374, 65393, 65410, 65425, 65438, 65449, 65459, 65468, 65476, 65483, 65489, 65495, 65500, 65504, 65508, 65511,
!   65514, 65517, 65519, 65521, 65523, 65524, 65526, 65527, 65528, 65529, 65530, 65530, 65531, 65532, 65532, 65533,
!   65533, 65533, 65534, 65534, 65534, 65534, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65536,
!   65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536,
!   65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536, 65536,
!   65536
! };
! static const ici ICLT[257] = {
!   0, 1, 3, 4, 6, 7, 9, 10, 11, 13, 14, 16, 17, 18, 20, 21,
!   22, 24, 25, 26, 28, 29, 30, 32, 33, 34, 36, 37, 38, 40, 41, 42,
!   44, 45, 46, 47, 49, 50, 51, 52, 54, 55, 56, 57, 59, 60, 61, 62,
!   63, 65, 66, 67, 68, 69, 71, 72, 73, 74, 75, 77, 78, 79, 80, 81,
!   82, 84, 85, 86, 87, 88, 89, 90, 92, 93, 94, 95, 96, 97, 98, 99,
!   100, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 116, 117,
!   118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133,
!   134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149,
!   150, 151, 152, 153, 154, 155, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164,
!   165, 166, 167, 168, 169, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 178,
!   179, 180, 181, 182, 183, 184, 185, 185, 186, 187, 188, 189, 190, 191, 192, 192,
!   193, 194, 195, 196, 197, 198, 198, 199, 200, 201, 202, 203, 203, 204, 205, 206,
!   207, 208, 208, 209, 210, 211, 212, 212, 213, 214, 215, 216, 216, 217, 218, 219,
!   220, 220, 221, 222, 223, 224, 224, 225, 226, 227, 228, 228, 229, 230, 231, 231,
!   232, 233, 234, 234, 235, 236, 237, 238, 238, 239, 240, 241, 241, 242, 243, 244,
!   244, 245, 246, 247, 247, 248, 249, 249, 250, 251, 252, 252, 253, 254, 255, 255,
!   256
! };
! void ictables(struct icetat *e) {
!   ici d, i, n;
!   for (d = -ICDMAX; d <= ICDMAX; d++) {
!     ici u = d + 4096, k = u >> 5, f = u & 31, v;
!     v = (ICSQA[k] * (32 - f) + ICSQA[k + 1] * f + 16) >> 5;
!     if (v < 1) v = 1; if (v > 65535) v = 65535;
!     e->SQ[d + ICDMAX] = v;
!   }
!   d = -ICDMAX;
!   for (i = 0; i < 4096; i++) {
!     ici cible = i * 16 + 8;
!     while (d < ICDMAX && e->SQ[d + ICDMAX] < cible) d++;
!     e->STR[i] = d;
!   }
!   for (i = 0; i <= 4096; i++) {
!     ici v = i * 16 + 8, ex = 0, m;
!     while ((v >> ex) > 1) ex++;
!     m = ((v << 8) >> ex) & 255;
!     e->COUT[i] = 256 * 16 - (256 * ex + ICLT[m]);
!     if (e->COUT[i] < 0) e->COUT[i] = 0;
!   }
!   for (n = 0; n < 64; n++) e->RATE[n] = 655360 / (10 * n + 16);
!   for (i = 0; i < 1024; i++) e->LR[i] = 256 + (768 * 1024) / (1024 + 64 * i);   /* élan des grands mélangeurs (vu c fois : c >> 6) */
!   for (i = 0; i < 256; i++) e->INV2[i] = ((icq)1 << 32) / ((icq)(i + 1) * (i + 1));
!   for (i = 0; i < ICNPMAX; i++) { e->R32[i] = 32; e->R48[i] = 48; }
!   for (i = 0; i < 128; i++) { ici v = i, b = 0; while (v > 0) { b++; v >>= 1; } e->RUN[i] = b * 160; }
! }
! inline __attribute__((always_inline)) ici icsquash(const struct icetat *e, ici d) { if (d < -ICDMAX) d = -ICDMAX; if (d > ICDMAX) d = ICDMAX; return e->SQ[d + ICDMAX]; }
! inline __attribute__((always_inline)) ici icstretch(const struct icetat *e, ici p16) { return e->STR[p16 >> 4]; }
! inline __attribute__((always_inline)) ici icclampd(ici d) { return d < -ICDMAX ? -ICDMAX : d > ICDMAX ? ICDMAX : d; }
! inline __attribute__((always_inline)) icw ichash(icw a, icw b) { icw h = a * 0x9E3779B1u ^ b * 0x85EBCA77u; h ^= h >> 15; h *= 0xC2B2AE3Du; h ^= h >> 13; h *= 0x27D4EB2Fu; h ^= h >> 16; return h; }
! inline __attribute__((always_inline)) ici icclamp255(ici v) { return v < 0 ? 0 : v > 255 ? 255 : v; }
! inline __attribute__((always_inline)) ici icmed(ici a, ici b, ici c) { ici mx = a > b ? a : b, mn = a < b ? a : b; if (c >= mx) return mn; if (c <= mn) return mx; return a + b - c; }
! inline __attribute__((always_inline)) ici icqlog(ici v) { ici q = 0; while (v > 0 && q < 15) { q++; v >>= 1; } return q; }
! inline __attribute__((always_inline)) ici icavg2(ici a, ici b) { return (a + b + 1) >> 1; }
! inline __attribute__((always_inline)) ici icabs(ici a) { return a < 0 ? -a : a; }
! inline __attribute__((always_inline)) ici icpaeth(ici a, ici b, ici c) { ici p = a + b - c, pa = icabs(p - a), pb = icabs(p - b), pc = icabs(p - c); return (pa <= pb && pa <= pc) ? a : pb <= pc ? b : c; }
! /* ---------- briques ---------- */
! inline __attribute__((always_inline)) icbucket *icbuck(struct icetat *e, icbucket *BK, icw h) {
!   icbucket *b = &BK[(h >> (32 - e->bbits)) & ~(icw)1]; ich c = (ich)(h & 0xFFFF); ici i;
!   if (c == 0) c = 1;
!   if (b[0].chk == c) return &b[0];
!   if (b[1].chk == c) return &b[1];
!   b += (((b[1].s[0] >> 16) & 255) < ((b[0].s[0] >> 16) & 255));          /* on remplace la moins vue */
!   b->chk = c; for (i = 0; i < 15; i++) b->s[i] = 32768u;
!   return b;
! }
! inline __attribute__((always_inline)) icslot *icslotT(struct icetat *e, icslot *T, icw h) {
!   icslot *s = &T[h >> (32 - e->tbits)]; icb c = (icb)(h & 255);
!   if (s->c != c) { s->c = c; s->p = 32768; s->n = 0; }
!   return s;
! }
! inline __attribute__((always_inline)) void icslot_upd(const struct icetat *e, icslot *s, ici bit) {
!   ici p = s->p;
!   p += (ici)((((icq)(bit << 16) - p) * e->RATE[s->n]) >> 16);
!   if (p < 32) p = 32; if (p > 65504) p = 65504;
!   s->p = (ich)p; if (s->n < 30) s->n++;
! }
! inline __attribute__((always_inline)) ici icmix_dot(icmixer *m, const ici *x, ici set, ici n) { const ici *w = m->w + set * m->n; icq s = 0; ici i; for (i = 0; i < n; i++) s += (icq)w[i] * x[i]; return icclampd((ici)(s >> 16)); }
! inline __attribute__((always_inline)) void icmix_upd(icmixer *m, const ici *x, ici set, ici err, ici n) {
!   ici *w = m->w + set * m->n, i;
!   for (i = 0; i < n; i++) w[i] += (ici)(((icq)x[i] * err) >> m->sh);
! }
! typedef ici icv8i __attribute__((vector_size(32), may_alias));
! typedef icw icv8u __attribute__((vector_size(32), may_alias));
! typedef icq icv4q __attribute__((vector_size(32), may_alias));
! typedef unsigned short icv16 __attribute__((vector_size(32), may_alias));
! typedef short icv16s __attribute__((vector_size(32), may_alias));
! typedef short icv16su __attribute__((vector_size(32), may_alias, aligned(2)));
! typedef icw icwu __attribute__((may_alias, aligned(1)));   /* 4 octets lus n'importe où */
! typedef char icv32c __attribute__((vector_size(32), may_alias));
! inline __attribute__((always_inline)) ici icapm_p(const struct icetat *e, icapm *a, ici p16, ici ctx, ici *idx, ici *wt) {
!   ici d = icstretch(e, p16) + 16 * 256, j, f;
!   if (d < 0) d = 0; if (d > 32 * 256 - 1) d = 32 * 256 - 1;
!   j = d >> 8; f = d & 255; *idx = ctx * 33 + j; *wt = f;
!   return ((ici)a->t[*idx] * (256 - f) + (ici)a->t[*idx + 1] * f) >> 8;
! }
! inline __attribute__((always_inline)) void icapm_upd(icapm *a, ici idx, ici wt, ici bit) {
!   ici g = bit ? 65535 : 0;
!   a->t[idx] += (((g - a->t[idx]) >> 6) * (256 - wt)) >> 8;
!   a->t[idx + 1] += (((g - a->t[idx + 1]) >> 6) * wt) >> 8;
! }
! /* Histogrammes des écarts : s = sommes cumulées (s[i] = nombre d'écarts de case <= i, cases en cercle) ; nombre de
!    cases <= i, pour i de 0 à 767 : G(i) = (i >> 8) * s[255] + s[i & 255]. Pour la décision j d'un canal, les valeurs
!    possibles ont des cases dans [lo + 1, lo + 2 range] (lo : au départ 191 - pred, à 256 près) ; « bit = 1 » : la
!    seconde moitié. Les bornes G(lo) et G(lo + 2 range) restent d'une décision à la suivante (une lecture par décision). */
! /* un écart de plus dans la case (192 + v - pred) & 255 : + 1 aux sommes cumulées de cette case à 255 (16 à la fois) */
! inline __attribute__((always_inline)) void icrm_upd(ich *s, ici v, ici pred) {
!   ici bin = (192 + v - pred) & 255, k = bin & ~15;
!   const icv16s lane = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
!   *(icv16 *)(s + k) -= (icv16)(lane >= (short)(bin & 15));
!   for (k += 16; k < 256; k += 16) *(icv16 *)(s + k) += 1;
!   if (s[255] >= 65000) for (k = 0; k < 256; k += 16) *(icv16 *)(s + k) >>= 1;
! }
! /* (format 6) histogrammes resserrés : 128 octets (2 lignes de cache) au lieu de 512. L'écart u = (128 + v - pred) & 255
!    (128 : écart nul) tombe dans une des 62 cases : au centre 32 cases d'un seul écart (-16 à 15), puis de chaque côté
!    4 cases de 2 écarts, 4 de 4, 3 de 8 et 4 de 16. z[0] = 0 ; z[1 + k] : le nombre d'écarts vus dans les cases 0 à k
!    (z[62] : tous). Dans une case large, le nombre d'écarts « avant u » suit la droite entre ses deux bornes.
!    La case de u : r = l'écart replié (0 à 127 : u - 128, ou 127 - u du côté négatif), sh = log2 de la largeur (par
!    tranche de 8 : ICHQSH), place du côté = (r >> sh) + ICHQC, case = 31 + place (côté positif) ou 30 - place.
!    HT[u] : case | sh << 8 | (place de u dans la case) << 12, par le même calcul. */
! void ichq_table(ich *HT) {
!   static const icb tsh[16] = {0, 0, 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4}, tc[16] = {0, 0, 8, 14, 14, 19, 19, 19, 23, 23, 23, 23, 23, 23, 23, 23};
!   ici u;
!   for (u = 0; u < 256; u++) {
!     ici neg = u < 128, r = neg ? 127 - u : u - 128, sh = tsh[r >> 3], pl = (r >> sh) + tc[r >> 3], k = neg ? 30 - pl : 31 + pl;
!     HT[u] = (ich)(k | sh << 8 | (u & ((1 << sh) - 1)) << 12);
!   }
! }
! /* un écart de plus : + 1 aux sommes après sa case */
! inline __attribute__((always_inline)) void ichq_upd(const ich *HT, ich *z, ici v, ici pred) {
!   ici k = HT[(128 + v - pred) & 255] & 63, m;
!   const icv16s lane = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
!   for (m = 0; m < 64; m += 16) *(icv16 *)(z + m) -= (icv16)(lane > (short)(k - m));
!   if (z[62] >= 65000) for (m = 0; m < 64; m += 16) *(icv16 *)(z + m) >>= 1;
! }
! /* le nombre d'écarts avant la place i (0 <= i < 768 ; un tour de 256 = tous les écarts, T) */
! inline __attribute__((always_inline)) ici ichq_g(const ich *HT, const ich *z, ici T, ici i) {
!   ici t = HT[i & 255], k = t & 63, a0 = z[k], a1 = z[k + 1];
!   return (i >> 8) * T + a0 + (((a1 - a0) * (t >> 12)) >> ((t >> 8) & 7));
! }
! /* les histogrammes d'un canal d'un pixel : leurs places (off, depuis le début des histogrammes du canal), leurs bornes */
! struct ichist { ici off[ICNH], lo[ICNH], T[ICNH], Glo[ICNH], Ghi[ICNH], Gm[ICNH]; ici nh, nh16; } __attribute__((aligned(32)));
! /* logarithme en base 2 de a (1 <= a < 2^24), en 1/2048 : l'exposant, puis les 11 premiers bits de la mantisse (droit par morceaux) */
! inline __attribute__((always_inline)) ici iclg(ici a) { ici ex = 31 - __builtin_clz((icw)a), t = (ici)((((icw)a << (23 - ex)) & 0x7FFFFFu) >> 12); return (ex << 11) + t; }
! /* 256 ln(a1 / a0) : le « stretch » de a1 / (a1 + a0) */
! inline __attribute__((always_inline)) ici iclgd(ici a1, ici a0) { return ((iclg(a1) - iclg(a0)) * 5678) >> 16; }
! inline __attribute__((always_inline)) void ichist_debut(const ich *rm, struct ichist *h) {
!   ici q;
!   for (q = 0; q < h->nh; q++) { const ich *s = rm + h->off[q]; ici l = h->lo[q], t = s[255]; h->T[q] = t; h->Glo[q] = (l >> 8) * t + s[l & 255]; h->Ghi[q] = h->Glo[q] + t; }
! }
! /* les entrées de la décision (range = 1 << j) : stretch de (n1 + 3/2) / (n + 3), n1 = G(lo + 2 range) - G(lo + range) */
! inline __attribute__((always_inline)) void ichist_bit(const ich *rm, struct ichist *h, ici range, short *x) {
!   ici q;
!   for (q = 0; q < h->nh; q++) {
!     ici im = h->lo[q] + range, gm = (im >> 8) * h->T[q] + rm[h->off[q] + (im & 255)];
!     h->Gm[q] = gm; x[q] = (short)iclgd(2 * (h->Ghi[q] - gm) + 3, 2 * (gm - h->Glo[q]) + 3);
!   }
! }
! /* (format 6) les mêmes avec les histogrammes resserrés : lo part de 384 - pred, les bornes sont des « avant la place » */
! inline __attribute__((always_inline)) void ichq_debut(const ich *HT, const ich *rm, struct ichist *h) {
!   ici q;
!   for (q = 0; q < h->nh; q++) { const ich *z = rm + h->off[q]; ici t = z[62]; h->T[q] = t; h->Glo[q] = ichq_g(HT, z, t, h->lo[q]); h->Ghi[q] = h->Glo[q] + t; }
! }
! inline __attribute__((always_inline)) void ichq_bit(const ich *HT, const ich *rm, struct ichist *h, ici range, short *x) {
!   ici q;
!   for (q = 0; q < h->nh; q++) {
!     ici gm = ichq_g(HT, rm + h->off[q], h->T[q], h->lo[q] + range);
!     h->Gm[q] = gm; x[q] = (short)iclgd(2 * (h->Ghi[q] - gm) + 3, 2 * (gm - h->Glo[q]) + 3);
!   }
! }
! inline __attribute__((always_inline)) void ichist_suite(struct ichist *h, ici range, ici bit) {
!   ici q;
!   if (bit) { for (q = 0; q < h->nh; q++) { h->lo[q] += range; h->Glo[q] = h->Gm[q]; } } else { for (q = 0; q < h->nh; q++) h->Ghi[q] = h->Gm[q]; }
! }
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! /* les mêmes calculs avec AVX2, 8 histogrammes à la fois */
! __attribute__((target("avx2"))) void ichist_bit_a(const ich *rm, struct ichist *h, ici range, short *x) {
!   ici q, z; ici idx[ICNH] __attribute__((aligned(32)));
!   for (q = 0; q < h->nh16; q += 8) *(icv8i *)(idx + q) = *(icv8i *)(h->off + q) + ((*(icv8i *)(h->lo + q) + range) & 255);
!   for (q = 0; q < h->nh16; q += 16) {
!     icv8i xx[2];
!     for (z = 0; z < 2; z++) {
!       ici qz = q + 8 * z; const ici *ix = idx + qz;
!       icv8i im = *(icv8i *)(h->lo + qz) + range, t = *(icv8i *)(h->T + qz);
!       icv8i sm = {rm[ix[0]], rm[ix[1]], rm[ix[2]], rm[ix[3]], rm[ix[4]], rm[ix[5]], rm[ix[6]], rm[ix[7]]};
!       icv8i gm = sm + (t & (im > 255)) + (t & (im > 511));
!       icv8i a1 = 2 * (*(icv8i *)(h->Ghi + qz) - gm) + 3, a0 = 2 * (gm - *(icv8i *)(h->Glo + qz)) + 3;
!       icv8i b1 = (icv8i)__builtin_ia32_cvtdq2ps256(a1) >> 12, b0 = (icv8i)__builtin_ia32_cvtdq2ps256(a0) >> 12;
!       *(icv8i *)(h->Gm + qz) = gm;
!       xx[z] = ((b1 - b0) * 5678) >> 16;
!     }
!     *(icv16su *)(x + q) = (icv16su)__builtin_ia32_permdi256((icv4q)__builtin_ia32_packssdw256(xx[0], xx[1]), 0xD8);
!   }
! }
! /* (format 6) 8 histogrammes resserrés à la fois : G(lo + add). La case est calculée (pas de table) ; ses deux bornes
!    sont lues d'un coup (4 octets à partir de z[k]). */
! #define ICHQ8(qz, add, gm) { \
!       ici ix[8] __attribute__((aligned(32))); \
!       icv8i im = *(const icv8i *)(h->lo + (qz)) + (add), tv = *(const icv8i *)(h->T + (qz)); \
!       icv8i u = im & 255, mm = (u < 128), rr = (u & 127) ^ (mm & 127), i3 = rr >> 3; \
!       icv8i sh = (icv8i)__builtin_ia32_pshufb256((icv32c)tsh, (icv32c)i3), cc = (icv8i)__builtin_ia32_pshufb256((icv32c)tcc, (icv32c)i3); \
!       icv8i fr = u & ((un << sh) - 1); \
!       *(icv8i *)ix = *(const icv8i *)(h->off + (qz)) + 31 + (((rr >> sh) + cc) ^ mm); \
!       { icv8i ww = {(ici)*(const icwu *)(rm + ix[0]), (ici)*(const icwu *)(rm + ix[1]), (ici)*(const icwu *)(rm + ix[2]), (ici)*(const icwu *)(rm + ix[3]), \
!                     (ici)*(const icwu *)(rm + ix[4]), (ici)*(const icwu *)(rm + ix[5]), (ici)*(const icwu *)(rm + ix[6]), (ici)*(const icwu *)(rm + ix[7])}; \
!         icv8i a0 = ww & 0xFFFF, a1 = (icv8i)((icv8u)ww >> 16); \
!         gm = a0 + (((a1 - a0) * fr) >> sh) + (tv & (im > 255)) + (tv & (im > 511)); } }
! #define ICHQCST \
!   const icv32c tsh = {0, 0, 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4}; \
!   const icv32c tcc = {0, 0, 8, 14, 14, 19, 19, 19, 23, 23, 23, 23, 23, 23, 23, 23, 0, 0, 8, 14, 14, 19, 19, 19, 23, 23, 23, 23, 23, 23, 23, 23}; \
!   const icv8i un = {1, 1, 1, 1, 1, 1, 1, 1};
! __attribute__((target("avx2"))) void ichq_debut_a(const ich *rm, struct ichist *h) {
!   ici q; ICHQCST
!   for (q = 0; q < h->nh16; q++) h->T[q] = rm[h->off[q] + 62];
!   for (q = 0; q < h->nh16; q += 8) { icv8i g; ICHQ8(q, 0, g); *(icv8i *)(h->Glo + q) = g; *(icv8i *)(h->Ghi + q) = g + *(const icv8i *)(h->T + q); }
! }
! __attribute__((target("avx2"))) void ichq_bit_a(const ich *rm, struct ichist *h, ici range, short *x) {
!   ici q, z; ICHQCST
!   for (q = 0; q < h->nh16; q += 16) {
!     icv8i xx[2];
!     for (z = 0; z < 2; z++) {
!       ici qz = q + 8 * z; icv8i gm;
!       ICHQ8(qz, range, gm);
!       { icv8i a1 = 2 * (*(icv8i *)(h->Ghi + qz) - gm) + 3, a0 = 2 * (gm - *(icv8i *)(h->Glo + qz)) + 3;
!         icv8i b1 = (icv8i)__builtin_ia32_cvtdq2ps256(a1) >> 12, b0 = (icv8i)__builtin_ia32_cvtdq2ps256(a0) >> 12;
!         *(icv8i *)(h->Gm + qz) = gm;
!         xx[z] = ((b1 - b0) * 5678) >> 16; }
!     }
!     *(icv16su *)(x + q) = (icv16su)__builtin_ia32_permdi256((icv4q)__builtin_ia32_packssdw256(xx[0], xx[1]), 0xD8);
!   }
! }
! #undef ICHQ8
! #undef ICHQCST
! __attribute__((target("avx2"))) void ichist_suite_a(struct ichist *h, ici range, ici bit) {
!   ici q;
!   if (bit) { for (q = 0; q < h->nh16; q += 8) { *(icv8i *)(h->lo + q) += range; *(icv8i *)(h->Glo + q) = *(icv8i *)(h->Gm + q); } }
!   else for (q = 0; q < h->nh16; q += 8) *(icv8i *)(h->Ghi + q) = *(icv8i *)(h->Gm + q);
! }
! __attribute__((target("avx2"))) void iccases_lire_a(icw *const *s, icw *sv, short *x) {
!   icv8i st[2], rn[2], ws[2] = {{(ici)*s[0], (ici)*s[1], (ici)*s[2], (ici)*s[3], (ici)*s[4], (ici)*s[5], (ici)*s[6], (ici)*s[7]}, {(ici)*s[8], (ici)*s[9], (ici)*s[10], 0, 0, 0, 0, 0}}; ici z;
!   for (z = 0; z < 2; z++) {
!     icv8i w = ws[z], pw = w & 0xFFFF, vu = ((w >> 16) & 255) != 0, r = (icv8i)((icv8u)w >> 24) & 127, der = (icv8i)((icv8u)w >> 31);
!     icv8i b1 = (icv8i)__builtin_ia32_cvtdq2ps256(pw) >> 12, b0 = (icv8i)__builtin_ia32_cvtdq2ps256(65536 - pw) >> 12;
!     icv8i a = (((icv8i)__builtin_ia32_cvtdq2ps256(r) >> 23) - 126) * 160;
!     st[z] = (((b1 - b0) * 5678) >> 16) & vu;
!     rn[z] = ((a ^ (der - 1)) - (der - 1)) & vu;                 /* dernier bit 1 : + a ; 0 : - a */
!     *(icv8i *)(sv + 8 * z) = w;
!   }
!   *(icv16s *)x = (icv16s)__builtin_ia32_permdi256((icv4q)__builtin_ia32_packssdw256(st[0], st[1]), 0xD8);
!   *(icv16s *)(x + 16) = (icv16s)__builtin_ia32_permdi256((icv4q)__builtin_ia32_packssdw256(rn[0], rn[1]), 0xD8);
! }
! /* les 8 grands mélangeurs ensemble : sommes des produits (16 à la fois), puis mises à jour */
! __attribute__((target("avx2"))) void icmix8_dot_a(short *const *w, const short *x, ici n, ici *d) {
!   icv8i a0 = {0, 0, 0, 0, 0, 0, 0, 0}, a1 = a0, a2 = a0, a3 = a0, a4 = a0, a5 = a0, a6 = a0, a7 = a0, s0, s1; ici i;
!   const short *w0 = w[0], *w1 = w[1], *w2 = w[2], *w3 = w[3], *w4 = w[4], *w5 = w[5], *w6 = w[6], *w7 = w[7];
!   for (i = 0; i < n; i += 16) {
!     icv16s xv = *(const icv16s *)(x + i);
!     a0 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w0 + i), xv); a1 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w1 + i), xv);
!     a2 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w2 + i), xv); a3 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w3 + i), xv);
!     a4 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w4 + i), xv); a5 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w5 + i), xv);
!     a6 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w6 + i), xv); a7 += (icv8i)__builtin_ia32_pmaddwd256(*(const icv16s *)(w7 + i), xv);
!   }
!   s0 = (icv8i)__builtin_ia32_phaddd256(__builtin_ia32_phaddd256(a0, a1), __builtin_ia32_phaddd256(a2, a3));
!   s1 = (icv8i)__builtin_ia32_phaddd256(__builtin_ia32_phaddd256(a4, a5), __builtin_ia32_phaddd256(a6, a7));
!   for (i = 0; i < 4; i++) { d[i] = s0[i] + s0[i + 4]; d[i + 4] = s1[i] + s1[i + 4]; }
! }
! __attribute__((target("avx2"))) void icmix8_upd_a(short *const *w, const short *x, ici n, const ici *e16) {
!   ici i, m;
!   for (m = 0; m < 8; m++) if (e16[m]) {
!     short ee = (short)e16[m], *wm = w[m]; icv16s ev = {ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee, ee};
!     for (i = 0; i < n; i += 16) *(icv16s *)(wm + i) = (icv16s)__builtin_ia32_paddsw256(*(icv16s *)(wm + i), __builtin_ia32_pmulhrsw256(*(const icv16s *)(x + i), ev));
!   }
! }
! #else
! void ichist_bit_a(const ich *rm, struct ichist *h, ici range, short *x) { }
! void ichq_debut_a(const ich *rm, struct ichist *h) { }
! void ichq_bit_a(const ich *rm, struct ichist *h, ici range, short *x) { }
! void iccases_lire_a(icw *const *s, icw *sv, short *x) { }
! void ichist_suite_a(struct ichist *h, ici range, ici bit) { }
! void icmix8_dot_a(short *const *w, const short *x, ici n, ici *d) { }
! void icmix8_upd_a(short *const *w, const short *x, ici n, const ici *e16) { }
! #endif
! /* les cases des contextes d'une décision (16 places, les ICNCTX = 11 premières servent ; une case : p | n << 16 | (dernier bit << 7 | série) << 24) :
!    les entrées x[0..15] = stretch(p) (0 si la case est neuve), x[16..31] = +-160 x (nombre de chiffres binaires de la série) */
! inline __attribute__((always_inline)) void iccases_lire(const struct icetat *e, icw *const *s, icw *sv, short *x, const ici simd) {
!   ici c;
!   if (simd) iccases_lire_a(s, sv, x);
!   else for (c = 0; c < 16; c++) {
!     icw w = c < ICNCTX ? *s[c] : 0; ici f = w >> 24, a = e->RUN[f & 127], sn = (w >> 16) & 255, pw = w & 0xFFFF;
!     sv[c] = w; x[c] = (short)(sn ? iclgd(pw, 65536 - pw) : 0); x[16 + c] = (short)(sn == 0 ? 0 : (f >> 7) ? a : -a);
!   }
! }
! /* les cases après le bit : p vers le bit (pas RATE[n]), n + 1 (60 au plus), la série ; 8 à la fois */
! inline __attribute__((always_inline)) void iccases_maj(const struct icetat *e, const icw *sv, icw *nv, ici bit) {
!   ici c, z; icw rt[16] __attribute__((aligned(32)));
!   for (c = 0; c < 16; c++) rt[c] = (icw)e->RATE[(sv[c] >> 16) & 255];
!   for (z = 0; z < 16; z += 8) {
!     icv8u w = *(const icv8u *)(sv + z), rate = *(const icv8u *)(rt + z), pw = w & 0xFFFF, sn = (w >> 16) & 255, f = w >> 24, r = f & 127, same, lo, hi;
!     same = (icv8u)((sn != 0) & ((f >> 7) == (icw)bit));
!     r = (same & (r - (icv8u)(r < 127))) | (~same & 1);          /* (r < 127) vaut -1 : r + 1 */
!     if (bit) pw += ((65536 - pw) * rate) >> 16; else pw -= (pw * rate) >> 16;
!     lo = (icv8u)(pw < 32); pw = (pw & ~lo) | (lo & 32); hi = (icv8u)(pw > 65504); pw = (pw & ~hi) | (hi & 65504);
!     sn -= (icv8u)(sn < 60);
!     *(icv8u *)(nv + z) = pw | sn << 16 | (((icw)bit << 7) | r) << 24;
!   }
! }
! /* grands mélangeurs : poids sur 16 bits (1 = 16384, bornés à +-2), entrées |x| <= 4095 ; somme des produits modulo 2^32, sortie =
!    somme >> 14 ; mise à jour w += (x e16 + 16384) >> 15 bornée à 16 bits (rien si e16 = 0) */
! inline __attribute__((always_inline)) void icmix8_dot(short *const *w, const short *x, ici n, ici *d, const ici simd) {
!   ici i, m;
!   if (simd) icmix8_dot_a(w, x, n, d); else for (m = 0; m < 8; m++) { const short *wm = w[m]; icw t = 0; for (i = 0; i < n; i++) t += (icw)(wm[i] * x[i]); d[m] = (ici)t; }
!   for (m = 0; m < 8; m++) d[m] = icclampd(d[m] >> 14);
! }
! inline __attribute__((always_inline)) void icmix8_upd(short *const *w, const short *x, ici n, const ici *e16, const ici simd) {
!   ici i, m;
!   if (simd) icmix8_upd_a(w, x, n, e16);
!   else for (m = 0; m < 8; m++) if (e16[m]) { short *wm = w[m]; ici ee = e16[m]; for (i = 0; i < n; i++) { ici v = wm[i] + ((x[i] * ee + 16384) >> 15); wm[i] = (short)(v > 32767 ? 32767 : v < -32768 ? -32768 : v); } }
! }
! /* mélangeurs finaux : 16 poids par jeu (11 servent), calcul exact ; mise à jour w += (x err) >> 17, 8 à la fois */
! inline __attribute__((always_inline)) ici icmixf_dot(const icmixer *m, const ici *x, ici set) { const ici *w = m->w + set * 16; icq s = 0; ici i; for (i = 0; i < 11; i++) s += (icq)w[i] * x[i]; return icclampd((ici)(s >> 16)); }
! inline __attribute__((always_inline)) void icmixf_upd(icmixer *m, const ici *x, ici set, ici err) {
!   icv8i *w = (icv8i *)(m->w + set * 16); const icv8i *xv = (const icv8i *)x;
!   w[0] += (xv[0] * err) >> 17; w[1] += (xv[1] * err) >> 17;
! }
! /* (niveau 1) mélangeurs finaux à 17 entrées : 32 poids par jeu (17 servent) */
! inline __attribute__((always_inline)) ici icmixg_dot(const icmixer *m, const ici *x, ici set) { const ici *w = m->w + set * 32; icq s = 0; ici i; for (i = 0; i < 17; i++) s += (icq)w[i] * x[i]; return icclampd((ici)(s >> 16)); }
! inline __attribute__((always_inline)) void icmixg_upd(icmixer *m, const ici *x, ici set, ici err) {
!   icv8i *w = (icv8i *)(m->w + set * 32); const icv8i *xv = (const icv8i *)x;
!   w[0] += (xv[0] * err) >> 17; w[1] += (xv[1] * err) >> 17; w[2] += (xv[2] * err) >> 17;
! }
! /* ---------- attente active polie ---------- */
! void icattente(ici *n) {
! #ifdef _WIN32
!   extern int __attribute__((stdcall)) SwitchToThread(void);
! #else
!   extern int sched_yield(void);
! #endif
!   if (++*n < 256) {
! #if defined(__x86_64__) || defined(__i386__)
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
! /* ---------- suivi : le décodeur attend que le codeur ait écrit l'octet pin de ce flux ---------- */
! static const icq ICECHEC = -4611686018427387904LL, ICTOUT = 4611686018427387904LL;
! void icsuivre(struct iccod *c) {
!   icq v; ici n = 0;
!   if (!c->pub) { c->nvu = ICTOUT; return; }
!   for (;;) {
!     v = __atomic_load_n(c->pub, __ATOMIC_ACQUIRE);
!     if (v >= 0) { if (v > c->pin) { c->nvu = v; return; } }
!     else {
!       if (v == ICECHEC) { c->nin = 0; c->err = 1; } else c->nin = -1 - v;
!       c->nvu = ICTOUT; return;
!     }
!     if (c->stop && __atomic_load_n(c->stop, __ATOMIC_RELAXED)) { c->nin = 0; c->err = 1; c->nvu = ICTOUT; return; }
!     icattente(&n);
!   }
! }
! inline __attribute__((always_inline)) ici iccode(struct iccod *c, ici p16, ici bit) {
!   icw xm = c->x1 + (icw)(((icu)(c->x2 - c->x1) * (icw)p16) >> 16);
!   if (c->dec) bit = c->x <= xm;
!   if (bit) c->x2 = xm; else c->x1 = xm + 1;
!   while (((c->x1 ^ c->x2) & 0xFF000000u) == 0) {
!     if (c->dec) { if (c->pin >= c->nvu) icsuivre(c); c->x = (c->x << 8) | (c->pin < c->nin ? c->in[c->pin] : 0); c->pin++; }
!     else { if (c->nout < c->maxout) c->out[c->nout] = (icb)(c->x2 >> 24); else c->err = 1; c->nout++; }
!     c->x1 <<= 8; c->x2 = (c->x2 << 8) | 255;
!   }
!   return bit;
! }
! /* ---------- voisin causal (dx > 0 : à gauche ; dy > 0 : au-dessus) du canal k ---------- */
! inline __attribute__((always_inline)) ici icP(const struct icetat *e, ici x, ici y, ici dx, ici dy, ici k) {
!   ici xx = x - dx, yy = y - dy;
!   if (dy == 0) {
!     if (xx < 0) return y > 0 ? e->px[((icq)(y - 1) * e->W) * e->NC + k] : 128;
!     return e->px[((icq)y * e->W + xx) * e->NC + k];
!   }
!   if (yy < 0) {
!     if (y == 0) return x > 0 ? e->px[((icq)x - 1) * e->NC + k] : 128;
!     yy = 0;
!   }
!   if (xx < 0) xx = 0; if (xx >= e->W) xx = e->W - 1;
!   return e->px[((icq)yy * e->W + xx) * e->NC + k];
! }
! /* le même, sans les règles des bords quand le pixel en est loin (in) ; pp : le pixel en cours */
! inline __attribute__((always_inline)) ici icPf(const struct icetat *e, const icb *pp, ici in, ici x, ici y, ici dx, ici dy, ici k) {
!   if (in) return pp[k - (dx + dy * e->W) * e->NC];
!   return icP(e, x, y, dx, dy, k);
! }
! inline __attribute__((always_inline)) icq icPI(const struct icetat *e, ici x, ici y, ici dx, ici dy) {
!   ici xx = x - dx, yy = y - dy;
!   if (dy == 0) { if (xx < 0) return y > 0 ? (icq)(y - 1) * e->W : -1; return (icq)y * e->W + xx; }
!   if (yy < 0) { if (y == 0) return x > 0 ? (icq)x - 1 : -1; yy = 0; }
!   if (xx < 0) xx = 0; if (xx >= e->W) xx = e->W - 1;
!   return (icq)yy * e->W + xx;
! }
! inline __attribute__((always_inline)) icw icpixh(const struct icetat *e, icq i) { icw h = 0x1234567u; ici k; if (i < 0) return 0x7777u; for (k = 0; k < e->NC; k++) h = h * 263 + e->px[i * e->NC + k]; return h; }
! inline __attribute__((always_inline)) ici iceqp(const struct icetat *e, icq a, icq b) { ici k; for (k = 0; k < e->NC; k++) if (e->px[a * e->NC + k] != e->px[b * e->NC + k]) return 0; return 1; }
! inline __attribute__((always_inline)) icq icrow(const struct icetat *e, ici x, ici y) { return (icq)(y % 3) * e->W + x; }
! /* ---------- l'étage « pixel » du mode 3 coeurs : « égal à N » dans un voisinage uni ---------- */
! /* Pour que la relecture puisse avancer canal par canal sur plusieurs coeurs, cet étage ne peut pas lire W en entier (ses
!    derniers canaux ne sont pas encore relus). Mais si W a lui-même été déclaré « égal à son voisin du dessus », il est connu
!    en entier par ce voisin (refW) ; sinon on ne regarde de W que le début : la première couleur codée, et la transparence
!    s'il y en a. La décision porte sur le pixel entier : « égal à N » (dans ce voisinage uni, N = W dès que W est connu). */
! inline __attribute__((always_inline)) icw icpixh0(const struct icetat *e, icq i) { icw h = 0x7654321u; ici k; for (k = 0; k <= e->kG; k++) h = h * 263 + e->px[i * e->NC + k]; return h; }
! inline __attribute__((always_inline)) ici iceq0(const struct icetat *e, icq a, icq b) { ici k; for (k = 0; k <= e->kG; k++) if (e->px[a * e->NC + k] != e->px[b * e->NC + k]) return 0; return 1; }
! inline __attribute__((always_inline)) void icpix_av(struct icetat *e, ici x, ici y) {
!   struct icpixs *s = &e->ps; ici W = e->W;
!   icq pi = (icq)y * W + x;
!   ici fl = 2, flst = 0;
!   if (x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN, iWW = x > 1 ? pi - 2 : iW, iNN = y > 1 ? pi - 2 * W : iN;
!     icq rW = s->refW, rWW = x > 1 ? s->refWW : s->refW;
!     ici eq = (rW >= 0 ? iceqp(e, rW, iNW) : iceq0(e, iW, iNW)) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2
!            | ((rW >= 0 && rWW >= 0) ? iceqp(e, rW, rWW) : iceq0(e, iW, iWW)) << 3 | iceqp(e, iN, iNN) << 4
!            | (rW >= 0 ? iceqp(e, rW, iN) : iceq0(e, iW, iN)) << 5 | (rW >= 0) << 6;
!     if ((eq & 64) ? (eq & 0x37) == 0x37 : (eq & 0x3F) == 0x3F) {   /* voisinage uni (plus strict si W n'est pas connu en entier) */
!       ici fW = e->pflag[iW] & 3, fN = e->pflag[iN] & 3, fNW = e->pflag[iNW] & 3, fNE = x + 1 < W ? e->pflag[iNE] & 3 : 3;
!       ici rq = s->runW == 0 ? 0 : s->runW < 2 ? 1 : s->runW < 4 ? 2 : s->runW < 8 ? 3 : s->runW < 16 ? 4 : s->runW < 64 ? 5 : 6;
!       icw hW = rW >= 0 ? icpixh(e, rW) : icpixh0(e, iW), hWW = rWW >= 0 ? icpixh(e, rWW) : icpixh0(e, iWW);
!       icw hN = icpixh(e, iN), hNW = icpixh(e, iNW), hNE = icpixh(e, iNE), hNN = icpixh(e, iNN);
!       icw hf[10], cd = 0x51ED27u; icslot *sf[10]; ici xf[12], c, bitf, setf, df, pf, ia, wa, pa, pfin, want;
!       ici fn2 = fN > 2 ? 2 : fN, fw2 = fW > 2 ? 2 : fW, fnw2 = fNW > 2 ? 2 : fNW, fne2 = fNE > 2 ? 2 : fNE;
!       flst = 1;
!       hf[0] = ichash(cd + 1, eq);
!       hf[1] = ichash(cd + 2, fW | fN << 2 | fNW << 4 | fNE << 6);
!       hf[2] = ichash(cd + 3, rq | (eq & 0x64) << 4);
!       hf[3] = ichash(cd + 5, hN);
!       hf[4] = ichash(cd + 6, ichash(hW, hN));
!       hf[5] = ichash(cd + 7, ichash(hNE, hNW) ^ hN);
!       hf[6] = ichash(cd + 8, eq | (fW | fN << 2) << 7);
!       hf[7] = ichash(cd + 9, ichash(ichash(hW, hN), ichash(hNW, hNE)));
!       hf[8] = ichash(cd + 10, ichash(ichash(hW, hWW), ichash(hN, hNN)));
!       hf[9] = ichash(cd + 11, ichash(hN, (icw)(eq | rq << 7)));
!       for (c = 0; c < 10; c++) { sf[c] = icslotT(e, s->T, hf[c]); xf[c] = sf[c]->n ? icstretch(e, sf[c]->p) : 0; }
!       xf[10] = 256; xf[11] = (eq & 64) ? 256 : -256;
!       setf = (eq & 127) * 4 + (fW == 0) * 2 + (fN == 0);
!       df = icmix_dot(&s->mfl, xf, setf, 12); pf = icsquash(e, df);
!       pa = icapm_p(e, &s->afl, pf, ((fw2 * 27 + fn2 * 9 + fnw2 * 3 + fne2) * 4) + (rq > 3 ? 3 : rq), &ia, &wa);
!       pfin = (pf + pa * 3) >> 2; if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!       want = e->dec ? 0 : iceqp(e, pi, iN);                            /* (codage) le pixel entier est-il celui de N ? */
!       bitf = iccode(&s->cd, pfin, want);
!       icmix_upd(&s->mfl, xf, setf, (bitf << 16) - pf, 12);
!       icapm_upd(&s->afl, ia, wa, bitf);
!       for (c = 0; c < 10; c++) icslot_upd(e, sf[c], bitf);
!       if (bitf) fl = 0;
!     }
!   }
!   e->pflag[pi] = (icb)(fl | flst << 2);
!   if (fl == 0) s->runW++; else s->runW = 0;
!   s->refWW = s->refW; s->refW = fl == 0 ? pi - W : -1;
! }
! /* ---------- l'étage « pixel » du mode « taux maxi » (plein) ----------
!    Trois candidats pour le pixel entier : W, N, et le pixel que prévoit la correspondance (M : celui qui a suivi le même
!    voisinage la dernière fois). Un candidat n'est proposé que si quelque chose parle pour lui (un voisin égal, ou la
!    correspondance d'accord) : dans une photo, presque jamais ; dans une capture ou un dessin, presque toujours. */
! inline __attribute__((always_inline)) void icpix_avp(struct icetat *e, ici x, ici y) {
!   struct icpixs *s = &e->ps; ici W = e->W;
!   icq pi = (icq)y * W + x;
!   icw ph; ici fl = 2, flst = 0;
!   ph = ichash(ichash(icpixh(e, icPI(e, x, y, 1, 0)), icpixh(e, icPI(e, x, y, 2, 0))),
!               ichash(icpixh(e, icPI(e, x, y, 1, 1)) ^ icpixh(e, icPI(e, x, y, 0, 1)) * 7, icpixh(e, icPI(e, x, y, -1, 1)) ^ icpixh(e, icPI(e, x, y, -2, 1)) * 13));
!   s->ph = ph;
!   if (s->mlen > 0 && s->mpos + 1 < pi) { s->mpos++; s->mact = 1; }
!   else { icw m = (x >= 2 && y >= 1) ? s->MT2[ph >> (32 - e->mtb)] : 0; if (m) { s->mpos = m - 1; s->mact = 1; } else s->mact = 0; s->mlen = 0; }
!   if (x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN, iWW = x > 1 ? pi - 2 : iW, iNN = y > 1 ? pi - 2 * W : iN, iM = s->mact ? s->mpos : -1;
!     ici eq = iceqp(e, iW, iNW) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2 | iceqp(e, iW, iWW) << 3 | iceqp(e, iN, iNN) << 4 | iceqp(e, iW, iN) << 5;
!     ici mW = iM >= 0 && iceqp(e, iM, iW), mN = iM >= 0 && iceqp(e, iM, iN);
!     ici mlq = s->mlen == 0 ? 0 : s->mlen < 4 ? 1 : s->mlen < 16 ? 2 : 3, mq = iM < 0 ? 0 : 1 + mW + 2 * mN;
!     ici gW, gN, gM, d, dd, nref = 0, ord[3] = {0, 1, 2}, taux[3], g[3];
!     /* un candidat n'est proposé que si, dans sa classe (voisins égaux, accord de la correspondance), il a vu juste assez
!        souvent : le compte est tenu pour tous les pixels, proposés ou non (icpix_ap) */
!     s->gval = 1; s->gref[0] = iW; s->gref[1] = iN; s->gref[2] = iM;
!     s->gex[0] = 1; s->gex[1] = !(eq & 32); s->gex[2] = iM >= 0 && !mW && !mN;
!     for (d = 0; d < 3; d++) {
!       ici cl = (d * 64 + (eq & 63)) * 5 + mq, n = s->gs[cl][0], h = s->gs[cl][1];
!       s->gcl[d] = cl; taux[d] = (h << 8) / (n + 1);
!       if (!s->gex[d]) g[d] = 0;
!       else if (n < 16) g[d] = d == 0 ? ((eq & 7) == 7 || (eq & 33) == 33) : d == 2 ? s->mlen >= 4 : 0;   /* classe encore peu vue */
!       else g[d] = h * 64 >= n * (d == 2 ? 56 : 63);   /* W, N : justes 63 fois sur 64 ; la correspondance : 7 fois sur 8 */
!     }
!     if (taux[ord[1]] > taux[ord[0]]) { ici t = ord[0]; ord[0] = ord[1]; ord[1] = t; }
!     if (taux[ord[2]] > taux[ord[1]]) { ici t = ord[1]; ord[1] = ord[2]; ord[2] = t; }
!     if (taux[ord[1]] > taux[ord[0]]) { ici t = ord[0]; ord[0] = ord[1]; ord[1] = t; }
!     gW = g[0]; gN = g[1]; gM = g[2];
!     if (gW | gN | gM) {
!       ici fW = e->pflag[iW] & 3, fN = e->pflag[iN] & 3, fNW = e->pflag[iNW] & 3, fNE = x + 1 < W ? e->pflag[iNE] & 3 : 2;
!       ici rq = s->runW == 0 ? 0 : s->runW < 2 ? 1 : s->runW < 4 ? 2 : s->runW < 8 ? 3 : s->runW < 16 ? 4 : s->runW < 64 ? 5 : 6;
!       ici fw2 = fW == 2 ? 2 : fW == 0 ? 0 : 1, fn2 = fN == 2 ? 2 : fN == 0 ? 0 : 1, fnw2 = fNW == 2 ? 2 : fNW == 0 ? 0 : 1, fne2 = fNE == 2 ? 2 : fNE == 0 ? 0 : 1;
!       icw hW = icpixh(e, iW), hWW = icpixh(e, iWW), hN = icpixh(e, iN), hNW = icpixh(e, iNW), hNE = icpixh(e, iNE), hNN = icpixh(e, iNN), hM = iM >= 0 ? icpixh(e, iM) : 0x12345u;
!       flst = 1;
!       for (dd = 0; dd < 3; dd++) {
!         icq iref; icw hf[12], cd = 0x51ED27u, href; icslot *sf[12]; ici xf[15], c, bitf, setf, df, pf, ia, wa, pa, pfin, want, mref, fm;
!         d = ord[dd]; cd += d * 977;
!         if (d == 0) { if (!gW) continue; iref = iW; href = hW; mref = iM < 0 ? 2 : mW; }
!         else if (d == 1) { if (!gN) continue; iref = iN; href = hN; mref = iM < 0 ? 2 : mN; }
!         else { if (!gM) continue; iref = iM; href = hM; mref = 1; }
!         hf[0] = ichash(cd + 1, eq | mq << 6 | nref << 9 | d << 11);
!         hf[1] = ichash(cd + 2, fW | fN << 2 | fNW << 4 | fNE << 6);
!         hf[2] = ichash(cd + 3, rq | (eq & 0x24) << 4 | mlq << 12);
!         hf[3] = ichash(cd + 4, mref | mlq << 2 | nref << 4 | d << 6);
!         hf[4] = ichash(cd + 5, href);
!         hf[5] = ichash(cd + 6, ichash(hW, hN));
!         hf[6] = ichash(cd + 7, ichash(hNE, hNW) ^ href);
!         hf[7] = ichash(cd + 8, eq | (fW | fN << 2) << 7);
!         hf[8] = ichash(cd + 9, ichash(ichash(hW, hN), ichash(hNW, hNE)));
!         hf[9] = ichash(cd + 10, ichash(ichash(hW, hWW), ichash(hN, hNN)));
!         hf[10] = ichash(cd + 11, ichash(href, (icw)(eq | rq << 7)));
!         hf[11] = ichash(cd + 12, ichash(hM, href) ^ (icw)mlq);
!         for (c = 0; c < 12; c++) { sf[c] = icslotT(e, s->T, hf[c]); xf[c] = sf[c]->n ? icstretch(e, sf[c]->p) : 0; }
!         fm = 256 + 32 * (mlq + 1);
!         xf[12] = mref == 2 ? 0 : mref ? fm : -fm;
!         xf[13] = 256; xf[14] = (d == 0 ? (eq & 8) : d == 1 ? (eq & 16) : mlq >= 2) ? 256 : -256;
!         setf = (d * 64 + (eq & 63)) * 5 + mq;
!         df = icmix_dot(&s->mfp, xf, setf, 15); pf = icsquash(e, df);
!         pa = icapm_p(e, &s->afp, pf, ((d * 81 + fw2 * 27 + fn2 * 9 + fnw2 * 3 + fne2) * 4) + (rq > 3 ? 3 : rq), &ia, &wa);
!         pfin = (pf + pa * 3) >> 2; if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!         want = e->dec ? 0 : iceqp(e, pi, iref);
!         bitf = iccode(&s->cd, pfin, want);
!         icmix_upd(&s->mfp, xf, setf, (bitf << 16) - pf, 15);
!         icapm_upd(&s->afp, ia, wa, bitf);
!         for (c = 0; c < 12; c++) icslot_upd(e, sf[c], bitf);
!         if (bitf) { fl = d == 2 ? 3 : d; break; }
!         nref++;
!       }
!     }
!   }
!   e->pflag[pi] = (icb)(fl | flst << 2);
!   e->pmatch[pi] = s->mact ? (icw)s->mpos + 1 : 0;
!   e->pmlen[pi] = (icb)(s->mlen > 255 ? 255 : s->mlen);
!   if (fl == 0) s->runW++; else s->runW = 0;
! }
! /* l'étage « pixel », après les canaux : la correspondance a-t-elle vu juste ? ; la place de ce voisinage */
! inline __attribute__((always_inline)) void icpix_ap(struct icetat *e, ici x, ici y) {
!   struct icpixs *s = &e->ps; icq pi = (icq)y * e->W + x;
!   if (s->gval) {   /* chaque candidat aurait-il vu juste ? */
!     ici d;
!     for (d = 0; d < 3; d++) if (s->gex[d]) {
!       unsigned short *q = s->gs[s->gcl[d]];
!       q[0]++; q[1] += (unsigned short)iceqp(e, s->gref[d], pi);
!       if (q[0] >= 1024) { q[0] >>= 1; q[1] >>= 1; }
!     }
!     s->gval = 0;
!   }
!   if (s->mact) { if (iceqp(e, s->mpos, pi)) s->mlen++; else s->mlen = 0; }
!   if (x >= 2 && y >= 1) s->MT2[s->ph >> (32 - e->mtb)] = (icw)pi + 1;
! }
! /* moindres carrés 2 x 2 par l'origine : y ~ a u + b v sur n échantillons ; a, b en 1/256 (bornés) ; 0 si le système est mal conditionné */
! inline __attribute__((always_inline)) ici icmc2(const ici *y, const ici *u, const ici *v, ici n, ici seuil, ici *a8, ici *b8) {
!   icq suu = 0, svv = 0, suv = 0, suy = 0, svy = 0, det; ici i;
!   for (i = 0; i < n; i++) { suu += u[i] * u[i]; svv += v[i] * v[i]; suv += u[i] * v[i]; suy += u[i] * y[i]; svy += v[i] * y[i]; }
!   det = suu * svv - suv * suv;
!   if (det <= (suu + svv) * seuil || det <= 0) return 0;
!   { icq an = suy * svv - svy * suv, bn = svy * suu - suy * suv; ici a = (ici)((an * 256) / det), b = (ici)((bn * 256) / det);
!     if (a < -512) a = -512; if (a > 768) a = 768; if (b < -512) b = -512; if (b > 768) b = 768; *a8 = a; *b8 = b; }
!   return 1;
! }
! /* ---------- un canal d'un pixel (codage ou décodage) ---------- */
! /* pente locale entre deux canaux, en 1/256 : moindres carrés sur n voisins (sommes sg, sr, sgg, sgr) ; 256 (pente 1) si le canal de
!    référence ne varie presque pas autour */
! inline __attribute__((always_inline)) ici icpente(icq n, icq sg, icq sr, icq sgg, icq sgr) {
!   icq var = n * sgg - sg * sg, cov = n * sgr - sg * sr; ici sl;
!   if (var <= 40) return 256;
!   sl = (ici)((cov * 256) / var); if (sl < -256) sl = -256; if (sl > 768) sl = 768;
!   return sl;
! }
! /* les histogrammes du prédicteur q : 0 aucun, 1 « A » seul, 2 « A » et « B ». Le premier canal : les deux pour tout le
!    plan. Les canaux qui ont une référence : pour le plan, « A » seul, et rien pour 8 prédicteurs qui n'apportaient rien ;
!    pour 6 prédicteurs croisés faibles, « A » seul. Les NLMS n'en ont pas ; le pondéré a les deux. */
! inline __attribute__((always_inline)) ici ichcl(ici q, ici nplan, ici nhist, ici iw, ici ref) {
!   if (q < nplan) { if (ref < 0) return q >= 38 ? 1 : 2;   /* (niveau 1) à partir du 38e : ceux du codeur maximum */ return (q < 32 && ((0x07C20C00u >> q) & 1)) ? 0 : 1; }
!   if (q < nhist) { ici r = q - nplan; if (ref < 0) return 1;   /* (niveau 1) les groupes de la 1re couleur */ return (r == 5 || r == 6 || r == 9 || r == 18 || r == 19 || r == 21) ? 1 : 2; }
!   return q == iw ? 2 : 0;
! }
! inline __attribute__((always_inline)) void iccanal_px(struct icetat *e, struct iccanal *cs, ici x, ici y, const ici simd, const ici hq) {
!   ici W = e->W, NC = e->NC, k = cs->k, q, j;
!   icq pi = (icq)y * W + x, ri = icrow(e, x, y);
!   ici flg = e->pflag[pi], fl = flg & 3, flst = flg >> 2;
!   if (fl != 2) {   /* pixel copié (décidé par l'étage « pixel ») : rien à coder, erreurs nulles */
!     if (e->dec) { icq src = !e->plein ? pi - W : fl == 0 ? pi - 1 : fl == 1 ? pi - W : (icq)e->pmatch[pi] - 1; e->px[pi * NC + k] = e->px[src * NC + k]; }
!     for (q = 0; q < ICNPMAX; q++) cs->perr[ri * ICNPMAX + q] = 0;
!     cs->ploss[ri] = 0;
!     return;
!   }
!   {
!     const icb *pp = e->px + pi * NC; ici in = x >= 4 && x + 4 < W && y >= 3;
!     ici Wv = icPf(e, pp, in, x, y, 1, 0, k), WWv = icPf(e, pp, in, x, y, 2, 0, k), WWWv = icPf(e, pp, in, x, y, 3, 0, k), Nv = icPf(e, pp, in, x, y, 0, 1, k), NNv = icPf(e, pp, in, x, y, 0, 2, k), NNNv = icPf(e, pp, in, x, y, 0, 3, k);
!     ici NWv = icPf(e, pp, in, x, y, 1, 1, k), NEv = icPf(e, pp, in, x, y, -1, 1, k), NEEv = icPf(e, pp, in, x, y, -2, 1, k), NWWv = icPf(e, pp, in, x, y, 2, 1, k), NNEv = icPf(e, pp, in, x, y, -1, 2, k), NNWv = icPf(e, pp, in, x, y, 1, 2, k);
!     ici NNEEv = icPf(e, pp, in, x, y, -2, 2, k), NNWWv = icPf(e, pp, in, x, y, 2, 2, k), NEEEv = icPf(e, pp, in, x, y, -3, 1, k), NNNEEv = icPf(e, pp, in, x, y, -2, 3, k);
!     ici NWWWv = icPf(e, pp, in, x, y, 3, 1, k), NNEEEv = icPf(e, pp, in, x, y, -3, 2, k), NNNWv = icPf(e, pp, in, x, y, 1, 3, k), NNNEv = icPf(e, pp, in, x, y, -1, 3, k);
!     ici ref = k > e->kG ? k - 1 : -1, ref2 = k - 2 >= e->kG ? k - 2 : -1, npred = 0, nplan, nhist, iw, best, qL, act, qa, loss, eavg[ICNPMAX], pred[ICNPMAX], nh;
!     struct ichist h;
!     icw hc[ICNCTX], ck = (icw)k * 0x1000193u + 1, cp = 0, wp = 0, npp = 0;
!     icbucket *bk[ICNCTX]; icw hb7[ICNCTX], hb3[2][ICNCTX];
!     ici dirq, nlu[ICNLN], nlbase, cur_prev, v, c0, cost = 0, eab, nv, rq = 0, mv, mst, mlen = e->pmlen[pi]; icw mp = e->pmatch[pi];
!     icq nls[ICNLM];
!     short dirv[16] __attribute__((aligned(32)));
!     /* prédicteurs du plan seul */
!     pred[npred++] = Wv; pred[npred++] = Nv; pred[npred++] = NWv; pred[npred++] = NEv;
!     pred[npred++] = Wv + Nv - NWv; pred[npred++] = icavg2(Wv, Nv); pred[npred++] = icmed(Wv, Nv, NWv);
!     pred[npred++] = Nv + NEv - NNEv; pred[npred++] = 2 * Wv - WWv; pred[npred++] = 2 * Nv - NNv;
!     pred[npred++] = Wv + NEv - Nv; pred[npred++] = icavg2(Wv, NEv); pred[npred++] = Nv + NWv - NNWv;
!     pred[npred++] = NWv + Wv - NWWv; pred[npred++] = (Nv * 3 + Wv * 3 - NNv - WWv + 2) >> 2;
!     pred[npred++] = icpaeth(Wv, Nv, NWv); pred[npred++] = Wv + NEEv - NEv; pred[npred++] = icavg2(Wv, NEEv);
!     pred[npred++] = 3 * Nv - 3 * NNv + NNNv; pred[npred++] = 3 * Wv - 3 * WWv + WWWv;
!     pred[npred++] = (2 * Wv - WWv) + (2 * Nv - NNv) - (2 * NWv - NNWWv);
!     pred[npred++] = (8 * Wv - 3 * WWv + (3 * NEEv - 3 * NNEEv + NNNEEv)) / 6;
!     pred[npred++] = (2 * NEv - NNEEv) + (2 * NWv - NNWWv) - (2 * Nv - NNv);
!     pred[npred++] = NEv + NWv - NNv; pred[npred++] = icavg2(2 * Nv - NNv, 2 * Wv - WWv);
!     pred[npred++] = Wv + Nv - NWv + ((NEv - Nv - Wv + NWv) >> 1);
!     pred[npred++] = NNEv + Wv - NNv; pred[npred++] = (NEEEv + Wv) >> 1;
!     {   /* pentes du plan ajustées autour (moindres carrés sur 6 voisins) : v - W ~ a (N - NW) + b (NE - N), puis
!            v - N ~ a (W - NW) + b (NE - NNE) ; sans ajustement possible : W + N - NW */
!       ici yy[6], uu[6], vv[6], a8, b8;
!       yy[0] = Wv - WWv; uu[0] = NWv - NWWv; vv[0] = Nv - NWv;
!       yy[1] = Nv - NWv; uu[1] = NNv - NNWv; vv[1] = NNEv - NNv;
!       yy[2] = NWv - NWWv; uu[2] = NNWv - NNWWv; vv[2] = NNv - NNWv;
!       yy[3] = NEv - Nv; uu[3] = NNEv - NNv; vv[3] = NNEEv - NNEv;
!       yy[4] = WWv - WWWv; uu[4] = NWWv - NWWWv; vv[4] = NWv - NWWv;
!       yy[5] = NEEv - NEv; uu[5] = NNEEv - NNEv; vv[5] = NNEEEv - NNEEv;
!       pred[npred++] = icmc2(yy, uu, vv, 6, 4, &a8, &b8) ? Wv + ((a8 * (Nv - NWv) + b8 * (NEv - Nv)) >> 8) : Wv + Nv - NWv;
!       yy[0] = Wv - NWv; uu[0] = WWv - NWWv; vv[0] = Nv - NNv;
!       yy[1] = Nv - NNv; uu[1] = NWv - NNWv; vv[1] = NEv - NNEv;
!       yy[2] = NWv - NNWv; uu[2] = NWWv - NNWWv; vv[2] = Nv - NNv;
!       yy[3] = NEv - NNEv; uu[3] = Nv - NNv; vv[3] = NEEv - NNEEv;
!       yy[4] = NNv - NNNv; uu[4] = NNWv - NNNWv; vv[4] = NNEv - NNNEv;
!       yy[5] = WWv - NWWv; uu[5] = WWWv - NWWWv; vv[5] = NWv - NNWv;
!       pred[npred++] = icmc2(yy, uu, vv, 6, 4, &a8, &b8) ? Nv + ((a8 * (Wv - NWv) + b8 * (NEv - NNEv)) >> 8) : Nv + Wv - NWv;
!     }
!     /* le long des pentes 2:1 et 1:2 (bords des décors isométriques, entre autres) : ce que valent ces voisins plus loin */
!     pred[npred++] = Wv + NWWv - NWWWv; pred[npred++] = Nv + NEEv - NNEEv; pred[npred++] = Nv + NWWv - NNWWv;
!     pred[npred++] = NEEv; pred[npred++] = NWWv;
!     pred[npred++] = Wv + NEEEv - NEEv; pred[npred++] = Nv + NNEv - NNNEv; pred[npred++] = Nv + NNWv - NNNWv;
!     if (e->niv) {   /* (niveau 1) les prédicteurs du plan du codeur maximum que le niveau 0 n'a pas : voisins jusqu'à 6 lignes et 7 colonnes */
!       const ici in2 = x >= 6 && x + 7 < W && y >= 6;   /* loin des bords pour ces voisins-là */
! #define FP(dx, dy) icPf(e, pp, in2, x, y, dx, dy, k)
!       ici W4 = FP(4, 0), W5 = FP(5, 0), W6 = FP(6, 0), N4 = FP(0, 4), N5 = FP(0, 5), N6 = FP(0, 6), N3W3 = FP(3, 3), N2W4 = FP(4, 2), N4E2 = FP(-2, 4), N6E2 = FP(-2, 6), N2E4 = FP(-4, 2);
!       ici N3E = FP(-1, 3), N2E3 = FP(-3, 2), N3E3 = FP(-3, 3), N4W2 = FP(2, 4), NW3 = FP(3, 1), N3W4 = FP(4, 3), N3W2 = FP(2, 3), N3W = FP(1, 3), N4W = FP(1, 4), N4E = FP(-1, 4);
!       ici NE4 = FP(-4, 1), NE5 = FP(-5, 1), NE6 = FP(-6, 1), NE7 = FP(-7, 1), NW4 = FP(4, 1), N4W4 = FP(4, 4), N4E4 = FP(-4, 4), N2W3 = FP(3, 2), t;
! #undef FP
! #define P2T(px, far, org) pred[npred++] = (org) + (px) - (far)
! #define P2A(a, b) pred[npred++] = ((a) + (b) + 1) >> 1
! #define P2C(v) pred[npred++] = (v)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2C((NEv * 2 + Wv - NNEv + 1) >> 1); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       { ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
!         if (dv - dh > 80) g = Wv; else if (dh - dv > 80) g = Nv;
!         else { ici b = (Wv + Nv) / 2 + (NEv - NWv) / 4;
!           g = dv - dh > 32 ? (b + Wv) / 2 : dv - dh > 8 ? (3 * b + Wv) / 4 : dh - dv > 32 ? (b + Nv) / 2 : dh - dv > 8 ? (3 * b + Nv) / 4 : b; }
!         P2C(g); }
!       P2C((6 * Wv - 4 * WWv + WWWv + 4 * NEv - 6 * NNEv + 4 * N3E - N4E) / 4);
!       P2C((10 * Wv - 10 * WWv + 5 * WWWv - W4 + 4 * NEv - 6 * NNEv + 4 * N3E - N4E) / 5);
!       P2C((15 * Wv - 4 * WWv + 10 * (3 * NEv - 3 * NNEv + N3E) - (3 * NEEEv - 3 * N2E3 + N3E3)) / 20);
!       P2C((6 * Nv - 4 * NNv + NNNv + 4 * NEv - 6 * NNEv + 4 * N3E - N4E) / 4);
!       P2C(((10 * Nv - 10 * NNv + 5 * NNNv - N4) + (4 * NEv - 6 * NNEv + 4 * N3E - N4E)) / 5);
!       P2C((6 * Nv - 4 * NNv + NNNv + 4 * NWv - 6 * NNWv + 4 * N3W - N4W) / 4);
!       P2C(((10 * Nv - 10 * NNv + 5 * NNNv - N4) + (4 * NWv - 6 * NNWv + 4 * N3W - N4W)) / 5);
!       P2C((6 * NEv - 4 * NNEEv + N3E3) / 3);
!       P2C(((6 * Wv - 4 * WWv + WWWv) + (6 * Nv - 4 * NNv + NNNv) - (6 * NWv - 4 * NNWWv + N3W3)) / 3);
!       P2C((15 * Wv - 20 * WWv + 15 * WWWv - 6 * W4 + W5) / 5);
! #undef P2T
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     /* le voisinage pour les prédicteurs appris (NLMS) */
!     nlbase = (Wv + Nv + 1) >> 1;
!     nlu[0] = Wv - nlbase; nlu[1] = Nv - nlbase; nlu[2] = NWv - nlbase; nlu[3] = NEv - nlbase; nlu[4] = WWv - nlbase; nlu[5] = NNv - nlbase; nlu[6] = NNEv - nlbase; nlu[7] = NWWv - nlbase;
!     nlu[8] = NEEv - nlbase; nlu[9] = WWWv - nlbase; nlu[10] = NNNv - nlbase; nlu[11] = NNWv - nlbase; nlu[12] = NNEEv - nlbase; nlu[13] = NNWWv - nlbase; nlu[14] = NEEEv - nlbase;
!     nlu[15] = 0; nlu[16] = 0; nlu[17] = 0; nlu[18] = 0; nlu[19] = 16;
!     if (ref >= 0) {   /* prédicteurs avec le canal codé juste avant (c : sa valeur dans ce pixel) */
!       ici c = pp[ref];
!       ici Wr = icPf(e, pp, in, x, y, 1, 0, ref), Nr = icPf(e, pp, in, x, y, 0, 1, ref), NWr = icPf(e, pp, in, x, y, 1, 1, ref), NEr = icPf(e, pp, in, x, y, -1, 1, ref);
!       ici WWr = icPf(e, pp, in, x, y, 2, 0, ref), NNr = icPf(e, pp, in, x, y, 0, 2, ref), NNEr = icPf(e, pp, in, x, y, -1, 2, ref), NNWr = icPf(e, pp, in, x, y, 1, 2, ref);
!       ici NWWr = icPf(e, pp, in, x, y, 2, 1, ref), NEEr = icPf(e, pp, in, x, y, -2, 1, ref), WWWr = icPf(e, pp, in, x, y, 3, 0, ref);
!       pred[npred++] = c;
!       pred[npred++] = Wv + c - Wr; pred[npred++] = Nv + c - Nr; pred[npred++] = NWv + c - NWr; pred[npred++] = NEv + c - NEr;
!       pred[npred++] = icavg2(Wv, Wv + c - Wr); pred[npred++] = icavg2(Nv, Nv + c - Nr);
!       pred[npred++] = (Wv + Nv - NWv) + c - (Wr + Nr - NWr);
!       pred[npred++] = (Nv + NEv - NNEv) + c - (Nr + NEr - NNEr);
!       pred[npred++] = icmed(Wv, Nv, NWv) + c - icmed(Wr, Nr, NWr);
!       pred[npred++] = (2 * Wv - WWv) + c - (2 * Wr - WWr); pred[npred++] = (2 * Nv - NNv) + c - (2 * Nr - NNr);
!       pred[npred++] = (Wv + NEv - Nv) + c - (Wr + NEr - Nr); pred[npred++] = NNv + c - NNr; pred[npred++] = WWv + c - WWr;
!       pred[npred++] = (Nv + NWv - NNWv) + c - (Nr + NWr - NNWr);
!       nlu[15] = c - nlbase; nlu[16] = Wr - nlbase; nlu[17] = Nr - nlbase;
!       { ici dd = c - icmed(Wr, Nr, NWr); rq = icqlog(icabs(dd)); if (rq > 7) rq = 7; }   /* la surprise du canal de référence dans ce pixel */
!       {   /* la pente locale entre les deux canaux (10 voisins, puis 4) : le canal suit sa référence avec cette pente */
!         ici gv[10], rv[10], a, sl, sl4; icq sg = 0, sr = 0, sgg = 0, sgr = 0, sg4, sr4, sgg4, sgr4;
!         gv[0] = Wr; gv[1] = Nr; gv[2] = NWr; gv[3] = NEr; gv[4] = WWr; gv[5] = NNr; gv[6] = NNEr; gv[7] = NNWr; gv[8] = NWWr; gv[9] = NEEr;
!         rv[0] = Wv; rv[1] = Nv; rv[2] = NWv; rv[3] = NEv; rv[4] = WWv; rv[5] = NNv; rv[6] = NNEv; rv[7] = NNWv; rv[8] = NWWv; rv[9] = NEEv;
!         for (a = 0; a < 4; a++) { sg += gv[a]; sr += rv[a]; sgg += gv[a] * gv[a]; sgr += gv[a] * rv[a]; }
!         sg4 = sg; sr4 = sr; sgg4 = sgg; sgr4 = sgr;
!         for (a = 4; a < 10; a++) { sg += gv[a]; sr += rv[a]; sgg += gv[a] * gv[a]; sgr += gv[a] * rv[a]; }
!         sl = icpente(10, sg, sr, sgg, sgr); sl4 = icpente(4, sg4, sr4, sgg4, sgr4);
!         pred[npred++] = (ici)((sr + ((sl * (10 * c - sg)) >> 8) + 5) / 10);
!         pred[npred++] = Wv + ((sl * (c - Wr)) >> 8);
!         pred[npred++] = Nv + ((sl * (c - Nr)) >> 8);
!         pred[npred++] = (Wv + Nv - NWv) + ((sl * (c - (Wr + Nr - NWr))) >> 8);
!         {   /* v - W ~ a (c - cW) + b (N - NW), ajusté sur 6 voisins */
!           ici yy[6], uu[6], vv[6], a8, b8;
!           yy[0] = Wv - WWv; uu[0] = Wr - WWr; vv[0] = NWv - NWWv;
!           yy[1] = Nv - NWv; uu[1] = Nr - NWr; vv[1] = NNv - NNWv;
!           yy[2] = NWv - NWWv; uu[2] = NWr - NWWr; vv[2] = NNWv - NNWWv;
!           yy[3] = NEv - Nv; uu[3] = NEr - Nr; vv[3] = NNEv - NNv;
!           yy[4] = WWv - WWWv; uu[4] = WWr - WWWr; vv[4] = NWWv - NWWWv;
!           yy[5] = NEEv - NEv; uu[5] = NEEr - NEr; vv[5] = NNEEv - NNEv;
!           pred[npred++] = icmc2(yy, uu, vv, 6, 4, &a8, &b8) ? Wv + ((a8 * (c - Wr) + b8 * (Nv - NWv)) >> 8) : Wv + c - Wr;
!         }
!         pred[npred++] = (ici)((sr4 + ((sl4 * (4 * c - sg4)) >> 8) + 2) / 4);
!         pred[npred++] = icavg2(Wv + ((sl4 * (c - Wr)) >> 8), Nv + ((sl4 * (c - Nr)) >> 8));
!       }
!       if (ref2 >= 0) {   /* et avec le canal d'avant encore (c2) */
!         ici c2 = pp[ref2];
!         ici W2 = icPf(e, pp, in, x, y, 1, 0, ref2), N2 = icPf(e, pp, in, x, y, 0, 1, ref2), NW2 = icPf(e, pp, in, x, y, 1, 1, ref2), NE2 = icPf(e, pp, in, x, y, -1, 1, ref2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!         nlu[18] = c2 - nlbase;
!         {   /* pente locale avec c2 ; puis le plan local des deux références : v ~ m + a (c - mc) + b (c2 - mc2) */
!           ici g2[10], r1[10], bv[10], a, sl, a8 = 0, b8 = 0, ok; icq sg = 0, sr = 0, sb = 0, sgg = 0, srr = 0, sgr = 0, sgb = 0, srb = 0, vg, vr, cgr, cgb, crb, det;
!           g2[0] = W2; g2[1] = N2; g2[2] = NW2; g2[3] = NE2; g2[4] = icPf(e, pp, in, x, y, 2, 0, ref2); g2[5] = icPf(e, pp, in, x, y, 0, 2, ref2); g2[6] = icPf(e, pp, in, x, y, -1, 2, ref2); g2[7] = icPf(e, pp, in, x, y, 1, 2, ref2); g2[8] = icPf(e, pp, in, x, y, 2, 1, ref2); g2[9] = icPf(e, pp, in, x, y, -2, 1, ref2);
!           r1[0] = Wr; r1[1] = Nr; r1[2] = NWr; r1[3] = NEr; r1[4] = WWr; r1[5] = NNr; r1[6] = NNEr; r1[7] = NNWr; r1[8] = NWWr; r1[9] = NEEr;
!           bv[0] = Wv; bv[1] = Nv; bv[2] = NWv; bv[3] = NEv; bv[4] = WWv; bv[5] = NNv; bv[6] = NNEv; bv[7] = NNWv; bv[8] = NWWv; bv[9] = NEEv;
!           for (a = 0; a < 10; a++) { sg += g2[a]; sr += r1[a]; sb += bv[a]; sgg += g2[a] * g2[a]; srr += r1[a] * r1[a]; sgr += g2[a] * r1[a]; sgb += g2[a] * bv[a]; srb += r1[a] * bv[a]; }
!           vg = 10 * sgg - sg * sg; vr = 10 * srr - sr * sr; cgr = 10 * sgr - sg * sr; cgb = 10 * sgb - sg * sb; crb = 10 * srb - sr * sb;
!           sl = icpente(10, sg, sb, sgg, sgb);
!           pred[npred++] = Wv + ((sl * (c2 - W2)) >> 8);
!           pred[npred++] = Nv + ((sl * (c2 - N2)) >> 8);
!           det = vr * vg - cgr * cgr; ok = det > (vr + vg) * 64 && det > 0;
!           if (ok) {
!             a8 = (ici)(((crb * vg - cgb * cgr) * 256) / det); b8 = (ici)(((cgb * vr - crb * cgr) * 256) / det);
!             if (a8 < -2048) a8 = -2048; if (a8 > 2048) a8 = 2048; if (b8 < -2048) b8 = -2048; if (b8 > 2048) b8 = 2048;
!           }
!           pred[npred++] = ok ? (ici)((sb + ((a8 * (10 * c - sr) + b8 * (10 * c2 - sg)) >> 8) + 5) / 10) : Wv + c - Wr;
!           pred[npred++] = ok ? Wv + ((a8 * (c - Wr) + b8 * (c2 - W2)) >> 8) : Nv + c - Nr;
!           pred[npred++] = ok ? Nv + ((a8 * (c - Nr) + b8 * (c2 - N2)) >> 8) : Nv + c2 - N2;
!         }
!       }
!     }
!     if (e->niv && !e->plein && ref < 0 && NC - e->kG >= 3 && k == e->kG) {   /* (niveau 1, 3 cœurs) 1re couleur : les pentes des deux autres canaux sur les lignes du dessus (ceux du pixel de gauche ne sont pas encore relus) */
!       ici kk, K;
!       for (kk = 1; kk <= 2; kk++) {
!         K = NC - kk;
!         /* sur la première ligne, « au-dessus » serait le pixel de gauche, pas encore relu pour ces canaux-là : valeur fixe (pentes nulles) */
!         { ici qN = y > 0 ? icPf(e, pp, in, x, y, 0, 1, K) : 128, qNW = y > 0 ? icPf(e, pp, in, x, y, 1, 1, K) : 128, qNE = y > 0 ? icPf(e, pp, in, x, y, -1, 1, K) : 128, qNN = y > 0 ? icPf(e, pp, in, x, y, 0, 2, K) : 128;
!           ici qNNW = y > 0 ? icPf(e, pp, in, x, y, 1, 2, K) : 128, qNNE = y > 0 ? icPf(e, pp, in, x, y, -1, 2, K) : 128, qNWW = y > 0 ? icPf(e, pp, in, x, y, 2, 1, K) : 128;
!           pred[npred++] = Wv + qN - qNW; pred[npred++] = (2 * Wv + qN - qNW + 1) >> 1;
!           pred[npred++] = Nv + qN - qNN; pred[npred++] = NWv + qN - qNNW; pred[npred++] = NEv + qN - qNNE;
!           pred[npred++] = Wv + qNE - qN; pred[npred++] = WWv + qN - qNWW; pred[npred++] = Wv + Nv - NWv + (qN - qNW) - (qNN - qNNW); }
!       }
!     }
!     if (e->niv && e->plein && ref < 0 && NC - e->kG >= 3 && k == e->kG) {   /* (niveau 1, taux maxi) 1re couleur : les deux autres canaux du pixel de gauche servent de référence (groupes A et B de paq8px, comme le codeur maximum) ; en mode 3 cœurs ces canaux ne sont pas encore relus */
!       ici K1 = NC - 1, K2 = NC - 2;
! #define BP(a, b, kk) icPf(e, pp, in, x, y, (a) + 1, (b), kk)
! #define GT(o, px, far) pred[npred++] = (o) + (px) - (far)
! #define GS(o, px, far) pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1
! #define GC(v) pred[npred++] = (v)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GT(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
!       GT((-3 * WWv + 8 * Wv + 2 * NEEv - NNEEv) / 6, p1, (-3 * WWp1 + 8 * Wp1 + 2 * NEEp1 - NNEEp1) / 6);
!       GT((WWv + 2 * NEEv - NNEEv + 1) >> 1, p1, (WWp1 + 2 * NEEp1 - NNEEp1 + 1) >> 1);
!       GT(Wv + Nv - NWv, p1, Wp1 + Np1 - NWp1); GT(Nv + NWv - NNWv, p1, Np1 + NWp1 - NNWp1); GT(Nv + NEv - NNEv, p1, Np1 + NEp1 - NNEp1);
!       GT(Nv + NNv - NNNv, p1, Np1 + NNp1 - NNNp1); GT(Wv + WWv - WWWv, p1, Wp1 + WWp1 - WWWp1); GT(Wv + NEEv - NEv, p1, Wp1 + NEEp1 - NEp1);
!       GT(2 * Nv - NNv, p1, 2 * Np1 - NNp1); GT(2 * Wv - WWv, p1, 2 * Wp1 - WWp1); GT(Wv + NEv - Nv, p1, Wp1 + NEp1 - Np1);
!       GT(NEv + NWv - NNv, p1, NEp1 + NWp1 - NNp1); GT(NWv + Wv - NWWv, p1, NWp1 + Wp1 - NWWp1);
!       GC(p2); GT(Nv, p2, Np2); GS(Nv, p2, Np2); GT(Wv, p2, Wp2); GS(Wv, p2, Wp2); GT(NEv, p2, NEp2); GT(NNv, p2, NNp2); GS(NWv, p2, NWp2);
!       GT(WWv, p2, WWp2); GS(NEv, p2, NNEEp2);
!       GT(Wv + Nv - NWv, p2, Wp2 + Np2 - NWp2); GT(Nv + NWv - NNWv, p2, Np2 + NWp2 - NNWp2); GT(Nv + NEv - NNEv, p2, Np2 + NEp2 - NNEp2);
!       GT(Wv + WWv - WWWv, p2, Wp2 + WWp2 - WWWp2); GT(2 * Nv - NNv, p2, 2 * Np2 - NNp2); GT(2 * Wv - WWv, p2, 2 * Wp2 - WWp2);
!       GT(2 * NWv - NNWWv, p2, 2 * NWp2 - NNWWp2); GT(2 * NEv - NNEEv, p2, 2 * NEp2 - NNEEp2);
! #undef BP
! #undef GT
! #undef GS
! #undef GC
!     }
!     if (e->niv && ref >= 0) {   /* (niveau 1) le bloc « x2 » du codeur maximum : prédicteurs portés par les canaux de référence */
! #define FR(dx, dy, kk) icPf(e, pp, in, x, y, dx, dy, kk)
!       ici c = pp[ref], Wr = FR(1, 0, ref), Nr = FR(0, 1, ref), NWr = FR(1, 1, ref), NEr = FR(-1, 1, ref), WWr = FR(2, 0, ref), NNr = FR(0, 2, ref);
!       ici NNNr = FR(0, 3, ref), WWWr = FR(3, 0, ref), NEEr = FR(-2, 1, ref), NNEEr = FR(-2, 2, ref), NWWr = FR(2, 1, ref);
! #define X2T(px, far, org) pred[npred++] = (org) + (px) - (far)
! #define X2S(px, far, org) pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1
!       X2S(c, NWr, NWv); X2S(c, NNEEr, NEv);
!       X2T(c, (-3 * WWr + 8 * Wr + (NEEr * 2 - NNEEr)) / 6, (-3 * WWv + 8 * Wv + (NEEv * 2 - NNEEv)) / 6);
!       X2T(c, (WWr + NEEr * 2 - NNEEr + 1) >> 1, (WWv + NEEv * 2 - NNEEv + 1) >> 1);
!       X2T(c, Nr + NNr - NNNr, Nv + NNv - NNNv); X2T(c, Wr + WWr - WWWr, Wv + WWv - WWWv); X2T(c, Wr + NEEr - NEr, Wv + NEEv - NEv);
!       X2T(c, NEr + NWr - NNr, NEv + NWv - NNv); X2T(c, NWr + Wr - NWWr, NWv + Wv - NWWv);
!       if (ref2 >= 0) {
!         ici c2 = pp[ref2], W2 = FR(1, 0, ref2), N2 = FR(0, 1, ref2), NW2 = FR(1, 1, ref2), WW2 = FR(2, 0, ref2), NN2 = FR(0, 2, ref2), NNEE2 = FR(-2, 2, ref2);
!         X2S(c2, N2, Nv); X2S(c2, W2, Wv); X2S(c2, NW2, NWv); X2T(c2, NN2, NNv); X2T(c2, WW2, WWv); X2T(c2, NW2, NWv); X2S(c2, NNEE2, NEv);
!         X2T(c2, 2 * N2 - NN2, 2 * Nv - NNv); X2T(c2, 2 * W2 - WW2, 2 * Wv - WWv);
!       }
! #undef X2T
! #undef X2S
! #undef FR
!     }
!     nhist = npred;   /* les prédicteurs 7 à nhist - 1 ont leurs histogrammes, et le pondéré (le dernier) */
!     { ici m; for (m = 0; m < ICNLM; m++) { icq s2 = 0; for (q = 0; q < ICNLN; q++) s2 += cs->nlw[m][q] * nlu[q]; nls[m] = s2; pred[npred++] = nlbase + (ici)(s2 >> 16); } }
!     for (q = 0; q < npred; q++) pred[q] = icclamp255(pred[q]);
!     /* erreurs moyennes de chaque prédicteur autour (W, N, NW, NE, WW, NN) */
!     {
!       icq rW = x > 0 ? icrow(e, x - 1, y) : -1, rN = y > 0 ? icrow(e, x, y - 1) : -1, rNW = (x > 0 && y > 0) ? icrow(e, x - 1, y - 1) : -1;
!       icq rNE = (y > 0 && x + 1 < W) ? icrow(e, x + 1, y - 1) : -1, rWW = x > 1 ? icrow(e, x - 2, y) : -1, rNN = y > 1 ? icrow(e, x, y - 2) : -1;
!       /* voisin absent : 32 (W : 2 x 32) ; sans la ligne du dessus, N, NW et NE ensemble 192 (48 chacun, N compté 2 fois) */
!       const icb *eW = rW >= 0 ? cs->perr + rW * ICNPMAX : e->R32, *eWW = rWW >= 0 ? cs->perr + rWW * ICNPMAX : e->R32;
!       const icb *eNN = rNN >= 0 ? cs->perr + rNN * ICNPMAX : e->R32, *eN = e->R48, *eNW = e->R48, *eNE = e->R48;
!       if (rN >= 0) {
!         eN = cs->perr + rN * ICNPMAX;
!         eNW = rNW >= 0 ? cs->perr + rNW * ICNPMAX : e->R32; eNE = rNE >= 0 ? cs->perr + rNE * ICNPMAX : e->R32;
!       }
!       for (q = 0; q < npred; q++) eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!       best = 0; for (q = 1; q < npred; q++) if (eavg[q] < eavg[best]) best = q;
!       {   /* prédicteur pondéré */
!         icq sw = 0, sp = 0;
!         for (q = 0; q < npred; q++) { icq w = e->INV2[eavg[q] > 255 ? 255 : eavg[q]]; sw += w; sp += w * pred[q]; }
!         pred[npred] = icclamp255((ici)((sp + sw / 2) / sw));
!         q = npred;
!         eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!         iw = npred;
!         npred++;
!       }
!       loss = 0;
!       loss += rW >= 0 ? cs->ploss[rW] : 64; loss += rN >= 0 ? cs->ploss[rN] : 64;
!       loss += rWW >= 0 ? cs->ploss[rWW] : 64; loss += rNN >= 0 ? cs->ploss[rNN] : 64;
!       loss += rNW >= 0 ? cs->ploss[rNW] : 64; loss += rNE >= 0 ? cs->ploss[rNE] : 64;
!     }
!     qL = icqlog(loss >> 3); if (qL > 15) qL = 15;
!     eab = eavg[best] > 31 ? 31 : eavg[best];
!     {   /* direction des contours la plus régulière (vertical, horizontal, deux diagonales) et son écart */
!       ici sv = (2 * icabs(Nv - (2 * NNv - NNNv)) + icabs(Wv - (2 * NWv - NNWv)) + icabs(NEv - (2 * NNEv - NNNEv))) / 4;
!       ici sh = (2 * icabs(Wv - (2 * WWv - WWWv)) + icabs(Nv - (2 * NWv - NWWv))) / 3;
!       ici sd1 = (2 * icabs(NWv - (2 * NNWWv - icPf(e, pp, in, x, y, 3, 3, k))) + icabs(Nv - (2 * NNWv - icPf(e, pp, in, x, y, 2, 3, k))) + icabs(Wv - (2 * NWWv - icPf(e, pp, in, x, y, 3, 2, k)))) / 4;
!       ici sd2 = (2 * icabs(NEv - (2 * NNEEv - icPf(e, pp, in, x, y, -3, 3, k))) + icabs(Nv - (2 * NNEv - NNNEEv)) + icabs(NEEv - (2 * NNEEEv - icPf(e, pp, in, x, y, -4, 3, k)))) / 4;
!       ici bd = 0, bs = sv; if (sh < bs) { bs = sh; bd = 1; } if (sd1 < bs) { bs = sd1; bd = 2; } if (sd2 < bs) { bs = sd2; bd = 3; }
!       dirq = bd * 8 + (bs == 0 ? 0 : bs < 2 ? 1 : bs < 4 ? 2 : bs < 8 ? 3 : bs < 16 ? 4 : bs < 32 ? 5 : bs < 64 ? 6 : 7);
!     }
!     act = icabs(Wv - NWv) + icabs(Nv - NWv) + icabs(Nv - NEv); qa = icqlog(act); if (qa > 7) qa = 7;
!     /* contextes hachés (cp : les canaux déjà codés de ce pixel ; wp : le pixel W, ses canaux jusqu'à celui-ci (les suivants ne sont
!        pas encore relus quand la relecture avance canal par canal) ; npp : le pixel N entier (sur la première ligne, où « N »
!        est le voisin de gauche : comme wp)) */
!     cur_prev = k > 0 ? pp[k - 1] : 0;
!     for (q = 0; q < k; q++) cp = cp * 257 + pp[q];
!     for (q = 0; q < NC; q++) { if (q <= k || e->plein) wp = wp * 257 + icPf(e, pp, in, x, y, 1, 0, q); if (q <= k || y > 0 || e->plein) npp = npp * 257 + icPf(e, pp, in, x, y, 0, 1, q); }
!     hc[0] = ichash(ck + 4, ichash(Wv | Nv << 8 | NEv << 16, NWv | WWv << 8 | NNv << 16));
!     hc[1] = ichash(ck + 5, ichash(wp, cp));
!     hc[2] = ichash(ck + 6, ichash(npp, cp));
!     hc[3] = ichash(ck + 7, ichash(ichash(wp, npp), cp));
!     hc[4] = ichash(ck + 8, NEv | NEEv << 8 | cp << 16);
!     hc[5] = ichash(ck + 10, (Wv >> 2) | (Nv >> 2) << 6 | (NWv >> 2) << 12 | (NEv >> 2) << 18 | qa << 24);
!     hc[6] = ichash(ck + 13, NNv | Nv << 8 | cp << 16);
!     hc[7] = ichash(ck + 14, WWv | Wv << 8 | cp << 16);
!     hc[8] = ichash(ck + 16, Nv | (icw)(cur_prev - icPf(e, pp, in, x, y, 0, 1, k > 0 ? k - 1 : k) + 256) << 8);
!     hc[9] = ichash(ck + 22, (pred[nplan] & 255) | (icw)qL << 8 | (icw)(ref >= 0) << 12);
!     hc[10] = ichash(ck + 40, cp);   /* les canaux déjà codés de ce pixel, seuls : la couleur */
!     for (q = 0; q < ICNCTX; q++) {   /* adresses des cases du demi-octet haut, préchargées tout de suite */
!       icw h7 = ichash(hc[q], 0x10000u), i7 = (h7 >> (32 - e->bbits)) & ~(icw)1;
!       hb7[q] = h7; __builtin_prefetch(&cs->BK[i7]); __builtin_prefetch(&cs->BK[i7 + 1]);
!     }
!     /* histogrammes des écarts : jusqu'à deux par prédicteur, « A » choisi par son erreur moyenne autour, « B » par le coût
!        récent (premier canal) ou par la surprise du canal de référence ; lesquels : ichcl */
!     nh = 0;
!     {
!       ici cb = ref >= 0 ? rq * 2 + (qL >= 8) : qL;
!       for (q = 7; q < npred; q++) {
!         ici cl = ichcl(q, nplan, nhist, iw, ref), ea, lo;
!         if (cl == 0) continue;
!         ea = eavg[q] > 31 ? 31 : eavg[q]; lo = (hq ? 384 : 447) - pred[q];          /* format 5 : 191 - pred, positif ; format 6 : 128 - pred, positif */
!         h.off[nh] = hq ? (ea * ICNPMAX + q) * 64 : (q * 32 + ea) * 256; h.lo[nh] = lo; nh++;
!         if (cl == 2) { h.off[nh] = hq ? ((32 + cb) * ICNPMAX + q) * 64 : (ICNPMAX * 32 + q * 16 + cb) * 256; h.lo[nh] = lo; nh++; }
!       }
!     }
!     h.nh = nh; h.nh16 = (nh + 15) & ~15;
!     for (q = nh; q < h.nh16; q++) { h.off[q] = 0; h.lo[q] = 0; h.T[q] = 0; h.Glo[q] = 0; h.Ghi[q] = 0; h.Gm[q] = 0; }
!     if (!hq) ichist_debut(cs->rm, &h); else if (simd) ichq_debut_a(cs->rm, &h); else ichq_debut(e->HT, cs->rm, &h);
!     nv = (32 + nh + 13 + 15) & ~15;
!     mv = mp ? e->px[((icq)mp - 1) * NC + k] : -1;
!     mst = (mlen + 1) * 32; if (mst > 2047) mst = 2047;
!     /* 12 prédictions données aussi telles quelles (leur bit, si le préfixe est le leur) */
!     dirv[0] = (short)(Wv | 256); dirv[1] = (short)(Nv | 256); dirv[2] = (short)(pred[4] | 256); dirv[3] = (short)(pred[6] | 256); dirv[4] = (short)(pred[best] | 256); dirv[5] = (short)(pred[nplan] | 256);
!     dirv[6] = (short)(pred[iw - 3] | 256); dirv[7] = (short)(pred[iw - 2] | 256); dirv[8] = (short)(pred[iw - 1] | 256); dirv[9] = (short)(pred[iw] | 256); dirv[10] = (short)(pred[5] | 256); dirv[11] = (short)(pred[2] | 256);
!     dirv[12] = 0; dirv[13] = 0; dirv[14] = 0; dirv[15] = 0;
!     v = e->dec ? 0 : pp[k];
!     const ici niv = e->niv; ici dv3 = e->W >> 9, dv19 = e->W >> 8, o1 = ref >= 0 ? e->px[pi * NC + ref] : 0, o2 = ref2 >= 0 ? e->px[pi * NC + ref2] : 0;
!     if (dv3 < 3) dv3 = 3; if (dv19 < 19) dv19 = 19;
!     c0 = 1;
!     for (j = 7; j >= 0; j--) {
!       short xin[ICNIN + 16] __attribute__((aligned(32))); ici n, bit, c, part, range = 1 << j, set[ICNMX], d[ICNMX], e16[ICNMX], xf[16] __attribute__((aligned(32))), df, df2, df3, sf1, sf2, sf3, pfin, m, want;
!       icw *s[ICNCTX], sv[16] __attribute__((aligned(32))), sn2[16] __attribute__((aligned(32))); short *wp8[ICNMX];
!       /* les jeux de poids de cette décision, préchargés pendant le calcul des entrées */
!       set[0] = ((7 - j) * 8 + qa) * 3 + flst; set[1] = (7 - j) * 8 + (qL >> 1); set[2] = c0; set[3] = best;
!       {   /* position dans le bloc 8 x 8, accord du préfixe avec 4 prédicteurs simples, erreur du meilleur, direction */
!         ici pv1 = pred[5] | 256, pv2 = pred[4] | 256, pv3 = pred[9] | 256, pv4 = pred[8] | 256;
!         set[4] = (x & 7) << 3 | (y & 7);
!         set[5] = ((7 - j) * 2 + ((pv1 >> (j + 1)) == c0)) * 8 + ((pv2 >> (j + 1)) == c0) * 4 + ((pv3 >> (j + 1)) == c0) * 2 + ((pv4 >> (j + 1)) == c0);
!         set[6] = eab * 8 + (7 - j);
!         set[7] = dirq * 4 + (j >= 7 ? 0 : j >= 6 ? 1 : j >= 3 ? 2 : 3);
!       }
!       for (m = 0; m < ICNMX; m++) { const char *wq = (const char *)(cs->mx[m].ws + set[m] * ICNIN); wp8[m] = (short *)wq; for (c = 0; c < 2 * nv; c += 64) __builtin_prefetch(wq + c); }
!       ici set2[8], d2[8], e16b[8], xg[32] __attribute__((aligned(32))); short *wp8b[8];
!       if (niv) {   /* (niveau 1) 8 grands mélangeurs de plus : colonne (2 pas), diagonale, canaux déjà codés du pixel, (qL, qa), (erreur, qL), meilleur prédicteur, ligne dans le bloc */
!         ici bp4 = j == 7 ? 0 : j >= 5 ? 1 : j >= 3 ? 2 : 3;
!         set2[0] = (x / dv3) & 511; set2[1] = (x / dv19) & 255; set2[2] = ((x + y) >> 5) & 255; set2[3] = ((o1 >> 5) * 8 + (o2 >> 5)) * 4 + ((7 - j) >> 1);
!         set2[4] = (qL * 8 + qa) * 4 + bp4; set2[5] = (eab * 16 + qL) * 2 + (j == 7); set2[6] = best * 4 + bp4; set2[7] = (7 - j) * 8 + (y & 7);
!         for (m = 0; m < 8; m++) { const char *wq = (const char *)(cs->mx2[m].ws + set2[m] * ICNIN); wp8b[m] = (short *)wq; for (c = 0; c < 2 * nv; c += 64) __builtin_prefetch(wq + c); }
!       }
!       if (j == 7) { for (c = 0; c < ICNCTX; c++) bk[c] = icbuck(e, cs->BK, hb7[c]); }
!       else if (j == 4) {   /* les cases du demi-octet bas : leurs deux adresses possibles (bit 4 : 0 ou 1), préchargées une décision avant */
!         ici b2;
!         for (b2 = 0; b2 < 2; b2++) for (c = 0; c < ICNCTX; c++) { icw h3 = ichash(hc[c], (icw)(c0 * 2 + b2)), i3 = (h3 >> (32 - e->bbits)) & ~(icw)1; hb3[b2][c] = h3; __builtin_prefetch(&cs->BK[i3]); __builtin_prefetch(&cs->BK[i3 + 1]); }
!       }
!       else if (j == 3) { for (c = 0; c < ICNCTX; c++) bk[c] = icbuck(e, cs->BK, hb3[c0 & 1][c]); }
!       part = j >= 4 ? c0 : (1 << (3 - j)) | (c0 & ((1 << (3 - j)) - 1));
!       for (c = 0; c < ICNCTX; c++) s[c] = &bk[c]->s[part - 1];   /* les cases de cette décision */
!       iccases_lire(e, s, sv, xin, simd);
!       { const icv16s zero = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}; *(icv16s *)(xin + nv - 16) = zero; }
!       if (hq) { if (simd) ichq_bit_a(cs->rm, &h, range, xin + 32); else ichq_bit(e->HT, cs->rm, &h, range, xin + 32); }
!       else if (simd) ichist_bit_a(cs->rm, &h, range, xin + 32); else ichist_bit(cs->rm, &h, range, xin + 32);
!       n = 32 + nh;
!       { icv16s pv = *(const icv16s *)dirv; *(icv16su *)(xin + n) = (icv16su)(((pv >> (j + 1)) == (short)c0) & ((((pv >> j) & 1) << 10) - 512)); }
!       if (e->plein) xin[n + 11] = (short)((mv >= 0 && ((mv | 256) >> (j + 1)) == c0) ? (((mv >> j) & 1) ? mst : -mst) : 0);   /* la correspondance (à la place de la 12e prédiction directe) */
!       xin[n + 12] = 256;
!       icmix8_dot(wp8, xin, nv, d, simd);
!       for (m = 0; m < ICNMX; m++) xf[m] = d[m];
!       xf[8] = 0; xf[9] = 0; xf[10] = 256; xf[11] = 0; xf[12] = 0; xf[13] = 0; xf[14] = 0; xf[15] = 0;
!       sf1 = (7 - j) * 3 + flst; sf2 = qL * 8 + (7 - j); sf3 = c0;
!       if (niv) {
!         icmix8_dot(wp8b, xin, nv, d2, simd);
!         for (m = 0; m < 8; m++) { xg[m] = d[m]; xg[8 + m] = d2[m]; }
!         xg[16] = 256; for (m = 17; m < 32; m++) xg[m] = 0;
!         df = icmixg_dot(&cs->nf, xg, sf1); df2 = icmixg_dot(&cs->nf2, xg, sf2); df3 = icmixg_dot(&cs->nf3, xg, sf3);
!       } else {
!       df = icmixf_dot(&cs->mf, xf, sf1); df2 = icmixf_dot(&cs->mf2, xf, sf2); df3 = icmixf_dot(&cs->mf3, xf, sf3);
!       }
!       pfin = icsquash(e, (df + df2 + df3) * 21845 >> 16);
!       if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!       want = (v >> j) & 1;
!       bit = iccode(&cs->cd, pfin, want);
!       cost += e->COUT[(bit ? pfin : 65536 - pfin) >> 4];
!       for (m = 0; m < ICNMX; m++) {   /* l'erreur de chaque grand mélangeur, avec son élan (plus fort au début) */
!         icw *cn = &cs->mx[m].cnt[set[m]], cc = *cn; ici err = (bit << 16) - icsquash(e, d[m]);
!         if (cc < 65535) *cn = cc + 1;
!         e16[m] = ((err * e->LR[cc >> 6]) >> 8) >> 4;
!       }
!       icmix8_upd(wp8, xin, nv, e16, simd);
!       if (niv) {
!         for (m = 0; m < 8; m++) { icw *cn = &cs->mx2[m].cnt[set2[m]], cc = *cn; ici err = (bit << 16) - icsquash(e, d2[m]); if (cc < 65535) *cn = cc + 1; e16b[m] = ((err * e->LR[cc >> 6]) >> 8) >> 4; }
!         icmix8_upd(wp8b, xin, nv, e16b, simd);
!         icmixg_upd(&cs->nf, xg, sf1, (bit << 16) - icsquash(e, df)); icmixg_upd(&cs->nf2, xg, sf2, (bit << 16) - icsquash(e, df2)); icmixg_upd(&cs->nf3, xg, sf3, (bit << 16) - icsquash(e, df3));
!       } else {
!       icmixf_upd(&cs->mf, xf, sf1, (bit << 16) - icsquash(e, df)); icmixf_upd(&cs->mf2, xf, sf2, (bit << 16) - icsquash(e, df2)); icmixf_upd(&cs->mf3, xf, sf3, (bit << 16) - icsquash(e, df3));
!       }
!       iccases_maj(e, sv, sn2, bit);   /* les cases : chacune depuis ce qui a été lu (deux contextes sur la même case : la dernière écrite reste) */
!       for (c = 0; c < ICNCTX; c++) *s[c] = sn2[c];
!       if (simd) ichist_suite_a(&h, range, bit); else ichist_suite(&h, range, bit);
!       c0 = c0 * 2 + bit;
!     }
!     v = c0 - 256;
!     if (e->dec) e->px[pi * NC + k] = (icb)v;
!     /* mises à jour par pixel */
!     {
!       ici nrm = 64, inv, m;
!       for (q = 0; q < ICNLN; q++) nrm += nlu[q] * nlu[q];
!       inv = (1 << 30) / nrm;
!       for (m = 0; m < ICNLM; m++) {
!         icq er = (icq)(v - nlbase) * 65536 - nls[m], g = (er * inv) >> 14;
!         for (q = 0; q < ICNLN; q++) cs->nlw[m][q] += ((g * nlu[q]) >> 16) >> (2 + 2 * m);
!       }
!     }
!     for (q = 0; q < npred; q++) cs->perr[ri * ICNPMAX + q] = (icb)icabs(v - pred[q]);
!     {
!       ici i = 0;
!       for (q = 7; q < npred; q++) {
!         ici cl = ichcl(q, nplan, nhist, iw, ref);
!         if (cl == 0) continue;
!         if (hq) { ichq_upd(e->HT, cs->rm + h.off[i++], v, pred[q]); if (cl == 2) ichq_upd(e->HT, cs->rm + h.off[i++], v, pred[q]); }
!         else { icrm_upd(cs->rm + h.off[i++], v, pred[q]); if (cl == 2) icrm_upd(cs->rm + h.off[i++], v, pred[q]); }
!       }
!     }
!     { ici c16 = cost >> 4; cs->ploss[ri] = (ich)(c16 > 65535 ? 65535 : c16); }
!   }
! }
! /* ---------- les rôles ---------- */
! /* fin d'une ligne d'un flux : la place écrite, pour le suivi */
! inline __attribute__((always_inline)) void icpublier(struct iccod *c) { if (c->pub && !c->dec && !c->err && c->nout <= c->maxout) __atomic_store_n(c->pub, c->nout, __ATOMIC_RELEASE); }
! inline __attribute__((always_inline)) ici icarret(struct icetat *e) { return (e->stop && __atomic_load_n(e->stop, __ATOMIC_RELAXED)) || __atomic_load_n(&e->echec, __ATOMIC_ACQUIRE); }
! inline __attribute__((always_inline)) void icavance(struct icetat *e) { icq n = __atomic_add_fetch(&e->nlig, 1, __ATOMIC_RELAXED); if (e->prog) __atomic_store_n(e->prog, n / e->NC, __ATOMIC_RELAXED); }
! /* le codeur d'un flux : le début (décodage : les 4 premiers octets) et la fin (codage : les 4 derniers) */
! void iccod_debut(struct iccod *c) { ici i; if (c->dec) for (i = 0; i < 4; i++) { if (c->pin >= c->nvu) icsuivre(c); c->x = (c->x << 8) | (c->pin < c->nin ? c->in[c->pin] : 0); c->pin++; } }
! void iccod_fin(struct iccod *c) {
!   ici i;
!   if (c->dec) { if (c->pin > c->nin + 4) c->err = 1; return; }
!   { ici nb; icw v = c->x1;
!     for (nb = 1; nb < 4; nb++) { icw m = 0xFFFFFFFFu >> (8 * nb), t = (c->x1 + m) & ~m; if (t >= c->x1 && t <= c->x2) { v = t; break; } }
!     if (v == 0) nb = 0;
!     for (i = 0; i < nb; i++) { if (c->nout < c->maxout) c->out[c->nout] = (icb)(v >> 24); else c->err = 1; c->nout++; v <<= 8; } }
!   if (c->pub) __atomic_store_n(c->pub, c->err ? ICECHEC : -1 - c->nout, __ATOMIC_RELEASE);
! }
! /* codage : le rôle « pixel » (les décisions de toute l'image), et un rôle par canal ; tous les pixels sont connus, donc
!    chaque rôle va à son rythme sur son fil (un canal attend seulement que les décisions de sa ligne soient prises) */
! inline __attribute__((always_inline)) void icrole_pix_g(struct icetat *e, const ici simd) {
!   ici x, y;
!   for (y = 0; y < e->H; y++) {
!     if (icarret(e) || e->ps.cd.err) { e->ps.cd.err = 1; break; }
!     for (x = 0; x < e->W; x++) { if (e->plein) { icpix_avp(e, x, y); icpix_ap(e, x, y); } else icpix_av(e, x, y); }
!     icpublier(&e->ps.cd);
!     __atomic_store_n(&e->plig, (icq)y + 1, __ATOMIC_RELEASE);
!   }
!   iccod_fin(&e->ps.cd);
! }
! inline __attribute__((always_inline)) void icrole_canal_g(struct icetat *e, struct iccanal *cs, const ici simd, const ici hq) {
!   ici x, y, n;
!   for (y = 0; y < e->H; y++) {
!     n = 0;
!     while (__atomic_load_n(&e->plig, __ATOMIC_ACQUIRE) <= y && !icarret(e)) icattente(&n);
!     if (icarret(e) || cs->cd.err) { cs->cd.err = 1; break; }
!     for (x = 0; x < e->W; x++) iccanal_px(e, cs, x, y, simd, hq);
!     icpublier(&cs->cd);
!     icavance(e);
!   }
!   iccod_fin(&cs->cd);
! }
! /* relecture : un rôle par groupe de canaux qui se suivent dans l'ordre de codage, chacun sur son fil ; les groupes avancent
!    ensemble, décalés. Le groupe g attend que le groupe g - 1 ait fini le pixel en cours (il lui faut ses canaux ; le premier
!    groupe relit aussi la décision de l'étage « pixel »). Le premier groupe attend que le dernier ait fini la ligne du dessus
!    jusqu'au pixel suivant (il lui faut les pixels entiers du dessus). Chaque groupe dit où il en est tous les 8 pixels, à
!    chaque fin de ligne, et avant d'attendre. Un seul groupe : tout à la suite, sans attente. */
! inline __attribute__((always_inline)) void icrole_dec_g(struct icetat *e, ici g, const ici simd, const ici hq) {
!   ici k0 = e->gdeb[g], k1 = e->gdeb[g + 1], ng = e->ng, W = e->W, x, y, k, n, err = 0; icq vu = 0, vd = 0, pi;
!   if (g == 0) iccod_debut(&e->ps.cd);
!   for (k = k0; k < k1; k++) iccod_debut(&e->ca[k].cd);
!   for (y = 0; y < e->H && !err; y++) {
!     for (x = 0; x < W; x++) {
!       pi = (icq)y * W + x;
!       if (g > 0 && vu <= pi) {
!         __atomic_store_n(&e->pos[g].v, pi, __ATOMIC_RELEASE);
!         n = 0; while ((vu = __atomic_load_n(&e->pos[g - 1].v, __ATOMIC_ACQUIRE)) <= pi) { if (icarret(e)) { err = 1; break; } icattente(&n); }
!         if (err) break;
!       }
!       if (g == 0 && ng > 1 && y > 0) {
!         icq besoin = (icq)(y - 1) * W + (x + 2 < W ? x + 2 : W);
!         if (vd < besoin) {
!           __atomic_store_n(&e->pos[0].v, pi, __ATOMIC_RELEASE);
!           n = 0; while ((vd = __atomic_load_n(&e->pos[ng - 1].v, __ATOMIC_ACQUIRE)) < besoin) { if (icarret(e)) { err = 1; break; } icattente(&n); }
!           if (err) break;
!         }
!       }
!       if (g == 0) { if (e->plein) icpix_avp(e, x, y); else icpix_av(e, x, y); }
!       for (k = k0; k < k1; k++) iccanal_px(e, &e->ca[k], x, y, simd, hq);
!       if (e->plein) icpix_ap(e, x, y);
!       if ((x & 7) == 7) __atomic_store_n(&e->pos[g].v, pi + 1, __ATOMIC_RELEASE);
!     }
!     if (err) break;
!     __atomic_store_n(&e->pos[g].v, (icq)(y + 1) * W, __ATOMIC_RELEASE);
!     if (g == 0) err |= e->ps.cd.err;
!     for (k = k0; k < k1; k++) err |= e->ca[k].cd.err;
!     if (icarret(e)) err = 1;
!     if (g == ng - 1 && e->prog) __atomic_store_n(e->prog, (icq)y + 1, __ATOMIC_RELAXED);
!   }
!   if (err) { e->ca[k0].cd.err = 1; __atomic_store_n(&e->echec, 1, __ATOMIC_RELEASE); }   /* les autres groupes s'arrêtent aussi */
!   if (g == 0) iccod_fin(&e->ps.cd);
!   for (k = k0; k < k1; k++) iccod_fin(&e->ca[k].cd);
! }
! void icrole1(struct icetat *e, ici r) { if (e->dec) { if (e->anc) icrole_dec_g(e, r, 0, 0); else icrole_dec_g(e, r, 0, 1); } else if (r == 0) icrole_pix_g(e, 0); else if (e->anc) icrole_canal_g(e, &e->ca[r - 1], 0, 0); else icrole_canal_g(e, &e->ca[r - 1], 0, 1); }
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! __attribute__((target("avx2"))) void icrole2(struct icetat *e, ici r) { if (e->dec) { if (e->anc) icrole_dec_g(e, r, 1, 0); else icrole_dec_g(e, r, 1, 1); } else if (r == 0) icrole_pix_g(e, 1); else if (e->anc) icrole_canal_g(e, &e->ca[r - 1], 1, 0); else icrole_canal_g(e, &e->ca[r - 1], 1, 1); }
! ici icavx2(void) {
!   unsigned int a, b, c, d, lo, hi; ici ok = 0;
!   __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(0), "c"(0));
!   if (a >= 7) {
!     __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(1), "c"(0));
!     if ((c & (1u << 27)) && (c & (1u << 28))) {
!       __asm__ volatile ("xgetbv" : "=a"(lo), "=d"(hi) : "c"(0));
!       if ((lo & 6) == 6) { __asm__ volatile ("cpuid" : "=a"(a), "=b"(b), "=c"(c), "=d"(d) : "a"(7), "c"(0)); if (b & (1u << 5)) ok = 1; }
!     }
!   }
!   return ok;
! }
! #else
! void icrole2(struct icetat *e, ici r) { icrole1(e, r); }
! ici icavx2(void) { return 0; }
! #endif
! /* un fil de travail. Codage : il prend les rôles libres l'un après l'autre (ils sont indépendants). Relecture : il prend un
!    groupe, un seul (les groupes avancent ensemble : il faut autant de fils que de groupes, voir op 2). */
! void icfil(struct icetat *e) {
!   for (;;) {
!     icq r = __atomic_fetch_add(&e->role, 1, __ATOMIC_ACQ_REL); ici k, err = 0;
!     if (r >= e->nroles) break;
!     if (e->avx2) icrole2(e, (ici)r); else icrole1(e, (ici)r);
!     if (e->dec) { if (r == 0) err = e->ps.cd.err; for (k = e->gdeb[r]; k < e->gdeb[r + 1]; k++) err |= e->ca[k].cd.err; }
!     else err = r == 0 ? e->ps.cd.err : e->ca[r - 1].cd.err;
!     if (err) __atomic_store_n(&e->echec, 1, __ATOMIC_RELEASE);
!     __atomic_add_fetch(&e->finis, 1, __ATOMIC_ACQ_REL);
!     if (e->dec) break;
!   }
! }
! /* ---------- mémoire de travail ---------- */
! char *icprend(char **p, icq n) { char *r = *p; *p += (n + 63) & ~(icq)63; return r; }
! void icmixer16_part(char **p, icmixer *m, ici nsets, ici w0) {
!   ici i;
!   m->n = ICNIN; m->nsets = nsets; m->sh = 0; m->w = 0;
!   m->ws = (short *)icprend(p, (icq)ICNIN * nsets * 2);
!   m->cnt = (icw *)icprend(p, (icq)nsets * 4);
!   for (i = 0; i < ICNIN * nsets; i++) m->ws[i] = (short)w0;
!   for (i = 0; i < nsets; i++) m->cnt[i] = 0;
! }
! void icmixer_part(char **p, icmixer *m, ici n, ici nsets, ici sh, ici w0) {
!   ici i;
!   m->n = n; m->nsets = nsets; m->sh = sh; m->ws = 0; m->cnt = 0;
!   m->w = (ici *)icprend(p, (icq)n * nsets * 4);
!   for (i = 0; i < n * nsets; i++) m->w[i] = w0;
! }
! /* mélangeur final : 16 poids par jeu, les 11 premiers servent */
! void icmixerf_part(char **p, icmixer *m, ici nsets, ici w0) {
!   ici i;
!   m->n = 16; m->nsets = nsets; m->sh = 17; m->ws = 0; m->cnt = 0;
!   m->w = (ici *)icprend(p, (icq)16 * nsets * 4);
!   for (i = 0; i < 16 * nsets; i++) m->w[i] = (i & 15) < 11 ? w0 : 0;
! }
! void icmixerg_part(char **p, icmixer *m, ici nsets, ici w0) {
!   ici i;
!   m->n = 32; m->nsets = nsets; m->sh = 17; m->ws = 0; m->cnt = 0;
!   m->w = (ici *)icprend(p, (icq)32 * nsets * 4);
!   for (i = 0; i < 32 * nsets; i++) m->w[i] = (i & 31) < 17 ? w0 : 0;
! }
! void icapm_part(struct icetat *e, char **p, icapm *a, ici n) {
!   ici c, j;
!   a->t = (ich *)icprend(p, (icq)n * 33 * 2);
!   for (c = 0; c < n; c++) for (j = 0; j < 33; j++) a->t[c * 33 + j] = (ich)icsquash(e, (j - 16) * 256);
! }
! ici iclog2(icq v) { ici b = 0; while (((icq)1 << b) < v && b < 40) b++; return b; }
! /* tailles des tables selon l'image (bmax : la plus grande table des contextes d'un canal, en bits) */
! void ictailles(ici W, ici H, ici bmax, ici *bb, ici *tb, ici *mb) {
!   icq np = (icq)W * H;
!   *bb = iclog2(np * 8); if (*bb < 14) *bb = 14; if (*bb > bmax) *bb = bmax;
!   *tb = iclog2(np * 12); if (*tb < 12) *tb = 12; if (*tb > ICTBITS) *tb = ICTBITS;
!   *mb = iclog2(np * 2); if (*mb < 10) *mb = 10; if (*mb > ICMTB) *mb = ICMTB;
! }
! /* nombre de jeux de poids des 8 grands mélangeurs d'un canal */
! enum { ICJEUX2 = 512 + 256 + 256 + 256 + 512 + 1024 + ICNPMAX * 4 + 64 };
! enum { ICJEUX = 8 * 8 * 3 + 8 * 8 + 256 + ICNPMAX + 64 + 8 * 16 + 32 * 8 + 32 * 4 };
! /* place d'un flux pendant le codage (0 : l'étage « pixel » ; ensuite : un canal) */
! icq iccapflux(ici W, ici H, ici s) { icq np = (icq)W * H; return s == 0 ? np * 2 + 4096 : np + np / 32 + 4096; }
! icq ictaille(ici W, ici H, ici NC, ici codage, ici bmax) {
!   icq np = (icq)W * H, t = sizeof(struct icetat) + 128; ici bb, tb, mb, k;
!   ictailles(W, H, bmax, &bb, &tb, &mb);
!   t += np * NC + 64 + np + 64 + np + 64 + np * 4 + 64 + ((icq)1 << mb) * 4 + 64;           /* px, pflag, pmlen, pmatch, MT2 */
!   t += 16 * 4 * 1024 + 64 + 2 * 33 * (3 * 81 * 4) + 64;                                     /* l'étage « pixel » complet */
!   t += ((icq)1 << tb) * 4 + 64 + 12 * 4 * 512 + 64 + 2 * 33 * (2 * 81 * 4) + 64;           /* l'étage « pixel » */
!   for (k = 0; k < NC; k++) {
!     t += ((icq)1 << bb) * 64 + 64 + (icq)ICNPMAX * 48 * 512 + 128 + (icq)3 * W * ICNPMAX + 64 + (icq)3 * W * 2 + 64;
!     t += (icq)(ICNIN * 2 + 4) * ICJEUX + 64 * 16;
!     t += (icq)(16 * 4) * (8 * 3 + 16 * 8 + 256) + 64 * 3;
!     t += (icq)(ICNIN * 2 + 4) * ICJEUX2 + 64 * 16 + (icq)(32 * 4) * (8 * 3 + 16 * 8 + 256) + 64 * 3;   /* (niveau 1) */
!   }
!   if (codage) { t += iccapflux(W, H, 0) + 64; for (k = 0; k < NC; k++) t += iccapflux(W, H, 1) + 64; }
!   return t + 64 * 64;
! }
! /* l'ordre de codage des canaux : la transparence d'abord (s'il y en a), puis les trois couleurs dans l'un des 6 ordres
!    (0 : V, R, B ; 1 : V, B, R ; 2 : R, V, B ; 3 : R, B, V ; 4 : B, V, R ; 5 : B, R, V) ; en mémoire : (gris | R, V, B), puis A */
! void icordre(struct icetat *e, ici NC, ici ordre) {
!   static const ici perm[6][3] = {{1, 0, 2}, {1, 2, 0}, {0, 1, 2}, {0, 2, 1}, {2, 1, 0}, {2, 0, 1}};
!   ici i;
!   if (ordre < 0 || ordre > 5 || NC < 3) ordre = 0;
!   e->ordre = ordre;
!   e->kA = (NC == 4 || NC == 2) ? 0 : -1; e->kG = e->kA >= 0 ? 1 : 0;
!   if (NC == 1) e->ord[0] = 0;
!   else if (NC == 2) { e->ord[0] = 1; e->ord[1] = 0; }
!   else if (NC == 3) { for (i = 0; i < 3; i++) e->ord[i] = perm[ordre][i]; }
!   else { e->ord[0] = 3; for (i = 0; i < 3; i++) e->ord[1 + i] = perm[ordre][i]; }
! }
! /* prépare tout (la mémoire doit suffire : ictaille) ; renvoie 0 sinon. nfils (relecture) : le nombre de fils qui appelleront
!    op 3 : les canaux sont répartis en autant de groupes (un seul fil : un groupe, tout à la suite) */
! ici icprepare(struct icetat *e, char *mem, icq taille, ici W, ici H, ici NC, icb *px, ici dec, ici ordre, ici bmax, ici nfils) {
!   char *p = mem, *fin = mem + taille; icq i, n, np = (icq)W * H;
!   ici k, q, m, s, g;
!   if (ictaille(W, H, NC, !dec, bmax) > taille + (icq)sizeof(struct icetat) + 128) return 0;
!   e->W = W; e->H = H; e->NC = NC; e->upx = px; e->dec = dec; e->nfl = NC + 1;
!   icordre(e, NC, ordre & 7); e->plein = (ordre >> 3) & 1; e->niv = (ordre >> 4) & 1; e->anc = (ordre >> 5) & 1; ichq_table(e->HT);     /* plein : contextes entiers, relecture sur un seul coeur */
!   if (e->plein) nfils = 1;
!   /* les groupes de la relecture : les couleurs réparties (les premiers groupes prennent le reste) ; la transparence va avec
!      la première couleur (l'étage « pixel », relu par le premier groupe, regarde les deux) */
!   { ici ncoul = NC - e->kG; e->ng = nfils < 1 ? 1 : nfils > ncoul ? ncoul : nfils;
!     e->gdeb[0] = 0; for (g = 0; g < e->ng; g++) e->gdeb[g + 1] = (g == 0 ? e->kG : e->gdeb[g]) + ncoul / e->ng + (g < ncoul % e->ng); }
!   e->nroles = dec ? e->ng : NC + 1;
!   e->role = 0; e->nlig = 0; e->echec = 0; e->finis = 0; e->plig = 0; e->suivi = 0; e->prog = 0; e->stop = 0;
!   for (g = 0; g < 4; g++) e->pos[g].v = 0;
!   ictables(e);
!   ictailles(W, H, bmax, &e->bbits, &e->tbits, &e->mtb);
!   e->px = (icb *)icprend(&p, np * NC); e->pflag = (icb *)icprend(&p, np); e->pmlen = (icb *)icprend(&p, np); e->pmatch = (icw *)icprend(&p, np * 4);
!   e->ps.MT2 = (icw *)icprend(&p, ((icq)1 << e->mtb) * 4); n = (icq)1 << e->mtb; for (i = 0; i < n; i++) e->ps.MT2[i] = 0;
!   e->ps.mpos = 0; e->ps.mlen = 0; e->ps.mact = 0; e->ps.ph = 0; e->ps.gval = 0;
!   for (i = 0; i < 3 * 64 * 5; i++) { e->ps.gs[i][0] = 0; e->ps.gs[i][1] = 0; }
!   e->ps.T = (icslot *)icprend(&p, ((icq)1 << e->tbits) * 4);
!   n = (icq)1 << e->tbits; for (i = 0; i < n; i++) ((icw *)e->ps.T)[i] = 0;
!   for (i = 0; i < np; i++) { e->pflag[i] = 0; e->pmlen[i] = 0; e->pmatch[i] = 0; }
!   icmixer_part(&p, &e->ps.mfl, 12, 2 * 64 * 4, 14, 1 << 14);
!   icmixer_part(&p, &e->ps.mfp, 15, 3 * 64 * 5, 14, 1 << 14);
!   icapm_part(e, &p, &e->ps.afl, 2 * 81 * 4);
!   icapm_part(e, &p, &e->ps.afp, 3 * 81 * 4);
!   e->ps.runW = 0; e->ps.refW = e->ps.refWW = -1;
!   for (k = 0; k < NC; k++) {
!     struct iccanal *c = &e->ca[k];
!     c->k = k;
!     c->BK = (icbucket *)icprend(&p, ((icq)1 << e->bbits) * 64); n = ((icq)1 << e->bbits) * 16; for (i = 0; i < n; i++) ((icw *)c->BK)[i] = 0;
!     c->rm = (ich *)icprend(&p, (icq)ICNPMAX * 48 * 512 + 64);
!     n = (icq)ICNPMAX * 48 * 256 + 32; for (i = 0; i < n; i++) c->rm[i] = 0;
!     c->perr = (icb *)icprend(&p, (icq)3 * W * ICNPMAX); c->ploss = (ich *)icprend(&p, (icq)3 * W * 2);
!     n = (icq)3 * W * ICNPMAX; for (i = 0; i < n; i++) c->perr[i] = 0;
!     n = (icq)3 * W; for (i = 0; i < n; i++) c->ploss[i] = 0;
!     icmixer16_part(&p, &c->mx[0], 8 * 8 * 3, 512);
!     icmixer16_part(&p, &c->mx[1], 8 * 8, 512);
!     icmixer16_part(&p, &c->mx[2], 256, 512);
!     icmixer16_part(&p, &c->mx[3], ICNPMAX, 512);
!     icmixer16_part(&p, &c->mx[4], 64, 512);
!     icmixer16_part(&p, &c->mx[5], 8 * 16, 512);
!     icmixer16_part(&p, &c->mx[6], 32 * 8, 512);
!     icmixer16_part(&p, &c->mx[7], 32 * 4, 512);
!     icmixerf_part(&p, &c->mf, 8 * 3, 1 << 12);
!     icmixerf_part(&p, &c->mf2, 16 * 8, 1 << 12);
!     icmixerf_part(&p, &c->mf3, 256, 1 << 12);
!     icmixer16_part(&p, &c->mx2[0], 512, 512); icmixer16_part(&p, &c->mx2[1], 256, 512); icmixer16_part(&p, &c->mx2[2], 256, 512); icmixer16_part(&p, &c->mx2[3], 256, 512);
!     icmixer16_part(&p, &c->mx2[4], 512, 512); icmixer16_part(&p, &c->mx2[5], 1024, 512); icmixer16_part(&p, &c->mx2[6], ICNPMAX * 4, 512); icmixer16_part(&p, &c->mx2[7], 64, 512);
!     icmixerg_part(&p, &c->nf, 8 * 3, 1 << 11); icmixerg_part(&p, &c->nf2, 16 * 8, 1 << 11); icmixerg_part(&p, &c->nf3, 256, 1 << 11);
!     for (m = 0; m < ICNLM; m++) for (q = 0; q < ICNLN; q++) c->nlw[m][q] = 0;
!   }
!   for (s = 0; s < e->nfl; s++) {
!     struct iccod *c = s == 0 ? &e->ps.cd : &e->ca[s - 1].cd;
!     c->x1 = 0; c->x2 = 0xFFFFFFFFu; c->x = 0; c->err = 0; c->nout = 0; c->pin = 0; c->dec = dec; c->pub = 0; c->stop = 0; c->nvu = ICTOUT; c->in = 0; c->nin = 0; c->out = 0; c->maxout = 0;
!     e->sbuf[s] = 0; e->scap[s] = 0;
!     if (!dec) { e->scap[s] = iccapflux(W, H, s); e->sbuf[s] = (icb *)icprend(&p, e->scap[s]); c->out = e->sbuf[s]; c->maxout = e->scap[s]; }
!   }
!   if (p > fin) return 0;
!   return 1;
! }
! /* l'échantillon d'un essai d'ordre : 9 morceaux (80 x 80 au plus) pris au milieu des 9 cases de l'image coupée en 3 x 3,
!    collés 3 par 3 (*sw x *sh) ; 0 si l'image est trop petite pour qu'un essai en vaille la peine */
! ici icechant(ici W, ici H, ici *sw, ici *sh) {
!   ici pw = W / 3 < 80 ? W / 3 : 80, ph = H / 3 < 80 ? H / 3 : 80;
!   *sw = 3 * pw; *sh = 3 * ph;
!   return pw >= 16 && ph >= 16;
! }
! /* les opérations */
! {
!   icq *b = (icq *)p_b;
!   struct icetat *e = (struct icetat *)(((icq)b[0] + 63) & ~(icq)63);
!   char *mem = (char *)e + ((sizeof(struct icetat) + 63) & ~(icq)63);
!   ici W = (ici)b[2], H = (ici)b[3], NC = (ici)(b[4] & 255), s, k;
!   v_r = -1;
!   switch (v_op) {
!     case 0: if (W >= 1 && H >= 1 && NC >= 1 && NC <= 4) v_r = ictaille(W, H, NC, 1, ICBBITS); break;   /* taille de la mémoire de travail */
!     case 1: {                                                                    /* prépare la compression */
!       icq i, np = (icq)W * H;
!       if (W < 1 || H < 1 || NC < 1 || NC > 4) break;
!       if (!icprepare(e, mem, (icq)b[1] - (mem - (char *)b[0]), W, H, NC, (icb *)b[5], 0, ((ici)b[14] & 31) | ((b[14] & 16) ? 0 : 32), ICBBITS, 0)) break;   /* niveau 0 : format 5 (fichiers « Très rapide » inchangés) ; niveau 1 : format 6 */
!       e->prog = (icq *)b[8]; e->stop = (volatile icq *)b[9]; e->suivi = (struct icsuivi *)b[10]; e->avx2 = icavx2();
!       for (i = 0; i < np; i++) for (k = 0; k < NC; k++) e->px[i * NC + k] = e->upx[i * NC + e->ord[k]];
!       if (e->suivi) e->suivi->ordre = e->ordre | e->plein << 3 | e->niv << 4 | e->anc << 5;
!       for (s = 0; s < e->nfl; s++) {
!         struct iccod *c = s == 0 ? &e->ps.cd : &e->ca[s - 1].cd;
!         c->stop = e->stop;
!         if (e->suivi) { e->suivi->buf[s] = e->sbuf[s]; e->suivi->pub[s] = 0; c->pub = &e->suivi->pub[s]; }
!       }
!       v_r = 1;
!     } break;
!     case 2: {                                                                    /* prépare la relecture (b[13] : nombre de fils) */
!       const icb *in = (const icb *)b[6]; icq nin = b[7], i, np = (icq)W * H, pos = 2, lg[ICNFL]; ici ordre;
!       struct icsuivi *sv = (struct icsuivi *)b[10];
!       if (W < 1 || H < 1 || NC < 1 || NC > 4) break;
!       if (sv) ordre = (ici)sv->ordre;
!       else {
!         if (nin < 2 || (in[0] != ICVER && in[0] != ICVER5) || in[1] > 31 || (in[1] & 7) > 5) { v_r = 0; break; }
!         if (in[0] == ICVER5 && (in[1] & 16) && !(in[1] & 8)) { v_r = 0; break; }   /* format 5 : le niveau 1 n'existait qu'en taux maxi */
!         ordre = in[1] | (in[0] == ICVER5 ? 32 : 0);
!         for (s = 0; s < NC && pos >= 0; s++) {   /* les tailles */
!           icq n = 0; ici dec = 0, o = 128;
!           while (o & 128) { if (pos >= nin || dec > 35) { pos = -1; break; } o = in[pos++]; n |= (icq)(o & 127) << dec; dec += 7; }
!           lg[s] = n;
!         }
!         if (pos < 0) { v_r = 0; break; }
!       }
!       if (!icprepare(e, mem, (icq)b[1] - (mem - (char *)b[0]), W, H, NC, (icb *)b[5], 1, ordre, ICBBITS, (ici)b[13])) break;
!       e->prog = (icq *)b[8]; e->stop = (volatile icq *)b[9]; e->avx2 = icavx2();
!       for (i = 0; i < np * NC; i++) e->px[i] = 0;
!       v_r = 1;
!       for (s = 0; s < e->nfl; s++) {
!         struct iccod *c = s == 0 ? &e->ps.cd : &e->ca[s - 1].cd;
!         c->stop = e->stop;
!         if (sv) { c->in = sv->buf[s]; c->nin = ICTOUT; c->pub = &sv->pub[s]; c->nvu = 0; }
!         else {
!           icq n = 0;
!           if (s < NC) n = lg[s]; else n = nin - pos;
!           if (n < 0 || pos + n > nin) { v_r = 0; break; }
!           c->in = in + pos; c->nin = n; pos += n;
!         }
!       }
!     } break;
!     case 3: icfil(e); v_r = 0; break;                                            /* un fil de travail */
!     case 4: {                                                                    /* la fin : le flux assemblé (codage), ou l'image (relecture) */
!       ici err = e->echec != 0 || e->finis < e->nroles, arret = e->stop && __atomic_load_n(e->stop, __ATOMIC_RELAXED);
!       for (s = 0; s < e->nfl; s++) err |= (s == 0 ? e->ps.cd.err : e->ca[s - 1].cd.err);
!       if (!e->dec) {
!         icb *out = (icb *)b[6]; icq cap = b[7], pos = 2 + 5 * (icq)NC;
!         for (s = 0; s < e->nfl; s++) pos += (s == 0 ? e->ps.cd.nout : e->ca[s - 1].cd.nout);
!         if (err || arret || pos > cap) {   /* échec : la relecture qui suit s'arrête aussi */
!           if (e->suivi) for (s = 0; s < e->nfl; s++) __atomic_store_n(&e->suivi->pub[s], ICECHEC, __ATOMIC_RELEASE);
!           if (arret) v_r = -2;
!           break;
!         }
!         out[0] = e->anc ? ICVER5 : ICVER; out[1] = (icb)(e->ordre | e->plein << 3 | e->niv << 4); pos = 2;
!         for (s = 0; s < NC; s++) { icq n = s == 0 ? e->ps.cd.nout : e->ca[s - 1].cd.nout; while (n >= 128) { out[pos++] = (icb)(n | 128); n >>= 7; } out[pos++] = (icb)n; }
!         for (s = 0; s < e->nfl; s++) {
!           icq n = s == 0 ? e->ps.cd.nout : e->ca[s - 1].cd.nout, i;
!           for (i = 0; i < n; i++) out[pos + i] = e->sbuf[s][i];
!           pos += n;
!         }
!         v_r = pos;
!       } else {
!         icq i, np = (icq)W * H;
!         if (arret) { v_r = -2; break; }
!         if (err) { v_r = 0; break; }
!         for (i = 0; i < np; i++) for (k = 0; k < NC; k++) e->upx[i * NC + e->ord[k]] = e->px[i * NC + k];
!         v_r = 1;
!       }
!     } break;
!     case 5: {                                                                    /* essai d'un ordre des canaux (b[14]) sur un échantillon : sa taille */
!       ici sw, sh, pw, ph, qx, qy, x, y; const icb *src = (const icb *)b[5];
!       if (W < 1 || H < 1 || NC < 3 || NC > 4 || !icechant(W, H, &sw, &sh)) break;
!       if (!icprepare(e, mem, (icq)b[1] - (mem - (char *)b[0]), sw, sh, NC, 0, 0, ((ici)b[14] & 31) | ((b[14] & 16) ? 0 : 32), ICBESSAI, 0)) break;
!       e->stop = (volatile icq *)b[9]; e->avx2 = icavx2();
!       pw = sw / 3; ph = sh / 3;
!       for (qy = 0; qy < 3; qy++) for (qx = 0; qx < 3; qx++) {
!         ici x0 = (2 * qx + 1) * W / 6 - pw / 2, y0 = (2 * qy + 1) * H / 6 - ph / 2;
!         for (y = 0; y < ph; y++) for (x = 0; x < pw; x++) {
!           const icb *sp = src + ((icq)(y0 + y) * W + x0 + x) * NC; icb *dp = e->px + ((icq)(qy * ph + y) * sw + qx * pw + x) * NC;
!           for (k = 0; k < NC; k++) dp[k] = sp[e->ord[k]];
!         }
!       }
!       icfil(e);
!       if (e->echec || (e->stop && __atomic_load_n(e->stop, __ATOMIC_RELAXED))) break;
!       v_r = 0; for (s = 0; s < e->nfl; s++) v_r += (s == 0 ? e->ps.cd.nout : e->ca[s - 1].cd.nout);
!     } break;
!     case 6: { ici sw, sh; v_r = (W >= 1 && H >= 1 && NC >= 3 && NC <= 4 && icechant(W, H, &sw, &sh)) ? ictaille(sw, sh, NC, 1, ICBESSAI) : 0; } break;   /* mémoire d'un essai (0 : pas d'essai) */
!   }
! }
  ProcedureReturn r
EndProcedure
