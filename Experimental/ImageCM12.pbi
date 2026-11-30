; ImageCM12.pbi : codeur rapide (ImageCM v12.9 : sans perte et ±N, N jusqu'à 32)
; Fabriqué par outils/gen_pbi.py (ne pas modifier à la main). Backend C de PureBasic 6.41 obligatoire.
; Interface : *b pointe sur 16 nombres .q (voir PB-SuperImageCompressor.pb). Résultat : taille (op 0, 1),
; 1 (op 2) ; -1 = échec ; -2 = arrêté.

Procedure.q ImageCM12(op.q, *b)
  Protected r.q
  r = -1
! typedef long long icq; typedef unsigned long long icu; typedef int ici; typedef unsigned int icw; typedef unsigned short ich; typedef unsigned char icb;
! enum { ICDMAX = 4095, ICNPMAX = 64, ICNCTX = 25, ICNIN = 160, ICNLN = 20, ICNLM = 3, ICBBITS = 20, ICBBITS2 = 22, ICTBITS = 20, ICMTB = 20, ICNMX = 8, ICNCTX2 = 16 };
! typedef struct { ich p; icb n; icb c; } icslot;
! typedef struct { ich chk; ich pad; icslot s[15]; } icbucket;
! typedef struct { ici *w; short *ws; icw *cnt; ici n, nsets, sh; } icmixer;
! typedef struct { ich *t; } icapm;
! struct icaide;
! struct icetat {
!   /* image */
!   ici W, H, NC, kA, kG, ord[4]; icb *px, *upx;     /* px : copie dans l'ordre de codage (A, G, R, B) ; upx : pixels du programme */
!   /* tables */
!   ici SQ[2 * ICDMAX + 1], STR[4096], COUT[4097], RATE[64], DT[1024]; icq INV2[256]; icb R32[ICNPMAX], R48[ICNPMAX]; ici RUN[128];
!   /* mémoires */
!   icbucket *BK; icslot *T; ich *rmA, *rmB; icw *MT2; icb *perr; ich *ploss; icb *pflag;
!   icmixer mx[ICNMX], mf, mf2, mf3, mfl; icapm a1, a2, afl;
!   icq nlw[ICNLM][4][ICNLN];
!   /* état */
!   ici mlen, mact, runW; icq mpos;
!   ici bbits, tbits, mtb;              /* tailles des tables (selon la taille de l'image) */
!   ici ver, nctx, nmx;                 /* (v11.6) version du flux (1 ou 2), nombre de contextes hachés, de mélangeurs */
!   ici near, gt, gd;                   /* (v12.4) quasi sans perte (codage) : écart max N (0 = sans perte), règle de l'écart (0, 1, 2) ;
!                                        (v12.7) gd : dégradés préservés */
!   /* codeur arithmétique */
!   icw x1, x2, x; icb *out; icq nout, maxout; const icb *in; icq nin, pin; ici dec, err;
!   icq *prog; volatile icq *stop; ici avx2;
!   volatile icq *pub; icq nvu;         /* (v11.4) suivi (voir l'en-tête) ; nvu : octets du flux qu'on sait écrits */
!   struct icaide *aide; icq ninp, ncan, canvu, nbit; /* (v12.5) fil d'aide (0 : aucun) ; blocs d'entrées lus ; commandes
!                                        « canal » écrites, prises (vu) ; bits envoyés */
!   ici amode, aetat, alig, arev, aforce; /* (v12.5) 1 : la ligne en cours avec le fil d'aide ; essai (0 en cours, 1 gardé, 2
!                                        revu) ; lignes de l'essai ; ligne de la prochaine revue ; essais seulement : 1 toujours
!                                        avec, 2 une ligne sur deux */
!   icq atH, anH, atM, anM, tsuivi, tcl, ncl;   /* temps et couleurs codées, avec et sans le fil d'aide ; temps passé à
!                                        attendre le flux (suivi, pas compté) ; temps et couleurs de la ligne en cours */
!   const icb *attendu;                 /* (v12.6) relecture de vérification : les pixels d'origine (ordre du programme), 0 sinon */
! };
! /* (v12.5) bloc d'échange avec le fil d'aide (aligné sur 64 octets) : chaque compteur sur sa ligne de cache ; les
!    entrées d'une décision en lignes de 28 nombres, chacune avec son numéro (le fil principal les attend toutes à la
!    fois : une seule attente de transfert entre les deux coeurs) */
! enum { ICAIDE_NCMD = 16, ICAIDE_NINP = 8, ICAIDE_NL = 5 };   /* (v12.6) 8 décisions : une couleur d'avance au plus */
! struct iccmd { ici k, npred, nplan, qL, v, lo, hi; ici pred[ICNPMAX]; icb ea[ICNPMAX]; };   /* (v12.6) v : la couleur si elle est connue,
!                                        -1 sinon (le fil d'aide attend chaque bit), -2 : quasi sans perte, valeurs permises lo..hi */
! struct icinp { short v[28]; icq tag; } __attribute__((aligned(64)));
! struct icnoeud { short v[2 * ICNPMAX]; icq tag; } __attribute__((aligned(64)));   /* (v12.6) entrées d'un nœud (quasi sans perte) ; tag : la couleur */
! struct icaide {
!   icq canpub; char p1[56];                 /* commandes « canal » publiées par le fil principal */
!   icq canfait; char p2[56];                /* commandes prises par le fil d'aide (leur place peut resservir) */
!   icq bitv; char p3[56];                   /* (v12.7) (numéro du bit << 16) | c0 après ce bit (toute la couleur en cours),
!                                        écrit par le fil principal (il peut avoir un bit d'avance) */
!   icq pret; struct icetat *e; icq choix, gain1, gain; char p4[24];   /* pret : 1 l'état est prêt, 2 fin (le fil d'aide
!                                        s'arrête) ; choix : 1 gardé, 2 arrêté ; gain1, gain : temps sans / avec (x 1000), au
!                                        premier essai et au dernier */
!   icq fait; char p5[56];                   /* couleurs finies par le fil d'aide (mises à jour comprises) */
!   icq valv; char p6[56];                   /* (v12.6) quasi sans perte : (couleur << 8) | valeur choisie, écrit par le fil principal */
!   struct iccmd cmd[ICAIDE_NCMD];
!   struct icinp inp[ICAIDE_NINP][2][ICAIDE_NL];   /* (v12.7) [décision][dernier bit de la couleur (la racine : 1)][ligne] */
!   struct icnoeud nd[256];                  /* (v12.6) quasi sans perte : les nœuds du sous-arbre de la couleur en cours */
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
!   /* stretch : inverse de squash sur p12 (la plus petite d dont squash(d) dépasse le milieu de la case) */
!   d = -ICDMAX;
!   for (i = 0; i < 4096; i++) {
!     ici cible = i * 16 + 8;
!     while (d < ICDMAX && e->SQ[d + ICDMAX] < cible) d++;
!     e->STR[i] = d;
!   }
!   /* coût en 1/256 bit de p (sur 4096 + 1) : 256 * (12 - log2(p)) */
!   for (i = 0; i <= 4096; i++) {
!     ici v = i * 16 + 8, ex = 0, m;
!     while ((v >> ex) > 1) ex++;
!     m = ((v << 8) >> ex) & 255;
!     e->COUT[i] = 256 * 16 - (256 * ex + ICLT[m]);
!     if (e->COUT[i] < 0) e->COUT[i] = 0;
!   }
!   for (n = 0; n < 64; n++) e->RATE[n] = 655360 / (10 * n + 16);
!   for (i = 0; i < 1024; i++) e->DT[i] = i ? (ici)(((icq)1 << 30) / (2 * i)) : 0;   /* p12 = ((2 n1 + 1) >> sh) * DT[t >> sh] >> 18 */
!   for (i = 0; i < 256; i++) e->INV2[i] = ((icq)1 << 32) / ((icq)(i + 1) * (i + 1));
!   for (i = 0; i < ICNPMAX; i++) { e->R32[i] = 32; e->R48[i] = 48; }   /* erreurs des voisins absents */
!   for (i = 0; i < 128; i++) { ici v = i, b = 0; while (v > 0) { b++; v >>= 1; } e->RUN[i] = b * 160; }   /* entrée « même bit r fois de suite » */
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
! /* (v12.4) quasi sans perte : écart permis au canal k (ordre de codage) du pixel (x, y), d'après l'image ORIGINALE
!    (upx) : 0 pour l'alpha ; règle 0 : N partout ; 1 : 1 sur les zones lisses (les 8 voisins à 3 près ou moins), N
!    ailleurs ; 2 : 1 jusqu'à 3, 2 jusqu'à 8, N au-delà ; (v12.7) 3 (N = 8) : 1 jusqu'à 3, 2 jusqu'à 8, 4 jusqu'à 16, N
!    au-delà ; avec les dégradés préservés : 0 sur les zones lisses (la valeur visée, icviser) */
! ici icgtol(const struct icetat *e, ici x, ici y, ici k) {
!   ici uk, c, d = 0, dx, dy;
!   if (k == e->kA) return 0;
!   if (!e->gd && (e->gt == 0 || e->near <= 1)) return e->near;
!   uk = e->ord[k]; c = e->upx[((icq)y * e->W + x) * e->NC + uk];
!   for (dy = -1; dy <= 1; dy++) for (dx = -1; dx <= 1; dx++) {
!     ici xx = x + dx, yy = y + dy, t;
!     if (xx < 0 || yy < 0 || xx >= e->W || yy >= e->H) continue;
!     t = (ici)e->upx[((icq)yy * e->W + xx) * e->NC + uk] - c; if (t < 0) t = -t; if (t > d) d = t;
!   }
!   if (e->gd && d <= 3) return 0;      /* (v12.7) dégradés préservés : la valeur visée (icviser), exactement */
!   if (e->gt == 0 || e->near <= 1) return e->near;
!   if (e->gt == 3) { ici t3 = d <= 3 ? 1 : d <= 8 ? 2 : d <= 16 ? 4 : d <= 32 ? 8 : d <= 64 ? 16 : 255; return t3 < e->near ? t3 : e->near; }   /* (v12.7) ±8 ; (5.9) ±16, ±32 */
!   if (e->gt == 2) return d <= 3 ? 1 : d <= 8 ? (e->near < 2 ? e->near : 2) : e->near;
!   return d <= 3 ? 1 : e->near;
! }
! /* ---------- briques ---------- */
! inline __attribute__((always_inline)) icbucket *icbuck(struct icetat *e, icw h) {
!   icbucket *b = &e->BK[h >> (32 - e->bbits)]; ich c = (ich)(h & 0xFFFF); ici i;
!   if (e->ver >= 2) {                   /* (v11.6) deux places voisines ; sinon on remplace la moins vue */
!     b = &e->BK[(h >> (32 - e->bbits)) & ~(icw)1];
!     if (c == 0) c = 1;
!     if (b[0].chk == c) return &b[0];
!     if (b[1].chk == c) return &b[1];
!     b += (b[1].s[0].n < b[0].s[0].n);
!     { icw *u = (icw *)b->s; b->chk = c; for (i = 0; i < 15; i++) u[i] = 32768u; }
!     return b;
!   }
!   if (b->chk != c) { icw *u = (icw *)b->s; b->chk = c; for (i = 0; i < 15; i++) u[i] = 32768u; }   /* p = 32768, n = 0, c = 0 */
!   return b;
! }
! inline __attribute__((always_inline)) icslot *icslotT(struct icetat *e, icw h) {
!   icslot *s = &e->T[h >> (32 - e->tbits)]; icb c = (icb)(h & 255);
!   if (s->c != c) { s->c = c; s->p = 32768; s->n = 0; }
!   return s;
! }
! /* case d'un contexte haché : p (et n) comme icslot_upd ; c = dernier bit (bit 7) et nombre de fois de suite (0 à 127) */
! inline __attribute__((always_inline)) void icslotB_upd(struct icetat *e, icslot *s, ici bit) {
!   ici f = s->c, r = f & 127; if (s->n && (f >> 7) == bit) { if (r < 127) r++; } else r = 1; s->c = (icb)(bit << 7 | r);
!   { ici p = s->p; p += (ici)((((icq)(bit << 16) - p) * e->RATE[s->n]) >> 16); if (p < 32) p = 32; if (p > 65504) p = 65504; s->p = (ich)p; if (s->n < 30) s->n++; }
! }
! inline __attribute__((always_inline)) void icslot_upd(struct icetat *e, icslot *s, ici bit) {
!   ici p = s->p;
!   p += (ici)((((icq)(bit << 16) - p) * e->RATE[s->n]) >> 16);
!   if (p < 32) p = 32; if (p > 65504) p = 65504;
!   s->p = (ich)p; if (s->n < 30) s->n++;
! }
! /* petits mélangeurs (final, décisions) : calcul exact en 64 bits */
! inline __attribute__((always_inline)) ici icmix_dot(const struct icetat *e, icmixer *m, const ici *x, ici set, ici n) { const ici *w = m->w + set * m->n; icq s = 0; ici i; for (i = 0; i < n; i++) s += (icq)w[i] * x[i]; return icclampd((ici)(s >> 16)); }
! inline __attribute__((always_inline)) void icmix_upd(icmixer *m, const ici *x, ici set, ici err, ici n, ici decroit) {
!   ici *w = m->w + set * m->n, i;
!   if (decroit) { icw c = m->cnt[set]; if (c < 65535) m->cnt[set] = c + 1; err = (ici)(((icq)err * (256 + (768 * 1024) / (1024 + (ici)c))) >> 8); }
!   for (i = 0; i < n; i++) w[i] += (ici)(((icq)x[i] * err) >> m->sh);
! }
! typedef ici icv8i __attribute__((vector_size(32)));
! typedef icw icv8u __attribute__((vector_size(32)));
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
!    seconde moitié. p12 = (2 n1 + 1) / (2 n + 2) par une table d'inverses ; les bornes G(lo) et G(lo + 2 range) restent
!    d'une décision à la suivante (une seule lecture par décision). */
! typedef unsigned short icv16 __attribute__((vector_size(32)));
! typedef short icv16s __attribute__((vector_size(32)));
! /* un écart de plus dans la case (192 + v - pred) & 255 : + 1 aux sommes cumulées de cette case à 255 (16 à la fois) */
! inline __attribute__((always_inline)) void icrm_upd(ich *s, ici v, ici pred) {
!   ici bin = (192 + v - pred) & 255, k = bin & ~15;
!   const icv16s lane = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
!   *(icv16 *)(s + k) -= (icv16)(lane >= (short)(bin & 15));       /* - (-1) dans les cases >= bin du premier bloc */
!   for (k += 16; k < 256; k += 16) *(icv16 *)(s + k) += 1;
!   if (s[255] >= 65000) for (k = 0; k < 256; k += 16) *(icv16 *)(s + k) >>= 1;
! }
! /* grands mélangeurs : poids sur 16 bits (1 = 2048, bornés à +-16), entrées |x| <= 4095 ; somme des produits modulo 2^32
!    (toujours la même partout), sortie = somme >> 11 ; mise à jour w += (x e16 + 16384) >> 15 bornée à 16 bits, avec
!    e16 = err >> 7 (|e16| <= 2047). 16 à la fois avec AVX2 (pmaddwd, pmulhrsw, paddsw : exactement ces calculs). */
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! __attribute__((target("avx2"))) ici icmix16_dot_a(const short *w, const short *x, ici n) {
!   icv8u a = {0, 0, 0, 0, 0, 0, 0, 0}; ici i; icw t = 0;
!   for (i = 0; i < n; i += 16) a += (icv8u)__builtin_ia32_pmaddwd256(*(const icv16s *)(w + i), *(const icv16s *)(x + i));
!   for (i = 0; i < 8; i++) t += a[i];
!   return (ici)t;
! }
! __attribute__((target("avx2"))) void icmix16_upd_a(short *w, const short *x, ici e16, ici n) {
!   icv16s ev; ici i;
!   for (i = 0; i < 16; i++) ev[i] = (short)e16;
!   for (i = 0; i < n; i += 16) *(icv16s *)(w + i) = __builtin_ia32_paddsw256(*(icv16s *)(w + i), __builtin_ia32_pmulhrsw256(*(const icv16s *)(x + i), ev));
! }
! #else
! ici icmix16_dot_a(const short *w, const short *x, ici n) { return 0; }
! void icmix16_upd_a(short *w, const short *x, ici e16, ici n) { }
! #endif
! inline __attribute__((always_inline)) ici icmixv_dot(icmixer *m, const short *x, ici set, ici n, const ici simd) {
!   const short *w = m->ws + set * m->n; icw t = 0; ici i;
!   if (simd) t = (icw)icmix16_dot_a(w, x, n); else for (i = 0; i < n; i++) t += (icw)(w[i] * x[i]);
!   return icclampd(((ici)t) >> 11);
! }
! inline __attribute__((always_inline)) void icmixv_upd(icmixer *m, const short *x, ici set, ici err, ici n, const ici simd) {
!   short *w = m->ws + set * m->n; icw c = m->cnt[set]; ici i, e16;
!   if (c < 65535) m->cnt[set] = c + 1;
!   err = (ici)(((icq)err * (256 + (768 * 1024) / (1024 + (ici)c))) >> 8);
!   e16 = err >> 7;
!   if (simd) icmix16_upd_a(w, x, e16, n);
!   else for (i = 0; i < n; i++) { ici v = w[i] + ((x[i] * e16 + 16384) >> 15); w[i] = (short)(v > 32767 ? 32767 : v < -32768 ? -32768 : v); }
! }
! /* (v12.5) horloge du processeur (x86 et x64 ; ailleurs 0 : le fil d'aide n'est jamais gardé) */
! icq ictemps(void) {
! #if defined(__x86_64__) || defined(__i386__)
!   return (icq)__builtin_ia32_rdtsc();
! #else
!   return 0;
! #endif
! }
! /* ---------- (v11.4) suivi : le décodeur attend que le codeur ait écrit l'octet pin (voir l'en-tête) ---------- */
! static const icq ICECHEC = -4611686018427387904LL, ICTOUT = 4611686018427387904LL;
! void icsuivre(struct icetat *e) {
!   icq v, t0;
!   if (!e->pub) { e->nvu = ICTOUT; return; }
!   t0 = ictemps();                      /* (v12.5) l'attente du flux, pas comptée dans l'essai du fil d'aide */
!   for (;;) {
!     v = __atomic_load_n(e->pub, __ATOMIC_ACQUIRE);
!     if (v >= 0) { if (v > e->pin) { e->nvu = v; e->tsuivi += ictemps() - t0; return; } }
!     else {
!       if (v == ICECHEC) { e->nin = 0; e->err = 1; } else e->nin = -1 - v;
!       e->nvu = ICTOUT; e->tsuivi += ictemps() - t0; return;
!     }
!     if (e->stop && *e->stop) { e->nin = 0; e->err = 1; e->nvu = ICTOUT; e->tsuivi += ictemps() - t0; return; }
!   }
! }
! void icpublier(struct icetat *e, icq v) { if (e->pub) __atomic_store_n(e->pub, v, __ATOMIC_RELEASE); }
! /* ---------- (v12.5) fil d'aide : attente active polie, commandes, entrées ---------- */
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
! /* la place de la prochaine commande « canal » (attend qu'elle soit libre ; le compteur du fil d'aide n'est relu que si
!    la file semble pleine) */
! struct iccmd *icaide_place(struct icetat *e) {
!   struct icaide *a = e->aide; ici n = 0;
!   while (e->ncan - e->canvu >= ICAIDE_NCMD) { e->canvu = __atomic_load_n(&a->canfait, __ATOMIC_ACQUIRE); if (e->ncan - e->canvu < ICAIDE_NCMD) break; icattente(&n); }
!   return &a->cmd[e->ncan % ICAIDE_NCMD];
! }
! void icaide_publier(struct icetat *e) { e->ncan++; __atomic_store_n(&e->aide->canpub, e->ncan, __ATOMIC_RELEASE); }
! void icaide_bit(struct icetat *e, ici c0b) { e->nbit++; __atomic_store_n(&e->aide->bitv, (e->nbit << 16) | c0b, __ATOMIC_RELEASE); }   /* (v12.7) c0b : c0 après le bit */
! /* les entrées des histogrammes pour la décision en cours (nh nombres) : toutes leurs lignes attendues ensemble ;
!    (v12.7) bp : le dernier bit de la couleur (c0 & 1 ; 1 à la racine) */
! void icaide_lire(struct icetat *e, short *x, ici nh, ici bp) {
!   struct icinp *l = e->aide->inp[e->ninp % ICAIDE_NINP][bp]; icq t = e->ninp + 1; ici n = 0, i, q, nl = (nh + 27) / 28, ok;
!   for (;;) { ok = 1; for (i = 0; i < nl; i++) ok &= __atomic_load_n(&l[i].tag, __ATOMIC_ACQUIRE) == t; if (ok) break; icattente(&n); }
!   for (i = 0; i < nl; i++) { const short *v = l[i].v; ici m = nh - 28 * i; if (m > 28) m = 28; for (q = 0; q < m; q++) x[28 * i + q] = v[q]; }
!   e->ninp++;
! }
! /* (v12.6) quasi sans perte, le fil d'aide : le nœud cp (niveau jj) et, en profondeur, ceux du dessous dont les valeurs
!    touchent lo..hi (le côté du milieu de lo..hi d'abord : la recherche y va souvent en premier) ; les bornes de chaque
!    histogramme viennent du nœud parent (Glo, Ghi) : une seule lecture de table par nœud, G(lo + rg), comme le codage */
! void icaide_sousarbre(struct icaide *a, const struct icetat *e, ici nh, const ici *hlo, const ici *hT, const ich *const *hh, ici lo, ici hi, icq vu, ici cp, ici jj, const ici *Glo, const ici *Ghi) {
!   struct icnoeud *nd = &a->nd[cp]; ici basev = (cp << (jj + 1)) & 255, rg = 1 << jj, q, c;
!   ici Gm[2 * ICNPMAX];
!   for (q = 0; q < nh; q++) {
!     ici im = hlo[q] + basev + rg, sh = 0; icw n1, t;
!     Gm[q] = (im >> 8) * hT[q] + hh[q][im & 255];
!     n1 = (icw)(Ghi[q] - Gm[q]); t = (icw)(Ghi[q] - Glo[q]) + 1;
!     if (t > 1023) sh = 22 - __builtin_clz(t);
!     nd->v[q] = (short)e->STR[(ici)((((icu)(2 * n1 + 1) >> sh) * e->DT[t >> sh]) >> 18)];
!   }
!   __atomic_store_n(&nd->tag, vu, __ATOMIC_RELEASE);
!   if (jj == 0) return;
!   for (c = 0; c < 2; c++) {
!     ici b = c ^ (((lo + hi) >> 1 >> jj) & 1), cb = basev + b * rg;
!     if (cb <= hi && cb + rg - 1 >= lo) icaide_sousarbre(a, e, nh, hlo, hT, hh, lo, hi, vu, cp * 2 + b, jj - 1, b ? Gm : Glo, b ? Ghi : Gm);
!   }
! }
! /* (v12.6) quasi sans perte : les entrées des histogrammes au nœud c0p de la couleur en cours (calculées par le fil d'aide) */
! void icaide_noeud(struct icetat *e, ici c0p, short *x, ici nh) {
!   const struct icnoeud *nd = &e->aide->nd[c0p]; ici n = 0, q;
!   while (__atomic_load_n(&nd->tag, __ATOMIC_ACQUIRE) != e->ncan) icattente(&n);
!   for (q = 0; q < nh; q++) x[q] = nd->v[q];
! }
! /* (v12.7) le fil d'aide : les entrées d'une décision (range = 1 << j) depuis les bornes lo, Glo, Ghi de ses
!    histogrammes (et Gm = G(lo + range), pour la suite) : 8 à la fois avec AVX2 ou un à la fois, le même calcul */
! inline __attribute__((always_inline)) void icaide_calc(const struct icetat *e, ici nh, ici nh8, ici range, const ich *const *hh, const ici *hT,
!     const ici *hlo, const ici *hGlo, const ici *hGhi, ici *hGm, short *xo, ici *hS, ici *hA, ici *hI, const ici simd) {
!   ici q;
!   if (!simd) for (q = 0; q < nh; q++) {
!     ici im = hlo[q] + range, Gm = (im >> 8) * hT[q] + hh[q][im & 255], sh = 0; icw n1 = (icw)(hGhi[q] - Gm), t = (icw)(hGhi[q] - hGlo[q]) + 1;
!     hGm[q] = Gm;
!     if (t > 1023) sh = 22 - __builtin_clz(t);
!     xo[q] = (short)e->STR[(ici)((((icu)(2 * n1 + 1) >> sh) * e->DT[t >> sh]) >> 18)];
!   } else {
!     for (q = 0; q < nh; q++) hS[q] = hh[q][(hlo[q] + range) & 255];
!     for (q = 0; q < nh8; q += 8) {
!       icv8i im = *(const icv8i *)(hlo + q) + range, gm = *(icv8i *)(hS + q) + (im >> 8) * *(const icv8i *)(hT + q), ghi = *(const icv8i *)(hGhi + q);
!       icv8i n1 = ghi - gm, t = ghi - *(const icv8i *)(hGlo + q) + 1, sh;
!       sh = -((t > 1023) + (t > 2047) + (t > 4095) + (t > 8191) + (t > 16383) + (t > 32767));
!       *(icv8i *)(hGm + q) = gm;
!       *(icv8u *)(hA + q) = (icv8u)(2 * n1 + 1) >> (icv8u)sh;
!       *(icv8u *)(hI + q) = (icv8u)t >> (icv8u)sh;
!     }
!     for (q = 0; q < nh; q++) hI[q] = e->DT[hI[q]];
!     for (q = 0; q < nh8; q += 8) {
!       icv8i av = *(icv8i *)(hA + q), d = *(icv8i *)(hI + q);
!       *(icv8i *)(hA + q) = (av * (d >> 11) + ((av * (d & 2047)) >> 11)) >> 7;
!     }
!     for (q = 0; q < nh; q++) xo[q] = (short)e->STR[hA[q]];
!   }
! }
! /* (v12.7) les entrées de la décision pub, place bp : chaque ligne, puis son numéro */
! inline __attribute__((always_inline)) void icaide_poser(struct icaide *a, icq pub, ici bp, const short *xo, ici nh, ici nl) {
!   struct icinp *l = a->inp[pub % ICAIDE_NINP][bp]; ici i;
!   for (i = 0; i < nl; i++) { short *v = l[i].v; ici m = nh - 28 * i, z; if (m > 28) m = 28; for (z = 0; z < m; z++) v[z] = xo[28 * i + z]; __atomic_store_n(&l[i].tag, pub + 1, __ATOMIC_RELEASE); }
! }
! /* (v12.7) les bornes après le bit b (depuis celles d'avant et Gm) ; lim : nh8 avec AVX2 (les cases de bourrage restent
!    cohérentes), nh sinon */
! inline __attribute__((always_inline)) void icaide_enfant(ici lim, ici b, ici range, const ici *lo0, const ici *Glo0, const ici *Ghi0, const ici *Gm0,
!     ici *lo1, ici *Glo1, ici *Ghi1) {
!   ici q;
!   if (b) for (q = 0; q < lim; q++) { lo1[q] = lo0[q] + range; Glo1[q] = Gm0[q]; Ghi1[q] = Ghi0[q]; }
!   else for (q = 0; q < lim; q++) { lo1[q] = lo0[q]; Glo1[q] = Glo0[q]; Ghi1[q] = Gm0[q]; }
! }
! /* (v12.7) le fil d'aide : le bit numéro *nb + 1 (le fil principal peut avoir un bit d'avance : il est dans c0) ; -1 : fin */
! inline __attribute__((always_inline)) ici icaide_prendre_bit(struct icaide *a, icq *nb) {
!   ici n1 = 0; icq bv, d;
!   for (;;) { bv = __atomic_load_n(&a->bitv, __ATOMIC_ACQUIRE); if ((bv >> 16) > *nb) break; if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 2) return -1; icattente(&n1); }
!   d = (bv >> 16) - *nb; (*nb)++;
!   return (ici)(((bv & 65535) >> (d - 1)) & 1);
! }
! /* le fil d'aide : attend que le compteur *c dépasse vu (0 : fin demandée) */
! ici icaide_attendre(struct icaide *a, icq *c, icq vu) {
!   ici n = 0;
!   while (__atomic_load_n(c, __ATOMIC_ACQUIRE) <= vu) {
!     if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 2) return 0;
!     icattente(&n);
!   }
!   return 1;
! }
! /* le fil d'aide : chaque couleur (commande « canal ») : le choix des histogrammes (comme icpixel), puis pour chaque
!    décision leurs entrées (comme icpixel, 8 à la fois avec AVX2 ou un à la fois : le même calcul), le bit (commande
!    « bit »), les bornes ; à la fin, leurs mises à jour. (v12.7) Au décodage, les entrées des deux décisions suivantes
!    possibles, avant le bit (trois jeux de bornes : celui de la décision en cours et ceux de ses deux suites) */
! inline __attribute__((always_inline)) void icaide_boucle_g(struct icaide *a, const ici simd) {
!   struct icetat *e; icq vu = 0, pub = 0, nb = 0; ici n0 = 0, q, j, k, npred, nplan, qL, nrmq, nh, nh8, nl, c0, bit, vk;
!   ici pred[ICNPMAX], rmq[ICNPMAX]; short xo[2 * ICNPMAX];
!   ici sl[3][2 * ICNPMAX] __attribute__((aligned(32))), hT[2 * ICNPMAX] __attribute__((aligned(32))), sGlo[3][2 * ICNPMAX] __attribute__((aligned(32)));
!   ici sGhi[3][2 * ICNPMAX] __attribute__((aligned(32))), sGm[3][2 * ICNPMAX] __attribute__((aligned(32))), hS[2 * ICNPMAX] __attribute__((aligned(32)));
!   ici hA[2 * ICNPMAX] __attribute__((aligned(32))), hI[2 * ICNPMAX] __attribute__((aligned(32)));
!   ici *hlo = sl[0], *hGlo = sGlo[0], *hGhi = sGhi[0], *hGm = sGm[0];   /* (v12.7) le jeu 0 : la racine (et le quasi sans perte) */
!   const ich *hh[2 * ICNPMAX];
!   ich *hsA[ICNPMAX], *hsB[ICNPMAX];
!   while (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 0) icattente(&n0);
!   if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) != 1) return;
!   e = a->e;
!   for (;;) {
!     struct iccmd *cm;
!     if (!icaide_attendre(a, &a->canpub, vu)) return;
!     cm = &a->cmd[vu % ICAIDE_NCMD];
!     k = cm->k; npred = cm->npred; nplan = cm->nplan; qL = cm->qL; vk = cm->v; nrmq = 0;
!     for (q = 0; q < npred; q++) {
!       ici g = q < nplan ? (q < 7 ? 0 : 1) : q >= npred - 4 ? (q == npred - 1 ? 5 : 4) : (q - nplan < 16 ? 2 : 3);
!       ici ea = cm->ea[q];
!       pred[q] = cm->pred[q];
!       hsA[q] = e->rmA + ((icq)((q * 4 + k) * 32 + ea)) * 256;
!       hsB[q] = e->rmB + ((icq)((q * 4 + k) * 16 + qL)) * 256;
!       if (g == 1 || g == 2 || g == 3 || g == 5) rmq[nrmq++] = q;
!     }
!     vu++; __atomic_store_n(&a->canfait, vu, __ATOMIC_RELEASE);
!     nh = 0;
!     for (q = 0; q < nrmq; q++) {
!       ici r = rmq[q], hc2;
!       for (hc2 = 0; hc2 < 2; hc2++) {
!         const ich *sp = hc2 ? hsB[r] : hsA[r]; ici lo = 447 - pred[r];
!         hh[nh] = sp; hT[nh] = sp[255]; hlo[nh] = lo; hGlo[nh] = (lo >> 8) * hT[nh] + sp[lo & 255]; hGhi[nh] = hGlo[nh] + hT[nh]; nh++;
!       }
!     }
!     for (nh8 = nh; nh8 & 7; nh8++) { hT[nh8] = 0; hlo[nh8] = 0; hGlo[nh8] = 0; hGhi[nh8] = 0; hS[nh8] = 0; }
!     nl = (nh + 27) / 28;
!     c0 = 1;
!     if (vk == -2) {   /* (v12.6) quasi sans perte : chaque nœud dont les valeurs touchent lo..hi (en profondeur) */
!       icaide_sousarbre(a, e, nh, hlo, hT, hh, cm->lo, cm->hi, vu, 1, 7, hGlo, hGhi);
!       { ici n1 = 0; icq vv;   /* la valeur choisie par le fil principal */
!         for (;;) { vv = __atomic_load_n(&a->valv, __ATOMIC_ACQUIRE); if ((vv >> 8) >= vu) break; if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 2) return; icattente(&n1); }
!         c0 = (ici)(vv & 255) + 256; }
!     } else {
!       /* (v12.7) la racine (place 1), puis à chaque décision : couleur connue, la bonne suite seulement (place : son bit) ;
!          sinon les deux suites possibles (places 0 et 1), puis le bit trouvé par le fil principal, qui choisit le jeu de
!          bornes de la décision suivante */
!       ici cur = 0, lim = simd ? nh8 : nh;
!       icaide_calc(e, nh, nh8, 128, hh, hT, sl[0], sGlo[0], sGhi[0], sGm[0], xo, hS, hA, hI, simd);
!       icaide_poser(a, pub, 1, xo, nh, nl); pub++;
!       for (j = 7; j >= 0; j--) {
!         ici range = 1 << j;
!         if (j == 0) bit = vk >= 0 ? vk & 1 : icaide_prendre_bit(a, &nb);
!         else if (vk >= 0) {   /* (v12.6) couleur connue : sans attendre le fil principal */
!           bit = (vk >> j) & 1;
!           if (bit) { for (q = 0; q < lim; q++) { sl[cur][q] += range; sGlo[cur][q] = sGm[cur][q]; } } else { for (q = 0; q < lim; q++) sGhi[cur][q] = sGm[cur][q]; }
!           icaide_calc(e, nh, nh8, range >> 1, hh, hT, sl[cur], sGlo[cur], sGhi[cur], sGm[cur], xo, hS, hA, hI, simd);
!           icaide_poser(a, pub, bit, xo, nh, nl); pub++;
!         } else {              /* (v12.7) décodage : les deux suites, puis le bit */
!           ici c1 = cur == 0 ? 1 : 0, c2 = cur == 2 ? 1 : 2, b;
!           for (b = 0; b < 2; b++) {
!             ici cb = b ? c2 : c1;
!             icaide_enfant(lim, b, range, sl[cur], sGlo[cur], sGhi[cur], sGm[cur], sl[cb], sGlo[cb], sGhi[cb]);
!             icaide_calc(e, nh, nh8, range >> 1, hh, hT, sl[cb], sGlo[cb], sGhi[cb], sGm[cb], xo, hS, hA, hI, simd);
!             icaide_poser(a, pub, b, xo, nh, nl);
!           }
!           pub++;
!           bit = icaide_prendre_bit(a, &nb);
!           if (bit >= 0) cur = bit ? c2 : c1;
!         }
!         if (bit < 0) return;
!         c0 = c0 * 2 + bit;
!       }
!     }
!     { ici v = c0 - 256; for (q = 0; q < nrmq; q++) { ici r = rmq[q]; icrm_upd(hsA[r], v, pred[r]); icrm_upd(hsB[r], v, pred[r]); } }
!     __atomic_store_n(&a->fait, vu, __ATOMIC_RELEASE);
!   }
! }
! void icaide_boucle1(struct icaide *a) { icaide_boucle_g(a, 0); }
! /* (v12.5) le choix, entre deux lignes (mêmes octets dans tous les cas) : on compare le temps d'une couleur codée
!    (les pixels unis ne comptent pas : le fil d'aide n'y fait rien), une ligne sans le fil d'aide, une ligne avec, à
!    partir de la ligne 8 (les 8 premières, sans, mettent les mémoires en route : elles ne faussent pas l'essai), au
!    moins 2 lignes et 3 000 couleurs de chaque côté (64 lignes au plus) ; gardé s'il fait gagner au moins 5 % ; arrêté
!    tout de suite s'il fait perdre plus de 25 % (dès 300 couleurs de chaque côté : l'essai coûte peu même sur un PC où
!    les coeurs se passent mal la main) ; revu toutes les 512 lignes (2 lignes et 1 500 couleurs de chaque côté, 32
!    lignes au plus) ; pas pour une petite image (moins de 16 lignes ou de 65 536 pixels) ; arrêté, le fil d'aide s'en va
!    (le fil principal reprend les histogrammes) */
! void icaide_reprendre(struct icetat *e) {   /* le fil d'aide a fini tout ce qu'il avait reçu */
!   ici n = 0;
!   while (__atomic_load_n(&e->aide->fait, __ATOMIC_ACQUIRE) < e->ncan) icattente(&n);
! }
! void icaide_lacher(struct icetat *e) {
!   struct icaide *a = e->aide;
!   if (!a) return;
!   icaide_reprendre(e);
!   __atomic_store_n(&a->pret, 2, __ATOMIC_RELEASE);
!   e->aide = 0; e->amode = 0;
! }
! void icaide_avant(struct icetat *e, ici y) {
!   ici m;
!   e->tcl = 0; e->ncl = 0;
!   if (!e->aide) { e->amode = 0; return; }
!   if (e->aforce) { m = e->aforce == 1 ? 1 : !(y & 1); if (m == 0 && e->amode) icaide_reprendre(e); e->amode = m; return; }   /* (essais) */
!   if (e->H < 16 || (icq)e->W * e->H < 65536) { e->aide->choix = 2; icaide_lacher(e); return; }
!   if (y < 8) m = 0;
!   else if (e->aetat == 1) { if (y >= e->arev) { e->aetat = 2; e->alig = 0; e->atH = e->anH = e->atM = e->anM = 0; m = 0; } else m = 1; }
!   else m = e->alig & 1;                 /* l'essai et la revue : une ligne sans, une ligne avec */
!   if (m == 0 && e->amode) icaide_reprendre(e);
!   e->amode = m;
! }
! void icaide_apres(struct icetat *e, ici y) {
!   struct icaide *a = e->aide; icq nmin, lmax;
!   if (!a || y < 8 || e->aetat == 1 || e->aforce) return;
!   if (e->amode) { e->atH += e->tcl; e->anH += e->ncl; } else { e->atM += e->tcl; e->anM += e->ncl; }
!   e->alig++;
!   nmin = e->aetat == 0 ? 3000 : 1500; lmax = e->aetat == 0 ? 64 : 32;
!   if ((e->anH >= nmin && e->anM >= nmin && e->alig >= 4) || e->alig >= lmax
!       || (e->anH >= 300 && e->anM >= 300 && e->atH * e->anM * 100 > e->atM * e->anH * 125)) {   /* (bien plus lent : fini) */
!     icq g = (e->atH > 0 && e->anH > 0 && e->anM > 0) ? (e->atM * e->anH * 1000) / (e->atH * e->anM) : 0;   /* temps sans / avec */
!     a->gain = g; if (!a->choix) a->gain1 = g;
!     if (e->anH >= 200 && e->anM >= 200 && e->atH > 0 && e->atH * e->anM * 100 <= e->atM * e->anH * 95) { a->choix = 1; e->aetat = 1; e->arev = y + 512; }
!     else { a->choix = 2; icaide_lacher(e); }
!   }
! }
! /* ---------- codeur arithmétique (32 bits, p sur 16 bits = probabilité que le bit vaille 1) ---------- */
! inline __attribute__((always_inline)) ici iccode(struct icetat *e, ici p16, ici bit) {
!   icw xm = e->x1 + (icw)(((icu)(e->x2 - e->x1) * (icw)p16) >> 16);
!   if (e->dec) bit = e->x <= xm;
!   if (bit) e->x2 = xm; else e->x1 = xm + 1;
!   while (((e->x1 ^ e->x2) & 0xFF000000u) == 0) {
!     if (e->dec) { if (e->pin >= e->nvu) icsuivre(e); e->x = (e->x << 8) | (e->pin < e->nin ? e->in[e->pin] : 0); e->pin++; }
!     else { if (e->nout < e->maxout) e->out[e->nout] = (icb)(e->x2 >> 24); else e->err = 1; e->nout++; }
!     e->x1 <<= 8; e->x2 = (e->x2 << 8) | 255;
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
! inline __attribute__((always_inline)) icq icPI(const struct icetat *e, ici x, ici y, ici dx, ici dy) {
!   /* indice (pixel) du voisin causal, mêmes règles ; -1 si aucun */
!   ici xx = x - dx, yy = y - dy;
!   if (dy == 0) { if (xx < 0) return y > 0 ? (icq)(y - 1) * e->W : -1; return (icq)y * e->W + xx; }
!   if (yy < 0) { if (y == 0) return x > 0 ? (icq)x - 1 : -1; yy = 0; }
!   if (xx < 0) xx = 0; if (xx >= e->W) xx = e->W - 1;
!   return (icq)yy * e->W + xx;
! }
! inline __attribute__((always_inline)) icw icpixh(const struct icetat *e, icq i) { icw h = 0x1234567u; ici k; if (i < 0) return 0x7777u; for (k = 0; k < e->NC; k++) h = h * 263 + e->px[i * e->NC + k]; return h; }
! inline __attribute__((always_inline)) ici iceqp(const struct icetat *e, icq a, icq b) { ici k; for (k = 0; k < e->NC; k++) if (e->px[a * e->NC + k] != e->px[b * e->NC + k]) return 0; return 1; }
! /* indices des tableaux par pixel gardés sur 3 lignes */
! inline __attribute__((always_inline)) icq icrow(const struct icetat *e, ici x, ici y) { return (icq)(y % 3) * e->W + x; }
! /* (v12.4) quasi sans perte : ce que la recherche lit du canal en cours (rempli au début du canal) */
! struct icnear {
!   struct icetat *e; icbucket **bk; const icw *hc; const ici *hT; const ich **hh;
!   ici k, x, y, nctx, nmx, nh, qa, flst, qL, best, eab, dirq, simd, mv, jreal, c0at3, tol, pv1, pv2, pv3, pv4, aid;   /* (v12.6) aid : au fil d'aide */
!   icbucket *bk7[ICNCTX]; ici hlo0[2 * ICNPMAX], dirc[12];
! };
! /* probabilité (16 bits) que le bit jj vaille 1 après le préfixe c0p, comme la calculera le codage, sans rien mettre à
!    jour (cases lues sans en créer) */
! ici icpeek(const struct icnear *n, ici c0p, ici jj) {
!   struct icetat *e = n->e;
!   short xp[ICNIN] __attribute__((aligned(32))); ici np = 0, nvp, cc, qq, mm, setp[ICNMX], dp[ICNMX], xfp[ICNMX + 3], dfp, df2p, df3p, pp, pa1p, pa2p, pfp, iap, wap, rg = 1 << jj, basev = (c0p << (jj + 1)) & 255;
!   ici k = n->k, nctx = n->nctx, nmx = n->nmx, partp = jj >= 4 ? c0p : (1 << (3 - jj)) | (c0p & ((1 << (3 - jj)) - 1));
!   if (n->aid) { const char *pn = (const char *)&e->aide->nd[c0p]; ici lq; for (lq = 0; lq < 2 * n->nh; lq += 64) __builtin_prefetch(pn + lq); }   /* (v12.6) */
!   for (cc = 0; cc < nctx; cc++) {
!     icbucket *bb = 0;
!     if (jj >= 4) bb = n->bk7[cc];
!     else { ici c04 = c0p >> (3 - jj);
!       if (n->jreal <= 3 && c04 == n->c0at3) bb = n->bk[cc];
!       else { icw h = ichash(n->hc[cc], (icw)c04); icbucket *b2 = &e->BK[(h >> (32 - e->bbits)) & ~(icw)1]; ich ck = (ich)(h & 0xFFFF); if (ck == 0) ck = 1; bb = b2[0].chk == ck ? &b2[0] : b2[1].chk == ck ? &b2[1] : 0; } }
!     if (bb) { icslot *t = &bb->s[partp - 1]; ici f = t->c, a = e->RUN[f & 127]; xp[np + cc] = t->n ? icstretch(e, t->p) : 0; xp[np + nctx + cc] = t->n == 0 ? 0 : (f >> 7) ? a : -a; }
!     else { xp[np + cc] = 0; xp[np + nctx + cc] = 0; }
!   }
!   np += 2 * nctx;
!   if (n->aid) { icaide_noeud(e, c0p, xp + np, n->nh); np += n->nh; }   /* (v12.6) calculées par le fil d'aide */
!   else for (qq = 0; qq < n->nh; qq++) {
!     ici lo2 = n->hlo0[qq] + basev, T2 = n->hT[qq], sh2 = 0; const ich *hq = n->hh[qq];
!     ici Glo2 = (lo2 >> 8) * T2 + hq[lo2 & 255], Gm2 = ((lo2 + rg) >> 8) * T2 + hq[(lo2 + rg) & 255], Ghi2 = ((lo2 + 2 * rg) >> 8) * T2 + hq[(lo2 + 2 * rg) & 255];
!     icw n12 = (icw)(Ghi2 - Gm2), t2 = (icw)(Ghi2 - Glo2) + 1;
!     if (t2 > 1023) sh2 = 22 - __builtin_clz(t2);
!     xp[np++] = e->STR[(ici)((((icu)(2 * n12 + 1) >> sh2) * e->DT[t2 >> sh2]) >> 18)];
!   }
!   for (cc = 0; cc < 12; cc++) { ici pv = icclamp255(n->dirc[cc]) | 256; xp[np++] = (pv >> (jj + 1)) == c0p ? (((pv >> jj) & 1) ? 512 : -512) : 0; }
!   { ici mv = n->mv, me = (mv >= 0 && ((mv | 256) >> (jj + 1)) == c0p) ? (mv >> jj) & 1 : -1, st = (e->mlen + 1) * 32; if (st > 2047) st = 2047; xp[np++] = me < 0 ? 0 : me ? st : -st; }
!   xp[np++] = 256;
!   nvp = (np + 15) & ~15; while (np < nvp) xp[np++] = 0;
!   setp[0] = ((k * 8 + (7 - jj)) * 8 + n->qa) * 3 + n->flst; setp[1] = (k * 8 + (7 - jj)) * 8 + (n->qL >> 1); setp[2] = k * 256 + c0p; setp[3] = k * ICNPMAX + n->best;
!   setp[4] = k * 64 + ((n->x & 7) << 3 | (n->y & 7));
!   setp[5] = ((k * 8 + (7 - jj)) * 2 + ((n->pv1 >> (jj + 1)) == c0p)) * 8 + ((n->pv2 >> (jj + 1)) == c0p) * 4 + ((n->pv3 >> (jj + 1)) == c0p) * 2 + ((n->pv4 >> (jj + 1)) == c0p);
!   setp[6] = (k * 32 + n->eab) * 8 + (7 - jj);
!   setp[7] = (k * 32 + n->dirq) * 4 + (jj >= 7 ? 0 : jj >= 6 ? 1 : jj >= 3 ? 2 : 3);
!   for (mm = 0; mm < nmx; mm++) { dp[mm] = icmixv_dot(&e->mx[mm], xp, setp[mm], np, n->simd); xfp[mm] = dp[mm]; }
!   xfp[nmx] = 0; xfp[nmx + 1] = 0; xfp[nmx + 2] = 256;
!   dfp = icmix_dot(e, &e->mf, xfp, (k * 8 + (7 - jj)) * 3 + n->flst, nmx + 3);
!   df2p = icmix_dot(e, &e->mf2, xfp, (k * 16 + n->qL) * 8 + (7 - jj), nmx + 3);
!   df3p = icmix_dot(e, &e->mf3, xfp, k * 256 + c0p, nmx + 3);
!   pp = icsquash(e, (dfp + df2p + df3p) * 21845 >> 16);
!   pa1p = icapm_p(e, &e->a1, pp, k * 256 + c0p, &iap, &wap);
!   pa2p = icapm_p(e, &e->a2, pp, ((k * 8 + (7 - jj)) * 16 + n->qL) * 32 + n->eab, &iap, &wap);
!   pfp = (2 * pp + pa1p + pa2p) >> 2; if (pfp < 1) pfp = 1; if (pfp > 65535) pfp = 65535;
!   return pfp;
! }
! /* meilleur coût (1/256 bit) pour finir le préfixe c0p du bit jj au bit 0 dans [blo, bhi] (valeurs paires, ou 255 ;
!    l'alpha : toutes) */
! ici icbest(const struct icnear *n, ici c0p, ici jj, ici blo, ici bhi, ici borne) {
!   /* (28 oct.) séparation et évaluation, mêmes octets : le coût exact s'il est sous borne, sinon une valeur >= borne ;
!      le bit le moins cher d'abord ; une branche dont le premier bit coûte déjà autant que le meilleur trouvé (ou que
!      borne) n'est pas explorée (les coûts ne sont jamais négatifs) : environ deux fois moins de icpeek */
!   struct icetat *e = n->e;
!   ici basev = (c0p << (jj + 1)) & 255, rg = 1 << jj, ok0 = basev <= bhi && basev + rg - 1 >= blo, ok1 = basev + rg <= bhi && basev + 2 * rg - 1 >= blo && !(jj == 0 && n->k != e->kA && basev != 254 && n->tol > 0), p1, k0, k1, m = 1 << 30, lim, c;
!   if (!ok0 && !ok1) return 1 << 30;
!   p1 = icpeek(n, c0p, jj);
!   k0 = e->COUT[(65536 - p1) >> 4]; k1 = e->COUT[p1 >> 4];
!   for (c = 0; c < 2; c++) {
!     ici bb = (k1 < k0) ? 1 - c : c, kb = bb ? k1 : k0;
!     if (!(bb ? ok1 : ok0)) continue;
!     lim = borne < m ? borne : m;
!     if (kb >= lim) continue;
!     kb += jj ? icbest(n, c0p * 2 + bb, jj - 1, blo, bhi, lim - kb) : 0;
!     if (kb < m) m = kb;
!   }
!   return m;
! }
! /* ---------- un pixel (codage ou décodage selon e->dec) ---------- */
! inline __attribute__((always_inline)) void icpixel(struct icetat *e, ici x, ici y, const ici simd) {
!   ici W = e->W, NC = e->NC, k, q, j, aid = e->amode;   /* (v12.5) aid : les histogrammes sont au fil d'aide (ligne en cours) */
!   icq pi = (icq)y * W + x, ri = icrow(e, x, y);
!   icw ph;
!   ici mok = 1, fl = 2, flst = 0; ici flcost = 0;
!   /* correspondance 2D */
!   ph = ichash(ichash(icpixh(e, icPI(e, x, y, 1, 0)), icpixh(e, icPI(e, x, y, 2, 0))),
!               ichash(icpixh(e, icPI(e, x, y, 1, 1)) ^ icpixh(e, icPI(e, x, y, 0, 1)) * 7, icpixh(e, icPI(e, x, y, -1, 1)) ^ icpixh(e, icPI(e, x, y, -2, 1)) * 13));
!   if (e->mlen > 0 && e->mpos + 1 < pi) { e->mpos++; e->mact = 1; }
!   else {
!     icw m = (x >= 2 && y >= 1) ? e->MT2[ph >> (32 - e->mtb)] : 0;
!     if (m) { e->mpos = m - 1; e->mact = 1; } else e->mact = 0;
!     e->mlen = 0;
!   }
!   /* décisions « égal à W », « égal à N » dans un voisinage uni */
!   if (x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN, iWW = x > 1 ? pi - 2 : iW, iNN = y > 1 ? pi - 2 * W : iN;
!     ici eq = iceqp(e, iW, iNW) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2 | iceqp(e, iW, iWW) << 3 | iceqp(e, iN, iNN) << 4 | iceqp(e, iW, iN) << 5;
!     if ((eq & 7) == 7 || (eq & 33) == 33) {
!       ici fW = e->pflag[iW], fN = e->pflag[iN], fNW = e->pflag[iNW], fNE = x + 1 < W ? e->pflag[iNE] : 3, dcs;
!       ici rq = e->runW == 0 ? 0 : e->runW < 2 ? 1 : e->runW < 4 ? 2 : e->runW < 8 ? 3 : e->runW < 16 ? 4 : e->runW < 64 ? 5 : 6;
!       ici mlq0 = e->mlen == 0 ? 0 : e->mlen < 4 ? 1 : e->mlen < 16 ? 2 : 3;
!       flst = 1;
!       for (dcs = 0; dcs < 2; dcs++) {
!         icq iref = dcs == 0 ? iW : iN; icw hf[12], cd = 0x51ED27u + dcs * 977; icslot *sf[12]; ici xf[15], c, bitf, mref, setf, df, pf, ia, wa, pa, pfin;
!         ici fn2 = fN > 2 ? 2 : fN, fw2 = fW > 2 ? 2 : fW, fnw2 = fNW > 2 ? 2 : fNW, fne2 = fNE > 2 ? 2 : fNE;
!         if (dcs == 1 && (eq & 32)) break;            /* N = W : déjà refusé */
!         mref = e->mact ? iceqp(e, e->mpos, iref) : 2;
!         hf[0] = ichash(cd + 1, eq);
!         hf[1] = ichash(cd + 2, fW | fN << 2 | fNW << 4 | fNE << 6);
!         hf[2] = ichash(cd + 3, rq | (eq & 0x24) << 4);
!         hf[3] = ichash(cd + 4, mref | mlq0 << 2);
!         hf[4] = ichash(cd + 5, icpixh(e, iref));
!         hf[5] = ichash(cd + 6, ichash(icpixh(e, iW), icpixh(e, iN)));
!         hf[6] = ichash(cd + 7, ichash(icpixh(e, iNE), icpixh(e, iNW)) ^ icpixh(e, iref));
!         hf[7] = ichash(cd + 8, eq | (fW | fN << 2) << 7);
!         hf[8] = ichash(cd + 9, ichash(ichash(icpixh(e, iW), icpixh(e, iN)), ichash(icpixh(e, iNW), icpixh(e, iNE))));
!         hf[9] = ichash(cd + 10, ichash(ichash(icpixh(e, iW), icpixh(e, iWW)), ichash(icpixh(e, iN), icpixh(e, iNN))));
!         hf[10] = ichash(cd + 11, ichash(icpixh(e, iref), (icw)(eq | rq << 7 | mref << 10)));
!         hf[11] = ichash(cd + 12, ichash(e->mact ? icpixh(e, e->mpos) : 0x12345u, icpixh(e, iref)) ^ (icw)mlq0);
!         for (c = 0; c < 12; c++) { sf[c] = icslotT(e, hf[c]); xf[c] = sf[c]->n ? icstretch(e, sf[c]->p) : 0; }
!         xf[12] = mref == 2 ? 0 : mref ? 256 + 32 * (mlq0 + 1) : -256 - 32 * (mlq0 + 1);
!         xf[13] = 256; xf[14] = ((eq >> dcs * 5) & 1) ? 256 : -256;
!         setf = (dcs * 64 + (eq & 63)) * 4 + (fW == 0) * 2 + (fN == 0);
!         df = icmix_dot(e, &e->mfl, xf, setf, 15); pf = icsquash(e, df);
!         pa = icapm_p(e, &e->afl, pf, ((dcs * 81 + fw2 * 27 + fn2 * 9 + fnw2 * 3 + fne2) * 4) + (rq > 3 ? 3 : rq), &ia, &wa);
!         pfin = (pf + pa * 3) >> 2; if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!         if (e->dec) bitf = 0; else if (!e->near) bitf = iceqp(e, pi, iref);
!         else { ici qq; bitf = 1; for (qq = 0; qq < NC; qq++) { ici dd = (ici)e->px[pi * NC + qq] - (ici)e->px[iref * NC + qq], tol = icgtol(e, x, y, qq); if (dd > tol || dd < -tol) bitf = 0; } }   /* (v12.4) */
!         bitf = iccode(e, pfin, bitf);
!         flcost += e->COUT[(bitf ? pfin : 65536 - pfin) >> 4];
!         icmix_upd(&e->mfl, xf, setf, (bitf << 16) - pf, 15, 0);
!         icapm_upd(&e->afl, ia, wa, bitf);
!         for (c = 0; c < 12; c++) icslot_upd(e, sf[c], bitf);
!         if (bitf) { fl = dcs; break; }
!         if (dcs == 1) flst = 2;
!       }
!     }
!   }
!   e->pflag[pi] = (icb)fl;
!   if (fl == 0) e->runW++; else e->runW = 0;
!   if (fl < 2) {
!     icq src = fl == 0 ? pi - 1 : pi - W;
!     for (k = 0; k < NC; k++) {
!       ici c16 = flcost >> 4;
!       e->px[pi * NC + k] = e->px[src * NC + k];
!       for (q = 0; q < ICNPMAX; q++) e->perr[(ri * NC + k) * ICNPMAX + q] = 0;
!       e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16);
!       if (e->mact && e->px[e->mpos * NC + k] != e->px[pi * NC + k]) mok = 0;
!     }
!     if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!     if (x >= 2 && y >= 1) e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1;
!     return;
!   }
!   icq tc0 = e->aide ? ictemps() - e->tsuivi : 0;   /* (v12.5) le temps des couleurs codées, pour l'essai du fil d'aide */
!   for (k = 0; k < NC; k++) {
!     ici Wv = icP(e, x, y, 1, 0, k), WWv = icP(e, x, y, 2, 0, k), WWWv = icP(e, x, y, 3, 0, k), Nv = icP(e, x, y, 0, 1, k), NNv = icP(e, x, y, 0, 2, k), NNNv = icP(e, x, y, 0, 3, k);
!     ici NWv = icP(e, x, y, 1, 1, k), NEv = icP(e, x, y, -1, 1, k), NEEv = icP(e, x, y, -2, 1, k), NWWv = icP(e, x, y, 2, 1, k), NNEv = icP(e, x, y, -1, 2, k), NNWv = icP(e, x, y, 1, 2, k);
!     ici NNEEv = icP(e, x, y, -2, 2, k), NNWWv = icP(e, x, y, 2, 2, k), NEEEv = icP(e, x, y, -3, 1, k), NNNEEv = icP(e, x, y, -2, 3, k);
!     ici ref = k > e->kG ? k - 1 : -1, npred = 0, nplan, best, qL, act, qa, loss, eavg[ICNPMAX], pred[ICNPMAX], rmq[ICNPMAX], nrmq = 0, nh;
!     ici hlo[2 * ICNPMAX] __attribute__((aligned(32))), hT[2 * ICNPMAX] __attribute__((aligned(32))), hGlo[2 * ICNPMAX] __attribute__((aligned(32)));
!     ici hGhi[2 * ICNPMAX] __attribute__((aligned(32))), hGm[2 * ICNPMAX] __attribute__((aligned(32))), hS[2 * ICNPMAX] __attribute__((aligned(32)));
!     ici hA[2 * ICNPMAX] __attribute__((aligned(32))), hI[2 * ICNPMAX] __attribute__((aligned(32))), nh8;
!     const ich *hh[2 * ICNPMAX];
!     ich *hsA[ICNPMAX], *hsB[ICNPMAX];
!     icw hc[ICNCTX], ck = (icw)k * 0x1000193u + 1, cp = 0, wp = 0, npp = 0;
!     icbucket *bk[ICNCTX]; icw hb7[ICNCTX];
!     ici dirq = 0, nctx = e->nctx, nmx = e->nmx, nlu[ICNLN], nln = 0, nlbase, cur_prev, ii, mv, mlq, v, c0, cost = 0;
!     /* (v12.6) vatt : la couleur attendue (relecture de vérification) ; vconnu : la couleur, si le fil d'aide peut la
!        connaître d'avance (codage sans perte, relecture de vérification), -1 sinon */
!     ici vatt = e->attendu ? e->attendu[pi * NC + e->ord[k]] : -1;
!     ici vconnu = !aid ? -1 : e->dec ? vatt : e->near ? -2 : e->px[pi * NC + k];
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
!     nplan = npred;
!     if (ref >= 0) {
!       ici c = e->px[pi * NC + ref];
!       ici Wr = icP(e, x, y, 1, 0, ref), Nr = icP(e, x, y, 0, 1, ref), NWr = icP(e, x, y, 1, 1, ref), NEr = icP(e, x, y, -1, 1, ref);
!       ici WWr = icP(e, x, y, 2, 0, ref), NNr = icP(e, x, y, 0, 2, ref), NNEr = icP(e, x, y, -1, 2, ref), NNWr = icP(e, x, y, 1, 2, ref);
!       pred[npred++] = c;
!       pred[npred++] = Wv + c - Wr; pred[npred++] = Nv + c - Nr; pred[npred++] = NWv + c - NWr; pred[npred++] = NEv + c - NEr;
!       pred[npred++] = icavg2(Wv, Wv + c - Wr); pred[npred++] = icavg2(Nv, Nv + c - Nr);
!       pred[npred++] = (Wv + Nv - NWv) + c - (Wr + Nr - NWr);
!       pred[npred++] = (Nv + NEv - NNEv) + c - (Nr + NEr - NNEr);
!       pred[npred++] = icmed(Wv, Nv, NWv) + c - icmed(Wr, Nr, NWr);
!       pred[npred++] = (2 * Wv - WWv) + c - (2 * Wr - WWr); pred[npred++] = (2 * Nv - NNv) + c - (2 * Nr - NNr);
!       pred[npred++] = (Wv + NEv - Nv) + c - (Wr + NEr - Nr); pred[npred++] = NNv + c - NNr; pred[npred++] = WWv + c - WWr;
!       pred[npred++] = (Nv + NWv - NNWv) + c - (Nr + NWr - NNWr);
!       if (k - 2 >= e->kG) {
!         ici c2 = e->px[pi * NC + k - 2];
!         ici W2 = icP(e, x, y, 1, 0, k - 2), N2 = icP(e, x, y, 0, 1, k - 2), NW2 = icP(e, x, y, 1, 1, k - 2), NE2 = icP(e, x, y, -1, 1, k - 2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!       }
!     }
!     /* NLMS */
!     {
!       ici vals[15], m;
!       vals[0] = Wv; vals[1] = Nv; vals[2] = NWv; vals[3] = NEv; vals[4] = WWv; vals[5] = NNv; vals[6] = NNEv; vals[7] = NWWv;
!       vals[8] = NEEv; vals[9] = WWWv; vals[10] = NNNv; vals[11] = NNWv; vals[12] = NNEEv; vals[13] = NNWWv; vals[14] = NEEEv;
!       nlbase = (Wv + Nv + 1) >> 1;
!       for (q = 0; q < 15; q++) nlu[nln++] = vals[q] - nlbase;
!       if (ref >= 0) {
!         nlu[nln++] = e->px[pi * NC + ref] - nlbase; nlu[nln++] = icP(e, x, y, 1, 0, ref) - nlbase; nlu[nln++] = icP(e, x, y, 0, 1, ref) - nlbase;
!         nlu[nln++] = (k - 2 >= e->kG) ? e->px[pi * NC + k - 2] - nlbase : 0;
!       } else { nlu[nln++] = 0; nlu[nln++] = 0; nlu[nln++] = 0; nlu[nln++] = 0; }
!       nlu[nln++] = 16;
!       for (m = 0; m < ICNLM; m++) { icq s2 = 0; for (q = 0; q < nln; q++) s2 += e->nlw[m][k][q] * nlu[q]; pred[npred++] = nlbase + (ici)(s2 >> 16); }
!     }
!     for (q = 0; q < npred; q++) pred[q] = icclamp255(pred[q]);
!     /* erreurs moyennes de chaque prédicteur autour (W, N, NW, NE, WW, NN) */
!     {
!       icq rW = x > 0 ? icrow(e, x - 1, y) : -1, rN = y > 0 ? icrow(e, x, y - 1) : -1, rNW = (x > 0 && y > 0) ? icrow(e, x - 1, y - 1) : -1;
!       icq rNE = (y > 0 && x + 1 < W) ? icrow(e, x + 1, y - 1) : -1, rWW = x > 1 ? icrow(e, x - 2, y) : -1, rNN = y > 1 ? icrow(e, x, y - 2) : -1;
!       /* voisin absent : 32 (W : 2 x 32) ; sans la ligne du dessus, N, NW et NE ensemble 192 (48 chacun, N compté 2 fois) */
!       const icb *eW = rW >= 0 ? e->perr + (rW * NC + k) * ICNPMAX : e->R32, *eWW = rWW >= 0 ? e->perr + (rWW * NC + k) * ICNPMAX : e->R32;
!       const icb *eNN = rNN >= 0 ? e->perr + (rNN * NC + k) * ICNPMAX : e->R32, *eN = e->R48, *eNW = e->R48, *eNE = e->R48;
!       if (rN >= 0) {
!         eN = e->perr + (rN * NC + k) * ICNPMAX;
!         eNW = rNW >= 0 ? e->perr + (rNW * NC + k) * ICNPMAX : e->R32; eNE = rNE >= 0 ? e->perr + (rNE * NC + k) * ICNPMAX : e->R32;
!       }
!       for (q = 0; q < npred; q++) eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!       best = 0; for (q = 1; q < npred; q++) if (eavg[q] < eavg[best]) best = q;
!       {   /* prédicteur pondéré */
!         icq sw = 0, sp = 0;
!         for (q = 0; q < npred; q++) { icq w = e->INV2[eavg[q] > 255 ? 255 : eavg[q]]; sw += w; sp += w * pred[q]; }
!         pred[npred] = icclamp255((ici)((sp + sw / 2) / sw));
!         q = npred;
!         eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!         npred++;
!       }
!       loss = 0;
!       loss += rW >= 0 ? e->ploss[rW * NC + k] : 64; loss += rN >= 0 ? e->ploss[rN * NC + k] : 64;
!       loss += rWW >= 0 ? e->ploss[rWW * NC + k] : 64; loss += rNN >= 0 ? e->ploss[rNN * NC + k] : 64;
!       loss += rNW >= 0 ? e->ploss[rNW * NC + k] : 64; loss += rNE >= 0 ? e->ploss[rNE * NC + k] : 64;
!     }
!     qL = icqlog(loss >> 3); if (qL > 15) qL = 15;
!     if (aid) {   /* (v12.5) au fil d'aide, au plus tôt : les prédictions et leurs erreurs (le choix de ses histogrammes) */
!       struct iccmd *cm = icaide_place(e);
!       cm->k = k; cm->npred = npred; cm->nplan = nplan; cm->qL = qL; cm->v = vconnu;
!       if (vconnu == -2) {   /* (v12.6) quasi sans perte : les valeurs permises (comme dans la boucle des décisions) */
!         ici vo = e->px[pi * NC + k], tl = icgtol(e, x, y, k), lo = vo - tl, hi = vo + tl; if (lo < 0) lo = 0; if (hi > 255) hi = 255;
!         if (k != e->kA && tl > 0) { lo = (lo + 1) & ~1; if (hi != 255) hi &= ~1; }   /* (v12.7) tl = 0 : la valeur visée */
!         cm->lo = lo; cm->hi = hi;
!       }
!       for (q = 0; q < npred; q++) { cm->pred[q] = pred[q]; cm->ea[q] = (icb)(eavg[q] > 31 ? 31 : eavg[q]); }
!       icaide_publier(e);
!     }
!     if (e->ver >= 2) {   /* (v11.6) direction des contours la plus régulière (vertical, horizontal, deux diagonales) et son écart */
!       ici sv = (2 * icabs(Nv - (2 * NNv - NNNv)) + icabs(Wv - (2 * NWv - NNWv)) + icabs(NEv - (2 * NNEv - icP(e, x, y, -1, 3, k)))) / 4;
!       ici sh = (2 * icabs(Wv - (2 * WWv - WWWv)) + icabs(Nv - (2 * NWv - NWWv))) / 3;
!       ici sd1 = (2 * icabs(NWv - (2 * NNWWv - icP(e, x, y, 3, 3, k))) + icabs(Nv - (2 * NNWv - icP(e, x, y, 2, 3, k))) + icabs(Wv - (2 * NWWv - icP(e, x, y, 3, 2, k)))) / 4;
!       ici sd2 = (2 * icabs(NEv - (2 * NNEEv - icP(e, x, y, -3, 3, k))) + icabs(Nv - (2 * NNEv - NNNEEv)) + icabs(NEEv - (2 * icP(e, x, y, -3, 2, k) - icP(e, x, y, -4, 3, k)))) / 4;
!       ici bd = 0, bs = sv; if (sh < bs) { bs = sh; bd = 1; } if (sd1 < bs) { bs = sd1; bd = 2; } if (sd2 < bs) { bs = sd2; bd = 3; }
!       dirq = bd * 8 + (bs == 0 ? 0 : bs < 2 ? 1 : bs < 4 ? 2 : bs < 8 ? 3 : bs < 16 ? 4 : bs < 32 ? 5 : bs < 64 ? 6 : 7);
!     }
!     act = icabs(Wv - NWv) + icabs(Nv - NWv) + icabs(Nv - NEv); qa = icqlog(act); if (qa > 7) qa = 7;
!     /* contextes hachés */
!     cur_prev = k > 0 ? e->px[pi * NC + k - 1] : 0;
!     for (q = 0; q < k; q++) cp = cp * 257 + e->px[pi * NC + q];
!     for (q = 0; q < NC; q++) { wp = wp * 257 + icP(e, x, y, 1, 0, q); npp = npp * 257 + icP(e, x, y, 0, 1, q); }
!     mv = e->mact ? e->px[e->mpos * NC + k] : -1;
!     mlq = e->mlen == 0 ? 0 : e->mlen < 2 ? 1 : e->mlen < 4 ? 2 : e->mlen < 8 ? 3 : e->mlen < 16 ? 4 : e->mlen < 32 ? 5 : 6;
!     ii = 0;
!     hc[ii++] = ichash(ck + 1, Wv | cp << 8);
!     hc[ii++] = ichash(ck + 2, Nv | cp << 8);
!     hc[ii++] = ichash(ck + 3, ichash(Wv | Nv << 8 | NWv << 16, cp));
!     hc[ii++] = ichash(ck + 4, ichash(Wv | Nv << 8 | NEv << 16, NWv | WWv << 8 | NNv << 16));
!     hc[ii++] = ichash(ck + 5, ichash(wp, cp));
!     hc[ii++] = ichash(ck + 6, ichash(npp, cp));
!     hc[ii++] = ichash(ck + 7, ichash(ichash(wp, npp), cp));
!     hc[ii++] = ichash(ck + 8, NEv | NEEv << 8 | cp << 16);
!     hc[ii++] = ichash(ck + 9, ((Wv + Nv - NWv) & 0x1FF) | cur_prev << 9);
!     hc[ii++] = ichash(ck + 10, (Wv >> 2) | (Nv >> 2) << 6 | (NWv >> 2) << 12 | (NEv >> 2) << 18 | qa << 24);
!     hc[ii++] = ichash(ck + 11, pred[best] | best << 8 | qL << 14);
!     hc[ii++] = ichash(ck + 12, (Wv + Nv) >> 1 | qL << 8);
!     hc[ii++] = ichash(ck + 13, NNv | Nv << 8 | cp << 16);
!     hc[ii++] = ichash(ck + 14, WWv | Wv << 8 | cp << 16);
!     hc[ii++] = ichash(ck + 15, Wv | NEv << 8 | (icw)(cur_prev - icP(e, x, y, 1, 0, k > 0 ? k - 1 : k) + 256) << 16);
!     hc[ii++] = ichash(ck + 16, Nv | (icw)(cur_prev - icP(e, x, y, 0, 1, k > 0 ? k - 1 : k) + 256) << 8);
!     hc[ii++] = ichash(ck + 17, pred[best] >> 1 | qa << 8 | (icw)k << 12);
!     hc[ii++] = ichash(ck + 18, (icw)(x < 4 ? x : 4) | (icw)(y < 4 ? y : 4) << 4);
!     hc[ii++] = ichash(ck + 19, ichash(Wv | Nv << 8 | NWv << 16, NEv | NEEv << 8 | NNEv << 16) ^ cp);
!     hc[ii++] = ichash(ck + 20, (icw)qL | (icw)qa << 4 | (icw)best << 8);
!     hc[ii++] = ichash(ck + 21, Wv | Nv << 8 | (icw)qL << 16);
!     hc[ii++] = ichash(ck + 22, (pred[nplan] & 255) | (icw)qL << 8 | (icw)(ref >= 0) << 12);
!     hc[ii++] = ichash(ck + 23, (icw)(mv + 1) | (icw)mlq << 9);
!     hc[ii++] = ichash(ck + 24, ichash(icpixh(e, icPI(e, x, y, 1, 1)), icpixh(e, icPI(e, x, y, -1, 1))) ^ cp * 31);
!     hc[ii++] = ichash(ck + 25, ichash(icpixh(e, icPI(e, x, y, 2, 0)), icpixh(e, icPI(e, x, y, 0, 2))) ^ ichash(wp, cp));
!     if (e->ver >= 2) {   /* (v11.6) les 16 contextes gardés */
!       static const ici garde[ICNCTX2] = {0, 1, 3, 4, 5, 6, 7, 8, 9, 12, 13, 15, 17, 18, 21, 22}; ici gi;
!       for (gi = 0; gi < ICNCTX2; gi++) hc[gi] = hc[garde[gi]];
!     }
!     for (q = 0; q < nctx; q++) {   /* (v11.6) adresses des cases du demi-octet haut, préchargées tout de suite */
!       icw h7 = ichash(hc[q], 0x10000u), i7 = (h7 >> (32 - e->bbits)) & ~(icw)1;
!       hb7[q] = h7; __builtin_prefetch(&e->BK[i7]); __builtin_prefetch(&e->BK[i7 + 1]);
!     }
!     /* histogrammes des écarts utilisés (plan d'ordre supérieur, canaux de référence, prédicteur pondéré) */
!     if (aid) {   /* (v12.5) au fil d'aide : seulement leur nombre */
!       for (q = 0; q < npred; q++) { ici g = q < nplan ? (q < 7 ? 0 : 1) : q >= npred - 4 ? (q == npred - 1 ? 5 : 4) : (q - nplan < 16 ? 2 : 3); if (g == 1 || g == 2 || g == 3 || g == 5) nrmq++; }
!       nh = 2 * nrmq; nh8 = nh;
!     } else {
!     for (q = 0; q < npred; q++) {
!       ici g = q < nplan ? (q < 7 ? 0 : 1) : q >= npred - 4 ? (q == npred - 1 ? 5 : 4) : (q - nplan < 16 ? 2 : 3);
!       ici ea = eavg[q] > 31 ? 31 : eavg[q];
!       hsA[q] = e->rmA + ((icq)((q * 4 + k) * 32 + ea)) * 256;
!       hsB[q] = e->rmB + ((icq)((q * 4 + k) * 16 + qL)) * 256;
!       if (g == 1 || g == 2 || g == 3 || g == 5) rmq[nrmq++] = q;
!     }
!     nh = 0;
!     for (q = 0; q < nrmq; q++) {
!       ici r = rmq[q], hc2;
!       for (hc2 = 0; hc2 < 2; hc2++) {
!         const ich *sp = hc2 ? hsB[r] : hsA[r]; ici lo = 447 - pred[r];          /* 191 - pred, positif */
!         hh[nh] = sp; hT[nh] = sp[255]; hlo[nh] = lo; hGlo[nh] = (lo >> 8) * hT[nh] + sp[lo & 255]; hGhi[nh] = hGlo[nh] + hT[nh]; nh++;
!       }
!     }
!     for (nh8 = nh; nh8 & 7; nh8++) { hT[nh8] = 0; hlo[nh8] = 0; hGlo[nh8] = 0; hGhi[nh8] = 0; hS[nh8] = 0; }
!     }
!     v = e->dec ? 0 : e->px[pi * NC + k];
!     struct icnear nr;                    /* (v12.4) quasi sans perte : rempli seulement au codage quasi sans perte */
!     if (e->near && !e->dec) {
!       nr.e = e; nr.bk = bk; nr.hc = hc; nr.hT = hT; nr.hh = hh; nr.k = k; nr.x = x; nr.y = y; nr.nctx = nctx; nr.nmx = nmx; nr.nh = nh;
!       nr.qa = qa; nr.flst = flst; nr.qL = qL; nr.best = best; nr.eab = eavg[best] > 31 ? 31 : eavg[best]; nr.dirq = dirq; nr.simd = simd; nr.mv = mv;
!       nr.jreal = 7; nr.c0at3 = -1; nr.tol = icgtol(e, x, y, k); nr.aid = vconnu == -2; nr.pv1 = pred[5] | 256; nr.pv2 = pred[4] | 256; nr.pv3 = pred[9] | 256; nr.pv4 = pred[8] | 256;
!       for (q = 0; q < nh; q++) nr.hlo0[q] = hlo[q];
!       nr.dirc[0] = Wv; nr.dirc[1] = Nv; nr.dirc[2] = pred[4]; nr.dirc[3] = pred[6]; nr.dirc[4] = pred[best]; nr.dirc[5] = pred[nplan]; nr.dirc[6] = pred[npred - 4]; nr.dirc[7] = pred[npred - 3];
!       nr.dirc[8] = pred[npred - 2]; nr.dirc[9] = pred[npred - 1]; nr.dirc[10] = pred[5]; nr.dirc[11] = pred[2];
!     }
!     c0 = 1;
!     for (j = 7; j >= 0; j--) {
!       short xin[ICNIN] __attribute__((aligned(32))); ici n = 0, nv, bit, c, part, c1 = (c0 << (j + 1)) & 255, range = 1 << j, mexp = -1, set[ICNMX], d[ICNMX], xf[ICNMX + 3], df, df2 = 0, df3 = 0, s3 = 0, p1f = 0, p2f = 0, p3f = 0, p, ia1, ia2, w1, w2, pa1, pa2, pfin, m;
!       icslot *s[ICNCTX];
!       ici dir[12];
!       if (e->near) nr.jreal = j;          /* (v12.4) (au décodage, near vaut toujours 0) */
!       if (vconnu == -2) {                 /* (v12.6) quasi sans perte : les lignes du nœud de cette décision */
!         const char *pn = (const char *)&e->aide->nd[c0]; ici lq; for (lq = 0; lq < 2 * nh; lq += 64) __builtin_prefetch(pn + lq);
!       }
!       if (aid && vconnu != -2 && j < 7) { /* (v12.6) les entrées du fil d'aide sont sans doute prêtes (il a une décision
!                                              d'avance, sauf pour la première de la couleur) : leurs lignes tout de suite ;
!                                              (v12.7) aussi au décodage (il a calculé les deux suites) : celle du bit trouvé */
!         const struct icinp *lp = e->aide->inp[e->ninp % ICAIDE_NINP][vatt >= 0 ? (vatt >> (j + 1)) & 1 : c0 & 1]; ici lq, nlp = (nh + 27) / 28;
!         for (lq = 0; lq < nlp; lq++) __builtin_prefetch(&lp[lq]);
!       }
!       if (j == 7) { for (c = 0; c < nctx; c++) bk[c] = icbuck(e, hb7[c]); if (e->near) for (c = 0; c < nctx; c++) nr.bk7[c] = bk[c]; }
!       else if (j == 3) {
!         icw hb[ICNCTX];
!         for (c = 0; c < nctx; c++) { icw i3; hb[c] = ichash(hc[c], (icw)c0); i3 = (hb[c] >> (32 - e->bbits)) & ~(icw)1; __builtin_prefetch(&e->BK[i3]); __builtin_prefetch(&e->BK[i3 + 1]); }
!         for (c = 0; c < nctx; c++) bk[c] = icbuck(e, hb[c]);
!         if (e->near) nr.c0at3 = c0;
!       }
!       part = j >= 4 ? c0 : (1 << (3 - j)) | (c0 & ((1 << (3 - j)) - 1));
!       for (c = 0; c < nctx; c++) {                         /* par contexte : stretch(p), puis (plus loin) la série */
!         icslot *t = &bk[c]->s[part - 1]; ici f = t->c, a = e->RUN[f & 127];
!         s[c] = t; xin[n + c] = t->n ? icstretch(e, t->p) : 0; xin[n + nctx + c] = t->n == 0 ? 0 : (f >> 7) ? a : -a;
!       }
!       n += 2 * nctx;
!       /* G(lo + range) lu, puis 8 à la fois : n1 = G(lo + 2 range) - G(lo + range), t = n + 1 ; sh = la plus petite
!          avec (t >> sh) <= 1023 (t <= 65001 : sh <= 6) ; a = (2 n1 + 1) >> sh <= 2047 ; d = DT[t >> sh] <= 2^29 ;
!          p12 = (a d) >> 18 = (a (d >> 11) + ((a (d & 2047)) >> 11)) >> 7 (exact, sur 32 bits) */
!       if (aid) { if (vconnu == -2) icaide_noeud(e, c0, xin + n, nh); else icaide_lire(e, xin + n, nh, vatt < 0 || j == 7 ? c0 & 1 : (vatt >> (j + 1)) & 1); n += nh; }    /* (v12.5) calculées par le fil d'aide ;
!                                        (v12.7) relecture V : la place du bit attendu (après un écart, e->err est mis et
!                                        le décodage continue sur le chemin du fil d'aide, comme en v12.6, sans l'attendre
!                                        sur une place qu'il n'écrira pas) */
!       else if (!simd) for (q = 0; q < nh; q++) {            /* le même calcul, un à la fois (sans AVX2) */
!         ici im = hlo[q] + range, Gm = (im >> 8) * hT[q] + hh[q][im & 255], sh = 0; icw n1 = (icw)(hGhi[q] - Gm), t = (icw)(hGhi[q] - hGlo[q]) + 1;
!         hGm[q] = Gm;
!         if (t > 1023) sh = 22 - __builtin_clz(t);
!         xin[n++] = e->STR[(ici)((((icu)(2 * n1 + 1) >> sh) * e->DT[t >> sh]) >> 18)];
!       } else {
!       for (q = 0; q < nh; q++) hS[q] = hh[q][(hlo[q] + range) & 255];
!       for (q = 0; q < nh8; q += 8) {
!         icv8i im = *(icv8i *)(hlo + q) + range, gm = *(icv8i *)(hS + q) + (im >> 8) * *(icv8i *)(hT + q), ghi = *(icv8i *)(hGhi + q);
!         icv8i n1 = ghi - gm, t = ghi - *(icv8i *)(hGlo + q) + 1, sh;
!         sh = -((t > 1023) + (t > 2047) + (t > 4095) + (t > 8191) + (t > 16383) + (t > 32767));
!         *(icv8i *)(hGm + q) = gm;
!         *(icv8u *)(hA + q) = (icv8u)(2 * n1 + 1) >> (icv8u)sh;
!         *(icv8u *)(hI + q) = (icv8u)t >> (icv8u)sh;
!       }
!       for (q = 0; q < nh; q++) hI[q] = e->DT[hI[q]];
!       for (q = 0; q < nh8; q += 8) {
!         icv8i a = *(icv8i *)(hA + q), d = *(icv8i *)(hI + q);
!         *(icv8i *)(hA + q) = (a * (d >> 11) + ((a * (d & 2047)) >> 11)) >> 7;
!       }
!       for (q = 0; q < nh; q++) xin[n++] = e->STR[hA[q]];
!       }
!       dir[0] = Wv; dir[1] = Nv; dir[2] = pred[4]; dir[3] = pred[6]; dir[4] = pred[best]; dir[5] = pred[nplan]; dir[6] = pred[npred - 4]; dir[7] = pred[npred - 3];
!       dir[8] = pred[npred - 2]; dir[9] = pred[npred - 1]; dir[10] = pred[5]; dir[11] = pred[2];
!       for (c = 0; c < 12; c++) { ici pv = icclamp255(dir[c]) | 256; xin[n++] = (pv >> (j + 1)) == c0 ? (((pv >> j) & 1) ? 512 : -512) : 0; }
!       if (mv >= 0 && ((mv | 256) >> (j + 1)) == c0) mexp = (mv >> j) & 1;
!       { ici st = (e->mlen + 1) * 32; if (st > 2047) st = 2047; xin[n++] = mexp < 0 ? 0 : mexp ? st : -st; }
!       xin[n++] = 256;
!       nv = (n + 15) & ~15; while (n < nv) xin[n++] = 0;
!       set[0] = ((k * 8 + (7 - j)) * 8 + qa) * 3 + flst; set[1] = (k * 8 + (7 - j)) * 8 + (qL >> 1); set[2] = k * 256 + c0; set[3] = k * ICNPMAX + best;
!       if (nmx > 4) {   /* (v11.6) position dans le bloc 8 x 8, accord du préfixe avec 4 prédicteurs simples, erreur du meilleur, direction */
!         ici pv1 = pred[5] | 256, pv2 = pred[4] | 256, pv3 = pred[9] | 256, pv4 = pred[8] | 256;
!         set[4] = k * 64 + ((x & 7) << 3 | (y & 7));
!         set[5] = ((k * 8 + (7 - j)) * 2 + ((pv1 >> (j + 1)) == c0)) * 8 + ((pv2 >> (j + 1)) == c0) * 4 + ((pv3 >> (j + 1)) == c0) * 2 + ((pv4 >> (j + 1)) == c0);
!         set[6] = (k * 32 + (eavg[best] > 31 ? 31 : eavg[best])) * 8 + (7 - j);
!         set[7] = (k * 32 + dirq) * 4 + (j >= 7 ? 0 : j >= 6 ? 1 : j >= 3 ? 2 : 3);
!       }
!       for (m = 0; m < nmx; m++) { d[m] = icmixv_dot(&e->mx[m], xin, set[m], n, simd); xf[m] = d[m]; }
!       xf[nmx] = 0; xf[nmx + 1] = 0; xf[nmx + 2] = 256;
!       df = icmix_dot(e, &e->mf, xf, (k * 8 + (7 - j)) * 3 + flst, nmx + 3);
!       if (e->ver >= 2) {   /* (v11.6) deux mélangeurs finaux de plus (coût récent ; préfixe), moyenne des trois */
!         df2 = icmix_dot(e, &e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), nmx + 3);
!         s3 = k * 256 + c0; df3 = icmix_dot(e, &e->mf3, xf, s3, nmx + 3);
!         p = icsquash(e, (df + df2 + df3) * 21845 >> 16); p1f = icsquash(e, df); p2f = icsquash(e, df2); p3f = icsquash(e, df3);
!       } else { p = icsquash(e, df); p1f = p; }
!       pa1 = icapm_p(e, &e->a1, p, k * 256 + c0, &ia1, &w1);
!       pa2 = icapm_p(e, &e->a2, p, ((k * 8 + (7 - j)) * 16 + qL) * 32 + (eavg[best] > 31 ? 31 : eavg[best]), &ia2, &w2);
!       pfin = (2 * p + pa1 + pa2) >> 2;
!       if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!       { ici want = (v >> j) & 1;
!         if (e->near && !e->dec) {           /* (v12.4) quasi sans perte : valeurs paires (ou 255) à l'écart permis près ; l'alpha exact */
!           ici lo = v - nr.tol, hi = v + nr.tol, ok0, ok1; if (lo < 0) lo = 0; if (hi > 255) hi = 255;
!           if (k != e->kA && nr.tol > 0) { lo = (lo + 1) & ~1; if (hi != 255) hi &= ~1; }   /* (v12.7) écart 0 : la valeur visée */
!           ok0 = c1 <= hi && c1 + range - 1 >= lo; ok1 = c1 + range <= hi && c1 + 2 * range - 1 >= lo;
!           if (j == 0 && k != e->kA && c1 != 254 && nr.tol > 0) ok1 = 0;
!           want = ok1;
!           if (ok0 && ok1) {                  /* want = (coût du 1) < (coût du 0) ; (28 oct.) le moins cher exploré d'abord, l'autre borné */
!             ici kz = e->COUT[(65536 - pfin) >> 4], ku = e->COUT[pfin >> 4], cz, cu;
!             if (!j) want = ku < kz;
!             else if (kz <= ku) { cz = kz + icbest(&nr, c0 * 2, j - 1, lo, hi, 1 << 30); cu = ku < cz ? ku + icbest(&nr, c0 * 2 + 1, j - 1, lo, hi, cz - ku) : cz; want = cu < cz; }
!             else { cu = ku + icbest(&nr, c0 * 2 + 1, j - 1, lo, hi, 1 << 30); cz = kz <= cu ? kz + icbest(&nr, c0 * 2, j - 1, lo, hi, cu + 1 - kz) : cu + 1; want = cu < cz; }
!           }
!         }
!         bit = iccode(e, pfin, want); }
!       if (vatt >= 0 && bit != ((vatt >> j) & 1)) e->err = 1;   /* (v12.6) relecture de vérification : pas le pixel attendu */
!       if (aid && vconnu == -1) icaide_bit(e, c0 * 2 + bit);   /* (v12.5) au plus tôt : le fil d'aide prépare la décision suivante */
!       cost += e->COUT[(bit ? pfin : 65536 - pfin) >> 4];
!       for (m = 0; m < nmx; m++) icmixv_upd(&e->mx[m], xin, set[m], (bit << 16) - icsquash(e, d[m]), n, simd);
!       icmix_upd(&e->mf, xf, (k * 8 + (7 - j)) * 3 + flst, (bit << 16) - p1f, nmx + 3, 0);
!       if (e->ver >= 2) {
!         icmix_upd(&e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), (bit << 16) - p2f, nmx + 3, 0);
!         icmix_upd(&e->mf3, xf, s3, (bit << 16) - p3f, nmx + 3, 0);
!       }
!       icapm_upd(&e->a1, ia1, w1, bit); icapm_upd(&e->a2, ia2, w2, bit);
!       for (c = 0; c < nctx; c++) icslotB_upd(e, s[c], bit);
!       if (!aid) { if (bit) { for (q = 0; q < nh; q++) { hlo[q] += range; hGlo[q] = hGm[q]; } } else { for (q = 0; q < nh; q++) hGhi[q] = hGm[q]; } }
!       c0 = c0 * 2 + bit;
!     }
!     v = c0 - 256;
!     e->px[pi * NC + k] = (icb)v;
!     if (aid && vconnu == -2) __atomic_store_n(&e->aide->valv, (e->ncan << 8) | v, __ATOMIC_RELEASE);   /* (v12.6) quasi sans perte */
!     /* mises à jour par pixel */
!     {
!       icq nrm = 64, g; ici m;
!       for (q = 0; q < nln; q++) nrm += (icq)nlu[q] * nlu[q];
!       for (m = 0; m < ICNLM; m++) {
!         icq s2 = 0, er;
!         for (q = 0; q < nln; q++) s2 += e->nlw[m][k][q] * nlu[q];
!         er = (icq)(v - nlbase) * 65536 - s2;
!         g = (er * 65536) / nrm;
!         for (q = 0; q < nln; q++) e->nlw[m][k][q] += ((g * nlu[q]) >> 16) >> (2 + 2 * m);
!       }
!     }
!     for (q = 0; q < npred; q++) {
!       ici er = icabs(v - pred[q]);
!       e->perr[(ri * NC + k) * ICNPMAX + q] = (icb)(er > 255 ? 255 : er);
!     }
!     if (!aid) for (q = 0; q < nrmq; q++) { ici r = rmq[q]; icrm_upd(hsA[r], v, pred[r]); icrm_upd(hsB[r], v, pred[r]); }
!     { ici c16 = cost >> 4; e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16); }
!     if (mv >= 0 && mv != v) mok = 0;
!   }
!   if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!   if (x >= 2 && y >= 1) e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1;
!   if (e->aide) { e->tcl += ictemps() - e->tsuivi - tc0; e->ncl += NC; }
! }
! /* une ligne : deux copies du même calcul, l'une avec les instructions AVX2 (plus rapide ; mêmes résultats, tout est entier) */
! void icligne(struct icetat *e, ici y) { ici x; for (x = 0; x < e->W; x++) icpixel(e, x, y, 0); }
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! __attribute__((target("avx2"))) void icligne2(struct icetat *e, ici y) { ici x; for (x = 0; x < e->W; x++) icpixel(e, x, y, 1); }
! __attribute__((target("avx2"))) void icaide_boucle2(struct icaide *a) { icaide_boucle_g(a, 1); }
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
! void icligne2(struct icetat *e, ici y) { icligne(e, y); }
! void icaide_boucle2(struct icaide *a) { icaide_boucle1(a); }
! ici icavx2(void) { return 0; }
! #endif
! /* ---------- mémoire de travail ---------- */
! void icmixer16_part(char **p, icmixer *m, ici n, ici nsets, ici w0) {
!   ici i;
!   m->n = n; m->nsets = nsets; m->sh = 0; m->w = 0;
!   m->ws = (short *)*p; *p += (((icq)n * nsets * 2) + 63) & ~(icq)63;
!   m->cnt = (icw *)*p; *p += (((icq)nsets * 4) + 63) & ~(icq)63;
!   for (i = 0; i < n * nsets; i++) m->ws[i] = (short)w0;
!   for (i = 0; i < nsets; i++) m->cnt[i] = 0;
! }
! void icmixer_part(char **p, icmixer *m, ici n, ici nsets, ici sh, ici w0) {
!   ici i;
!   m->n = n; m->nsets = nsets; m->sh = sh;
!   m->w = (ici *)*p; *p += (((icq)n * nsets * 4) + 63) & ~(icq)63;
!   m->cnt = (icw *)*p; *p += (((icq)nsets * 4) + 63) & ~(icq)63;
!   for (i = 0; i < n * nsets; i++) m->w[i] = w0;
!   for (i = 0; i < nsets; i++) m->cnt[i] = 0;
! }
! void icapm_part(struct icetat *e, char **p, icapm *a, ici n) {
!   ici c, j;
!   a->t = (ich *)*p; *p += (((icq)n * 33 * 2) + 63) & ~(icq)63;
!   for (c = 0; c < n; c++) for (j = 0; j < 33; j++) a->t[c * 33 + j] = (ich)icsquash(e, (j - 16) * 256);
! }
! ici iclog2(icq v) { ici b = 0; while (((icq)1 << b) < v && b < 40) b++; return b; }
! void ictailles(ici W, ici H, ici NC, ici ver, ici *bb, ici *tb, ici *mb) {
!   icq np = (icq)W * H;
!   *bb = iclog2(np * NC * 8); if (*bb < 14) *bb = 14; if (*bb > (ver >= 2 ? ICBBITS2 : ICBBITS)) *bb = ver >= 2 ? ICBBITS2 : ICBBITS;
!   *tb = iclog2(np * 12); if (*tb < 12) *tb = 12; if (*tb > ICTBITS) *tb = ICTBITS;
!   *mb = iclog2(np * 2); if (*mb < 10) *mb = 10; if (*mb > ICMTB) *mb = ICMTB;
! }
! icq ictaille(ici W, ici H, ici NC) {
!   icq t = sizeof(struct icetat) + 64 + (icq)W * H * (NC + 1) + 128; ici bb, tb, mb;
!   ictailles(W, H, NC, 2, &bb, &tb, &mb);
!   t += ((icq)1 << bb) * 64 + ((icq)1 << tb) * 4 + (icq)ICNPMAX * 4 * 32 * 512 + (icq)ICNPMAX * 4 * 16 * 512 + ((icq)1 << mb) * 4;
!   t += (icq)3 * W * NC * ICNPMAX + (icq)3 * W * NC * 2;
!   t += (icq)(ICNIN * 2 + 4) * (NC * 8 * 8 * 3 + NC * 8 * 8 + NC * 256 + NC * ICNPMAX + NC * 64 + NC * 8 * 16 + NC * 32 * 8 + NC * 32 * 4) + 64 * 8;   /* grands mélangeurs (poids de 16 bits) */
!   t += (ICNMX + 3) * 4 * (NC * 8 * 3 + NC * 16 * 8 + NC * 256) + 4 * (NC * 8 * 3 + NC * 16 * 8 + NC * 256) + 64 * 6 + 15 * 4 * 512 + 4 * 512;
!   t += 2 * 33 * (NC * 256 + NC * 8 * 16 * 32 + 2 * 81 * 4);
!   return t + 64 * 40;
! }
! /* une part de la mémoire de travail (multiple de 64 octets) */
! char *icprend(char **p, icq n) { char *r = *p; *p += (n + 63) & ~(icq)63; return r; }
! /* prépare tout ; renvoie 0 si la mémoire ne suffit pas */
! ici icprepare(struct icetat *e, char *mem, icq taille, ici W, ici H, ici NC, icb *px, ici ver) {
!   char *p = mem, *fin = mem + taille; icq i, n;
!   ici k, q, m;
!   e->W = W; e->H = H; e->NC = NC; e->upx = px;
!   e->ver = ver; e->nctx = ver >= 2 ? ICNCTX2 : ICNCTX; e->nmx = ver >= 2 ? ICNMX : 4;
!   e->near = 0; e->gt = 0; e->gd = 0; e->aide = 0; e->ninp = 0; e->ncan = 0; e->canvu = 0; e->nbit = 0; e->amode = 0; e->aetat = 0; e->alig = 0; e->arev = 0; e->aforce = 0;
!   e->atH = 0; e->anH = 0; e->atM = 0; e->anM = 0; e->tsuivi = 0; e->tcl = 0; e->ncl = 0; e->attendu = 0;
!   /* ordre de codage : A d'abord (s'il y en a), puis G (ou le gris), R, B ; en mémoire : (gris | R, G, B), puis A */
!   e->kA = (NC == 4 || NC == 2) ? 0 : -1; e->kG = e->kA >= 0 ? 1 : 0;
!   if (NC == 1) { e->ord[0] = 0; } else if (NC == 2) { e->ord[0] = 1; e->ord[1] = 0; }
!   else if (NC == 3) { e->ord[0] = 1; e->ord[1] = 0; e->ord[2] = 2; } else { e->ord[0] = 3; e->ord[1] = 1; e->ord[2] = 0; e->ord[3] = 2; }
!   ictables(e);
!   ictailles(W, H, NC, ver, &e->bbits, &e->tbits, &e->mtb);
!   e->BK = (icbucket *)icprend(&p, ((icq)1 << e->bbits) * (icq)sizeof(icbucket)); e->T = (icslot *)icprend(&p, ((icq)1 << e->tbits) * (icq)sizeof(icslot));
!   e->rmA = (ich *)icprend(&p, (icq)ICNPMAX * 4 * 32 * 256 * 2); e->rmB = (ich *)icprend(&p, (icq)ICNPMAX * 4 * 16 * 256 * 2);
!   e->MT2 = (icw *)icprend(&p, ((icq)1 << e->mtb) * 4);
!   e->perr = (icb *)icprend(&p, (icq)3 * W * NC * ICNPMAX); e->ploss = (ich *)icprend(&p, (icq)3 * W * NC * 2);
!   e->pflag = (icb *)icprend(&p, (icq)W * H); e->px = (icb *)icprend(&p, (icq)W * H * NC);
!   if (p > fin) return 0;
!   /* zéro partout (la mémoire vient du programme, mais par sûreté) */
!   n = ((icq)1 << e->bbits) * 16; for (i = 0; i < n; i++) ((icw *)e->BK)[i] = 0;
!   n = (icq)1 << e->tbits; for (i = 0; i < n; i++) ((icw *)e->T)[i] = 0;
!   n = (icq)ICNPMAX * 4 * 32 * 256; for (i = 0; i < n; i++) e->rmA[i] = 0;
!   n = (icq)ICNPMAX * 4 * 16 * 256; for (i = 0; i < n; i++) e->rmB[i] = 0;
!   n = (icq)1 << e->mtb; for (i = 0; i < n; i++) e->MT2[i] = 0;
!   n = (icq)3 * W * NC * ICNPMAX; for (i = 0; i < n; i++) e->perr[i] = 0;
!   n = (icq)3 * W * NC; for (i = 0; i < n; i++) e->ploss[i] = 0;
!   n = (icq)W * H; for (i = 0; i < n; i++) e->pflag[i] = 0;
!   icmixer16_part(&p, &e->mx[0], ICNIN, NC * 8 * 8 * 3, 64);
!   icmixer16_part(&p, &e->mx[1], ICNIN, NC * 8 * 8, 64);
!   icmixer16_part(&p, &e->mx[2], ICNIN, NC * 256, 64);
!   icmixer16_part(&p, &e->mx[3], ICNIN, NC * ICNPMAX, 64);
!   if (ver >= 2) {
!     icmixer16_part(&p, &e->mx[4], ICNIN, NC * 64, 64);
!     icmixer16_part(&p, &e->mx[5], ICNIN, NC * 8 * 16, 64);
!     icmixer16_part(&p, &e->mx[6], ICNIN, NC * 32 * 8, 64);
!     icmixer16_part(&p, &e->mx[7], ICNIN, NC * 32 * 4, 64);
!     icmixer_part(&p, &e->mf, ICNMX + 3, NC * 8 * 3, 15, 1 << 12);
!     icmixer_part(&p, &e->mf2, ICNMX + 3, NC * 16 * 8, 15, 1 << 12);
!     icmixer_part(&p, &e->mf3, ICNMX + 3, NC * 256, 15, 1 << 12);
!   } else icmixer_part(&p, &e->mf, 7, NC * 8 * 3, 15, 1 << 13);
!   icmixer_part(&p, &e->mfl, 15, 2 * 64 * 4, 14, 1 << 14);
!   icapm_part(e, &p, &e->a1, NC * 256); icapm_part(e, &p, &e->a2, NC * 8 * 16 * 32); icapm_part(e, &p, &e->afl, 2 * 81 * 4);
!   if (p > fin) return 0;
!   for (m = 0; m < ICNLM; m++) for (k = 0; k < 4; k++) for (q = 0; q < ICNLN; q++) e->nlw[m][k][q] = 0;
!   e->mlen = 0; e->mact = 0; e->runW = 0; e->mpos = 0;
!   e->x1 = 0; e->x2 = 0xFFFFFFFFu; e->x = 0; e->err = 0; e->nout = 0; e->pin = 0;
!   return 1;
! }
! /* (v12.7) dégradés préservés : dans les zones lisses de l'original (comme icgtol), la valeur visée devient l'original
!    adouci (flou binomial 9 x 9, poids 1 8 28 56 70 56 28 8 1 dans chaque sens, bords prolongés, arrondi), à 1 près de
!    l'original ; écrite dans px (la copie dans l'ordre de codage), lue par le codage comme l'original ailleurs */
! void icviser(struct icetat *e) {
!   static const ici BW[9] = {1, 8, 28, 56, 70, 56, 28, 8, 1};
!   ici W = e->W, H = e->H, NC = e->NC, k, x, y, i, j;
!   for (k = 0; k < NC; k++) {
!     ici uk = e->ord[k];
!     if (k == e->kA) continue;
!     for (y = 0; y < H; y++) {
!       if (e->stop && *e->stop) return;
!       for (x = 0; x < W; x++) {
!         ici c = e->upx[((icq)y * W + x) * NC + uk], d = 0, sm = 0, tv;
!         for (j = -1; j <= 1; j++) for (i = -1; i <= 1; i++) {
!           ici xx = x + i, yy = y + j, u;
!           if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue;
!           u = (ici)e->upx[((icq)yy * W + xx) * NC + uk] - c; if (u < 0) u = -u; if (u > d) d = u;
!         }
!         if (d > 3) continue;
!         for (j = -4; j <= 4; j++) {
!           ici yy = y + j, sl = 0; const icb *r;
!           if (yy < 0) yy = 0; if (yy >= H) yy = H - 1;
!           r = e->upx + (icq)yy * W * NC + uk;
!           for (i = -4; i <= 4; i++) { ici xx = x + i; if (xx < 0) xx = 0; if (xx >= W) xx = W - 1; sl += BW[i + 4] * r[(icq)xx * NC]; }
!           sm += BW[j + 4] * sl;
!         }
!         tv = (sm + 32768) >> 16; if (tv < c - 1) tv = c - 1; if (tv > c + 1) tv = c + 1; if (tv > 255) tv = 255; if (tv < 0) tv = 0;
!         e->px[((icq)y * W + x) * NC + k] = (icb)tv;
!       }
!     }
!   }
! }
! /* compresse : renvoie le nombre d'octets écrits, -1 si la place manque */
! icq iccompresse1(struct icetat *e, icb *out, icq maxout) {
!   ici x, y;
!   e->dec = 0; e->out = out; e->maxout = maxout; e->nout = 0;
!   if (maxout < 1) return -1;
!   out[0] = (icb)e->ver; e->nout = 1;            /* version du codage */
!   { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->px[i * e->NC + k] = e->upx[i * e->NC + e->ord[k]]; }
!   if (e->gd && e->near) icviser(e);   /* (v12.7) dégradés préservés */
!   for (y = 0; y < e->H; y++) {
!     if (e->nout > maxout) return -1;
!     if (e->stop && *e->stop) return -2;
!     icaide_avant(e, y);                   /* (v12.5) */
!     if (e->avx2) icligne2(e, y); else icligne(e, y);
!     icaide_apres(e, y);
!     if (e->prog) __atomic_store_n(e->prog, (icq)y + 1, __ATOMIC_RELAXED);
!     if (!e->err && e->nout <= maxout) icpublier(e, e->nout);
!   }
!   for (x = 0; x < 4; x++) { if (e->nout < maxout) out[e->nout] = (icb)(e->x1 >> 24); else e->err = 1; e->nout++; e->x1 <<= 8; }
!   if (e->near && !e->err) { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->upx[i * e->NC + e->ord[k]] = e->px[i * e->NC + k]; }   /* (v12.4) l'image refaite */
!   return e->err ? -1 : e->nout;
! }
! /* (v11.4) le codage, et sa fin publiée pour le suivi */
! icq iccompresse(struct icetat *e, icb *out, icq maxout) {
!   icq r = iccompresse1(e, out, maxout);
!   icpublier(e, r > 0 ? -1 - r : ICECHEC);
!   return r;
! }
! /* décompresse dans e->px : renvoie 1, ou 0 si les données ne sont pas d'une version connue */
! ici icdecompresse(struct icetat *e, const icb *in, icq nin) {
!   ici x, y;
!   e->dec = 1; e->in = in; e->nin = nin; e->pin = 1; e->nvu = ICTOUT;
!   if (e->pub) { e->pin = 4; e->nvu = 0; icsuivre(e); e->pin = 1; nin = e->nin; }   /* (v11.4) suivi : au moins 5 octets, ou la fin */
!   if (nin < 5 || in[0] != e->ver) return 0;
!   for (x = 0; x < 4; x++) { if (e->pin >= e->nvu) icsuivre(e); e->x = (e->x << 8) | (e->pin < e->nin ? in[e->pin] : 0); e->pin++; }
!   for (y = 0; y < e->H; y++) {
!     if (e->stop && *e->stop) return -2;
!     if (e->err) return 0;                        /* (v11.4) suivi : le codage a échoué */
!     icaide_avant(e, y);                   /* (v12.5) */
!     if (e->avx2) icligne2(e, y); else icligne(e, y);
!     icaide_apres(e, y);
!     if (e->prog) __atomic_store_n(e->prog, (icq)y + 1, __ATOMIC_RELAXED);
!   }
!   { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->upx[i * e->NC + e->ord[k]] = e->px[i * e->NC + k]; }
!   if (e->err) return 0;
!   return e->pin <= e->nin + 4 ? 1 : 0;
! }
! /* (v11.6) version du flux à relire (son premier octet) : 1 ou 2, sinon 0 ; avec un suivi, attend que cet octet
!    soit écrit (0 si le codage échoue ou si l'arrêt est demandé avant) */
! ici icversion(const icb *in, icq nin, volatile icq *pub, volatile icq *stop) {
!   icq v;
!   if (pub) for (;;) {
!     v = __atomic_load_n(pub, __ATOMIC_ACQUIRE);
!     if (v >= 1) break;
!     if (v < 0) { if (v == ICECHEC || -1 - v < 1) return 0; break; }
!     if (stop && *stop) return 0;
!   }
!   else if (nin < 1) return 0;
!   return (in[0] == 1 || in[0] == 2) ? in[0] : 0;
! }
! /* les opérations */
! {
!   icq *b = (icq *)p_b;
!   struct icetat *e; struct icaide *ctl = 0;
!   v_r = -1;
!   switch (v_op) {
!     case 0: v_r = ictaille((ici)b[2], (ici)b[3], (ici)(b[4] & 255)); break;   /* taille de la mémoire de travail */
!     case 1: case 2: {
!       char *mem = (char *)(((icq)b[0] + 63) & ~(icq)63);
!       e = (struct icetat *)mem; mem += (sizeof(struct icetat) + 63) & ~(icq)63;
!       if (b[2] < 1 || b[3] < 1 || (b[4] & 255) < 1 || (b[4] & 255) > 4 || b[4] < 0) break;
!       { icq nq = (b[4] >> 8) & 255, fa = (b[4] >> 16) & 15, fv = (b[4] >> 20) & 1;   /* (v12.4) N : 0, 1, 2 ou 4 (codage) ; (v12.6) V : op 2 */
!         if ((b[4] >> 22) != 0 || fa > 3 || (fv && (v_op != 2 || !b[12])) || (nq != 0 && (v_op != 1 || (nq != 1 && nq != 2 && nq != 4 && nq != 8 && nq != 16 && nq != 32)))) break;
!         if (((b[4] >> 21) & 1) && (v_op != 1 || nq == 0)) break;   /* (v12.7) G : au codage quasi sans perte seulement */
!         if (fa) ctl = (struct icaide *)(((icq)b[11] + 63) & ~(icq)63); }                                                   /* (v12.5) fil d'aide */
!       { ici ver = v_op == 1 ? 2 : icversion((const icb *)b[6], b[7], (volatile icq *)b[10], (volatile icq *)b[9]);
!         if (ver == 0) { v_r = 0; break; }
!         if (!icprepare(e, mem, (icq)b[1] - (mem - (char *)b[0]), (ici)b[2], (ici)b[3], (ici)(b[4] & 255), (icb *)b[5], ver)) break;
!         if (v_op == 1) { e->near = (ici)((b[4] >> 8) & 255); e->gt = e->near <= 1 ? 0 : e->near == 2 ? 1 : e->near == 4 ? 2 : 3; e->gd = (ici)((b[4] >> 21) & 1); }
!         if ((b[4] >> 20) & 1) e->attendu = (const icb *)b[12]; }   /* (v12.6) */
!       e->prog = (icq *)b[8]; e->stop = (volatile icq *)b[9]; e->pub = (volatile icq *)b[10]; e->nvu = ICTOUT;
!       e->avx2 = icavx2();
!       if (ctl) {   /* (v12.5) le fil d'aide peut commencer ((v12.6) aussi pour le codage quasi sans perte) */
!         { ctl->e = e; e->aide = ctl; e->aforce = (ici)((b[4] >> 16) & 15) - 1; __atomic_store_n(&ctl->pret, 1, __ATOMIC_RELEASE); }
!       }
!       if (v_op == 1) v_r = iccompresse(e, (icb *)b[6], b[7]);
!       else v_r = icdecompresse(e, (const icb *)b[6], b[7]);
!       if (ctl) __atomic_store_n(&ctl->pret, 2, __ATOMIC_RELEASE);
!     } break;
!     case 3: {   /* (v12.5) le fil d'aide (*b : le bloc d'échange), sur un autre fil */
!       struct icaide *a = (struct icaide *)(((icq)p_b + 63) & ~(icq)63);
!       if (icavx2()) icaide_boucle2(a); else icaide_boucle1(a);
!       v_r = 0;
!     } break;
!     case 4: v_r = (icq)sizeof(struct icaide) + 64; break;   /* (v12.5) taille du bloc d'échange */
!   }
! }
  ProcedureReturn r
EndProcedure
