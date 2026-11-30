; ==================================================================================================================
; PBSIC_Miniatures 1.5 - les miniatures des fichiers .pbsic (PB-SuperImageCompressor) dans l'Explorateur de Windows.
;
; Auteur: David (projet PB-SuperImageCompressor). Code: Claude Opus 5.5 (Anthropic), pour David, le 15 novembre 2026
; (1.5: le 30 novembre 2026).
;
; VERSIONS:
;   1.0: première version.
;   1.1: commentaires à jour.
;   1.2: retiré le contrôle du format à la compilation (« CompilerError » ligne 28), qui bloquait la compilation.
;   1.3: pour les fichiers du programme 4.5: la miniature à 256 pixels en couleur pleine (le codeur de la vignette la
;        relit) ; un fichier peut ranger un aperçu et une miniature: la DLL prend la miniature, sinon l'aperçu ; une
;        vignette déjà à la taille demandée est rendue telle quelle (sans recalcul).
;   1.4: pour les fichiers du programme 5.1, qui ne rangent plus de miniature: la DLL décompresse l'image entière (le
;        codeur Rapide V4, le même que le programme ; une seule décompression à la fois) et la réduit, comme Windows
;        pour ses images ; Windows garde la miniature dans son cache. Une miniature rangée (versions 4.5 à 5.0) est
;        toujours prise en premier ; à défaut de tout, l'aperçu. Le codeur est celui du programme 5.2: il relit les
;        niveaux « Rapide » (flux 5) et « Moyen » (flux 6). Le programme garde la miniature de chaque image qu'il
;        compresse dans son cache (%LOCALAPPDATA%\PB-SuperImageCompressor\PBSIC_<empreinte>_<taille du flux>_<l>x<h>
;        .mini): la DLL la prend là, sans décompresser.
;   1.5: les fichiers du programme 5.4 portent le numéro de codeur 40 (avant: 12), le numéro que
;        PB-SuperImageCompressor Expérimental donne à ce même codeur: la DLL lit les deux numéros, donc aussi les
;        fichiers « Très rapide » et « Rapide » sans perte de l'Expérimental. Les fichiers de ses autres codeurs (dont
;        l'octet des options ne veut pas dire la même chose) gardent l'icône blanche de Windows.
;
; COMPILATION: PureBasic 6.41 ou plus, Windows x64, Compilateur > Options du compilateur:
;   compilateur C, « Optimiser le code généré » coché, « Créer un exécutable threadsafe » coché (la décompression
;   avance sur plusieurs cœurs),
;   Format de l'exécutable: « Shared DLL » ;
;   puis Compilateur > Créer un exécutable... : PBSIC_Miniatures.dll, dans le dossier du programme PB-SuperImageCompressor.
;   (« Compiler/Exécuter » (F5) ne fabrique pas la DLL: une DLL ne se lance pas, c'est Windows qui la charge.)
; ACTIVATION: dans PB-SuperImageCompressor, bouton « Lier les .pbsic à ce programme » (inscription pour ton compte
;   Windows seulement, sans droits d'administrateur) ; « Les délier » défait tout (à faire avant de remplacer la DLL:
;   Windows la garde ouverte tant qu'elle sert).
;
; COMMENT ÇA MARCHE: quand l'Explorateur veut la miniature d'un .pbsic qu'il n'a pas encore dans son cache, Windows
;   charge cette DLL à part, dans un processus isolé (une erreur ici ne peut pas planter l'Explorateur), lui donne le
;   fichier (IInitializeWithStream) et lui demande une image de cx pixels au plus (IThumbnailProvider: 256 en « très
;   grandes icônes »). Comme Windows le fait pour ses propres images, la DLL décompresse l'image entière (codeur Rapide
;   V4: environ 420 Mo de mémoire et quelques secondes pour une capture 1273 x 1018 ; une seule décompression à la fois,
;   même si l'Explorateur en demande plusieurs) et la réduit à cx pixels de côté (Lanczos, jamais plus grande que
;   l'image). Windows garde ensuite la miniature dans son cache (%LocalAppData%\Microsoft\Windows\Explorer,
;   thumbcache_*.db): les fois suivantes, la DLL n'est plus appelée. Rien n'est ajouté au fichier .pbsic.
;   Un fichier qui range une miniature (versions 4.5 à 5.0 du programme) la donne tout de suite, sans décompression ;
;   de même un fichier compressé sur ce PC: le programme a gardé sa miniature dans son cache.
;   Un fichier que la DLL ne sait pas décompresser (fait par un autre programme, ou par une version plus ancienne du
;   codeur Rapide) donne son aperçu s'il en a un, sinon il garde l'icône blanche de Windows.
;   Le format du fichier et des vignettes: voir l'en-tête de PB-SuperImageCompressor.
; ==================================================================================================================

EnableExplicit

CompilerIf Defined(PB_Compiler_Backend, #PB_Constant)
  CompilerIf #PB_Compiler_Backend <> #PB_Backend_C
    CompilerError "Les codeurs sont écrits en C: choisis le compilateur C dans les options du compilateur."
  CompilerEndIf
CompilerEndIf
CompilerIf #PB_Compiler_Thread = 0
  CompilerError "Coche «Créer un exécutable threadsafe» dans les options du compilateur (la décompression utilise plusieurs cœurs)."
CompilerEndIf

; ------------------------------------------------------------------------------------------------------------------
; --- DEBUT DU CODEUR ---  (en C, dans les lignes qui commencent par « ! » ; ne pas modifier à la main)
; Le codeur ImageTR de PB-SuperImageCompressor bêta 9.2 (ImageTR.pbi, copié tel quel): niveau 0 (« Rapide » ici, le « Très
; rapide » de la bêta) = format 5, les fichiers des versions 4.0 à 5.2 à l'octet près ; niveau 1 (« Moyen » ici, le
; « Rapide » de la bêta) = format 6 (histogrammes des écarts en 128 octets, 16 grands mélangeurs, plus de prédicteurs).
; Interface: *b pointe sur 16 nombres .q: b[0] mémoire de travail (à zéro), b[1] sa taille, b[2] largeur, b[3] hauteur,
; b[4] canaux, b[5] les pixels (R, V, B (, A)), b[6] le flux, b[7] sa place (compression) ou sa taille (relecture),
; b[8] adresse du compteur de lignes faites, b[9] adresse de la demande d'arrêt, b[10] adresse du bloc du « suivi »
; (relecture pendant la compression: le même bloc, à zéro, pour les deux) ou 0, b[13] (relecture) le nombre de fils
; qui appelleront op 3, b[14] (compression, essai) ordre des canaux (0 à 5), plus 8 pour le mode « taux maxi », plus 16
; pour le niveau 1 (« Moyen »).
; op 0: taille de la mémoire de travail ; op 1: prépare la compression (1 bon) ; op 2: prépare la relecture (1 bon ;
; 0: flux inconnu ou abîmé) ; op 3: un fil de travail (compression: il prend les flux libres l'un après l'autre,
; depuis 1 à 5 fils ; relecture: il prend UN groupe de canaux, et il faut exactement les b[13] fils annoncés, car
; chaque groupe attend le précédent) ; op 4: la fin (compression: taille du flux assemblé ; relecture: 1 bon ;
; -1 ou 0 échec ; -2 arrêté) ; op 5: essai d'un ordre et d'un mode sur un échantillon (sa taille ; -1 échec) ; op 6:
; taille de la mémoire d'un essai (0: image trop petite, pas d'essai).
; ------------------------------------------------------------------------------------------------------------------
Procedure.q ImageCM(op.q, *b)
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
; ------------------------------------------------------------------------------------------------------------------
; --- FIN DU CODEUR ---
; ------------------------------------------------------------------------------------------------------------------
;
; ------------------------------------------------------------------------------------------------------------------
; --- DEBUT DU CODEUR DE LA VIGNETTE ---  (en C, dans les lignes qui commencent par « ! » ; ne pas modifier à la main)
; Interface: *b pointe sur 16 nombres .q. op 0: taille de la mémoire de travail (b[2], b[3]: l'image, 0 s'il n'y a rien
; à réduire ; b[6], b[7]: la vignette ; b[12], b[13]: l'aperçu, 0 s'il n'y a rien à agrandir) ; op 1: réduit l'image
; (b[5], b[2] x b[3], b[4] canaux) en vignette RVB (b[8], b[6] x b[7]) ; op 2: code la vignette b[8] (qualité b[9]) dans
; b[10] (place b[11]): sa taille, -1 échec ; op 3: relit la vignette b[10] (taille b[11], qualité b[9]) dans b[8]: 1 bon,
; 0 abîmée ; op 4: agrandit la vignette b[8] en aperçu RVB (b[14], b[12] x b[13]). b[0]: la mémoire, b[1]: sa taille.
; La qualité: 1 à 100, plus 128 pour la couleur en pleine résolution (sinon à demi-résolution).
; ------------------------------------------------------------------------------------------------------------------
Procedure.q Vignette(op.q, *b)
  Protected r.q
  r = -1
! typedef long long vgq; typedef int vgi; typedef unsigned int vgw; typedef unsigned short vgh; typedef unsigned char vgb;
! enum { VGNIN = 7, VGTB = 20, VGMS = 256 };
! typedef struct { vgh p; vgb n, chk; } vgcase;
! struct vgac { vgw x1, x2, x; vgb *buf; vgq n, cap, pos; vgi dec, err; };
! struct vgplan { vgi w, h, bw, bh; float *px; vgi *q; vgb *nz; };
! struct vgetat { vgi SQ[4096], ST[4096], RATE[256], QT[2][64], W[VGMS][VGNIN]; vgcase *T; struct vgac ac; struct vgplan P[3]; vgi sub; };   /* sub: 1 couleur à demi-résolution (4:2:0), 0 pleine (4:4:4) */
! static const vgi VGZZ[64] = {0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,26,33,40,48,41,34,27,20,13,6,7,14,21,28,35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63};
! /* tables de quantification de base (en 1/16): celles du JPEG à la puissance 0,8 (plus plates: l'aperçu est agrandi), la chroma x 0,7 */
! static const vgi VGQB[2][64] = {
!   {256,190,176,256,354,533,647,747,203,203,230,294,378,717,737,687,230,217,256,354,533,707,824,697,230,269,330,412,647,992,928,757,281,330,501,697,815,1188,1136,900,354,479,687,776,937,1144,1223,1037,627,776,909,992,1136,1292,1283,1118,853,1037,1064,1091,1214,1109,1136,1100},
!   {188,197,248,424,770,770,770,770,197,223,264,557,770,770,770,770,248,264,488,770,770,770,770,770,424,557,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770,770}};
! /* la DCT: 4096 C(u) cos((2x + 1) u pi / 16) en entiers (prédictions des bords: identiques partout), puis en flottants */
! static const vgi VGBS[8][8] = {{1448,1448,1448,1448,1448,1448,1448,1448},{2009,1703,1138,400,-400,-1138,-1703,-2009},{1892,784,-784,-1892,-1892,-784,784,1892},{1703,-400,-2009,-1138,1138,2009,400,-1703},{1448,-1448,-1448,1448,1448,-1448,-1448,1448},{1138,-2009,400,1703,-1703,-400,2009,-1138},{784,-1892,1892,-784,-784,1892,-1892,784},{400,-1138,1703,-2009,2009,-1703,1138,-400}};
! static const float VGCS[8][8] = {{0.353553391f,0.353553391f,0.353553391f,0.353553391f,0.353553391f,0.353553391f,0.353553391f,0.353553391f},{0.490392640f,0.415734806f,0.277785117f,0.097545161f,-0.097545161f,-0.277785117f,-0.415734806f,-0.490392640f},{0.461939766f,0.191341716f,-0.191341716f,-0.461939766f,-0.461939766f,-0.191341716f,0.191341716f,0.461939766f},{0.415734806f,-0.097545161f,-0.490392640f,-0.277785117f,0.277785117f,0.490392640f,0.097545161f,-0.415734806f},{0.353553391f,-0.353553391f,-0.353553391f,0.353553391f,0.353553391f,-0.353553391f,-0.353553391f,0.353553391f},{0.277785117f,-0.490392640f,0.097545161f,0.415734806f,-0.415734806f,-0.097545161f,0.490392640f,-0.277785117f},{0.191341716f,-0.461939766f,0.461939766f,-0.191341716f,-0.191341716f,0.461939766f,-0.461939766f,0.191341716f},{0.097545161f,-0.277785117f,0.415734806f,-0.490392640f,0.490392640f,-0.415734806f,0.277785117f,-0.097545161f}};
! /* ---------- codeur arithmétique (32 bits ; p16: probabilité que le bit vaille 1) ---------- */
! void vgac_init(struct vgac *a, vgb *buf, vgq n, vgi dec) {
!   vgi i; a->x1 = 0; a->x2 = 0xFFFFFFFFu; a->x = 0; a->buf = buf; a->n = dec ? n: 0; a->cap = n; a->pos = 0; a->dec = dec; a->err = 0;
!   if (dec) for (i = 0; i < 4; i++) { a->x = (a->x << 8) | (a->pos < a->n ? a->buf[a->pos]: 0); a->pos++; }
! }
! vgi vgac_bit(struct vgac *a, vgi p16, vgi bit) {
!   vgw xm = a->x1 + (vgw)(((unsigned long long)(a->x2 - a->x1) * (vgw)p16) >> 16);
!   if (a->dec) bit = a->x <= xm;
!   if (bit) a->x2 = xm; else a->x1 = xm + 1;
!   while (((a->x1 ^ a->x2) & 0xFF000000u) == 0) {
!     if (a->dec) { a->x = (a->x << 8) | (a->pos < a->n ? a->buf[a->pos]: 0); a->pos++; }
!     else { if (a->n < a->cap) a->buf[a->n] = (vgb)(a->x2 >> 24); else a->err = 1; a->n++; }
!     a->x1 <<= 8; a->x2 = (a->x2 << 8) | 255;
!   }
!   return bit;
! }
! void vgac_fin(struct vgac *a) {
!   vgi nb, i; vgw v = a->x1;
!   if (a->dec) { if (a->pos > a->n + 4) a->err = 1; return; }
!   for (nb = 1; nb < 4; nb++) { vgw m = 0xFFFFFFFFu >> (8 * nb), t = (a->x1 + m) & ~m; if (t >= a->x1 && t <= a->x2) { v = t; break; } }
!   if (v == 0) nb = 0;
!   for (i = 0; i < nb; i++) { if (a->n < a->cap) a->buf[a->n] = (vgb)(v >> 24); else a->err = 1; a->n++; v <<= 8; }
! }
! /* ---------- modèle: cases hachées et mélangeur (tout en entiers) ---------- */
! vgi vgsquash(vgi d) {
!   static const vgi t[33] = {1,2,3,6,10,16,27,45,73,120,194,310,488,747,1101,1546,2047,2549,2994,3348,3607,3785,3901,3975,4024,4050,4068,4079,4085,4089,4092,4093,4094};
!   vgi w; if (d > 2047) return 4095; if (d < -2047) return 1; w = d & 127; d = (d >> 7) + 16; return (t[d] * (128 - w) + t[d + 1] * w + 64) >> 7;
! }
! inline __attribute__((always_inline)) vgw vghash(vgw a, vgw b) { vgw h = a * 0x9E3779B1u ^ b * 0x85EBCA77u; h ^= h >> 15; h *= 0xC2B2AE3Du; h ^= h >> 13; h *= 0x27D4EB2Fu; h ^= h >> 16; return h; }
! inline __attribute__((always_inline)) vgi vgabs(vgi a) { return a < 0 ? -a: a; }
! void vgmodele(struct vgetat *e) {
!   vgi x, pi = 0, i, j; vgq n = (vgq)1 << VGTB;
!   for (x = -2047; x <= 2047; x++) { vgi v = vgsquash(x); for (i = pi; i <= v; i++) e->ST[i] = x; pi = v + 1; }
!   for (i = pi; i < 4096; i++) e->ST[i] = 2047;
!   for (i = 0; i < 4096; i++) e->SQ[i] = vgsquash(i - 2048);
!   for (i = 0; i < 256; i++) e->RATE[i] = 131072 / (2 * i + 3);
!   for (i = 0; i < VGMS; i++) for (j = 0; j < VGNIN; j++) e->W[i][j] = j == VGNIN - 1 ? 0: 20000;
!   for (x = 0; x < n; x++) { e->T[x].p = 0; e->T[x].n = 0; e->T[x].chk = 0; }
! }
! /* une décision: n contextes (hachés), jeu de poids ms */
! vgi vgbit(struct vgetat *e, const vgw *h, vgi n, vgi ms, vgi bit) {
!   vgcase *c[VGNIN]; vgi x[VGNIN], i, p, d, p16; vgq s = 0;
!   for (i = 0; i < n; i++) {
!     vgw k = h[i]; vgcase *q = &e->T[k >> (32 - VGTB)]; vgb ck = (vgb)(k & 255);
!     if (q->chk != ck || q->n == 0) { q->chk = ck; q->p = 32768; q->n = 0; }
!     c[i] = q; x[i] = q->n ? e->ST[q->p >> 4]: 0;
!   }
!   for (; i < VGNIN - 1; i++) x[i] = 0;
!   x[VGNIN - 1] = 256;
!   for (i = 0; i < VGNIN; i++) s += (vgq)e->W[ms][i] * x[i];
!   d = (vgi)(s >> 16); if (d > 2047) d = 2047; if (d < -2047) d = -2047;
!   p = e->SQ[d + 2048]; p16 = p * 16 + 8; if (p16 < 32) p16 = 32; if (p16 > 65504) p16 = 65504;
!   bit = vgac_bit(&e->ac, p16, bit);
!   { vgi err = (bit << 12) - p; for (i = 0; i < VGNIN; i++) e->W[ms][i] += (x[i] * err) >> 10; }
!   for (i = 0; i < n; i++) { vgcase *q = c[i]; vgi pp = q->p; pp += (vgi)((((vgq)(bit << 16) - pp) * e->RATE[q->n]) >> 16); if (pp < 64) pp = 64; if (pp > 65472) pp = 65472; q->p = (vgh)pp; if (q->n < 30) q->n++; }
!   return bit;
! }
! /* entier >= 0 en Exp-Golomb: le nombre de chiffres en unaire, puis les chiffres */
! vgi vgeg(struct vgetat *e, vgw base, const vgw *ex, vgi nex, vgi ms, vgi v) {
!   vgw h[VGNIN]; vgi k, i, b, t = v + 1, nb = 0, r = 1;
!   if (!e->ac.dec) while ((t >> (nb + 1)) > 0) nb++;
!   for (k = 0; k < 20; k++) {
!     for (i = 0; i < nex; i++) h[i] = vghash(ex[i], base * 64 + k);
!     h[nex] = vghash(base, k);
!     b = vgbit(e, h, nex + 1, ms, e->ac.dec ? 0: k < nb);
!     if (!b) break;
!   }
!   nb = k;
!   for (i = nb - 1; i >= 0; i--) {
!     vgi bi = e->ac.dec ? 0: (t >> i) & 1, top = nb - 1 - i;
!     vgw cx = base * 4096 + nb * 64 + (top < 2 ? top * 2 + (r & 1): 8 + (top > 6 ? 6: top));
!     h[0] = vghash(0xB17, cx); h[1] = vghash(ex[0], cx);
!     b = vgbit(e, h, 2, ms + 1, bi);
!     r = r * 2 + b;
!   }
!   return r - 1;
! }
! /* ---------- un bloc 8 x 8: l'intérieur 7 x 7, puis la première ligne et la première colonne devinées par la continuité
!    avec les blocs voisins (comme Lepton), puis le DC ; coefficients dans l'ordre naturel (i = v * 8 + u) ---------- */
! inline __attribute__((always_inline)) vgi vgfdiv(vgq a, vgq b) { vgq q = a / b; if ((a % b != 0) && ((a < 0) != (b < 0))) q--; return (vgi)q; }
! vgi vgpredbord(const struct vgetat *e, const vgi *q, const vgi *nb, vgi c, vgi f, vgi vert) {
!   vgq s7 = 0, k0 = 0; vgi k;
!   for (k = 0; k < 8; k++) { vgi i = vert ? k * 8 + f: f * 8 + k; s7 += (vgq)nb[i] * e->QT[c][i] * VGBS[k][7]; }
!   for (k = 1; k < 8; k++) { vgi i = vert ? k * 8 + f: f * 8 + k; k0 += (vgq)q[i] * e->QT[c][i] * VGBS[k][0]; }
!   return vgfdiv(s7 - k0, VGBS[0][0]);
! }
! inline __attribute__((always_inline)) vgi vgbkt(vgi v) { return v == 0 ? 0: v < 2 ? 1: v < 3 ? 2: v < 5 ? 3: v < 8 ? 4: v < 12 ? 5: v < 18 ? 6: v < 28 ? 7: v < 42 ? 8: 9; }
! inline __attribute__((always_inline)) vgi vgband(vgi i) { return i < 3 ? i: i < 6 ? 3: i < 10 ? 4: i < 15 ? 5: i < 21 ? 6: i < 28 ? 7: i < 36 ? 8: i < 45 ? 9: 10; }
! inline __attribute__((always_inline)) vgi vgbq(vgi v) { v = v < 0 ? -v: v; return v == 0 ? 0: v < 4 ? 1: v < 8 ? 2: v < 12 ? 3: v < 16 ? 4: v < 24 ? 5: v < 32 ? 6: v < 48 ? 7: v < 64 ? 8: v < 96 ? 9: v < 128 ? 10: v < 192 ? 11: v < 256 ? 12: 13; }
! /* un coefficient: nul ?, signe, amplitude */
! vgi vgcoef(struct vgetat *e, vgi v, const vgw *cx, vgi ncx, vgw sgx, vgw mbase, vgi ms, vgi sanszero) {
!   vgw h[VGNIN]; vgi z = 1, sg, m, i;
!   if (!sanszero) { for (i = 0; i < ncx; i++) h[i] = cx[i]; z = vgbit(e, h, ncx, ms, v != 0); }
!   if (!z) return 0;
!   h[0] = sgx; h[1] = vghash(sgx, 77); sg = vgbit(e, h, 2, ms + 1, v < 0);
!   m = vgeg(e, mbase, cx, ncx < 3 ? ncx: 3, ms + 2, vgabs(v) - 1) + 1; if (m > 4095) m = 4095;   /* flux abîmé */
!   return sg ? -m: m;
! }
! void vgplan_code(struct vgetat *e, vgi pl) {
!   struct vgplan *P = &e->P[pl], *lum = &e->P[0]; vgi bx, by, i, c = pl ? 1: 0, dec = e->ac.dec;
!   for (by = 0; by < P->bh; by++) for (bx = 0; bx < P->bw; bx++) {
!     vgq bi = (vgq)by * P->bw + bx;
!     vgi *q = P->q + bi * 64, *qa = by ? q - (vgq)P->bw * 64: 0, *ql = bx ? q - 64: 0, *qal = (bx && by) ? qa - 64: 0;
!     vgi nza = by ? P->nz[bi - P->bw]: -1, nzl = bx ? P->nz[bi - 1]: -1, nzp, ln = 0, k, n7 = 0, rem, left, e2;
!     vgw h[VGNIN], cx[VGNIN];
!     if (pl && e->sub) { vgi lx = bx * 2, ly = by * 2, dx, dy, s = 0; for (dy = 0; dy < 2; dy++) for (dx = 0; dx < 2; dx++) if (lx + dx < lum->bw && ly + dy < lum->bh) s += lum->nz[(ly + dy) * lum->bw + lx + dx]; ln = vgbkt(s / 4) + 1; }
!     else if (pl) ln = vgbkt(lum->nz[bi]) + 1;
!     nzp = nza >= 0 && nzl >= 0 ? (nza + nzl + 1) / 2: nza >= 0 ? nza: nzl >= 0 ? nzl: -1;
!     /* 1. le nombre de non nuls de l'intérieur (arbre binaire de 6 bits) */
!     if (!dec) for (i = 0; i < 64; i++) n7 += (i & 7) && (i >> 3) && q[i];
!     { vgi node = 1, b, v = 0;
!       for (b = 5; b >= 0; b--) { vgw base = (vgw)(pl * 100 + 1) * 1000 + node; vgi bit = dec ? 0: (n7 >> b) & 1;
!         h[0] = vghash(base, nzp + 2); h[1] = vghash(base + 7, (nza + 2) * 80 + nzl + 2); h[2] = vghash(base + 9, vgbkt(nzp < 0 ? 0: nzp) * 16 + ln); h[3] = vghash(base + 11, 0);
!         bit = vgbit(e, h, 4, c * 2 + (b == 5), bit); node = node * 2 + bit; v = v * 2 + bit; }
!       n7 = v; P->nz[bi] = (vgb)n7; }
!     /* 2. l'intérieur, dans l'ordre zigzag */
!     rem = n7; left = 49;
!     for (k = 1; k < 64 && rem > 0; k++) {
!       vgi i2 = VGZZ[k], u = i2 & 7, v = i2 >> 3, ma, mlv, mal, f1, f2, m2, val, bd = vgband(k), rb;
!       vgw base = (vgw)(pl * 100 + 4) * 100000 + k * 64;
!       if (!u || !v) continue;
!       ma = qa ? vgabs(qa[i2]): 0; mlv = ql ? vgabs(ql[i2]): 0; mal = qal ? vgabs(qal[i2]): 0;
!       f1 = u > 1 ? vgabs(q[i2 - 1]): 0; f2 = v > 1 ? vgabs(q[i2 - 8]): 0;
!       m2 = (2 * (ma + mlv) + mal + 1) / 2; rb = rem > 8 ? 8: rem;
!       cx[0] = vghash(base, rb); cx[1] = vghash(base + 1, vgbkt(m2) * 8 + (ma > 0) * 2 + (mlv > 0));
!       cx[2] = vghash(base + 2, (vgbkt(n7) * 4 + (rem > 3 ? 3: rem - 1)) * 16 + (f1 > 2 ? 2: f1) * 4 + (f2 > 2 ? 2: f2));
!       cx[3] = vghash((vgw)(pl * 100 + 5) * 1000 + bd, vgbkt(rem) * 16 + vgbkt(m2)); cx[4] = vghash(base + 3, ln * 16 + (ma > 6 ? 6: ma)); cx[5] = vghash(base + 4, (mlv > 6 ? 6: mlv) * 8 + vgbkt(f1 + f2));
!       val = vgcoef(e, dec ? 0: q[i2], cx, 6, vghash((vgw)(pl * 100 + 6) * 1000 + k, (qa ? (qa[i2] > 0) - (qa[i2] < 0) + 1: 3) * 4 + (ql ? (ql[i2] > 0) - (ql[i2] < 0) + 1: 3)),
!                    pl * 10 + 2 + (bd > 4), 12 + c * 32 + (bd < 10 ? bd: 10) * 3, rem == left);
!       q[i2] = val; if (val) rem--; left--;
!     }
!     for (; k < 64; k++) { vgi i2 = VGZZ[k]; if ((i2 & 7) && (i2 >> 3)) q[i2] = 0; }
!     /* 3. la première ligne (v = 0, devinée par le bloc du dessus), puis la première colonne (u = 0, par celui de gauche) */
!     for (e2 = 0; e2 < 2; e2++) {
!       const vgi *nb = e2 == 0 ? qa: ql; vgi pr[8], f, s = 0, nzd = 0; vgw eb = (vgw)(pl * 100 + 20 + e2) * 10000;
!       for (f = 1; f < 8; f++) { vgi i2 = e2 == 0 ? f: f * 8; pr[f] = nb ? (vgi)(((vgq)vgpredbord(e, q, nb, c, f, e2 == 0) * 16) / e->QT[c][i2]): 0; s += vgabs(pr[f]); }
!       for (f = 1; f < 8; f++) {
!         vgi i2 = e2 == 0 ? f: f * 8, val, pb = vgbq(pr[f]), ps = pr[f] > 0 ? 2: pr[f] < 0 ? 0: 1, nzx = nzd > 3 ? 3: nzd, fp = f > 1 ? vgabs(q[e2 == 0 ? f - 1: (f - 1) * 8]): 3;
!         cx[0] = vghash(eb + 1000 + f, pb * 8 + nzx * 2 + (nb != 0)); cx[1] = vghash(eb + 2000 + f, vgbkt(n7)); cx[2] = vghash(eb + 3000, pb * 4 + nzx);
!         cx[3] = vghash(eb + 4000 + f, (fp > 2 ? (f > 1 ? 2: 3): fp) * 16 + pb); cx[4] = vghash(eb + 6000 + f, vgbkt(n7) * 16 + pb); cx[5] = vghash(eb + 7000 + f, vgbkt(s / 16) * 16 + pb);
!         val = vgcoef(e, dec ? 0: q[i2], cx, 6, vghash(eb + 5000 + f, ps * 16 + pb), pl * 10 + 6 + e2, 70 + c * 16 + e2 * 8 + (f < 3 ? f: 3) * 2, 0);
!         q[i2] = val; if (val) nzd++;
!       }
!     }
!     /* 4. le DC, deviné de même par le bloc de gauche et celui du dessus */
!     { vgi pl0 = 0, pa0 = 0, pr, r, conf, s; vgw base = (vgw)(pl * 100 + 2) * 1000;
!       if (ql) pl0 = vgpredbord(e, q, ql, c, 0, 0);
!       if (qa) pa0 = vgpredbord(e, q, qa, c, 0, 1);
!       if (ql && qa) { pr = vgfdiv((vgq)pl0 + pa0, 2); conf = vgbkt(vgabs(pl0 - pa0) / e->QT[c][0] * 2) + 1; } else if (ql) { pr = pl0; conf = 11; } else if (qa) { pr = pa0; conf = 12; } else { pr = 0; conf = 13; }
!       pr = vgfdiv((vgq)pr * 2 + e->QT[c][0], 2 * e->QT[c][0]);
!       r = dec ? 0: q[0] - pr;
!       h[0] = vghash(base, conf); h[1] = vghash(base + 1, vgbkt(n7) * 16 + conf); h[2] = vghash(base + 2, 0); h[3] = vghash(base + 3, ln * 16 + conf);
!       s = vgbit(e, h, 4, 4 + c, r != 0);
!       if (s) { vgw ex[2]; vgi sg, m; h[0] = vghash(base + 4, conf); h[1] = vghash(base + 5, 0); sg = vgbit(e, h, 2, 6 + c, r < 0);
!         ex[0] = vghash(base + 6, conf); ex[1] = vghash(base + 7, vgbkt(n7) * 16 + ln); m = vgeg(e, pl * 10 + 1, ex, 2, 8 + c * 2, vgabs(r) - 1) + 1; r = sg ? -m: m; }
!       r += pr; q[0] = r > 4095 ? 4095: r < -4095 ? -4095: r; }   /* bornes: sans effet sur un flux sain */
!   }
! }
! /* ---------- préparation: tables, plans (mémoire fournie par le programme) ---------- */
! char *vgprend(char **p, vgq n) { char *r = *p; *p += (n + 63) & ~(vgq)63; return r; }
! vgq vgtaille(vgi tw, vgi th) {
!   vgq t = sizeof(struct vgetat) + 256 + ((vgq)1 << VGTB) * 4 + 64; vgi pl;
!   for (pl = 0; pl < 3; pl++) { vgi bw = (tw + 7) / 8, bh = (th + 7) / 8; t += (vgq)bw * bh * 64 * 4 * 2 + bw * bh + 64 * 3; }   /* (assez pour la couleur pleine) */
!   return t;
! }
! struct vgetat *vgprepare(char *mem, vgq taille, vgi tw, vgi th, vgi qual) {
!   struct vgetat *e = (struct vgetat *)(((vgq)mem + 63) & ~(vgq)63); char *p = (char *)e + ((sizeof(struct vgetat) + 63) & ~(vgq)63); vgi pl, c, i, s;
!   if (tw < 1 || th < 1 || vgtaille(tw, th) > taille) return 0;
!   e->sub = !(qual & 128); qual &= 127;   /* qualité: 1 à 100, plus 128 pour la couleur pleine */
!   e->T = (vgcase *)vgprend(&p, ((vgq)1 << VGTB) * 4);
!   for (pl = 0; pl < 3; pl++) {
!     struct vgplan *P = &e->P[pl]; vgq n;
!     P->w = pl && e->sub ? (tw + 1) / 2: tw; P->h = pl && e->sub ? (th + 1) / 2: th; P->bw = (P->w + 7) / 8; P->bh = (P->h + 7) / 8; n = (vgq)P->bw * P->bh;
!     P->px = (float *)vgprend(&p, n * 64 * 4); P->q = (vgi *)vgprend(&p, n * 64 * 4); P->nz = (vgb *)vgprend(&p, n);
!     for (i = 0; i < n * 64; i++) { P->px[i] = 0; P->q[i] = 0; } for (i = 0; i < n; i++) P->nz[i] = 0;
!   }
!   if (qual < 1) qual = 1; if (qual > 100) qual = 100;
!   s = qual < 50 ? 5000 / qual: 200 - 2 * qual;
!   for (c = 0; c < 2; c++) for (i = 0; i < 64; i++) { vgi v = (VGQB[c][i] * s + 800) / 1600; e->QT[c][i] = v < 1 ? 1: v > 255 ? 255: v; }
!   vgmodele(e);
!   return e;
! }
! /* ---------- DCT 8 x 8 (flottants: seule l'image refaite en dépend, pas la relecture du flux) ---------- */
! void vgfdct(const float *in, float *out) { float t[64]; vgi u, v, x, y; for (y = 0; y < 8; y++) for (u = 0; u < 8; u++) { float s = 0; for (x = 0; x < 8; x++) s += VGCS[u][x] * in[y * 8 + x]; t[y * 8 + u] = s; } for (v = 0; v < 8; v++) for (u = 0; u < 8; u++) { float s = 0; for (y = 0; y < 8; y++) s += VGCS[v][y] * t[y * 8 + u]; out[v * 8 + u] = s; } }
! void vgidct(const float *in, float *out) { float t[64]; vgi u, v, x, y; for (v = 0; v < 8; v++) for (x = 0; x < 8; x++) { float s = 0; for (u = 0; u < 8; u++) s += VGCS[u][x] * in[v * 8 + u]; t[v * 8 + x] = s; } for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) { float s = 0; for (v = 0; v < 8; v++) s += VGCS[v][y] * t[v * 8 + x]; out[y * 8 + x] = s; } }
! /* quantification: pour chaque coefficient, la valeur qui donne le moins de (erreur)^2 + 0,08 x (bits estimés) */
! void vgquant(struct vgetat *e, vgi pl) {
!   struct vgplan *P = &e->P[pl]; vgi bx, by, x, y, i, c = pl ? 1: 0; float in[64], out[64];
!   for (by = 0; by < P->bh; by++) for (bx = 0; bx < P->bw; bx++) {
!     for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) { vgi xx = bx * 8 + x, yy = by * 8 + y; if (xx >= P->w) xx = P->w - 1; if (yy >= P->h) yy = P->h - 1; in[y * 8 + x] = P->px[(vgq)yy * P->bw * 8 + xx] - 128; }
!     vgfdct(in, out);
!     for (i = 0; i < 64; i++) {
!       vgi n = VGZZ[i], qv, k, best; float v = out[n] / e->QT[c][n], a = v < 0 ? -v: v, bc = 1e30f;
!       qv = (vgi)(a + 0.5f); best = qv;
!       if (i) for (k = qv; k >= 0 && k >= qv - 2; k--) {
!         float r = k == 0 ? 0.4f: 2.5f + 1.6f * (k == 1 ? 0.0f: k == 2 ? 1.0f: k == 3 ? 1.585f: k < 6 ? 2.161f: k < 12 ? 3.0f: 4.0f), cst = (a - k) * (a - k) + 0.08f * r;
!         if (cst < bc) { bc = cst; best = k; } }
!       P->q[((vgq)by * P->bw + bx) * 64 + n] = v < 0 ? -best: best;
!     }
!   }
! }
! /* le plan refait, puis le filtre anti-blocs (adoucit les bords de bloc quand la marche est petite devant le pas) */
! void vgrefait(struct vgetat *e, vgi pl) {
!   struct vgplan *P = &e->P[pl]; vgi bx, by, x, y, i, c = pl ? 1: 0, st = P->bw * 8, W = P->bw * 8, H = P->bh * 8; float in[64], out[64], th = 1.5f * e->QT[c][1] / 4.0f;
!   for (by = 0; by < P->bh; by++) for (bx = 0; bx < P->bw; bx++) {
!     for (i = 0; i < 64; i++) in[i] = (float)P->q[((vgq)by * P->bw + bx) * 64 + i] * e->QT[c][i];
!     vgidct(in, out);
!     for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) P->px[(vgq)(by * 8 + y) * st + bx * 8 + x] = out[y * 8 + x] + 128;
!   }
!   for (y = 0; y < H; y++) for (x = 8; x < W; x += 8) {
!     float *p = &P->px[(vgq)y * st + x], p1 = p[-2], p0 = p[-1], q0 = p[0], q1 = p[1], d = q0 - p0, ad = d < 0 ? -d: d, a1 = p1 - p0, a2 = q1 - q0;
!     if (a1 < 0) a1 = -a1; if (a2 < 0) a2 = -a2;
!     if (ad < th && a1 < th / 2 && a2 < th / 2) { p[-1] = p0 + d * 0.375f; p[0] = q0 - d * 0.375f; p[-2] = p1 + d * 0.125f; p[1] = q1 - d * 0.125f; }
!   }
!   for (y = 8; y < H; y += 8) for (x = 0; x < W; x++) {
!     float *p = &P->px[(vgq)y * st + x], p1 = p[-2 * st], p0 = p[-st], q0 = p[0], q1 = p[st], d = q0 - p0, ad = d < 0 ? -d: d, a1 = p1 - p0, a2 = q1 - q0;
!     if (a1 < 0) a1 = -a1; if (a2 < 0) a2 = -a2;
!     if (ad < th && a1 < th / 2 && a2 < th / 2) { p[-st] = p0 + d * 0.375f; p[0] = q0 - d * 0.375f; p[-2 * st] = p1 + d * 0.125f; p[st] = q1 - d * 0.125f; }
!   }
! }
! inline __attribute__((always_inline)) vgb vgoctet(float v) { return v <= 0 ? 0: v >= 255 ? 255: (vgb)(v + 0.5f); }
! /* ---------- réduction et agrandissement (Lanczos 3, comme pour les mesures) ---------- */
! float vgsin(float x) {   /* sinus sans bibliothèque: ramené à [-pi/2, pi/2], polynôme de degré 9 */
!   float x2; vgi k;
!   k = (vgi)(x * 0.318309886f + (x >= 0 ? 0.5f: -0.5f)); x -= k * 3.14159265f; if (k & 1) x = -x;
!   x2 = x * x; return x * (1 + x2 * (-0.166666667f + x2 * (0.00833333333f + x2 * (-0.000198412698f + x2 * 2.75573192e-6f))));
! }
! float vglanczos(float x) { float a; if (x < 0) x = -x; if (x < 1e-6f) return 1; if (x >= 3) return 0; a = 3.14159265f * x; return 3 * vgsin(a) * vgsin(a / 3) / (a * a); }
! /* les poids d'une passe: n0 valeurs vers n1 ; renvoie le nombre de prises par valeur */
! vgi vgnprises(vgi n0, vgi n1) { return (vgi)(6 * (n1 < n0 ? (float)n0 / n1: 1.0f)) + 6; }
! vgi vgpoids(vgi n0, vgi n1, float *wb, vgi *ib) {
!   float sc = (float)n1 / n0, fs = sc < 1 ? sc: 1, sup = 3 / fs; vgi i, j, k, nt = vgnprises(n0, n1);
!   for (i = 0; i < n1; i++) {
!     float cen = (i + 0.5f) / sc - 0.5f, tot = 0; vgi j0 = (vgi)(cen - sup) - 1;
!     for (k = 0; k < nt; k++) { float w = 0; j = j0 + k; if ((float)j > cen - sup && (float)j < cen + sup) w = vglanczos((j - cen) * fs); wb[i * nt + k] = w; tot += w; ib[i * nt + k] = j < 0 ? 0: j >= n0 ? n0 - 1: j; }
!     for (k = 0; k < nt; k++) wb[i * nt + k] /= tot;
!   }
!   return nt;
! }
! /* applique une passe à m lignes: src (pas s0 entre valeurs, l0 entre lignes) -> dst (s1, l1), nc canaux */
! void vgappl(const float *src, vgq s0, vgq l0, float *dst, vgq s1, vgq l1, vgi m, vgi nc, vgi n1, vgi nt, const float *wb, const vgi *ib) {
!   vgi y, i, k, t;
!   for (y = 0; y < m; y++) for (i = 0; i < n1; i++) for (k = 0; k < nc; k++) {
!     float s = 0; for (t = 0; t < nt; t++) s += wb[i * nt + t] * src[y * l0 + ib[i * nt + t] * s0 + k];
!     dst[y * l1 + i * s1 + k] = s;
!   }
! }
! vgq vgtaille_ech(vgi w0, vgi h0, vgi w1, vgi h1) {   /* mémoire de travail d'une réduction ou d'un agrandissement */
!   vgi nh = vgnprises(w0, w1), nv = vgnprises(h0, h1);
!   return (vgq)w0 * 4 * 4 + (vgq)w1 * h0 * 4 * 4 + (vgq)w1 * h1 * 4 * 4 + (vgq)w1 * nh * 8 + (vgq)h1 * nv * 8 + 64 * 8;
! }
! /* src: octets (nc canaux par pixel) -> dst: octets RVB ; la transparence est posée sur un damier clair */
! vgi vgechelle(char *mem, vgq taille, const vgb *src, vgi w0, vgi h0, vgi nc, vgb *dst, vgi w1, vgi h1) {
!   char *p = (char *)(((vgq)mem + 63) & ~(vgq)63); float *a, *b, *c, *wh, *wv; vgi *ih, *iv, x, y, k, ncf = nc == 4 ? 4: 3, nh, nv;
!   if (w0 < 1 || h0 < 1 || w1 < 1 || h1 < 1 || (nc != 3 && nc != 4) || vgtaille_ech(w0, h0, w1, h1) + 64 > taille) return 0;
!   nh = vgnprises(w0, w1); nv = vgnprises(h0, h1);
!   a = (float *)vgprend(&p, (vgq)w0 * 4 * 4); b = (float *)vgprend(&p, (vgq)w1 * h0 * 4 * 4); c = (float *)vgprend(&p, (vgq)w1 * h1 * 4 * 4);
!   wh = (float *)vgprend(&p, (vgq)w1 * nh * 4); ih = (vgi *)vgprend(&p, (vgq)w1 * nh * 4); wv = (float *)vgprend(&p, (vgq)h1 * nv * 4); iv = (vgi *)vgprend(&p, (vgq)h1 * nv * 4);
!   vgpoids(w0, w1, wh, ih); vgpoids(h0, h1, wv, iv);
!   for (y = 0; y < h0; y++) {   /* passe horizontale, ligne par ligne (couleurs prémultipliées par la transparence) */
!     for (x = 0; x < w0; x++) { const vgb *s = src + ((vgq)y * w0 + x) * nc; float al = nc == 4 ? s[3] / 255.0f: 1, *d = a + (vgq)x * ncf; for (k = 0; k < 3; k++) d[k] = s[k] * al; if (ncf == 4) d[3] = al; }
!     vgappl(a, ncf, 0, b + (vgq)y * w1 * ncf, ncf, 0, 1, ncf, w1, nh, wh, ih);
!   }
!   vgappl(b, (vgq)w1 * ncf, ncf, c, (vgq)w1 * ncf, ncf, w1, ncf, h1, nv, wv, iv);   /* passe verticale, colonne par colonne */
!   for (y = 0; y < h1; y++) for (x = 0; x < w1; x++) {
!     const float *s = c + ((vgq)y * w1 + x) * ncf; vgb *d = dst + ((vgq)y * w1 + x) * 3;
!     float al = ncf == 4 ? (s[3] < 0 ? 0: s[3] > 1 ? 1: s[3]): 1, fond = ((x >> 3) + (y >> 3)) & 1 ? 204.0f: 255.0f;
!     for (k = 0; k < 3; k++) d[k] = vgoctet(s[k] + fond * (1 - al));
!   }
!   return 1;
! }
! /* RVB -> YCbCr dans les plans (couleur à demi-résolution 4:2:0, ou pleine 4:4:4) */
! void vgcouleurs(struct vgetat *e, const vgb *img, vgi w, vgi h) {
!   struct vgplan *Y = &e->P[0], *B = &e->P[1], *R = &e->P[2]; vgi x, y, cw = B->w, ch = B->h;
!   for (y = 0; y < h; y++) for (x = 0; x < w; x++) { const vgb *p = img + ((vgq)y * w + x) * 3; Y->px[(vgq)y * Y->bw * 8 + x] = 0.299f * p[0] + 0.587f * p[1] + 0.114f * p[2]; }
!   for (y = 0; y < ch; y++) for (x = 0; x < cw; x++) {
!     float sb = 0, sr = 0; vgi n = 0, dx, dy;
!     if (!e->sub) { const vgb *p = img + ((vgq)y * w + x) * 3; B->px[(vgq)y * B->bw * 8 + x] = -0.168736f * p[0] - 0.331264f * p[1] + 0.5f * p[2] + 128; R->px[(vgq)y * R->bw * 8 + x] = 0.5f * p[0] - 0.418688f * p[1] - 0.081312f * p[2] + 128; continue; }
!     for (dy = 0; dy < 2; dy++) for (dx = 0; dx < 2; dx++) { vgi xx = 2 * x + dx, yy = 2 * y + dy; const vgb *p; if (xx >= w || yy >= h) continue; p = img + ((vgq)yy * w + xx) * 3; sb += -0.168736f * p[0] - 0.331264f * p[1] + 0.5f * p[2] + 128; sr += 0.5f * p[0] - 0.418688f * p[1] - 0.081312f * p[2] + 128; n++; }
!     B->px[(vgq)y * B->bw * 8 + x] = sb / n; R->px[(vgq)y * R->bw * 8 + x] = sr / n;
!   }
! }
! /* les plans refaits -> RVB (couleur à demi-résolution agrandie en bilinéaire) */
! void vgrvb(struct vgetat *e, vgb *out, vgi w, vgi h) {
!   struct vgplan *Y = &e->P[0], *B = &e->P[1], *R = &e->P[2]; vgi x, y, cw = B->w, ch = B->h; vgq s = (vgq)B->bw * 8;
!   for (y = 0; y < h; y++) for (x = 0; x < w; x++) {
!     float yy = Y->px[(vgq)y * Y->bw * 8 + x], fx = e->sub ? (x - 0.5f) / 2: (float)x, fy = e->sub ? (y - 0.5f) / 2: (float)y, ax, ay, cb, cr; vgi x0, y0, x1, y1; vgb *o = out + ((vgq)y * w + x) * 3;
!     if (fx < 0) fx = 0; if (fy < 0) fy = 0; if (fx > cw - 1) fx = (float)(cw - 1); if (fy > ch - 1) fy = (float)(ch - 1);
!     x0 = (vgi)fx; y0 = (vgi)fy; ax = fx - x0; ay = fy - y0; x1 = x0 + 1 < cw ? x0 + 1: x0; y1 = y0 + 1 < ch ? y0 + 1: y0;
!     cb = (B->px[y0 * s + x0] * (1 - ax) + B->px[y0 * s + x1] * ax) * (1 - ay) + (B->px[y1 * s + x0] * (1 - ax) + B->px[y1 * s + x1] * ax) * ay;
!     cr = (R->px[y0 * s + x0] * (1 - ax) + R->px[y0 * s + x1] * ax) * (1 - ay) + (R->px[y1 * s + x0] * (1 - ax) + R->px[y1 * s + x1] * ax) * ay;
!     o[0] = vgoctet(yy + 1.402f * (cr - 128)); o[1] = vgoctet(yy - 0.344136f * (cb - 128) - 0.714136f * (cr - 128)); o[2] = vgoctet(yy + 1.772f * (cb - 128));
!   }
! }
! {
!   vgq *b = (vgq *)p_b;
!   v_r = -1;
!   switch (v_op) {
!     case 0: {   /* mémoire de travail: b[2], b[3] l'image (0 si rien à réduire) ; b[6], b[7] la vignette ; b[12], b[13] l'aperçu (0 si rien à agrandir) */
!       vgq t = vgtaille((vgi)b[6], (vgi)b[7]), t2;
!       if (b[2] > 0 && b[3] > 0) { t2 = vgtaille_ech((vgi)b[2], (vgi)b[3], (vgi)b[6], (vgi)b[7]); if (t2 > t) t = t2; }
!       if (b[12] > 0 && b[13] > 0) { t2 = vgtaille_ech((vgi)b[6], (vgi)b[7], (vgi)b[12], (vgi)b[13]); if (t2 > t) t = t2; }
!       v_r = t + 256; } break;
!     case 1:     /* réduire l'image (b[5], b[2] x b[3], b[4] canaux) en vignette RVB (b[8], b[6] x b[7]) */
!       v_r = vgechelle((char *)b[0], b[1], (const vgb *)b[5], (vgi)b[2], (vgi)b[3], (vgi)b[4], (vgb *)b[8], (vgi)b[6], (vgi)b[7]); break;
!     case 2: {   /* coder la vignette b[8] (qualité b[9]) dans b[10] (place b[11]): sa taille, -1 échec */
!       struct vgetat *e = vgprepare((char *)b[0], b[1], (vgi)b[6], (vgi)b[7], (vgi)b[9]); vgi pl;
!       if (!e) break;
!       vgcouleurs(e, (const vgb *)b[8], (vgi)b[6], (vgi)b[7]);
!       for (pl = 0; pl < 3; pl++) vgquant(e, pl);
!       vgac_init(&e->ac, (vgb *)b[10], b[11], 0);
!       for (pl = 0; pl < 3; pl++) vgplan_code(e, pl);
!       vgac_fin(&e->ac);
!       v_r = e->ac.err ? -1: e->ac.n; } break;
!     case 3: {   /* relire la vignette b[10] (taille b[11], qualité b[9]) dans b[8]: 1 bon, 0 abîmée */
!       struct vgetat *e = vgprepare((char *)b[0], b[1], (vgi)b[6], (vgi)b[7], (vgi)b[9]); vgi pl;
!       if (!e) break;
!       vgac_init(&e->ac, (vgb *)b[10], b[11], 1);
!       for (pl = 0; pl < 3; pl++) vgplan_code(e, pl);
!       vgac_fin(&e->ac);
!       if (e->ac.err) { v_r = 0; break; }
!       for (pl = 0; pl < 3; pl++) vgrefait(e, pl);
!       vgrvb(e, (vgb *)b[8], (vgi)b[6], (vgi)b[7]);
!       v_r = 1; } break;
!     case 4:     /* agrandir la vignette b[8] en aperçu RVB (b[14], b[12] x b[13]) */
!       v_r = vgechelle((char *)b[0], b[1], (const vgb *)b[8], (vgi)b[6], (vgi)b[7], 3, (vgb *)b[14], (vgi)b[12], (vgi)b[13]); break;
!   }
! }
  ProcedureReturn r
EndProcedure
; ------------------------------------------------------------------------------------------------------------------
; --- FIN DU CODEUR DE LA VIGNETTE ---
; ------------------------------------------------------------------------------------------------------------------


; --- nombres « 7 bits par octet » (le bit 7 dit « encore un octet »), octet de poids faible d'abord ---
Procedure.q LireNombre7(*d, n.q, *pos.Quad)
  Protected v.q, dec, o
  Repeat
    If *pos\q >= n Or dec > 35: ProcedureReturn -1: EndIf
    o = PeekA(*d + *pos\q)
    *pos\q = *pos\q + 1
    v = v | ((o & 127) << dec)
    dec = dec + 7
  Until (o & 128) = 0
  ProcedureReturn v
EndProcedure

Structure VignetteLue                ; la description d'une vignette rangée dans un fichier .pbsic
  l.q
  h.q
  q.i
  n.q                                ; sa taille
  pos.q                              ; où elle commence
EndStructure

; --- lit la description d'une vignette rangée (largeur, hauteur, qualité, taille) à partir de *pos, et passe après elle ;
; renvoie 1, ou 0 si elle est abîmée ou coupée (la même que dans le programme) ---
Procedure LireVignette(*d, n.q, *pos.Quad, *v.VignetteLue)
  *v\l = LireNombre7(*d, n, *pos)
  *v\h = LireNombre7(*d, n, *pos)
  *v\q = -1
  If *pos\q < n: *v\q = PeekA(*d + *pos\q): *pos\q = *pos\q + 1: EndIf
  *v\n = LireNombre7(*d, n, *pos)
  *v\pos = *pos\q
  If *v\l < 1 Or *v\h < 1 Or *v\l > 65535 Or *v\h > 65535 Or *v\q < 1 Or (*v\q & 127) < 1 Or *v\n < 1 Or *v\pos + *v\n > n
    ProcedureReturn 0
  EndIf
  *pos\q = *v\pos + *v\n
  ProcedureReturn 1
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
; Les objets COM que Windows appelle
; ------------------------------------------------------------------------------------------------------------------

; résultats (HRESULT, en nombres signés 32 bits)
#R_OK = 0
#R_FAUX = 1
#R_PASINTERFACE = -2147467262        ; E_NOINTERFACE ($80004002)
#R_POINTEUR = -2147467261            ; E_POINTER ($80004003)
#R_ECHEC = -2147467259               ; E_FAIL ($80004005)
#R_PASAGREGATION = -2147221232       ; CLASS_E_NOAGGREGATION ($80040110)
#R_CLASSEINCONNUE = -2147221231      ; CLASS_E_CLASSNOTAVAILABLE ($80040111)
#R_MEMOIRE = -2147024882             ; E_OUTOFMEMORY ($8007000E)
#R_DEJAPRET = -2147023649            ; HRESULT_FROM_WIN32(ERROR_ALREADY_INITIALIZED) ($800704DF)

#DebutLu = 64                        ; on lit d'abord l'en-tête et la description de la première vignette
#VignetteMax = 4194304               ; une vignette plus grosse que ça est refusée
#CoteMax = 4096                      ; une vignette de plus de 4096 pixels de côté aussi
#FichierMax = 1073741824             ; un fichier de plus de 1 Go n'est pas décompressé pour sa miniature
#PixelsMax = 100000000               ; ni une image de plus de 100 millions de pixels (mémoire)
#FilsMax = 3                         ; la décompression avance sur 3 cœurs au plus (un par couleur)

Structure Objet                      ; une miniature demandée par Windows
  *vt                                ; ses méthodes IThumbnailProvider (avec IUnknown)
  *vtInit                            ; ses méthodes IInitializeWithStream
  refs.l
  *donnees                           ; le début du fichier (en-tête et vignettes)
  taille.q                           ; ce qui en est lu
  fin.l                              ; 1: le fichier est lu jusqu'au bout
EndStructure

Structure Fabrique
  *vt
EndStructure

Structure Nombres16
  b.q[16]
EndStructure

Structure Decodage                   ; une décompression: les 16 nombres du codeur Rapide, et ce que ses fils regardent
  b.q[16]
  depart.l                           ; 0: les fils attendent ; 1: au travail ; -1: rien à faire
  avance.q                           ; (le compteur de lignes du codeur)
  arret.q                            ; (la demande d'arrêt du codeur: jamais)
EndStructure

Global Dim VtMin.i(3)                ; QueryInterface, AddRef, Release, GetThumbnail
Global Dim VtInit.i(3)               ; QueryInterface, AddRef, Release, Initialize
Global Dim VtFab.i(4)                ; QueryInterface, AddRef, Release, CreateInstance, LockServer
Global LaFabrique.Fabrique
Global Objets.l, Verrous.l
Global VerrouDecodage                ; une seule décompression à la fois (mémoire: environ 420 Mo pour 1273 x 1018)

; --- l'objet: IUnknown et IThumbnailProvider ---
Procedure.l Min_QueryInterface(*this.Objet, *riid, *ppv.Integer)
  If *ppv = 0: ProcedureReturn #R_POINTEUR: EndIf
  If CompareMemory(*riid, ?IID_IUnknown, 16) Or CompareMemory(*riid, ?IID_IThumbnailProvider, 16)
    *ppv\i = *this
  ElseIf CompareMemory(*riid, ?IID_IInitializeWithStream, 16)
    *ppv\i = *this + OffsetOf(Objet\vtInit)
  Else
    *ppv\i = 0
    ProcedureReturn #R_PASINTERFACE
  EndIf
  *this\refs = *this\refs + 1
  ProcedureReturn #R_OK
EndProcedure

Procedure.l Min_AddRef(*this.Objet)
  *this\refs = *this\refs + 1
  ProcedureReturn *this\refs
EndProcedure

Procedure.l Min_Release(*this.Objet)
  Protected r.l
  *this\refs = *this\refs - 1
  r = *this\refs
  If r = 0
    If *this\donnees: FreeMemory(*this\donnees): EndIf
    FreeMemory(*this)
    Objets = Objets - 1
  EndIf
  ProcedureReturn r
EndProcedure

; --- relit une vignette rangée dans le fichier et la ramène à tw x th dans *rvb (R, V, B) ; renvoie 1, ou 0 ---
Procedure RelireVignette(*d, *v.VignetteLue, *rvb, tw, th)
  Protected nb.Nombres16, t.q, *mem, *vig, vl = *v\l, vh = *v\h, ok
  nb\b[6] = vl: nb\b[7] = vh: nb\b[12] = tw: nb\b[13] = th
  t = Vignette(0, @nb)
  If t > 0: *mem = AllocateMemory(t): EndIf
  *vig = AllocateMemory(vl * vh * 3 + 64)
  If *mem And *vig
    nb\b[0] = *mem: nb\b[1] = t: nb\b[8] = *vig: nb\b[9] = *v\q: nb\b[10] = *d + *v\pos: nb\b[11] = *v\n: nb\b[14] = *rvb
    If Vignette(3, @nb) = 1
      If tw = vl And th = vh          ; déjà à la bonne taille (une miniature de 256 en « très grandes icônes »)
        CopyMemory(*vig, *rvb, vl * vh * 3)
        ok = 1
      ElseIf Vignette(4, @nb) = 1
        ok = 1
      EndIf
    EndIf
  EndIf
  If *mem: FreeMemory(*mem): EndIf
  If *vig: FreeMemory(*vig): EndIf
  ProcedureReturn ok
EndProcedure

; --- le dossier du cache des miniatures du programme: %LOCALAPPDATA%\PB-SuperImageCompressor (le même que dans le
; programme ; pas le dossier Temp, qui peut être un autre dans le processus isolé des miniatures) ---
Procedure.s DossierMiniatures()
  Protected d.s = GetEnvironmentVariable("LOCALAPPDATA")
  If d = "": ProcedureReturn GetTemporaryDirectory(): EndIf
  If Right(d, 1) <> "\": d = d + "\": EndIf
  ProcedureReturn d + "PB-SuperImageCompressor\"
EndProcedure

; --- la miniature gardée par le programme dans son cache (juste après la compression): son nom vient de l'en-tête du
; .pbsic (empreinte CRC32 de l'image, taille du flux, dimensions), comme dans le programme ---
Procedure.s NomMiniatureCache(*d)
  ProcedureReturn DossierMiniatures() + "PBSIC_" + RSet(Hex(PeekL(*d + 18) & $FFFFFFFF), 8, "0") + "_" + Str(PeekL(*d + 22) & $FFFFFFFF) + "_" + Str(PeekL(*d + 10)) + "x" + Str(PeekL(*d + 14)) + ".mini"
EndProcedure

; --- lit cette miniature (« PBSV », largeur, hauteur, qualité, taille, puis la vignette codée) et la ramène à tw x th
; dans *rvb ; renvoie 1, ou 0 (pas dans le cache, abîmée, ou plus petite que la taille demandée) ---
Procedure LireMiniatureCache(nom.s, *rvb, tw, th)
  Protected fic, *buf, v.VignetteLue, ok
  fic = ReadFile(#PB_Any, nom)
  If fic = 0: ProcedureReturn 0: EndIf
  If ReadLong(fic) = $56534250
    v\l = ReadLong(fic): v\h = ReadLong(fic): v\q = ReadLong(fic): v\n = ReadLong(fic): v\pos = 0
    If v\l >= 1 And v\h >= 1 And v\l <= #CoteMax And v\h <= #CoteMax And tw <= v\l And th <= v\h And v\n > 0 And v\n <= #VignetteMax And Lof(fic) = 20 + v\n
      *buf = AllocateMemory(v\n + 64)
      If *buf
        If ReadData(fic, *buf, v\n) = v\n: ok = RelireVignette(*buf, @v, *rvb, tw, th): EndIf
        FreeMemory(*buf)
      EndIf
    EndIf
  EndIf
  CloseFile(fic)
  ProcedureReturn ok
EndProcedure

; --- un fil de la décompression ---
Procedure FilDecodage(*t.Decodage)
  While *t\depart = 0
    Delay(1)
  Wend
  If *t\depart = 1: ImageCM(3, *t + OffsetOf(Decodage\b)): EndIf
EndProcedure

; --- décompresse l'image entière d'un .pbsic du codeur Rapide V4 (*d: le fichier, ses n octets ; le flux commence à
; pos), puis la réduit en *rvb (R, V, B, tw x th) ; renvoie 1, ou 0 (format que cette DLL ne lit pas, fichier abîmé ou
; coupé, pas assez de mémoire). Une seule décompression à la fois (VerrouDecodage) ---
Procedure DecompresserMiniature(*d, n.q, pos.q, *rvb, tw, th)
  Protected W = PeekL(*d + 10), H = PeekL(*d + 14), NC = PeekA(*d + 9), nflux.q = PeekL(*d + 22) & $FFFFFFFF
  Protected t.Decodage, nb.Nombres16, taille.q, tv.q, *mem, *px, *memv, nfils, crees, i, ok
  Protected Dim fils.i(#FilsMax)
  If PeekA(*d + 5) <> 1 Or (PeekA(*d + 6) <> 12 And PeekA(*d + 6) <> 40) Or PeekA(*d + 7) <> 0: ProcedureReturn 0: EndIf   ; pas le codeur Rapide V4 (40 ; 12 avant le programme 5.4)
  If (NC <> 3 And NC <> 4) Or W < 1 Or H < 1 Or W * H > #PixelsMax Or nflux < 2 Or pos + nflux > n: ProcedureReturn 0: EndIf
  If PeekA(*d + pos) <> 5 And PeekA(*d + pos) <> 6: ProcedureReturn 0: EndIf   ; les flux 5 (« Rapide ») et 6 (« Moyen »)
  nfils = CountCPUs(#PB_System_ProcessCPUs)
  If nfils > #FilsMax: nfils = #FilsMax: EndIf
  If nfils < 1: nfils = 1: EndIf
  If PeekA(*d + pos + 1) & 8: nfils = 1: EndIf                 ; mode « taux maxi »: un seul fil
  LockMutex(VerrouDecodage)
  FillMemory(@t, SizeOf(Decodage), 0)
  t\b[2] = W: t\b[3] = H: t\b[4] = NC
  taille = ImageCM(0, @t + OffsetOf(Decodage\b))
  If taille > 0
    *mem = AllocateMemory(taille + 64)
    *px = AllocateMemory(W * H * NC + 64)
  EndIf
  If *mem And *px
    t\b[0] = *mem: t\b[1] = taille + 64: t\b[5] = *px: t\b[6] = *d + pos: t\b[7] = nflux
    t\b[8] = @t\avance: t\b[9] = @t\arret
    For i = 1 To nfils - 1            ; les autres fils, qui attendent le départ
      fils(i) = CreateThread(@FilDecodage(), @t)
      If fils(i): crees = crees + 1: EndIf
    Next
    t\b[13] = crees + 1               ; exactement le nombre de fils qui travailleront (celui-ci compris)
    If ImageCM(2, @t + OffsetOf(Decodage\b)) = 1
      t\depart = 1
      ImageCM(3, @t + OffsetOf(Decodage\b))
    Else
      t\depart = -1
    EndIf
    For i = 1 To nfils - 1
      If fils(i): WaitThread(fils(i)): EndIf
    Next
    If t\depart = 1 And ImageCM(4, @t + OffsetOf(Decodage\b)) = 1: ok = 1: EndIf
  EndIf
  If *mem: FreeMemory(*mem): EndIf    ; la mémoire du codeur rendue avant de réduire
  If ok
    ok = 0
    nb\b[2] = W: nb\b[3] = H: nb\b[6] = tw: nb\b[7] = th
    tv = Vignette(0, @nb)
    If tv > 0: *memv = AllocateMemory(tv): EndIf
    If *memv
      nb\b[0] = *memv: nb\b[1] = tv: nb\b[4] = NC: nb\b[5] = *px: nb\b[8] = *rvb
      ok = Bool(Vignette(1, @nb) = 1)
      FreeMemory(*memv)
    EndIf
  EndIf
  If *px: FreeMemory(*px): EndIf
  UnlockMutex(VerrouDecodage)
  ProcedureReturn ok
EndProcedure

; GetThumbnail: la miniature du fichier, à cx pixels de côté au plus, en image 32 bits pour Windows: la miniature rangée
; (versions 4.5 à 5.0), sinon l'image entière décompressée et réduite, sinon l'aperçu
Procedure.l Min_GetThumbnail(*this.Objet, cx.l, *bmp.Integer, *alpha.Long)
  Protected *d = *this\donnees, n.q = *this\taille, pos.q, options, va.VignetteLue, vm.VignetteLue, *v.VignetteLue
  Protected W, H, tw, th, *grand, i.q, ok, bi.BITMAPINFO, *pix, hbmp
  If *bmp = 0 Or *alpha = 0: ProcedureReturn #R_POINTEUR: EndIf
  *bmp\i = 0
  If *d = 0 Or n < 30: ProcedureReturn #R_ECHEC: EndIf
  If PeekS(*d, 5, #PB_Ascii) <> "PBSIC": ProcedureReturn #R_ECHEC: EndIf
  ; (1.5) seulement les fichiers de ce codeur (40 ; 12 avant le programme 5.4), sans perte: dans ceux des autres codeurs
  ; de PB-SuperImageCompressor Expérimental, l'octet des options ne dit pas s'il y a un aperçu
  If PeekA(*d + 5) <> 1 Or (PeekA(*d + 6) <> 12 And PeekA(*d + 6) <> 40) Or PeekA(*d + 7) <> 0: ProcedureReturn #R_ECHEC: EndIf
  If cx < 16: cx = 16: EndIf
  If cx > 2048: cx = 2048: EndIf
  options = PeekA(*d + 8)
  pos = 26
  If options & 1                      ; l'aperçu (bit 0)
    If LireVignette(*d, n, @pos, @va) = 0: ProcedureReturn #R_ECHEC: EndIf
  EndIf
  If options & 2                      ; la miniature (bit 1, versions 4.5 à 5.0): prise telle quelle
    If LireVignette(*d, n, @pos, @vm) = 0: ProcedureReturn #R_ECHEC: EndIf
    *v = @vm
  EndIf
  If *v = 0                           ; pas de miniature rangée: l'image entière, décompressée et réduite
    W = PeekL(*d + 10): H = PeekL(*d + 14)
    If W >= 1 And H >= 1
      If W >= H                       ; cx pixels de côté, mais jamais plus grande que l'image
        tw = cx: If tw > W: tw = W: EndIf
        th = (H * tw + W / 2) / W
      Else
        th = cx: If th > H: th = H: EndIf
        tw = (W * th + H / 2) / H
      EndIf
      If tw < 1: tw = 1: EndIf
      If th < 1: th = 1: EndIf
      *grand = AllocateMemory(tw * th * 3 + 64)
      If *grand
        ok = LireMiniatureCache(NomMiniatureCache(*d), *grand, tw, th)   ; gardée par le programme: rien à décompresser
        If ok = 0: ok = DecompresserMiniature(*d, n, pos, *grand, tw, th): EndIf
        If ok = 0: FreeMemory(*grand): *grand = 0: EndIf
      EndIf
    EndIf
    If ok = 0 And options & 1: *v = @va: EndIf   ; illisible ici: l'aperçu, s'il y en a un
  EndIf
  If ok = 0 And *v                    ; une vignette rangée, ramenée à cx pixels de côté
    If *v\l > #CoteMax Or *v\h > #CoteMax: ProcedureReturn #R_ECHEC: EndIf
    If *v\l >= *v\h
      tw = cx: th = (*v\h * cx + *v\l / 2) / *v\l
    Else
      th = cx: tw = (*v\l * cx + *v\h / 2) / *v\h
    EndIf
    If tw < 1: tw = 1: EndIf
    If th < 1: th = 1: EndIf
    *grand = AllocateMemory(tw * th * 3 + 64)
    If *grand: ok = RelireVignette(*d, *v, *grand, tw, th): EndIf
  EndIf
  If ok
    bi\bmiHeader\biSize = SizeOf(BITMAPINFOHEADER)
    bi\bmiHeader\biWidth = tw
    bi\bmiHeader\biHeight = -th       ; lignes de haut en bas
    bi\bmiHeader\biPlanes = 1
    bi\bmiHeader\biBitCount = 32
    bi\bmiHeader\biCompression = #BI_RGB
    hbmp = CreateDIBSection_(0, @bi, #DIB_RGB_COLORS, @*pix, 0, 0)
    If hbmp And *pix
      For i = 0 To tw * th - 1        ; B, V, R, opaque
        PokeA(*pix + i * 4, PeekA(*grand + i * 3 + 2))
        PokeA(*pix + i * 4 + 1, PeekA(*grand + i * 3 + 1))
        PokeA(*pix + i * 4 + 2, PeekA(*grand + i * 3))
        PokeA(*pix + i * 4 + 3, 255)
      Next
      *bmp\i = hbmp
      *alpha\l = 1                    ; WTSAT_RGB: pas de transparence
    ElseIf hbmp
      DeleteObject_(hbmp)
    EndIf
  EndIf
  If *grand: FreeMemory(*grand): EndIf
  If *bmp\i: ProcedureReturn #R_OK: EndIf
  ProcedureReturn #R_ECHEC
EndProcedure

; --- l'objet vu comme IInitializeWithStream (*this pointe sur son champ vtInit) ---
Procedure.l Init_QueryInterface(*this, *riid, *ppv)
  ProcedureReturn Min_QueryInterface(*this - OffsetOf(Objet\vtInit), *riid, *ppv)
EndProcedure

Procedure.l Init_AddRef(*this)
  ProcedureReturn Min_AddRef(*this - OffsetOf(Objet\vtInit))
EndProcedure

Procedure.l Init_Release(*this)
  ProcedureReturn Min_Release(*this - OffsetOf(Objet\vtInit))
EndProcedure

; lit depuis le flux voulu octets dans *buf ; renvoie le nombre d'octets lus (moins à la fin du fichier)
Procedure.q LireFlux(*flux.IStream, *buf, voulu.q)
  Protected n.q, lu.l, r.l
  While n < voulu
    lu = 0
    r = *flux\Read(*buf + n, voulu - n, @lu)
    If r < 0 Or lu <= 0: Break: EndIf
    n = n + lu
  Wend
  ProcedureReturn n
EndProcedure

; lit la suite du fichier, pour en avoir au moins voulu octets dans *o\donnees ; renvoie 1, ou 0 si le fichier est plus
; court (ou pas de mémoire)
Procedure Completer(*o.Objet, *flux.IStream, voulu.q)
  Protected *plus
  If *o\taille >= voulu: ProcedureReturn 1: EndIf
  If *o\fin Or voulu > #FichierMax: ProcedureReturn 0: EndIf
  *plus = ReAllocateMemory(*o\donnees, voulu + 64)
  If *plus = 0: ProcedureReturn 0: EndIf
  *o\donnees = *plus
  *o\taille = *o\taille + LireFlux(*flux, *o\donnees + *o\taille, voulu - *o\taille)
  If *o\taille < voulu: *o\fin = 1: ProcedureReturn 0: EndIf
  ProcedureReturn 1
EndProcedure

; Initialize: lit le début du fichier: l'en-tête, puis les vignettes rangées après lui (l'aperçu, la miniature) ; sans
; miniature rangée, tout le fichier (il sera décompressé)
Procedure.l Init_Initialize(*this, *flux.IStream, mode.l)
  Protected *o.Objet = *this - OffsetOf(Objet\vtInit), options, k, pos.q, vl.q, vh.q, vn.q, lu, nflux.q
  If *o\donnees: ProcedureReturn #R_DEJAPRET: EndIf
  If *flux = 0: ProcedureReturn #R_POINTEUR: EndIf
  *o\donnees = AllocateMemory(#DebutLu + 64)
  If *o\donnees = 0: ProcedureReturn #R_MEMOIRE: EndIf
  *o\taille = LireFlux(*flux, *o\donnees, #DebutLu)
  If *o\taille < #DebutLu: *o\fin = 1: EndIf
  If *o\taille >= 30 And PeekS(*o\donnees, 5, #PB_Ascii) = "PBSIC" And PeekA(*o\donnees + 5) = 1 And (PeekA(*o\donnees + 6) = 12 Or PeekA(*o\donnees + 6) = 40) And PeekA(*o\donnees + 7) = 0
    options = PeekA(*o\donnees + 8)
    pos = 26
    lu = 1
    For k = 0 To 1                    ; bit 0: l'aperçu ; bit 1: la miniature (après l'aperçu)
      If options & (1 << k)
        Completer(*o, *flux, pos + 32)   ; de quoi lire sa description (sauf à la fin d'un tout petit fichier)
        vl = LireNombre7(*o\donnees, *o\taille, @pos)
        vh = LireNombre7(*o\donnees, *o\taille, @pos)
        pos = pos + 1                 ; sa qualité
        vn = LireNombre7(*o\donnees, *o\taille, @pos)
        If vl < 1 Or vh < 1 Or vn < 1 Or vn > #VignetteMax: lu = 0: Break: EndIf
        If Completer(*o, *flux, pos + vn) = 0: lu = 0: Break: EndIf
        pos = pos + vn
      EndIf
    Next
    ; pas de miniature rangée, et le codeur Rapide sans perte: tout le flux est lu, pour décompresser l'image
    ; (sauf si le programme a gardé sa miniature dans son cache)
    If lu And (options & 2) = 0 And PeekA(*o\donnees + 5) = 1 And (PeekA(*o\donnees + 6) = 12 Or PeekA(*o\donnees + 6) = 40) And PeekA(*o\donnees + 7) = 0 And FileSize(NomMiniatureCache(*o\donnees)) <= 0
      nflux = PeekL(*o\donnees + 22) & $FFFFFFFF
      If pos + nflux <= #FichierMax: Completer(*o, *flux, pos + nflux): EndIf
    EndIf
  EndIf
  ProcedureReturn #R_OK
EndProcedure

; --- la fabrique (une seule, statique) ---
Procedure.l Fab_QueryInterface(*this, *riid, *ppv.Integer)
  If *ppv = 0: ProcedureReturn #R_POINTEUR: EndIf
  If CompareMemory(*riid, ?IID_IUnknown, 16) Or CompareMemory(*riid, ?IID_IClassFactory, 16)
    *ppv\i = *this
    ProcedureReturn #R_OK
  EndIf
  *ppv\i = 0
  ProcedureReturn #R_PASINTERFACE
EndProcedure

Procedure.l Fab_AddRef(*this)
  ProcedureReturn 2
EndProcedure

Procedure.l Fab_Release(*this)
  ProcedureReturn 1
EndProcedure

Procedure.l Fab_CreateInstance(*this, *outer, *riid, *ppv.Integer)
  Protected *o.Objet, r.l
  If *ppv = 0: ProcedureReturn #R_POINTEUR: EndIf
  *ppv\i = 0
  If *outer: ProcedureReturn #R_PASAGREGATION: EndIf
  *o = AllocateMemory(SizeOf(Objet))
  If *o = 0: ProcedureReturn #R_MEMOIRE: EndIf
  *o\vt = @VtMin(0)
  *o\vtInit = @VtInit(0)
  *o\refs = 1
  Objets = Objets + 1
  r = Min_QueryInterface(*o, *riid, *ppv)
  Min_Release(*o)                     ; si l'interface demandée n'existe pas, l'objet disparaît ici
  ProcedureReturn r
EndProcedure

Procedure.l Fab_LockServer(*this, verrou.l)
  If verrou: Verrous = Verrous + 1: Else: Verrous = Verrous - 1: EndIf
  ProcedureReturn #R_OK
EndProcedure

; --- les fonctions de la DLL ---
ProcedureDLL AttachProcess(Instance)  ; au chargement: les tables des méthodes
  VtMin(0) = @Min_QueryInterface(): VtMin(1) = @Min_AddRef(): VtMin(2) = @Min_Release(): VtMin(3) = @Min_GetThumbnail()
  VtInit(0) = @Init_QueryInterface(): VtInit(1) = @Init_AddRef(): VtInit(2) = @Init_Release(): VtInit(3) = @Init_Initialize()
  VtFab(0) = @Fab_QueryInterface(): VtFab(1) = @Fab_AddRef(): VtFab(2) = @Fab_Release(): VtFab(3) = @Fab_CreateInstance(): VtFab(4) = @Fab_LockServer()
  LaFabrique\vt = @VtFab(0)
  VerrouDecodage = CreateMutex()
EndProcedure

ProcedureDLL.l DllGetClassObject(*clsid, *riid, *ppv.Integer)
  If *ppv = 0: ProcedureReturn #R_POINTEUR: EndIf
  *ppv\i = 0
  If CompareMemory(*clsid, ?CLSID_Miniatures, 16) = 0: ProcedureReturn #R_CLASSEINCONNUE: EndIf
  ProcedureReturn Fab_QueryInterface(@LaFabrique, *riid, *ppv)
EndProcedure

ProcedureDLL.l DllCanUnloadNow()
  If Objets <= 0 And Verrous <= 0: ProcedureReturn #R_OK: EndIf
  ProcedureReturn #R_FAUX
EndProcedure

DataSection                          ; les identifiants (GUID, octets dans l'ordre de la mémoire)
  CLSID_Miniatures:                  ; {C272D3EF-EB1A-4BE3-B486-F6B3271271A7}, comme #CLSID_Miniatures dans le programme
  Data.a $EF, $D3, $72, $C2, $1A, $EB, $E3, $4B, $B4, $86, $F6, $B3, $27, $12, $71, $A7
  IID_IUnknown:                      ; {00000000-0000-0000-C000-000000000046}
  Data.a $00, $00, $00, $00, $00, $00, $00, $00, $C0, $00, $00, $00, $00, $00, $00, $46
  IID_IClassFactory:                 ; {00000001-0000-0000-C000-000000000046}
  Data.a $01, $00, $00, $00, $00, $00, $00, $00, $C0, $00, $00, $00, $00, $00, $00, $46
  IID_IThumbnailProvider:            ; {E357FCCD-A995-4576-B01F-234630154E96}
  Data.a $CD, $FC, $57, $E3, $95, $A9, $76, $45, $B0, $1F, $23, $46, $30, $15, $4E, $96
  IID_IInitializeWithStream:         ; {B824B49D-22AC-4161-AC8A-9916E8FA3F7F}
  Data.a $9D, $B4, $24, $B8, $AC, $22, $61, $41, $AC, $8A, $99, $16, $E8, $FA, $3F, $7F
EndDataSection

; IDE Options = PureBasic 6.41 (Windows - x64)
; ExecutableFormat = Shared dll
; CursorPosition = 2346
; FirstLine = 2294
; Folding = -----
; Optimizer
; EnableThread
; EnableXP
; Executable = PBSIC_Miniatures.dll
; Compiler = PureBasic 6.41 - C Backend (Windows - x64)
; EnableCompileCount = 6
; EnableBuildCount = 5
; EnableExeConstant