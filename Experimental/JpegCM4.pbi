; JpegCM4.pbi — pour PB-SuperImageCompressor (bêta 6.2, 8 novembre 2026 ; flux de la 6.1, inchangé).
; JpegCM4 : le mode JPEG « maximum » : JpegCM3 (le recompresseur JPEG sans perte, le .jpg exact rendu) + une couche de
; plus : beaucoup de contextes hachés (prédictions de Lakhani des deux côtés du bloc, prédiction « intra » : les
; pixels des blocs voisins prolongés dans le bloc, couleur prédite par la luminance (le bleu et le rouge d'un bloc
; ressemblent à son gris à un facteur près, mesuré sur les blocs voisins ; le rouge aussi par le bleu du même bloc),
; nombre de coefficients non nuls...), états de bits, trois jeux de poids. Flux de VERSION 4 (son premier octet : 4) :
; JpegCM3 ne le relit pas, et JpegCM4 ne relit pas la version 3. Environ 6 % de moins que JpegCM3 sur les coefficients,
; 10 à 16 fois plus lent sur une photo (6.2 : adresses demandées à l'avance, 20 % plus rapide que la 6.1, mêmes
; fichiers), 110 à 230 Mo de mémoire. Mêmes opérations et mêmes nombres *b que JpegCM2 et JpegCM3.
; Licence GPL ; idées de paq8px, packJPG, Lepton, lpaq1 et des codeurs vidéo (prédiction intra ; AV1 et VVC pour la
; couleur prédite par la luminance).
; C tiré de essai_c/jc4/jpegcm4_corps.c (outils/fait_jc4.py, avec jcintra.c et jccfl.c) par outils/gen_jc4pbi.py.
; Fichier en UTF-8 avec BOM, fins de ligne LF.

DisableDebugger
Procedure.q JpegCM4(op, *b)
  Protected r.q
  r = -1
  CompilerIf #PB_Compiler_Backend = #PB_Backend_C
    !enum { JMXI = 96, JMXC = 704, JFI = 8 };   /* (jc4) entrées et jeux de poids du mélangeur du mode maximum */
    !/* (jc4) table des états de bits de paq8px (GPL), comme dans ImageCM (essai etat) */
    !static const unsigned char JCSTN[256][4] = {
    !  {1, 2, 0, 0}, {3, 5, 1, 0}, {4, 6, 0, 1}, {7, 10, 2, 0}, {8, 12, 1, 1}, {9, 13, 1, 1}, {11, 14, 0, 2}, {15, 19, 3, 0},
    !  {16, 23, 2, 1}, {17, 24, 2, 1}, {18, 25, 2, 1}, {20, 27, 1, 2}, {21, 28, 1, 2}, {22, 29, 1, 2}, {26, 30, 0, 3}, {31, 33, 4, 0},
    !  {32, 35, 3, 1}, {32, 35, 3, 1}, {32, 35, 3, 1}, {32, 35, 3, 1}, {34, 37, 2, 2}, {34, 37, 2, 2}, {34, 37, 2, 2}, {34, 37, 2, 2},
    !  {34, 37, 2, 2}, {34, 37, 2, 2}, {36, 39, 1, 3}, {36, 39, 1, 3}, {36, 39, 1, 3}, {36, 39, 1, 3}, {38, 40, 0, 4}, {41, 43, 5, 0},
    !  {42, 45, 4, 1}, {42, 45, 4, 1}, {44, 47, 3, 2}, {44, 47, 3, 2}, {46, 49, 2, 3}, {46, 49, 2, 3}, {48, 51, 1, 4}, {48, 51, 1, 4},
    !  {50, 52, 0, 5}, {53, 43, 6, 0}, {54, 57, 5, 1}, {54, 57, 5, 1}, {56, 59, 4, 2}, {56, 59, 4, 2}, {58, 61, 3, 3}, {58, 61, 3, 3},
    !  {60, 63, 2, 4}, {60, 63, 2, 4}, {62, 65, 1, 5}, {62, 65, 1, 5}, {50, 66, 0, 6}, {67, 55, 7, 0}, {68, 57, 6, 1}, {68, 57, 6, 1},
    !  {70, 73, 5, 2}, {70, 73, 5, 2}, {72, 75, 4, 3}, {72, 75, 4, 3}, {74, 77, 3, 4}, {74, 77, 3, 4}, {76, 79, 2, 5}, {76, 79, 2, 5},
    !  {62, 81, 1, 6}, {62, 81, 1, 6}, {64, 82, 0, 7}, {83, 69, 8, 0}, {84, 71, 7, 1}, {84, 71, 7, 1}, {86, 73, 6, 2}, {86, 73, 6, 2},
    !  {44, 59, 5, 3}, {44, 59, 5, 3}, {58, 61, 4, 4}, {58, 61, 4, 4}, {60, 49, 3, 5}, {60, 49, 3, 5}, {76, 89, 2, 6}, {76, 89, 2, 6},
    !  {78, 91, 1, 7}, {78, 91, 1, 7}, {80, 92, 0, 8}, {93, 69, 9, 0}, {94, 87, 8, 1}, {94, 87, 8, 1}, {96, 45, 7, 2}, {96, 45, 7, 2},
    !  {48, 99, 2, 7}, {48, 99, 2, 7}, {88, 101, 1, 8}, {88, 101, 1, 8}, {80, 102, 0, 9}, {103, 69, 10, 0}, {104, 87, 9, 1}, {104, 87, 9, 1},
    !  {106, 57, 8, 2}, {106, 57, 8, 2}, {62, 109, 2, 8}, {62, 109, 2, 8}, {88, 111, 1, 9}, {88, 111, 1, 9}, {80, 112, 0, 10}, {113, 85, 11, 0},
    !  {114, 87, 10, 1}, {114, 87, 10, 1}, {116, 57, 9, 2}, {116, 57, 9, 2}, {62, 119, 2, 9}, {62, 119, 2, 9}, {88, 121, 1, 10}, {88, 121, 1, 10},
    !  {90, 122, 0, 11}, {123, 85, 12, 0}, {124, 97, 11, 1}, {124, 97, 11, 1}, {126, 57, 10, 2}, {126, 57, 10, 2}, {62, 129, 2, 10}, {62, 129, 2, 10},
    !  {98, 131, 1, 11}, {98, 131, 1, 11}, {90, 132, 0, 12}, {133, 85, 13, 0}, {134, 97, 12, 1}, {134, 97, 12, 1}, {136, 57, 11, 2}, {136, 57, 11, 2},
    !  {62, 139, 2, 11}, {62, 139, 2, 11}, {98, 141, 1, 12}, {98, 141, 1, 12}, {90, 142, 0, 13}, {143, 95, 14, 0}, {144, 97, 13, 1}, {144, 97, 13, 1},
    !  {68, 57, 12, 2}, {68, 57, 12, 2}, {62, 81, 2, 12}, {62, 81, 2, 12}, {98, 147, 1, 13}, {98, 147, 1, 13}, {100, 148, 0, 14}, {149, 95, 15, 0},
    !  {150, 107, 14, 1}, {150, 107, 14, 1}, {108, 151, 1, 14}, {108, 151, 1, 14}, {100, 152, 0, 15}, {153, 95, 16, 0}, {154, 69, 15, 1}, {80, 155, 1, 15},
    !  {100, 156, 0, 16}, {157, 95, 17, 0}, {158, 69, 16, 1}, {80, 159, 1, 16}, {100, 160, 0, 17}, {161, 95, 18, 0}, {162, 69, 17, 1}, {80, 163, 1, 17},
    !  {100, 164, 0, 18}, {165, 95, 19, 0}, {166, 69, 18, 1}, {80, 167, 1, 18}, {100, 168, 0, 19}, {169, 95, 20, 0}, {170, 69, 19, 1}, {80, 171, 1, 19},
    !  {100, 172, 0, 20}, {173, 95, 21, 0}, {174, 69, 20, 1}, {80, 175, 1, 20}, {100, 176, 0, 21}, {177, 95, 22, 0}, {178, 69, 21, 1}, {80, 179, 1, 21},
    !  {100, 180, 0, 22}, {181, 95, 23, 0}, {182, 69, 22, 1}, {80, 183, 1, 22}, {100, 184, 0, 23}, {185, 95, 24, 0}, {186, 69, 23, 1}, {80, 187, 1, 23},
    !  {100, 188, 0, 24}, {189, 95, 25, 0}, {190, 69, 24, 1}, {80, 191, 1, 24}, {100, 192, 0, 25}, {193, 95, 26, 0}, {194, 69, 25, 1}, {80, 195, 1, 25},
    !  {100, 196, 0, 26}, {197, 95, 27, 0}, {198, 69, 26, 1}, {80, 199, 1, 26}, {100, 200, 0, 27}, {201, 95, 28, 0}, {202, 69, 27, 1}, {80, 203, 1, 27},
    !  {100, 204, 0, 28}, {205, 95, 29, 0}, {206, 69, 28, 1}, {80, 207, 1, 28}, {100, 208, 0, 29}, {209, 95, 30, 0}, {210, 69, 29, 1}, {80, 211, 1, 29},
    !  {100, 212, 0, 30}, {213, 95, 31, 0}, {214, 69, 30, 1}, {80, 215, 1, 30}, {100, 216, 0, 31}, {217, 95, 32, 0}, {218, 69, 31, 1}, {80, 219, 1, 31},
    !  {100, 220, 0, 32}, {221, 95, 33, 0}, {222, 69, 32, 1}, {80, 223, 1, 32}, {100, 224, 0, 33}, {225, 95, 34, 0}, {226, 69, 33, 1}, {80, 227, 1, 33},
    !  {100, 228, 0, 34}, {229, 95, 35, 0}, {230, 69, 34, 1}, {80, 231, 1, 34}, {100, 232, 0, 35}, {233, 95, 36, 0}, {234, 69, 35, 1}, {80, 235, 1, 35},
    !  {100, 236, 0, 36}, {237, 95, 37, 0}, {238, 69, 36, 1}, {80, 239, 1, 36}, {100, 240, 0, 37}, {241, 95, 38, 0}, {242, 69, 37, 1}, {80, 243, 1, 37},
    !  {100, 244, 0, 38}, {245, 95, 39, 0}, {246, 69, 38, 1}, {80, 247, 1, 38}, {100, 248, 0, 39}, {249, 95, 40, 0}, {250, 69, 39, 1}, {80, 251, 1, 39},
    !  {100, 252, 0, 40}, {249, 95, 41, 0}, {250, 69, 40, 1}, {80, 251, 1, 40}, {100, 252, 0, 41}, {1, 2, 0, 0}, {1, 2, 0, 0}, {1, 2, 0, 0}
    !};
    !typedef long long jcq; typedef unsigned long long jcu; typedef int jci; typedef unsigned int jcw;
    !typedef unsigned short jch; typedef unsigned char jcb; typedef short jcs;
    !enum { JCVER = 1 ? 4 : 3, JCMAXC = 4, JCCORR = 1000, JCLIM = 255 };
    !typedef struct { jci ok; jcb bits[17]; jcb val[256]; jci maxcode[18], valptr[17], mincode[17]; jch code[256]; jcb size[256]; } jchuf;
    !typedef struct { jci id, h, v, tq; jci bw, bh, rbw, rbh; jcs *coef; jcq nb; } jccomp;
    !typedef struct { jch p; jch n; } jcp;
    !/* lecteur et écrivain de bits (octets 0xFF suivis de 0x00 dans le flux) */
    !typedef struct { const jcb *p; jcq n, i; jcw acc; jci nb, err; } jcbr;
    !typedef struct { jcb *p; jcq n, max; jcw acc; jci nb, err; } jcbw;
    !/* codeur arithmétique binaire */
    !typedef struct { jcw x1, x2, x; jcb *out; jcq nout, max; const jcb *in; jcq nin, pin; jci dec, err; } jcac;
    !struct jcetat {
    !  /* trame */
    !  jci prog, P, X, Y, nc, hmax, vmax, mcux, mcuy, ri, frame;
    !  jccomp c[JCMAXC];
    !  jchuf dc[4], ac[4];
    !  jci Q[4][64], qok[4];          /* tables de quantification (dans l'ordre du zigzag, comme les coefficients) */
    !  jcq nbt;                       /* blocs en tout */
    !  /* balayage en cours */
    !  jci ns, sc[JCMAXC], std[JCMAXC], sta[JCMAXC], Ss, Se, Ah, Al, nscan;
    !  /* mode du parcours : 0 lecture du fichier, 1 trame seule (en-têtes), 2 refaire le fichier */
    !  jci mode, err;
    !  jcb *raw; jcq nraw, maxraw;    /* les en-têtes gardés tels quels */
    !  struct { jcp *t; jcw tm; jci *w1, *w2, *w3; jch *ap, *ap2; jcp *mm; jcw *mh; } rm;   /* (v3) le modèle des octets bruts */
    !  jcbw *w;                       /* mode 2 : le fichier refait */
    !  /* modèle */
    !  jcp *pdz2, *pdm2, *pds2, *pz6, *pe6, *pz7, *pzx, *pex, *psx, *pz5, *pnz2; jci *wn; jci *x2nz, *x2z, *x2e, *x2m, *x2s, *x2bz, *x2be, *x2bm, *x2bs; jch *anz, *az, *ae, *am, *as, *abz, *abe, *abm, *abs_, *ad; jci *x1d, *x2d;
    !  jcp *xp; jci *xw; jch *xa;     /* (v3) les modèles en plus (essais 29) */
    !  jcp *pnz, *pz1, *pz2, *pz3, *pz4, *pe1, *pe2, *pe3, *pe4, *pm, *pm2, *pm3, *ps, *ps2, *ps3, *pdz, *pdm, *pds, *praw;
    !  jci *wz, *we, *wm, *ws;        /* poids des mélangeurs */
    !  jcp *pen, *pez1, *pez2, *pez3, *pee1, *pee2, *pee3, *pem1, *pem2, *pes1, *pes2;   /* (bords) */
    !  jci *wbz, *wbe, *wbm, *wbs;
    !  jcs STR[4096];                 /* stretch */
    !  jcb KUP[64], KLE[64];          /* dans le zigzag : le coefficient au-dessus, à gauche (64 : aucun) */
    !  jcb ZI[64];                    /* rang dans le zigzag d'un coefficient (ligne * 8 + colonne) */
    !  jcb ZZ[64];                    /* (ligne * 8 + colonne) du coefficient de rang k dans le zigzag */
    !  jcq *prog_cpt; volatile jcq *stop; jcq fait;
    !  jcw RATE[JCLIM + 1];
    !  jcw *hxt; jcw hx[40], hsub; jci nhx, hcl, pcv, pcv2; jci *mxw, *mxw2; jcq sU[8], sV[8]; jcb *hst; jcp *smp; jch *mxa; jcw *mxn, *mxn2; jci *mxw3; jcw *mxn3, hsel; jci *fnw, *fnw2; jci pdcf, ipN, ipW, ipB, idc, pdc3; jci *mxw4; jcw *mxn4, hsel4; jci cdc; jcq *lhk; jci *lhv;   /* (jc4) mode maximum ; (0) le mélangeur final ; (2) la prédiction du côté opposé */
    !};
    !/* ---------------------------------------------------------------- petits outils */
    !jci jcbitlen(jcw v) { jci n = 0; while (v) { n++; v >>= 1; } return n; }
    !jci jcbe16(const jcb *p) { return (p[0] << 8) | p[1]; }
    !/* ---------------------------------------------------------------- tables de Huffman (annexe C de la norme) */
    !jci jchufprep(jchuf *h) {
    !  jci k = 0, l, i, si, code, nsym = 0;
    !  jcb hs[257]; jch hc[257];
    !  for (l = 1; l <= 16; l++) nsym += h->bits[l];
    !  if (nsym > 256 || nsym < 1) return 0;
    !  for (l = 1; l <= 16; l++) for (i = 0; i < h->bits[l]; i++) hs[k++] = (jcb)l;
    !  hs[k] = 0;
    !  code = 0; si = hs[0]; k = 0;
    !  while (hs[k]) {
    !    while (hs[k] == si) { hc[k++] = (jch)code; code++; }
    !    if (code > (1 << si)) return 0;
    !    code <<= 1; si++;
    !  }
    !  for (i = 0; i < 256; i++) { h->size[i] = 0; h->code[i] = 0; }
    !  for (i = 0; i < nsym; i++) { h->code[h->val[i]] = hc[i]; h->size[h->val[i]] = hs[i]; }
    !  k = 0;
    !  for (l = 1; l <= 16; l++) {
    !    if (h->bits[l]) { h->valptr[l] = k; h->mincode[l] = hc[k]; k += h->bits[l]; h->maxcode[l] = hc[k - 1]; }
    !    else h->maxcode[l] = -1;
    !  }
    !  h->maxcode[17] = 0x7FFFFFFF;
    !  h->ok = 1;
    !  return 1;
    !}
    !/* ---------------------------------------------------------------- bits */
    !jci jcgetbit(jcbr *r) {
    !  if (r->nb == 0) {
    !    jcb c;
    !    if (r->i >= r->n) { r->err = 1; return 0; }
    !    c = r->p[r->i];
    !    if (c == 0xFF) {
    !      if (r->i + 1 >= r->n || r->p[r->i + 1] != 0) { r->err = 1; return 0; }
    !      r->i += 2;
    !    } else r->i++;
    !    r->acc = c; r->nb = 8;
    !  }
    !  r->nb--;
    !  return (jci)((r->acc >> r->nb) & 1);
    !}
    !jci jcgetbits(jcbr *r, jci n) { jci v = 0; while (n-- > 0) v = (v << 1) | jcgetbit(r); return v; }
    !jci jcextend(jci v, jci s) { return v < (1 << (s - 1)) ? v - (1 << s) + 1 : v; }
    !jci jchufdec(jcbr *r, const jchuf *h) {
    !  jci code = jcgetbit(r), l = 1;
    !  if (!h->ok) { r->err = 1; return 0; }
    !  while (code > h->maxcode[l]) { code = (code << 1) | jcgetbit(r); l++; if (l > 16) { r->err = 1; return 0; } }
    !  return h->val[h->valptr[l] + code - h->mincode[l]];
    !}
    !/* fin d'un intervalle ou du balayage : les bits qui restent dans l'octet doivent être des 1 */
    !void jcpadr(jcbr *r) { if (r->nb && (r->acc & ((1u << r->nb) - 1)) != (1u << r->nb) - 1) r->err = 1; r->nb = 0; }
    !void jcbyte(jcbw *w, jci c) { if (w->n < w->max) w->p[w->n] = (jcb)c; else w->err = 1; w->n++; }
    !void jcput(jcbw *w, jcw v, jci n) {
    !  while (n > 0) {
    !    n--; w->acc = (w->acc << 1) | ((v >> n) & 1); w->nb++;
    !    if (w->nb == 8) { jcb c = (jcb)w->acc; jcbyte(w, c); if (c == 0xFF) jcbyte(w, 0); w->nb = 0; w->acc = 0; }
    !  }
    !}
    !void jcpadw(jcbw *w) { while (w->nb) jcput(w, 1, 1); }
    !void jcsym(jcbw *w, const jchuf *h, jci s) { if (!h->ok || h->size[s] == 0) { w->err = 1; return; } jcput(w, h->code[s], h->size[s]); }
    !/* ---------------------------------------------------------------- blocs d'un balayage, dans l'ordre du flux */
    !/* appelle f pour chaque bloc ; renvoie 0 en cas d'erreur. Entre deux intervalles (DRI), rst(). */
    !typedef struct {
    !  struct jcetat *e; jcbr *r; jcbw *w; jci pred[JCMAXC]; jci eobrun, be; jcb bb[JCCORR + 128];
    !} jcscan;
    !jcs *jcblock(struct jcetat *e, jci ci, jci bx, jci by) { return e->c[ci].coef + ((jcq)by * e->c[ci].bw + bx) * 64; }
    !/* --- lecture d'un bloc */
    !void jcdecbase(jcscan *s, jci ci, jcs *b, const jchuf *hd, const jchuf *ha) {
    !  jcbr *r = s->r; jci t, k, rs, rr, v;
    !  t = jchufdec(r, hd); if (t > 15) { r->err = 1; return; }
    !  v = t ? jcextend(jcgetbits(r, t), t) : 0;
    !  s->pred[ci] += v; b[0] = (jcs)s->pred[ci];
    !  for (k = 1; k < 64; k++) {
    !    rs = jchufdec(r, ha); rr = rs >> 4; t = rs & 15;
    !    if (t) { k += rr; if (k > 63) { r->err = 1; return; } b[k] = (jcs)jcextend(jcgetbits(r, t), t); }
    !    else { if (rr != 15) break; k += 15; }
    !    if (r->err) return;
    !  }
    !}
    !void jcdecdcfirst(jcscan *s, jci ci, jcs *b, const jchuf *hd) {
    !  jcbr *r = s->r; jci t, v;
    !  t = jchufdec(r, hd); if (t > 15) { r->err = 1; return; }
    !  v = t ? jcextend(jcgetbits(r, t), t) : 0;
    !  s->pred[ci] += v; b[0] = (jcs)(s->pred[ci] * (1 << s->e->Al));
    !}
    !void jcdecdcref(jcscan *s, jcs *b) { if (jcgetbit(s->r)) b[0] = (jcs)(b[0] | (1 << s->e->Al)); }
    !void jcdecacfirst(jcscan *s, jcs *b, const jchuf *ha) {
    !  struct jcetat *e = s->e; jcbr *r = s->r; jci k, rs, rr, t;
    !  if (s->eobrun > 0) { s->eobrun--; return; }
    !  for (k = e->Ss; k <= e->Se; k++) {
    !    rs = jchufdec(r, ha); rr = rs >> 4; t = rs & 15;
    !    if (t) { k += rr; if (k > e->Se) { r->err = 1; return; } b[k] = (jcs)(jcextend(jcgetbits(r, t), t) * (1 << e->Al)); }
    !    else {
    !      if (rr == 15) { k += 15; if (k > e->Se) { r->err = 1; return; } }
    !      else { s->eobrun = 1 << rr; if (rr) s->eobrun += jcgetbits(r, rr); s->eobrun--; break; }
    !    }
    !    if (r->err) return;
    !  }
    !}
    !void jcdecacref(jcscan *s, jcs *b, const jchuf *ha) {
    !  struct jcetat *e = s->e; jcbr *r = s->r; jci k = e->Ss, rs, rr, t, p1 = 1 << e->Al, m1 = -(1 << e->Al);
    !  if (s->eobrun == 0) {
    !    for (; k <= e->Se; k++) {
    !      rs = jchufdec(r, ha); rr = rs >> 4; t = rs & 15;
    !      if (t) { if (t != 1) { r->err = 1; return; } t = jcgetbit(r) ? p1 : m1; }
    !      else if (rr != 15) { s->eobrun = 1 << rr; if (rr) s->eobrun += jcgetbits(r, rr); break; }
    !      do {
    !        jcs *c = b + k;
    !        if (*c != 0) { if (jcgetbit(r)) { if ((*c & p1) == 0) { if (*c >= 0) *c = (jcs)(*c + p1); else *c = (jcs)(*c + m1); } } }
    !        else { if (--rr < 0) break; }
    !        k++;
    !      } while (k <= e->Se);
    !      if (t) { if (k > e->Se) { r->err = 1; return; } b[k] = (jcs)t; }
    !      if (r->err) return;
    !    }
    !  }
    !  if (s->eobrun > 0) {
    !    for (; k <= e->Se; k++) {
    !      jcs *c = b + k;
    !      if (*c != 0) { if (jcgetbit(r)) { if ((*c & p1) == 0) { if (*c >= 0) *c = (jcs)(*c + p1); else *c = (jcs)(*c + m1); } } }
    !    }
    !    s->eobrun--;
    !  }
    !}
    !/* --- écriture d'un bloc (règles de libjpeg : jchuff.c, jcphuff.c) */
    !void jcencbase(jcscan *s, jci ci, const jcs *b, const jchuf *hd, const jchuf *ha) {
    !  jcbw *w = s->w; jci d = b[0] - s->pred[ci], t, n, k, r = 0, v;
    !  s->pred[ci] = b[0];
    !  t = d < 0 ? -d : d; n = jcbitlen((jcw)t);
    !  jcsym(w, hd, n); if (n) jcput(w, (jcw)(d < 0 ? d - 1 : d), n);
    !  for (k = 1; k < 64; k++) {
    !    v = b[k];
    !    if (v == 0) { r++; continue; }
    !    while (r > 15) { jcsym(w, ha, 0xF0); r -= 16; }
    !    t = v < 0 ? -v : v; n = jcbitlen((jcw)t);
    !    jcsym(w, ha, (r << 4) + n); jcput(w, (jcw)(v < 0 ? v - 1 : v), n);
    !    r = 0;
    !  }
    !  if (r > 0) jcsym(w, ha, 0);
    !}
    !void jcencdcfirst(jcscan *s, jci ci, const jcs *b, const jchuf *hd) {
    !  jcbw *w = s->w; jci t2 = ((jci)b[0]) >> s->e->Al, t = t2 - s->pred[ci], n;
    !  s->pred[ci] = t2; t2 = t;
    !  if (t < 0) { t = -t; t2--; }
    !  n = jcbitlen((jcw)t);
    !  jcsym(w, hd, n); if (n) jcput(w, (jcw)t2, n);
    !}
    !void jcencdcref(jcscan *s, const jcs *b) { jcput(s->w, (jcw)(((jci)b[0]) >> s->e->Al), 1); }
    !void jcbuffered(jcscan *s, jci deb, jci n) { jci i; for (i = 0; i < n; i++) jcput(s->w, s->bb[deb + i], 1); }
    !void jceobrun(jcscan *s, const jchuf *ha) {
    !  if (s->eobrun > 0) {
    !    jci t = s->eobrun, n = 0;
    !    while ((t >>= 1)) n++;
    !    if (n > 14) { s->w->err = 1; return; }
    !    jcsym(s->w, ha, n << 4);
    !    if (n) jcput(s->w, (jcw)s->eobrun, n);
    !    s->eobrun = 0;
    !    jcbuffered(s, 0, s->be);
    !    s->be = 0;
    !  }
    !}
    !void jcencacfirst(jcscan *s, const jcs *b, const jchuf *ha) {
    !  struct jcetat *e = s->e; jcbw *w = s->w; jci k, r = 0, t, t2, n;
    !  for (k = e->Ss; k <= e->Se; k++) {
    !    t = b[k];
    !    if (t == 0) { r++; continue; }
    !    if (t < 0) { t = -t; t >>= e->Al; t2 = ~t; } else { t >>= e->Al; t2 = t; }
    !    if (t == 0) { r++; continue; }
    !    if (s->eobrun > 0) jceobrun(s, ha);
    !    while (r > 15) { jcsym(w, ha, 0xF0); r -= 16; }
    !    n = jcbitlen((jcw)t);
    !    jcsym(w, ha, (r << 4) + n); jcput(w, (jcw)t2, n);
    !    r = 0;
    !  }
    !  if (r > 0) { s->eobrun++; if (s->eobrun == 0x7FFF) jceobrun(s, ha); }
    !}
    !void jcencacref(jcscan *s, const jcs *b, const jchuf *ha) {
    !  struct jcetat *e = s->e; jcbw *w = s->w; jci k, r = 0, t, eob = 0, br = 0, brb; jci av[64];
    !  for (k = e->Ss; k <= e->Se; k++) { t = b[k]; if (t < 0) t = -t; t >>= e->Al; av[k] = t; if (t == 1) eob = k; }
    !  brb = s->be;
    !  for (k = e->Ss; k <= e->Se; k++) {
    !    t = av[k];
    !    if (t == 0) { r++; continue; }
    !    while (r > 15 && k <= eob) {
    !      jceobrun(s, ha); jcsym(w, ha, 0xF0); r -= 16;
    !      jcbuffered(s, brb, br); brb = 0; br = 0;
    !    }
    !    if (t > 1) { if (brb + br >= JCCORR + 64) { w->err = 1; return; } s->bb[brb + br] = (jcb)(t & 1); br++; continue; }
    !    jceobrun(s, ha);
    !    jcsym(w, ha, (r << 4) + 1);
    !    jcput(w, b[k] < 0 ? 0u : 1u, 1);
    !    jcbuffered(s, brb, br); brb = 0; br = 0; r = 0;
    !  }
    !  if (r > 0 || br > 0) {
    !    s->eobrun++; s->be += br;
    !    if (s->eobrun == 0x7FFF || s->be > JCCORR - 64 + 1) jceobrun(s, ha);
    !  }
    !}
    !/* --- un balayage entier : lecture (mode 0) ou écriture (mode 2) ; renvoie 0 en cas d'erreur */
    !jci jcscanrun(struct jcetat *e, jcscan *s) {
    !  jci kind, mx, my, x, y, i, h, v, ci, nmcu, total, rst = 0, cpt = 0, single = e->ns == 1;
    !  jcq tot;
    !  /* 0 séquentiel ; 1 DC premier ; 2 DC affinage ; 3 AC premier ; 4 AC affinage */
    !  if (!e->prog) kind = 0;
    !  else if (e->Ss == 0) kind = e->Ah == 0 ? 1 : 2;
    !  else kind = e->Ah == 0 ? 3 : 4;
    !  if (kind >= 3 && !single) return 0;
    !  for (i = 0; i < JCMAXC; i++) s->pred[i] = 0;
    !  s->eobrun = 0; s->be = 0;
    !  if (single) { ci = e->sc[0]; mx = e->c[ci].rbw; my = e->c[ci].rbh; }
    !  else { mx = e->mcux; my = e->mcuy; ci = 0; }
    !  tot = (jcq)mx * my;
    !  if (tot > 0x7FFFFFFF) return 0;
    !  total = (jci)tot;
    !  for (nmcu = 0; nmcu < total; nmcu++) {
    !    if (e->ri && nmcu > 0 && (nmcu % e->ri) == 0) {
    !      /* fin d'un intervalle : RSTn */
    !      if (e->mode == 0) {
    !        jcpadr(s->r);
    !        if (s->r->i + 1 >= s->r->n || s->r->p[s->r->i] != 0xFF || s->r->p[s->r->i + 1] != (jcb)(0xD0 + (rst & 7))) return 0;
    !        s->r->i += 2;
    !      } else {
    !        if (kind >= 3) jceobrun(s, &e->ac[e->sta[0]]);
    !        jcpadw(s->w); jcbyte(s->w, 0xFF); jcbyte(s->w, 0xD0 + (rst & 7));
    !      }
    !      rst++;
    !      for (i = 0; i < JCMAXC; i++) s->pred[i] = 0;
    !      s->eobrun = 0; s->be = 0;
    !    }
    !    x = nmcu % mx; y = nmcu / mx;
    !    for (i = 0; i < e->ns; i++) {
    !      jccomp *c;
    !      jci cc = single ? ci : e->sc[i], nh, nv;
    !      c = &e->c[cc];
    !      nh = single ? 1 : c->h; nv = single ? 1 : c->v;
    !      for (v = 0; v < nv; v++) for (h = 0; h < nh; h++) {
    !        jci bx = single ? x : x * c->h + h, by = single ? y : y * c->v + v;
    !        jcs *b = jcblock(e, cc, bx, by);
    !        const jchuf *hd = &e->dc[e->std[i]], *ha = &e->ac[e->sta[i]];
    !        if (e->mode == 0) {
    !          switch (kind) {
    !            case 0: jcdecbase(s, cc, b, hd, ha); break;
    !            case 1: jcdecdcfirst(s, cc, b, hd); break;
    !            case 2: jcdecdcref(s, b); break;
    !            case 3: jcdecacfirst(s, b, ha); break;
    !            default: jcdecacref(s, b, ha);
    !          }
    !          if (s->r->err) return 0;
    !        } else {
    !          switch (kind) {
    !            case 0: jcencbase(s, cc, b, hd, ha); break;
    !            case 1: jcencdcfirst(s, cc, b, hd); break;
    !            case 2: jcencdcref(s, b); break;
    !            case 3: jcencacfirst(s, b, ha); break;
    !            default: jcencacref(s, b, ha);
    !          }
    !          if (s->w->err) return 0;
    !        }
    !      }
    !    }
    !    if (++cpt == 4096) { cpt = 0; if (e->stop && *e->stop) { e->err = 2; return 0; } }
    !  }
    !  if (e->mode == 0) { jcpadr(s->r); if (s->r->err) return 0; }
    !  else { if (kind >= 3) jceobrun(s, &e->ac[e->sta[0]]); jcpadw(s->w); if (s->w->err) return 0; }
    !  return 1;
    !}
    !/* ---------------------------------------------------------------- les marqueurs du fichier (ou des en-têtes gardés) */
    !/* mode 0 : buf = le fichier ; les en-têtes sont copiés dans e->raw, les balayages lus.
    !   mode 1 : buf = les en-têtes ; seulement la trame (pour savoir combien de blocs).
    !   mode 2 : buf = les en-têtes ; le fichier est refait dans e->w (balayages écrits depuis les coefficients). */
    !jci jcrawput(struct jcetat *e, const jcb *p, jcq n) {
    !  jcq i;
    !  if (e->mode == 0) { if (e->nraw + n > e->maxraw) return 0; for (i = 0; i < n; i++) e->raw[e->nraw + i] = p[i]; e->nraw += n; }
    !  else if (e->mode == 2) { for (i = 0; i < n; i++) jcbyte(e->w, p[i]); if (e->w->err) return 0; }
    !  return 1;
    !}
    !jci jcframe(struct jcetat *e, const jcb *p, jci L, jci m, char *mem, jcq memtaille) {
    !  jci i, j;
    !  jcq off = 0;
    !  if (e->frame || L < 8) return 0;
    !  e->prog = m == 0xC2; e->P = p[0]; e->Y = jcbe16(p + 1); e->X = jcbe16(p + 3); e->nc = p[5];
    !  if (e->P != 8 || e->X < 1 || e->Y < 1 || e->nc < 1 || e->nc > JCMAXC || L != 6 + 3 * e->nc) return 0;
    !  e->hmax = 1; e->vmax = 1;
    !  for (i = 0; i < e->nc; i++) {
    !    e->c[i].id = p[6 + 3 * i]; e->c[i].h = p[7 + 3 * i] >> 4; e->c[i].v = p[7 + 3 * i] & 15; e->c[i].tq = p[8 + 3 * i];
    !    if (e->c[i].h < 1 || e->c[i].h > 4 || e->c[i].v < 1 || e->c[i].v > 4) return 0;
    !    for (j = 0; j < i; j++) if (e->c[j].id == e->c[i].id) return 0;
    !    if (e->c[i].h > e->hmax) e->hmax = e->c[i].h;
    !    if (e->c[i].v > e->vmax) e->vmax = e->c[i].v;
    !  }
    !  e->mcux = (e->X + 8 * e->hmax - 1) / (8 * e->hmax); e->mcuy = (e->Y + 8 * e->vmax - 1) / (8 * e->vmax);
    !  e->nbt = 0;
    !  for (i = 0; i < e->nc; i++) {
    !    jccomp *c = &e->c[i];
    !    jcq cw = ((jcq)e->X * c->h + e->hmax - 1) / e->hmax, ch = ((jcq)e->Y * c->v + e->vmax - 1) / e->vmax;
    !    c->rbw = (jci)((cw + 7) / 8); c->rbh = (jci)((ch + 7) / 8);
    !    if (e->nc == 1) { c->bw = c->rbw; c->bh = c->rbh; }
    !    else { c->bw = e->mcux * c->h; c->bh = e->mcuy * c->v; }
    !    c->nb = (jcq)c->bw * c->bh;
    !    e->nbt += c->nb;
    !  }
    !  if (e->nbt > ((jcq)1 << 23)) return 0;            /* (au plus 8 millions de blocs : environ 1 Go de coefficients) */
    !  /* les coefficients, à zéro (mode 0 et 2 : dans la mémoire donnée) */
    !  if (mem) {
    !    if (e->nbt * 128 > memtaille) return 0;
    !    for (i = 0; i < e->nc; i++) { e->c[i].coef = (jcs *)(mem + off); off += e->c[i].nb * 128; }
    !    if (e->mode == 0) { jcq k, nn = e->nbt * 64; jcs *z = (jcs *)mem; for (k = 0; k < nn; k++) z[k] = 0; }
    !  }
    !  e->frame = 1;
    !  return 1;
    !}
    !jci jcdht(struct jcetat *e, const jcb *p, jci L) {
    !  jci i = 0, j, t, n;
    !  while (i < L) {
    !    jchuf *h;
    !    t = p[i++];
    !    if ((t & 15) > 3 || (t >> 4) > 1 || i + 16 > L) return 0;
    !    h = (t >> 4) ? &e->ac[t & 15] : &e->dc[t & 15];
    !    h->bits[0] = 0; n = 0;
    !    for (j = 1; j <= 16; j++) { h->bits[j] = p[i++]; n += h->bits[j]; }
    !    if (n > 256 || i + n > L) return 0;
    !    for (j = 0; j < n; j++) h->val[j] = p[i++];
    !    if (!jchufprep(h)) return 0;
    !  }
    !  return 1;
    !}
    !jci jcdqt(struct jcetat *e, const jcb *p, jci L) {
    !  jci i = 0, k;
    !  while (i < L) {
    !    jci pq = p[i] >> 4, tq = p[i] & 15;
    !    i++;
    !    if (tq > 3 || pq > 1 || i + 64 * (pq + 1) > L) return 0;
    !    for (k = 0; k < 64; k++) { e->Q[tq][k] = pq ? jcbe16(p + i + 2 * k) : p[i + k]; }
    !    i += 64 * (pq + 1);
    !    e->qok[tq] = 1;
    !  }
    !  return 1;
    !}
    !jci jcsos(struct jcetat *e, const jcb *p, jci L) {
    !  jci i, j, n;
    !  if (!e->frame || L < 1) return 0;
    !  n = p[0];
    !  if (n < 1 || n > e->nc || L != 4 + 2 * n) return 0;
    !  for (i = 0; i < n; i++) {
    !    jci id = p[1 + 2 * i], t = p[2 + 2 * i];
    !    for (j = 0; j < e->nc && e->c[j].id != id; j++) ;
    !    if (j == e->nc) return 0;
    !    e->sc[i] = j; e->std[i] = t >> 4; e->sta[i] = t & 15;
    !    if (e->std[i] > 3 || e->sta[i] > 3) return 0;
    !  }
    !  e->ns = n; e->Ss = p[1 + 2 * n]; e->Se = p[2 + 2 * n]; e->Ah = p[3 + 2 * n] >> 4; e->Al = p[3 + 2 * n] & 15;
    !  if (!e->prog) { if (e->Ss != 0 || e->Se != 63 || e->Ah || e->Al) return 0; }
    !  else {
    !    if (e->Ss > e->Se || e->Se > 63 || e->Al > 13 || e->Ah > 13) return 0;
    !    if (e->Ss == 0 && e->Se != 0) return 0;
    !    if (e->Ss > 0 && n != 1) return 0;
    !  }
    !  {
    !    jci blocs = 0;
    !    for (i = 0; i < n; i++) blocs += e->c[e->sc[i]].h * e->c[e->sc[i]].v;
    !    if (n > 1 && blocs > 10) return 0;
    !  }
    !  e->nscan++;
    !  return 1;
    !}
    !/* renvoie 1 si tout le fichier (ou les en-têtes) a été parcouru */
    !jci jcparse(struct jcetat *e, const jcb *buf, jcq len, char *mem, jcq memtaille, jcbr *rd) {
    !  jcq pos = 2, deb = 0;
    !  if (len < 4 || buf[0] != 0xFF || buf[1] != 0xD8) return 0;
    !  e->frame = 0; e->ri = 0; e->nscan = 0;
    !  { jci i; for (i = 0; i < 4; i++) { e->dc[i].ok = 0; e->ac[i].ok = 0; e->qok[i] = 0; } }
    !  for (;;) {
    !    jci m, L;
    !    if (pos + 1 >= len) return 0;
    !    if (buf[pos] != 0xFF) return 0;
    !    while (pos + 1 < len && buf[pos + 1] == 0xFF) pos++;
    !    if (pos + 1 >= len) return 0;
    !    m = buf[pos + 1]; pos += 2;
    !    if (m == 0xD9) {                                    /* EOI : la fin, et ce qui suit, tels quels */
    !      return jcrawput(e, buf + deb, len - deb);
    !    }
    !    if ((m >= 0xD0 && m <= 0xD8) || m == 0x01 || m == 0x00) return 0;
    !    if (pos + 2 > len) return 0;
    !    L = jcbe16(buf + pos);
    !    if (L < 2 || pos + L > len) return 0;
    !    switch (m) {
    !      case 0xC4: if (!jcdht(e, buf + pos + 2, L - 2)) return 0; break;
    !      case 0xDB: if (!jcdqt(e, buf + pos + 2, L - 2)) return 0; break;
    !      case 0xC0: case 0xC1: case 0xC2:
    !        if (!jcframe(e, buf + pos + 2, L - 2, m, e->mode == 1 ? 0 : mem, memtaille)) return 0;
    !        break;
    !      case 0xC3: case 0xC5: case 0xC6: case 0xC7: case 0xC8: case 0xC9: case 0xCA: case 0xCB:
    !      case 0xCD: case 0xCE: case 0xCF: case 0xDC: case 0xDE: case 0xDF:
    !        return 0;                                       /* sans perte, hiérarchique, arithmétique, DNL : pas lus ici */
    !      case 0xDD: if (L != 4) return 0; e->ri = jcbe16(buf + pos + 2); break;
    !      case 0xDA:
    !        if (!jcsos(e, buf + pos + 2, L - 2)) return 0;
    !        pos += L;
    !        if (!jcrawput(e, buf + deb, pos - deb)) return 0;
    !        if (e->mode == 1) { deb = pos; continue; }
    !        {
    !          /* le balayage : (mode 0) lu dans le fichier à partir de pos ; (mode 2) écrit dans e->w */
    !          jcscan *sc = (jcscan *)(mem + e->nbt * 128);
    !          sc->e = e; sc->r = rd; sc->w = e->w;
    !          if (e->mode == 0) { rd->p = buf; rd->n = len; rd->i = pos; rd->nb = 0; rd->err = 0; rd->acc = 0; }
    !          if (!jcscanrun(e, sc)) return 0;
    !          if (e->mode == 0) pos = rd->i;
    !          deb = pos;
    !        }
    !        continue;
    !      default: break;
    !    }
    !    pos += L;
    !  }
    !}
    !/* ---------------------------------------------------------------- codeur arithmétique */
    !jci jccode(jcac *a, jci p16, jci bit) {
    !  jcw xmid;
    !  if (p16 < 32) p16 = 32; else if (p16 > 65503) p16 = 65503;
    !  xmid = a->x1 + (jcw)(((jcu)(a->x2 - a->x1) * (jcw)p16) >> 16);
    !  if (a->dec) bit = a->x <= xmid;
    !  if (bit) a->x2 = xmid; else a->x1 = xmid + 1;
    !  while (((a->x1 ^ a->x2) & 0xFF000000u) == 0) {
    !    if (a->dec) { a->x = (a->x << 8) | (a->pin < a->nin ? a->in[a->pin] : 0); a->pin++; }
    !    else { if (a->nout < a->max) a->out[a->nout] = (jcb)(a->x2 >> 24); else a->err = 1; a->nout++; }
    !    a->x1 <<= 8; a->x2 = (a->x2 << 8) | 255;
    !  }
    !  return bit;
    !}
    !jci jcbit(struct jcetat *e, jcac *a, jcp *p, jci bit) {
    !  bit = jccode(a, p->p, bit);
    !  p->p = (jch)((jci)p->p + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)p->p) * (jcq)e->RATE[p->n]) >> 16));
    !  if (p->n < JCLIM) p->n++;
    !  return bit;
    !}
    !/* ---------------------------------------------------------------- le modèle des coefficients */
    !enum { JNZC = 12, JMB = 12, JRQ = 8, JKZ = 14, JWS = 12 };
    !jci jcqnz(jci v) { static const jcb t[64] = {0,1,2,3,4,4,5,5,6,6,6,6,7,7,7,7,8,8,8,8,8,8,8,8,9,9,9,9,9,9,9,9,
    !  10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10}; return t[v > 63 ? 63 : v]; }
    !jci jcqm(jci v) {
    !  if (v < 4) return v;
    !  if (v < 6) return 4;
    !  if (v < 8) return 5;
    !  if (v < 12) return 6;
    !  if (v < 16) return 7;
    !  if (v < 24) return 8;
    !  if (v < 32) return 9;
    !  if (v < 64) return 10;
    !  return 11;
    !}
    !jci jcqrq(jci v) { if (v <= 4) return v - 1; if (v <= 6) return 4; if (v <= 9) return 5; if (v <= 14) return 6; return 7; }
    !jci jcqr4(jci v) { return v <= 1 ? 0 : v <= 3 ? 1 : v <= 7 ? 2 : 3; }
    !jci jcqk(jci k) { static const jcb t[64] = {0,1,2,3,4,5,6,6,7,7,8,8,8,8,9,9,9,9,9,9,10,10,10,10,10,10,10,10,
    !  11,11,11,11,11,11,11,11,12,12,12,12,12,12,12,12,12,12,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13}; return t[k]; }
    !enum { JCNNZ = (2 * JNZC * 64),
    !       JCNZ1 = (2 * 64 * JRQ * JMB),
    !       JCNZ2 = (2 * 64 * JMB * 4),
    !       JCNZ3 = (2 * 64 * 256),
    !       JCNE1 = (2 * JKZ * JMB * 16),
    !       JCNE2 = (2 * JKZ * JMB * 16),
    !       JCNE3 = (2 * 64 * 4 * 16),
    !       JCNM = (2 * JKZ * JMB * 256),
    !       JCNS = (2 * 64 * 9),
    !       JCNS2 = (2 * 64 * 27),
    !       JCNS3 = (2 * 64 * 9 * 4),
    !       JCNDZ = (2 * 12 * 8 * 16),
    !       JCNDM = (2 * 16 * 16),
    !       JCNDS = (2 * 4 * 3),
    !       JCNRAW = (256 * 256),
    !       JCNZ4 = (2 * 64 * 11 * JRQ),
    !       JCNE4 = (2 * 64 * 12 * 16),
    !       JCNM2 = (2 * 64 * 256),
    !       JCNM3 = (2 * JKZ * JMB * 256),
    !       JCNEN = (2 * 2 * 11 * 8 * 8),
    !       JCNEZ1 = (2 * 2 * 8 * 13 * 8),
    !       JCNEZ2 = (2 * 2 * 8 * 12 * 8),
    !       JCNEZ3 = (2 * 2 * 8 * 13 * 12),
    !       JCNEE1 = (2 * 2 * 8 * 16 * 16),
    !       JCNEE2 = (2 * 2 * 8 * 12 * 16),
    !       JCNEE3 = (2 * 2 * 8 * 8 * 16),
    !       JCNEM1 = (2 * 2 * 8 * 256 * 3),
    !       JCNEM2 = (2 * 2 * 8 * 12 * 256),
    !       JCNES1 = (2 * 2 * 8 * 3 * 13),
    !       JCNES2 = (2 * 2 * 8 * 9),
    !       JCNZX = (2 * 64 * 13 * 13),
    !       JCNDZ2 = (2 * 12 * 16),
    !       JCNDM2 = (2 * 12 * 16 * 16),
    !       JCNDS2 = (2 * 4 * 9),
    !       JCNZ6 = (2 * 64 * 12 * 12),
    !       JCNE6 = (2 * JKZ * 12 * 12 * 16),
    !       JCNZ7 = (2 * 64 * 12 * 4),
    !       JCNEX = (2 * JKZ * 13 * 13 * 16),
    !       JCNSX = (2 * 64 * 3 * 3 * 3),
    !       JCNZ5 = (2 * 64 * 12 * JRQ),
    !       JCNNZ2 = (2 * 13 * 64),
    !       JCNBORD = (JCNEN + JCNEZ1 + JCNEZ2 + JCNEZ3 + JCNEE1 + JCNEE2 + JCNEE3 + JCNEM1 + JCNEM2 + JCNES1 + JCNES2),
    !       JCNPROB = (JCNDZ2 + JCNDM2 + JCNDS2 + JCNZ6 + JCNE6 + JCNZ7 + JCNZX + JCNEX + JCNSX + JCNZ5 + JCNNZ2 + JCNBORD + JCNNZ + JCNZ1 + JCNZ2 + JCNZ3 + JCNZ4 + JCNE1 + JCNE2 + JCNE3 + JCNE4 + JCNM + JCNM2 + JCNM3 + JCNS + JCNS2 + JCNS3 + JCNDZ + JCNDM + JCNDS + JCNRAW),
    !       JCMXZ = (2 * 64 * 4),
    !       JCMXE = (2 * JKZ * 16),
    !       JCMXM = (2 * 256),
    !       JCMXS = (2 * 64),
    !       JCMXBZ = (2 * 2 * 8),
    !       JCMXBE = (2 * 2 * 8 * 16),
    !       JCMXBM = (2 * 2 * 256),
    !       JCMXBS = (2 * 2 * 8),
    !       JCMXN = (2 * 64),
    !       JW2NZ = 24,
    !       JW2Z = (2 * 12 * 8),
    !       JW2E = (2 * 12 * 16),
    !       JW2M = (2 * 14 * 256),
    !       JW2S = (2 * 27),
    !       JW2BZ = (4 * 8 * 13),
    !       JW2BE = (4 * 8 * 12 * 16),
    !       JW2BM = (4 * 8 * 256),
    !       JW2BS = (4 * 8 * 3),
    !       JW2D = (2 * 12 * 16 + 2 * 16 * 16 + 2 * 4 * 3),
    !       JCNW2 = ((JW2NZ + JW2Z + JW2E + JW2M + JW2S + JW2BZ + JW2BE + JW2BM + JW2BS + JW2D * 2) * JWS),
    !       JANZ = (2 * 13 * 64),
    !       JAZ = (2 * 64 * 12),
    !       JAE = (2 * 14 * 13 * 16),
    !       JAM = (2 * 12 * 256),
    !       JAS = (2 * 64 * 3),
    !       JABZ = (4 * 8 * 8),
    !       JABE = (4 * 8 * 16 * 16),
    !       JABM = (4 * 8 * 3 * 256),
    !       JABS = (4 * 8 * 13),
    !       JAD = (2 * 12 * 8 * 16 + 2 * 16 * 16 + 2 * 4 * 3),
    !       JCNAPM = (JANZ + JAZ + JAE + JAM + JAS + JABZ + JABE + JABM + JABS + JAD),
    !       JCNW = ((JCMXZ + JCMXE + JCMXM + JCMXS + JCMXBZ + JCMXBE + JCMXBM + JCMXBS + JCMXN) * JWS) };
    !enum { XBN2 = 0, XBN3 = XBN2 + 4 * 9 * 9 * 8, XBN4 = XBN3 + 4 * 12 * 8 * 8, XE7 = XBN4 + 4 * 11 * 9 * 8,
    !       XE8 = XE7 + 2 * 64 * 12 * 16, XZ8 = XE8 + 2 * 14 * 11 * 8 * 16, XZ9 = XZ8 + 2 * 64 * 16 * 8, XEE4 = XZ9 + 2 * 64 * 12 * 12,
    !       XEE5 = XEE4 + 4 * 8 * 32 * 16, JCNX = XEE5 + 4 * 8 * 11 * 16,
    !       XWB1 = 0, XWB2 = XWB1 + 32 * JWS, JCNXW = XWB2 + 32 * JWS,
    !       XAB = 0, JCNXA = XAB + 4 * 11 * 8 };
    !jci jcabs(jci v) { return v < 0 ? -v : v; }
    !jci jcsg(jci v) { return v > 0 ? 1 : v < 0 ? 2 : 0; }
    !/* (jc4) logarithme signé (16 log2(|x| + 1), comme le signedLog de paq8px, à 1/16 près) */
    !jci jcgrp(jci h) { return h < 128 ? 0 : h < 160 ? 1 : h < 192 ? 2 : h < 320 ? 3 : h < 352 ? 4 : h < 416 ? 5 : h < 480 ? 6 : h < 512 ? 7 : 8; }
    !jci jcslg(jcq x) { jcq a = (x < 0 ? -x : x) + 1; jci l = 0, f; while ((a >> l) > 1) l++; f = l >= 4 ? (jci)((a >> (l - 4)) & 15) : (jci)((a << (4 - l)) & 15); return (x < 0 ? -1 : 1) * (l * 16 + f); }
    !/* probabilités sur 12 bits : squash (logistique) et son inverse stretch (comme lpaq) */
    !/* (2) log du rapport entre la grandeur prédite |p| (x f) et le seuil s (x 16), borné, par pas de 1/4 d'octave */
    !jci jcpbq(jci p, jci f, jcq s) { jcq a = p < 0 ? -(jcq)p : p; jci d; s *= f; d = (jcslg(a) - jcslg(s)) / 4; return d < -12 ? -12 : d > 12 ? 12 : d; }
    !jci jcsquash(jci d) {
    !  static const jch t[33] = {1,2,3,6,10,16,27,45,73,120,194,310,488,747,1101,1546,2047,2549,2994,3348,3607,3785,3901,3975,4022,4050,4068,4079,4085,4089,4092,4093,4094};
    !  jci w;
    !  if (d > 2047) return 4095;
    !  if (d < -2047) return 1;
    !  w = d & 127; d = (d >> 7) + 16;
    !  return (t[d] * (128 - w) + t[d + 1] * w + 64) >> 7;
    !}
    !/* une décision mélangée : n modèles (probabilités adaptatives), poids w (n + 1 avec le biais) */
    !jci jcmix(struct jcetat *e, jcac *a, jcp **ps, jci n, jci *w, jci bit) {
    !  jci st[12], i, p12, err; jcq dot = 0;
    !  for (i = 0; i < n; i++) { st[i] = e->STR[ps[i]->p >> 4]; dot += (jcq)w[i] * st[i]; }
    !  st[n] = 256; dot += (jcq)w[n] * 256;
    !  p12 = jcsquash((jci)(dot >> 16));
    !  if (p12 < 1) p12 = 1;
    !  if (p12 > 4095) p12 = 4095;
    !  bit = jccode(a, p12 << 4, bit);
    !  err = ((bit << 12) - p12) >> 1;
    !  for (i = 0; i <= n; i++) w[i] += (st[i] * err) >> 10;
    !  for (i = 0; i < n; i++) {
    !    jcp *p = ps[i];
    !    p->p = (jch)((jci)p->p + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)p->p) * (jcq)e->RATE[p->n]) >> 16));
    !    if (p->n < JCLIM) p->n++;
    !  }
    !  return bit;
    !}
    !enum { JMXA = 8, JAPW1 = 2, JAPW2 = 4 - 2, JAPR = 7 };   /* (v12.4) les réglages des mesures du prototype */
    !/* une décision : deux mélangeurs (poids w, w2 : deux sélections), moyenne dans le domaine logistique, puis APM */
    !jci jcmixx(struct jcetat *e, jcac *a, jcp **ps, jci n, jci *w, jci *w2, jch *ap, jci bit) {
    !  jci st[12], i, p1, p2, s1, s2, sm, pm, u, j, f, pa, pf, err; jcq d1 = 0, d2 = 0;
    !  for (i = 0; i < n; i++) { st[i] = e->STR[ps[i]->p >> 4]; d1 += (jcq)w[i] * st[i]; d2 += (jcq)w2[i] * st[i]; }
    !  st[n] = 256; d1 += (jcq)w[n] * 256; d2 += (jcq)w2[n] * 256;
    !  s1 = (jci)(d1 >> 16); s2 = (jci)(d2 >> 16);
    !  if (s1 > 2047) s1 = 2047; if (s1 < -2047) s1 = -2047; if (s2 > 2047) s2 = 2047; if (s2 < -2047) s2 = -2047;
    !  p1 = jcsquash(s1); p2 = jcsquash(s2); sm = (s1 + s2) >> 1; pm = jcsquash(sm);
    !  u = sm + 2048; if (u < 0) u = 0; if (u > 4095) u = 4095; j = u >> 7; f = u & 127;
    !  pa = ((jci)ap[j] * (128 - f) + (jci)ap[j + 1] * f) >> 7;
    !  pf = ((pm << 4) * JAPW1 + pa * JAPW2) >> 2;
    !  if (e->nhx > 0) {   /* (jc4) contextes hachés + mélangeur du mode maximum */
    !    jci xs[JMXI], nx = 0, q, s, pmx, er, cold = 0; jcq dot = 0; jcw *sl[40]; jci *mw = e->mxw + e->hcl * JMXI;
    !    jcw node = ((jcw)((char *)w - (char *)e) + e->hsub * 0x01000193u) * 0x9E3779B1u;
    !    xs[nx++] = s1; xs[nx++] = s2; xs[nx++] = e->STR[pa >> 4]; xs[nx++] = e->STR[pf >> 4];
    !    for (q = 0; q < n; q++) xs[nx++] = st[q];   /* (jc4, 1) les entrées de JpegCM3, une par une */
    !    jcw hpf[40];   /* (1, vitesse) les adresses d'abord, demandées à la mémoire toutes ensemble ; même résultat */
    !    for (q = 0; q < e->nhx; q++) {
    !      jcw h = (e->hx[q] ^ node) * 0x2545F491u; h ^= h >> 15; h *= 0x9E3779B1u; h ^= h >> 13; hpf[q] = h;
    !      __builtin_prefetch(e->hxt + ((h >> (32 - 24)) & ~(jcw)3));
    !      __builtin_prefetch(e->hst + ((h >> (32 - 24)) & ~(jcw)3));
    !    }
    !    for (q = 0; q < e->nhx; q++) {
    !      jcw h = hpf[q], c8, *t;
    !      { /* (1) paniers de 4 cases : on cherche le contrôle ; sinon on remplace la case la moins vue */
    !        jcw *b4 = e->hxt + ((h >> (32 - 24)) & ~(jcw)3); jci i4, lo = 0; c8 = h & 255;
    !        t = 0;
    !        for (i4 = 0; i4 < 4; i4++) if ((b4[i4] >> 24) == c8 && (b4[i4] & 0x00FF0000u)) { t = b4 + i4; break; }
    !        if (!t) {
    !          for (i4 = 1; i4 < 4; i4++) if (((b4[i4] >> 16) & 255) < ((b4[lo] >> 16) & 255)) lo = i4;
    !          t = b4 + lo; *t = (c8 << 24) | 32768u;
    !          e->hst[t - e->hxt] = 0;
    !        }
    !      }
    !      sl[q] = t;
    !      cold += ((*t >> 16) & 255) < 4;   /* (4) les contextes encore presque neufs */
    !      xs[nx++] = ((*t >> 16) & 255) ? e->STR[(*t & 65535) >> 4] : 0;
    !      { jcb st0 = e->hst[t - e->hxt]; xs[nx++] = st0 ? e->STR[e->smp[(0 ? jcgrp(e->hcl) * 32 * 256 : 0) + q * 256 + st0].p >> 4] : 0; }
    !    }
    !    xs[nx++] = 256;
    !    for (q = 0; q < nx; q++) dot += (jcq)mw[q] * xs[q];
    !    s = (jci)(dot >> 16); if (s > 2047) s = 2047; if (s < -2047) s = -2047;
    !    { jci *mw2 = e->mxw2 + (jcq)((((jcw)((char *)w2 - (char *)e)) * 0x9E3779B1u) >> (32 - 12)) * JMXI, s2b, p1b, p2b; jcq d2b = 0;
    !      for (q = 0; q < nx; q++) d2b += (jcq)mw2[q] * xs[q];
    !      s2b = (jci)(d2b >> 16); if (s2b > 2047) s2b = 2047; if (s2b < -2047) s2b = -2047;
    !      jci *mw3 = e->mxw3 + (jcq)((((jcw)e->hcl * 0x9E3779B1u) ^ ((4 ? (jcw)(cold > 7 ? 7 : cold) : e->hsel) * 0x85EBCA77u)) * 0x2545F491u >> (32 - 12)) * JMXI, s3b, p3b; jcq d3b = 0;
    !      for (q = 0; q < nx; q++) d3b += (jcq)mw3[q] * xs[q];
    !      s3b = (jci)(d3b >> 16); if (s3b > 2047) s3b = 2047; if (s3b < -2047) s3b = -2047; p3b = jcsquash(s3b);
    !      p1b = jcsquash(s); p2b = jcsquash(s2b); pmx = jcsquash((s + s2b + s3b) / 3);
    !      bit = jccode(a, pmx << 4, bit);
    !      { jcw i2 = (jcw)((mw2 - e->mxw2) / JMXI), c1 = e->mxn[e->hcl]++, c2 = e->mxn2[i2]++; jci sh1 = c1 < 1024 ? 4 - 2 : c1 < 8192 ? 4 - 1 : 4, sh2 = c2 < 1024 ? 4 - 2 : c2 < 8192 ? 4 - 1 : 4;
    !        er = ((bit << 12) - p1b) * 1 >> sh1; for (q = 0; q < nx; q++) mw[q] += (xs[q] * er) >> 10;
    !        er = ((bit << 12) - p2b) * 1 >> sh2; for (q = 0; q < nx; q++) mw2[q] += (xs[q] * er) >> 10;
    !        { jcw i3 = (jcw)((mw3 - e->mxw3) / JMXI), c3 = e->mxn3[i3]++; jci sh3 = c3 < 1024 ? 4 - 2 : c3 < 8192 ? 4 - 1 : 4;
    !          er = ((bit << 12) - p3b) * 1 >> sh3; for (q = 0; q < nx; q++) mw3[q] += (xs[q] * er) >> 10; }
    !      }
    !    }
    !    for (q = 0; q < e->nhx; q++) { jcw v = *sl[q], pp = v & 65535, nn = (v >> 16) & 255;
    !      pp = (jcw)((jci)pp + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)pp) * (jcq)e->RATE[nn]) >> 16));
    !      if (nn < 255 && nn < JCLIM) nn++;
    !      *sl[q] = (v & 0xFF000000u) | (nn << 16) | (pp & 65535);
    !      { jcb *hs = e->hst + (sl[q] - e->hxt); jcp *sm = e->smp + (0 ? jcgrp(e->hcl) * 32 * 256 : 0) + q * 256 + *hs;
    !        if (*hs) { sm->p = (jch)((jci)sm->p + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)sm->p) * (jcq)e->RATE[sm->n]) >> 16)); if (sm->n < JCLIM) sm->n++; }
    !        *hs = JCSTN[*hs][bit]; }
    !    }
    !  } else
    !  bit = jccode(a, pf, bit);
    !  err = ((bit << 12) - p1) * JMXA >> 3; for (i = 0; i <= n; i++) w[i] += (st[i] * err) >> 10;
    !  err = ((bit << 12) - p2) * JMXA >> 3; for (i = 0; i <= n; i++) w2[i] += (st[i] * err) >> 10;
    !  { jci g = bit ? 65535 : 0; ap[j] = (jch)((jci)ap[j] + ((((g - (jci)ap[j]) * (128 - f)) >> 7) >> JAPR)); ap[j + 1] = (jch)((jci)ap[j + 1] + ((((g - (jci)ap[j + 1]) * f) >> 7) >> JAPR)); }
    !  for (i = 0; i < n; i++) {
    !    jcp *p = ps[i];
    !    p->p = (jch)((jci)p->p + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)p->p) * (jcq)e->RATE[p->n]) >> 16));
    !    if (p->n < JCLIM) p->n++;
    !  }
    !  return bit;
    !}
    !/* (prédiction du DC) la somme des cosinus d'une ligne (pas 1 : la première ligne, u) ou d'une colonne (pas 8 : la
    !   première colonne, v) des coefficients déquantifiés, à la position x (0, 1, 6, 7 : rangs 0 à 3) ; 4096 C(u) cos */
    !static const jci JCCOS[4][8] = {{2896, 4017, 3784, 3406, 2896, 2276, 1567, 799}, {2896, 3406, 1567, -799, -2896, -4017, -3784, -2276},
    !  {2896, -3406, 1567, 799, -2896, 4017, -3784, 2276}, {2896, -4017, 3784, -3406, 2896, -2276, 1567, -799}};
    !jcq jcbord(const struct jcetat *e, const jcs *b, const jci *q, jci pas, jci x, jci u0) {
    !  jcq s = 0; jci u;
    !  for (u = u0; u < 8; u++) { jci kk = e->ZI[u * pas]; s += (jcq)JCCOS[x][u] * b[kk] * q[kk]; }
    !  return s;
    !}
    !/* le DC prédit (en unités 2896 * F00), d'un voisin (L : pas 1 ; A : pas 8) */
    !jcq jcdcbord(const struct jcetat *e, const jcs *b, const jcs *v, const jci *q, jci pas) {
    !  jcq s7 = jcbord(e, v, q, pas, 3, 0), s6 = jcbord(e, v, q, pas, 2, 0), b0 = jcbord(e, b, q, pas, 0, 1), b1 = jcbord(e, b, q, pas, 1, 1);
    !  return (s7 + (s7 - s6) / 2) - (b0 - (b1 - b0) / 2);
    !}
    !jci jcdivr(jcq n, jcq d) { return (jci)(n >= 0 ? (n + d / 2) / d : -((-n + d / 2) / d)); }
    !/* (bords) la valeur d'un coefficient du bord prédite par la continuité avec le voisin (Lakhani) : pour la première
    !   colonne (bord = 0, voisin L) F(v, 0) ; pour la première ligne (bord = 1, voisin A) F(0, u). Quantifiée ; *ok = 0 sans
    !   voisin ou sans table. Les coefficients de l'intérieur du bloc (7 x 7) sont déjà connus. */
    !static const jci JPQT[8] = {2896, 4323, 4892, 5508, 5792, 5421, 4243, 2336};
    !jci jcpredbord(const struct jcetat *e, const jcs *b, const jcs *V, const jci *q, jci bord, jci t, jci *ok) {
    !  jcq P = 0; jci i, kk, kt;
    !  *ok = 0;
    !  if (!V || !q) return 0;
    !  for (i = 0; i < 8; i++) {
    !    kk = bord == 0 ? e->ZI[t * 8 + i] : e->ZI[i * 8 + t];
    !    P += (jcq)JCCOS[3][i] * V[kk] * q[kk];
    !    if (i > 0) P -= (jcq)JCCOS[0][i] * b[kk] * q[kk];
    !  }
    !  kt = bord == 0 ? e->ZI[t * 8] : e->ZI[t];
    !  if (q[kt] <= 0) return 0;
    !  *ok = 1;
    !  return jcdivr(P, (jcq)2896 * q[kt]);
    !}
    !/* (DC) la prédiction du DC d'un bloc (ses AC connus, ses voisins connus) ; *dctx : sa confiance (0 à 11) */
    !jci jcdcpred(const struct jcetat *e, jci ci, jci bx, jci by, const jci *q, jci *dctx) {
    !  const jccomp *c = &e->c[ci];
    !  const jcs *b = e->c[ci].coef + ((jcq)by * c->bw + bx) * 64;
    !  const jcs *A = by > 0 ? b - (jcq)c->bw * 64 : 0, *L = bx > 0 ? b - 64 : 0, *AL = (A && L) ? A - 64 : 0;
    !  jci a0 = A ? A[0] : (L ? L[0] : 0), l0 = L ? L[0] : a0, al0 = AL ? AL[0] : (a0 + l0) / 2, mx, mn, g, pred;
    !  if (q && q[0] > 0 && (A || L)) {
    !    jcq den = (jcq)2896 * q[0], dh = 0, dv = 0;
    !    if (L) dh = jcdcbord(e, b, L, q, 1);
    !    if (A) dv = jcdcbord(e, b, A, q, 8);
    !    if (A && L) { pred = jcdivr(dh + dv, 2 * den); *dctx = jcqm(jcdivr(dh > dv ? dh - dv : dv - dh, den)); }
    !    else { pred = jcdivr(A ? dv : dh, den); *dctx = 10; }
    !    if (*dctx > 10) *dctx = 10;
    !  } else {
    !    if (A && L) { mx = a0 > l0 ? a0 : l0; mn = a0 < l0 ? a0 : l0; g = a0 + l0 - al0; pred = al0 >= mx ? mn : al0 <= mn ? mx : g; }
    !    else pred = a0;
    !    *dctx = 11;
    !  }
    !  return pred;
    !}
    !/* jcintra.c (8 nov. 2026, nuit) : prédiction « intra » pour le mode JPEG maximum (essai, option 3).
    !   Les pixels des blocs voisins déjà codés (gauche L, dessus A, dessus-gauche AL, dessus-droite AR ; même composante)
    !   sont refaits (IDCT entière) le long du bord commun ; on prolonge ces pixels dans le bloc courant (comme les modes
    !   « intra » des codeurs vidéo : vertical, horizontal, plan, diagonales), on choisit la direction par l'orientation
    !   des pixels voisins, puis la DCT de ce bloc prédit donne une prédiction pour CHAQUE coefficient (intérieur compris).
    !   Tout en entiers : les mêmes nombres au codage et à la relecture. */
    !/* JCOS8[x][u] = 4096 C(u) cos((2x + 1) u pi / 16), C(0) = 1 / racine(2) */
    !static const jci JCOS8[8][8] = {
    !  {2896, 4017, 3784, 3406, 2896, 2276, 1567, 799}, {2896, 3406, 1567, -799, -2896, -4017, -3784, -2276},
    !  {2896, 2276, -1567, -4017, -2896, 799, 3784, 3406}, {2896, 799, -3784, -2276, 2896, 3406, -1567, -4017},
    !  {2896, -799, -3784, 2276, 2896, -3406, -1567, 4017}, {2896, -2276, -1567, 4017, -2896, -799, 3784, -3406},
    !  {2896, -3406, 1567, 799, -2896, 4017, -3784, 2276}, {2896, -4017, 3784, -3406, 2896, -2276, 1567, -799}};
    !/* les pixels d'un bloc (en 1/16 de niveau, sans le décalage de 128) sur une ligne y (ligne = 1) ou une colonne x (ligne = 0) */
    !void jcpix_ligne(const struct jcetat *e, const jcs *b, const jci *q, jci ligne, jci pos, jci *out) {
    !  jcq t[8]; jci u, v, i;
    !  /* t[u] (ligne y = pos) = somme sur v de COS8[pos][v] F(u, v) q ; puis p(x) = somme sur u de COS8[x][u] t[u] */
    !  for (u = 0; u < 8; u++) {
    !    jcq s = 0;
    !    for (v = 0; v < 8; v++) {
    !      jci k = ligne ? e->ZI[v * 8 + u] : e->ZI[u * 8 + v];   /* ligne : F(u = colonne, v = ligne) ; colonne : u et v échangés */
    !      if (b[k]) s += (jcq)JCOS8[pos][v] * b[k] * q[k];
    !    }
    !    t[u] = s;
    !  }
    !  for (i = 0; i < 8; i++) {
    !    jcq s = 0;
    !    for (u = 0; u < 8; u++) s += (jcq)JCOS8[i][u] * t[u];
    !    /* p = s / (4 * 4096 * 4096) niveaux ; en 1/16 : s / (4 * 4096 * 256) */
    !    out[i] = (jci)(s >= 0 ? (s + 2097152) / 4194304 : -((-s + 2097152) / 4194304));
    !  }
    !}
    !/* la prédiction des 64 coefficients (rangés dans l'ordre du zigzag, en unités quantifiées x 16), ou 0 si rien ;
    !   *mode : la direction choisie (pour les contextes) */
    !jci jcintra(const struct jcetat *e, const jcs *A, const jcs *L, const jcs *AL, const jcs *AR, const jci *q, jci *FH, jci *mode, jci *FH2) {
    !  jci T[17], Lc[9], x, y, u, v, k, P[8][8], gxx = 0, gyy = 0, gxy = 0, conf = 0;
    !  jci rowA6[8], rowA7[8], colL6[8], colL7[8];
    !  *mode = 0;
    !  for (k = 0; k < 64; k++) { FH[k] = 0; if (FH2) FH2[k] = 0; }
    !  if (!q || (!A && !L)) return 0;
    !  if (A) { jcpix_ligne(e, A, q, 1, 7, rowA7); jcpix_ligne(e, A, q, 1, 6, rowA6); }
    !  if (L) { jcpix_ligne(e, L, q, 0, 7, colL7); jcpix_ligne(e, L, q, 0, 6, colL6); }
    !  /* les échantillons de référence : T[0] = coin (AL), T[1..8] = la ligne du dessus, T[9..16] = celle du dessus-droite */
    !  if (A) {
    !    for (x = 0; x < 8; x++) T[1 + x] = rowA7[x];
    !    if (AR) { jci r[8]; jcpix_ligne(e, AR, q, 1, 7, r); for (x = 0; x < 8; x++) T[9 + x] = r[x]; }
    !    else for (x = 0; x < 8; x++) T[9 + x] = rowA7[7];
    !  }
    !  if (L) for (y = 0; y < 8; y++) Lc[1 + y] = colL7[y];
    !  if (!A) { for (x = 0; x < 17; x++) T[x] = colL7[0]; }
    !  if (!L) { for (y = 1; y < 9; y++) Lc[y] = rowA7[0]; }
    !  if (AL) { jci r[8]; jcpix_ligne(e, AL, q, 1, 7, r); T[0] = r[7]; } else T[0] = A ? T[1] : Lc[1];
    !  Lc[0] = T[0];
    !  { jci T2[17], L2[9], i9; for (i9 = 0; i9 < 17; i9++) T2[i9] = T[i9]; for (i9 = 0; i9 < 9; i9++) L2[i9] = Lc[i9];   /* (1) références lissées [1 2 1] */
    !    for (i9 = 1; i9 < 16; i9++) T[i9] = (T2[i9 - 1] + 2 * T2[i9] + T2[i9 + 1] + 2) / 4;
    !    for (i9 = 1; i9 < 8; i9++) Lc[i9] = (L2[i9 - 1] + 2 * L2[i9] + L2[i9 + 1] + 2) / 4; }
    !  /* l'orientation : gradients le long des deux bords (deux dernières lignes de A, deux dernières colonnes de L) */
    !  if (A) for (x = 0; x < 7; x++) { jci gx = rowA7[x + 1] - rowA7[x], gy = rowA7[x] - rowA6[x]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16; }
    !  if (L) for (y = 0; y < 7; y++) { jci gy = colL7[y + 1] - colL7[y], gx = colL7[y] - colL6[y]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16; }
    !  /* (3 3) plus de lignes et de colonnes des voisins pour l'orientation : les lignes 4 à 6 de A, les colonnes 4 à 6 de L */
    !  if (A) { jci r5[8], r4[8]; jcpix_ligne(e, A, q, 1, 5, r5); jcpix_ligne(e, A, q, 1, 4, r4);
    !    for (x = 0; x < 7; x++) { jci gx = rowA6[x + 1] - rowA6[x], gy = rowA6[x] - r5[x]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16;
    !      gx = r5[x + 1] - r5[x]; gy = r5[x] - r4[x]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16; } }
    !  if (L) { jci c5[8], c4[8]; jcpix_ligne(e, L, q, 0, 5, c5); jcpix_ligne(e, L, q, 0, 4, c4);
    !    for (y = 0; y < 7; y++) { jci gy = colL6[y + 1] - colL6[y], gx = colL6[y] - c5[y]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16;
    !      gy = c5[y + 1] - c5[y]; gx = c5[y] - c4[y]; gxx += gx * gx / 16; gyy += gy * gy / 16; gxy += gx * gy / 16; } }
    !  /* (3 2) 16 directions de contour : celle où les pixels voisins varient le moins (énergie du gradient le long
    !     de la direction : ex^2 gxx + 2 ex ey gxy + ey^2 gyy, la plus petite) ; trop peu de structure : le plan */
    !  {
    !    static const jci DIR[16][2] = {{64, 0}, {63, 12}, {59, 24}, {53, 36}, {45, 45}, {36, 53}, {24, 59}, {12, 63}, {0, 64},
    !      {-12, 63}, {-24, 59}, {-36, 53}, {-45, 45}, {-53, 36}, {-59, 24}, {-63, 12}};
    !    jcq best = -1, worst = 0; jci i, bi = 0;
    !    for (i = 0; i < 16; i++) {
    !      jcq ex = DIR[i][0], ey = DIR[i][1], en = ex * ex * gxx + 2 * ex * ey * gxy + ey * ey * gyy;
    !      if (best < 0 || en < best) { best = en; bi = i; }
    !      if (en > worst) worst = en;
    !    }
    !    *mode = (gxx + gyy < 64 || 2 * worst < 4 * best) ? 16 : bi;   /* pas de direction nette : le plan (4 : 2 x le rapport) */
    !  }
    !  for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) {
    !    static const jci DIR2[16][2] = {{64, 0}, {63, 12}, {59, 24}, {53, 36}, {45, 45}, {36, 53}, {24, 59}, {12, 63}, {0, 64},
    !      {-12, 63}, {-24, 59}, {-36, 53}, {-45, 45}, {-53, 36}, {-59, 24}, {-63, 12}};
    !    jci p;
    !    if (*mode == 16) p = ((7 - x) * Lc[1 + y] + (x + 1) * T[9] + (7 - y) * T[1 + x] + (y + 1) * Lc[8] + 8) / 16;
    !    else {
    !      jci ex = DIR2[*mode][0], ey = DIR2[*mode][1], useTop;
    !      /* le rayon vers l'arrière depuis (x, y) : (x - t ex, y - t ey) ; il touche la ligne du dessus (y = -1) à t = (y + 1) / ey,
    !         la colonne de gauche (x = -1) à t = (x + 1) / ex si ex > 0 */
    !      if (ey == 0) useTop = 0;
    !      else if (ex <= 0) useTop = 1;
    !      else useTop = (jcq)(y + 1) * ex < (jcq)(x + 1) * ey;   /* t_dessus < t_gauche */
    !      if (useTop) {
    !        jcq num = ((jcq)x * ey - (jcq)(y + 1) * ex) * 64, xt = num >= 0 ? num / ey : -((-num + ey - 1) / ey);   /* x touché, en 1/64 (arrondi vers le bas) */
    !        jci ip = (jci)(xt >= 0 ? xt / 64 : -((-xt + 63) / 64)), f = (jci)(xt - (jcq)ip * 64), i0 = 1 + ip, i1 = 2 + ip;
    !        if (i0 < 0) i0 = 0; if (i0 > 16) i0 = 16; if (i1 < 0) i1 = 0; if (i1 > 16) i1 = 16;
    !        p = (T[i0] * (64 - f) + T[i1] * f + 32) / 64;
    !      } else {
    !        jcq num = ((jcq)y * ex - (jcq)(x + 1) * ey) * 64, yt = num >= 0 ? num / ex : -((-num + ex - 1) / ex);
    !        jci ip = (jci)(yt >= 0 ? yt / 64 : -((-yt + 63) / 64)), f = (jci)(yt - (jcq)ip * 64), i0 = 1 + ip, i1 = 2 + ip;
    !        if (i0 < 0) i0 = 0; if (i0 > 8) i0 = 8; if (i1 < 0) i1 = 0; if (i1 > 8) i1 = 8;
    !        p = (Lc[i0] * (64 - f) + Lc[i1] * f + 32) / 64;
    !      }
    !    }
    !    P[y][x] = p;
    !  }
    !  if (FH2) {   /* (3) la prédiction « plan » en plus, toujours */
    !    jci P2[8][8];
    !    for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) P2[y][x] = ((7 - x) * Lc[1 + y] + (x + 1) * T[9] + (7 - y) * T[1 + x] + (y + 1) * Lc[8] + 8) / 16;
    !    for (v = 0; v < 8; v++) for (u = 0; u < 8; u++) {
    !      jcq s = 0;
    !      for (y = 0; y < 8; y++) { jcq r = 0; for (x = 0; x < 8; x++) r += (jcq)JCOS8[x][u] * P2[y][x]; s += r * JCOS8[y][v]; }
    !      k = e->ZI[v * 8 + u];
    !      if (q[k] > 0) { jcq d = (jcq)4 * 4096 * 4096 * q[k]; FH2[k] = (jci)(s >= 0 ? (s + d / 2) / d : -((-s + d / 2) / d)); }
    !    }
    !  }
    !  /* DCT du bloc prédit : F(u, v) q = (1/4) somme C(u) C(v) p cos cos ; P en 1/16 -> FH en 1/16 d'unité quantifiée */
    !  for (v = 0; v < 8; v++) for (u = 0; u < 8; u++) {
    !    jcq s = 0;
    !    for (y = 0; y < 8; y++) { jcq r = 0; for (x = 0; x < 8; x++) r += (jcq)JCOS8[x][u] * P[y][x]; s += r * JCOS8[y][v]; }
    !    k = e->ZI[v * 8 + u];
    !    if (q[k] > 0) { jcq d = (jcq)4 * 4096 * 4096 * q[k]; FH[k] = (jci)(s >= 0 ? (s + d / 2) / d : -((-s + d / 2) / d)); }   /* P en 1/16 : FH en 1/16 d'unité quantifiée */
    !  }
    !  return 1;
    !}
    !
    !/* jccfl.c (8 nov. 2026, nuit) : la chrominance prédite par la luminance (« CfL », comme AV1 et VVC), pour le mode JPEG
    !   maximum (essai, option 4). Pour un bloc de chrominance : les pixels de luminance qu'il couvre (les blocs de Y,
    !   IDCT entière), réduits à sa taille (moyenne 2 x 2 en 4:2:0), puis leur DCT dans les pas de quantification de la
    !   chrominance : LH (en 1/16 d'unité). La chrominance ressemble à la luminance à un facteur près (positif ou négatif,
    !   selon les couleurs) : ce facteur se mesure sur les blocs voisins déjà connus (moindres carrés), puis la prédiction
    !   d'un coefficient = facteur x LH. Tout en entiers. */
    !/* les pixels (en 1/16) d'un bloc entier : P[y][x] */
    !void jcpix_bloc(const struct jcetat *e, const jcs *b, const jci *q, jci P[8][8]) {
    !  jcq t[8][8]; jci x, y, u, v;
    !  for (v = 0; v < 8; v++) for (x = 0; x < 8; x++) {   /* t[v][x] = somme sur u de COS8[x][u] F(u, v) q */
    !    jcq s = 0;
    !    for (u = 0; u < 8; u++) { jci k = e->ZI[v * 8 + u]; if (b[k]) s += (jcq)JCOS8[x][u] * b[k] * q[k]; }
    !    t[v][x] = s;
    !  }
    !  for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) {
    !    jcq s = 0;
    !    for (v = 0; v < 8; v++) if (t[v][x]) s += (jcq)JCOS8[y][v] * t[v][x];
    !    P[y][x] = (jci)(s >= 0 ? (s + 2097152) / 4194304 : -((-s + 2097152) / 4194304));
    !  }
    !}
    !/* LH (64, ordre du zigzag, 1/16 d'unité de la table qc) du bloc de chrominance (bx, by) de la composante ci ; 0 si rien */
    !jci jccfl_lh(const struct jcetat *e, jci ci, jci bx, jci by, const jci *qc, jci *LH) {
    !  const jccomp *c = &e->c[ci], *cy = &e->c[0];
    !  const jci *qy = e->qok[cy->tq & 3] ? e->Q[cy->tq & 3] : 0;
    !  jci sx, sy, i, j, x, y, u, v, k, R[8][8];
    !  for (k = 0; k < 64; k++) LH[k] = 0;
    !  if (!qy || !qc || c->h <= 0 || c->v <= 0 || cy->h % c->h || cy->v % c->v) return 0;
    !  sx = cy->h / c->h; sy = cy->v / c->v;
    !  if (sx < 1 || sy < 1 || sx > 2 || sy > 2) return 0;
    !  for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) R[y][x] = 0;
    !  for (j = 0; j < sy; j++) for (i = 0; i < sx; i++) {
    !    jci lx = bx * sx + i, ly = by * sy + j, P[8][8];
    !    if (lx >= cy->bw || ly >= cy->bh) return 0;
    !    jcpix_bloc(e, cy->coef + ((jcq)ly * cy->bw + lx) * 64, qy, P);
    !    /* la part de ce bloc de Y dans le bloc de chrominance : x de i * 8 / sx à (i + 1) * 8 / sx */
    !    for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) R[(j * 8 + y) / sy][(i * 8 + x) / sx] += P[y][x];
    !  }
    !  for (y = 0; y < 8; y++) for (x = 0; x < 8; x++) R[y][x] /= sx * sy;
    !  for (v = 0; v < 8; v++) for (u = 0; u < 8; u++) {
    !    jcq s = 0;
    !    for (y = 0; y < 8; y++) { jcq r = 0; for (x = 0; x < 8; x++) r += (jcq)JCOS8[x][u] * R[y][x]; s += r * JCOS8[y][v]; }
    !    k = e->ZI[v * 8 + u];
    !    if (qc[k] > 0) { jcq d = (jcq)4 * 4096 * 4096 * qc[k]; LH[k] = (jci)(s >= 0 ? (s + d / 2) / d : -((-s + d / 2) / d)); }
    !  }
    !  return 1;
    !}
    !/* (vitesse) le LH de chaque bloc, gardé : un bloc sert de voisin à six autres ; 4096 places, la place d'un bloc est
    !   son numéro modulo 4096, sa clé dit qui l'occupe (sinon on le recalcule : le résultat ne change jamais) */
    !jci jccfl_lhc(const struct jcetat *e, jci ci, jci bx, jci by, const jci *qc, jci *LH) {
    !  struct jcetat *em = (struct jcetat *)e;
    !  jcq cle = ((jcq)(ci + 1) << 40) | ((jcq)by << 20) | (jcq)bx, i = ((jcq)by * e->c[ci].bw + bx) & (4096 - 1);
    !  jci k, ok, *v = em->lhv + i * 65;
    !  if (em->lhk[i] == cle) { for (k = 0; k < 64; k++) LH[k] = v[k + 1]; return v[0]; }
    !  ok = jccfl_lh(e, ci, bx, by, qc, LH);
    !  em->lhk[i] = cle; v[0] = ok; for (k = 0; k < 64; k++) v[k + 1] = LH[k];
    !  return ok;
    !}
    !/* la prédiction CfL des 64 coefficients (1/16 d'unité) du bloc (bx, by) : facteur mesuré sur les voisins A, L, AL ;
    !   *conf : 0 rien, 1 à 3 la force de la mesure ; rend 1 si une prédiction existe.
    !   (1) pour le rouge (ci == 2) : le bleu du même bloc est déjà connu (les composantes sont codées l'une après
    !   l'autre) ; la prédiction devient alpha x LH + beta x bleu, les deux facteurs mesurés ensemble sur les voisins. */
    !/* le bloc de bleu (bx, by) dans les unités (1/16) de la table du rouge qc ; 0 si les deux composantes diffèrent */
    !jci jccfl_cb(const struct jcetat *e, jci bx, jci by, const jci *qc, jci *CB) {
    !  const jccomp *c1 = &e->c[1], *c2 = &e->c[2];
    !  const jci *q1 = e->qok[c1->tq & 3] ? e->Q[c1->tq & 3] : 0;
    !  const jcs *B; jci k;
    !  if (e->nc < 3 || !q1 || !qc || c1->h != c2->h || c1->v != c2->v || c1->bw != c2->bw || c1->bh != c2->bh) return 0;
    !  if (bx >= c1->bw || by >= c1->bh) return 0;
    !  B = c1->coef + ((jcq)by * c1->bw + bx) * 64;
    !  for (k = 0; k < 64; k++) { jcq v = (jcq)B[k] * q1[k] * 16; CB[k] = qc[k] > 0 ? (jci)(v >= 0 ? (v + qc[k] / 2) / qc[k] : -((-v + qc[k] / 2) / qc[k])) : 0; }
    !  return 1;
    !}
    !/* les facteurs alpha (et beta pour le rouge) x 1024 par moindres carrés, à partir des sommes ; *conf : la force */
    !void jccfl_fit(jcq num, jcq den, jcq scc, jcq slc, jcq snc, jcq snn, jci okcb, jcq *pa, jcq *pb, jci *conf) {
    !  den += 16 * 256;   /* un peu de retenue : sans mesure, le facteur reste près de 0 */
    !  if (okcb) {
    !    /* (1) les deux facteurs ensemble : on ramène les sommes sous 2^25 pour rester dans 64 bits */
    !    jcq a1024, b1024, Sll = den, Scc = scc + 16 * 256, Slc = slc, Snl = num * 16, Snc = snc * 16, mx = 0, det; jci sh = 0;
    !    mx = Sll > Scc ? Sll : Scc; if ((Slc < 0 ? -Slc : Slc) > mx) mx = Slc < 0 ? -Slc : Slc;
    !    if ((Snl < 0 ? -Snl : Snl) > mx) mx = Snl < 0 ? -Snl : Snl; if ((Snc < 0 ? -Snc : Snc) > mx) mx = Snc < 0 ? -Snc : Snc;
    !    while ((mx >> sh) >= ((jcq)1 << 25)) sh++;
    !    Sll >>= sh; Scc >>= sh; Slc = Slc >= 0 ? Slc >> sh : -((-Slc) >> sh); Snl = Snl >= 0 ? Snl >> sh : -((-Snl) >> sh); Snc = Snc >= 0 ? Snc >> sh : -((-Snc) >> sh);
    !    det = Sll * Scc - Slc * Slc;
    !    if (det <= 0) { a1024 = 0; b1024 = 0; }
    !    else { a1024 = (Snl * Scc - Slc * Snc) * 1024 / det; b1024 = (Sll * Snc - Slc * Snl) * 1024 / det; }
    !    if (a1024 > 4096) a1024 = 4096; if (a1024 < -4096) a1024 = -4096;
    !    if (b1024 > 4096) b1024 = 4096; if (b1024 < -4096) b1024 = -4096;
    !    *pa = a1024; *pb = b1024;
    !    { jcq aa = a1024 < 0 ? -a1024 : a1024, ab = b1024 < 0 ? -b1024 : b1024, am = aa > ab ? aa : ab;
    !      *conf = am == 0 ? 0 : am < 256 ? 1 : am < 1024 ? 2 : 3;
    !      if (0 && am) {   /* le reste après l'ajustement, par rapport à l'énergie des voisins (sommes décalées de sh) */
    !        jcq nn = snn >> sh, res = nn - (2 * (a1024 * Snl + b1024 * Snc)) / 1024 + (a1024 * Sll / 1024) * a1024 / 1024 + (2 * (a1024 * Slc / 1024) * b1024) / 1024 + (b1024 * Scc / 1024) * b1024 / 1024, q;
    !        if (res < 0) res = 0;
    !        q = nn > 0 ? res * 16 / nn : 16;
    !        *conf = q < 4 ? 3 : q < 10 ? 2 : 1; } }
    !    return;
    !  }
    !  {
    !    jcq a1024 = num * 16 * 1024 / den;   /* facteur x 1024 (N en unités, LN en 1/16) */
    !    if (a1024 > 4096) a1024 = 4096; if (a1024 < -4096) a1024 = -4096;
    !    *pa = a1024; *pb = 0;
    !    *conf = a1024 == 0 ? 0 : (a1024 < 0 ? -a1024 : a1024) < 256 ? 1 : (a1024 < 0 ? -a1024 : a1024) < 1024 ? 2 : 3;
    !    if (0 && a1024) {
    !      jcq S = den - 16 * 256, res = snn - (2 * a1024 * (num * 16)) / 1024 + (a1024 * S / 1024) * a1024 / 1024, q;
    !      if (res < 0) res = 0;
    !      q = snn > 0 ? res * 16 / snn : 16;
    !      *conf = q < 4 ? 3 : q < 10 ? 2 : 1; }
    !  }
    !}
    !jci jccfl(const struct jcetat *e, jci ci, jci bx, jci by, const jci *qc, jci *PC, jci *conf) {
    !  const jccomp *c = &e->c[ci];
    !  jci LH[64], LN[64], CB[64], CN[64], k, nb, okcb = 0, bd, cf2;
    !  jcq num[2] = {0, 0}, den[2] = {0, 0}, scc[2] = {0, 0}, slc[2] = {0, 0}, snc[2] = {0, 0}, snn[2] = {0, 0}, a1024, b1024, ab[2], bb[2];
    !  jci d0[6], l0[6], c0[6], okn[6] = {0, 0, 0, 0, 0, 0};   /* (4 >= 4) le DC, le DC de luminance et de bleu des voisins */
    !  *conf = 0;
    !  for (k = 0; k < 64; k++) PC[k] = 0;
    !  if (!jccfl_lhc(e, ci, bx, by, qc, LH)) return 0;
    !  if (1 && ci == 2) okcb = jccfl_cb(e, bx, by, qc, CB);
    !  for (nb = 0; nb < 6; nb++) {
    !    const signed char DX[6] = {-1, 0, -1, 1, 0, -2}, DY[6] = {-1, -1, 0, -1, -2, 0};   /* AL, A, L, AR, AA, LL */
    !    jci nx = bx + DX[nb], ny = by + DY[nb];
    !    const jcs *N;
    !    if (nx < 0 || ny < 0 || nx >= c->bw) continue;
    !    N = c->coef + ((jcq)ny * c->bw + nx) * 64;
    !    if (!jccfl_lhc(e, ci, nx, ny, qc, LN)) continue;
    !    if (okcb && !jccfl_cb(e, nx, ny, qc, CN)) okcb = 0;
    !    okn[nb] = 1; d0[nb] = N[0]; l0[nb] = LN[0]; c0[nb] = okcb ? CN[0] : 0;
    !    for (k = 1; k < 64; k++) { bd = (0 > 0 && k > 0) ? 1 : 0;
    !      num[bd] += (jcq)N[k] * LN[k]; den[bd] += (jcq)LN[k] * LN[k]; snn[bd] += (jcq)256 * N[k] * N[k];
    !      if (okcb) { scc[bd] += (jcq)CN[k] * CN[k]; slc[bd] += (jcq)LN[k] * CN[k]; snc[bd] += (jcq)N[k] * CN[k]; } }
    !  }
    !  jccfl_fit(num[0] + num[1], den[0] + den[1], scc[0] + scc[1], slc[0] + slc[1], snc[0] + snc[1], snn[0] + snn[1], okcb, &a1024, &b1024, conf);
    !  if (0 > 0) { jccfl_fit(num[0], den[0], scc[0], slc[0], snc[0], snn[0], okcb, &ab[0], &bb[0], &cf2); jccfl_fit(num[1], den[1], scc[1], slc[1], snc[1], snn[1], okcb, &ab[1], &bb[1], &cf2); }
    !  for (k = 1; k < 64; k++) {
    !    jcq ak = a1024, bk = b1024;
    !    if (0 > 0) { bd = k > 0 ? 1 : 0; ak = ab[bd]; bk = bb[bd]; }
    !    PC[k] = (jci)(((jcq)LH[k] * ak + (okcb ? (jcq)CB[k] * bk : 0)) / 1024);
    !  }
    !  { jcq s0 = 0; jci n0 = 0;   /* (4 >= 4) le DC : celui des voisins du dessus et de gauche, plus le facteur x l'écart de luminance (et de bleu) */
    !    for (nb = 1; nb < 3; nb++) if (okn[nb]) { s0 += (jcq)16 * d0[nb] + ((jcq)(LH[0] - l0[nb]) * a1024 + (okcb ? (jcq)(CB[0] - c0[nb]) * b1024 : 0)) / 1024; n0++; }
    !    PC[0] = n0 ? (jci)(s0 / n0) : 0; }
    !  return 1;
    !}
    !
    !/* code (ou relit) les coefficients de tous les blocs : pour chaque bloc, le nombre de coefficients non nuls de
    !   l'intérieur (7 x 7), ces coefficients (zigzag), puis les deux bords (première colonne, première ligne) prédits par
    !   leurs voisins, puis le DC */
    !jci jccoefs(struct jcetat *e, jcac *a) {
    !  jci ci, bx, by, k, dec = a->dec;
    !  jci LEFT7[65];   /* (v3) positions de l'intérieur (7 x 7) du rang k du zigzag à la fin */
    !  LEFT7[64] = 0; for (k = 63; k >= 1; k--) LEFT7[k] = LEFT7[k + 1] + (e->ZZ[k] >= 8 && (e->ZZ[k] & 7) != 0); LEFT7[0] = LEFT7[1];
    !  for (ci = 0; ci < e->nc; ci++) {
    !    jccomp *c = &e->c[ci];
    !    jci cc = ci == 0 ? 0 : 1;
    !    const jci *qt = e->qok[c->tq & 3] ? e->Q[c->tq & 3] : 0;
    !    jci sx = 0, sy = 0, xcb = 0;
    !    if (ci > 0 && c->h > 0 && c->v > 0 && e->c[0].h % c->h == 0 && e->c[0].v % c->v == 0) { sx = e->c[0].h / c->h; sy = e->c[0].v / c->v; if (sx > 4 || sy > 4) sx = sy = 0; }
    !    if (ci == 2 && e->c[1].h == c->h && e->c[1].v == c->v) xcb = 1;
    !    for (by = 0; by < c->bh; by++) for (bx = 0; bx < c->bw; bx++) {
    !      jcs *b = jcblock(e, ci, bx, by);
    !      const jcs *Yb[16]; jci nY = 0, nzY = 0, yi, yj; const jcs *Cb = xcb ? jcblock(e, 1, bx, by) : 0; jci ssum = 0;
    !      if (sx) for (yj = 0; yj < sy; yj++) for (yi = 0; yi < sx; yi++) { jci lx = bx * sx + yi, ly = by * sy + yj; if (lx < e->c[0].bw && ly < e->c[0].bh) Yb[nY++] = jcblock(e, 0, lx, ly); }
    !      jcs *A = by > 0 ? b - (jcq)c->bw * 64 : 0, *L = bx > 0 ? b - 64 : 0, *AL = (A && L) ? A - 64 : 0;
    !      jci FH[64], FH2[64], imode = 0, iok = 0, PC[64], pconf = 0, pok = 0;
    !      { const jcs *AR = (by > 0 && bx + 1 < c->bw) ? A + 64 : 0; iok = jcintra(e, A, L, AL, AR, qt, FH, &imode, 3 ? FH2 : 0); }
    !      if (ci > 0) pok = jccfl(e, ci, bx, by, qt, PC, &pconf);
    !      jci nz = 0, nz7 = 0, nzA = 0, nzL = 0, ctx, node, i, rem, pred, r, bord;
    !      for (k = 1; k < 64; k++) {
    !        jci n = e->ZZ[k];
    !        if (n < 8 || (n & 7) == 0) continue;
    !        if (!dec) nz7 += b[k] != 0;
    !        if (A) nzA += A[k] != 0;
    !        if (L) nzL += L[k] != 0;
    !      }
    !      if (A && L) ctx = jcqnz((nzA + nzL + 1) >> 1); else if (A) ctx = jcqnz(nzA); else if (L) ctx = jcqnz(nzL); else ctx = JNZC - 1;
    !      if (nY) { for (yi = 0; yi < nY; yi++) for (k = 1; k < 64; k++) { jci n = e->ZZ[k]; if (n >= 8 && (n & 7)) nzY += Yb[yi][k] != 0; } nzY = jcqnz((nzY + nY / 2) / nY); } else nzY = 12;
    !      e->nhx = 0;   /* (jc4) */
    !      /* 1. le nombre de coefficients non nuls de l'intérieur (0 à 49 ; 6 bits, arbre) */
    !      node = 1;
    !      { jcw hk = ((jcw)cc << 24) ^ 0x1b873593u; jci nzAL = 0, k3;
    !        if (AL) for (k3 = 1; k3 < 64; k3++) { jci n3 = e->ZZ[k3]; if (n3 >= 8 && (n3 & 7)) nzAL += AL[k3] != 0; }
    !        e->hx[0] = ((jcw)((jcw)(A ? nzA : 63) | (jcw)(L ? nzL : 63) << 8) + (jcw)(0) * 0x1000193u) * 0x6F4F2A35u + hk;
    !        e->hx[1] = ((jcw)((jcw)(A ? nzA : 63) | (jcw)(L ? nzL : 63) << 8 | (jcw)(AL ? nzAL : 63) << 16) + (jcw)(1) * 0x1000193u) * 0x6F4F2A35u + hk;
    !        e->hx[2] = ((jcw)((jcw)nzY | (jcw)ctx << 8) + (jcw)(2) * 0x1000193u) * 0x6F4F2A35u + hk;
    !        e->hx[3] = ((jcw)((jcw)(bx >> 1) | (jcw)ctx << 16) + (jcw)(3) * 0x1000193u) * 0x6F4F2A35u + hk;
    !        e->hx[4] = ((jcw)((jcw)((A ? nzA : 0) + (L ? nzL : 0)) | (jcw)nzY << 8) + (jcw)(4) * 0x1000193u) * 0x6F4F2A35u + hk;
    !        e->nhx = 5; e->hcl = 640 + cc; e->hsub = 0; e->hsel = (jcw)ctx | (jcw)nzY << 8;
    !        { /* (1) le nombre de coefficients de l'intérieur que la prédiction intra voit non nuls, et leur grandeur totale */
    !          jci k4, ni = 0; jcq sa = 0;
    !          if (iok) for (k4 = 1; k4 < 64; k4++) { jci n4 = e->ZZ[k4]; if (n4 >= 8 && (n4 & 7)) { jci f4 = FH[k4] < 0 ? -FH[k4] : FH[k4]; ni += f4 >= 8; sa += f4; } }
    !          e->hx[e->nhx++] = (((jcw)(iok ? (ni > 31 ? 31 : ni) : 63) | (jcw)(iok ? imode : 31) << 6 | (jcw)ctx << 12) + 0x7f4a7c15u) * 0x6F4F2A35u + hk;
    !          e->hx[e->nhx++] = (((jcw)(jcslg(sa) / 8) | (jcw)jcqnz(A ? nzA : 0) << 8 | (jcw)jcqnz(L ? nzL : 0) << 12) + 0x2545f491u) * 0x6F4F2A35u + hk; }
    !        if (ci > 0) { /* (4 >= 2) le nombre de coefficients de l'intérieur que la luminance voit non nuls */
    !          jci k4, nc = 0; jcq sc = 0;
    !          if (pok) for (k4 = 1; k4 < 64; k4++) { jci n4 = e->ZZ[k4]; if (n4 >= 8 && (n4 & 7)) { jci f4 = PC[k4] < 0 ? -PC[k4] : PC[k4]; nc += f4 >= 8; sc += f4; } }
    !          e->hx[e->nhx++] = (((jcw)(pok ? (nc > 31 ? 31 : nc) : 63) | (jcw)(pok ? pconf : 7) << 6 | (jcw)ctx << 12) + 0x510e527fu) * 0x6F4F2A35u + hk;
    !          e->hx[e->nhx++] = (((jcw)(jcslg(sc) / 8) | (jcw)(pok ? pconf : 7) << 8 | (jcw)nzY << 12) + 0x9b05688cu) * 0x6F4F2A35u + hk; }
    !        { /* (1) l'activité des voisins (somme des grandeurs de leur intérieur), le saut de DC entre voisins, le bloc du dessus-droite */
    !          jci k6; jcq sA6 = 0, sL6 = 0; jci nzAR = 63; const jcs *AR6 = (by > 0 && bx + 1 < c->bw) ? A + 64 : 0;
    !          for (k6 = 1; k6 < 64; k6++) { jci n6 = e->ZZ[k6]; if (n6 >= 8 && (n6 & 7)) { if (A) sA6 += jcabs(A[k6]); if (L) sL6 += jcabs(L[k6]); } }
    !          if (AR6) { nzAR = 0; for (k6 = 1; k6 < 64; k6++) { jci n6 = e->ZZ[k6]; if (n6 >= 8 && (n6 & 7)) nzAR += AR6[k6] != 0; } }
    !          e->hx[e->nhx++] = (((jcw)(jcslg(sA6 + sL6) / 4) | (jcw)ctx << 10) + 0x3c6ef372u) * 0x6F4F2A35u + hk;
    !          e->hx[e->nhx++] = (((jcw)(A ? nzA : 63) | (jcw)nzAR << 8 | (jcw)(L ? nzL : 63) << 16) + 0x9e3779b9u) * 0x6F4F2A35u + hk;
    !          e->hx[e->nhx++] = (((jcw)((A && L) ? jcslg(A[0] - L[0]) / 4 : 0x3FF) & 0x3FF) | (jcw)ctx << 10 | (jcw)nzY << 16) * 0x6F4F2A35u + hk + 0xbb67ae85u; }
    !        }
    !      for (i = 5; i >= 0; i--) {
    !        jcp *pn[2]; jci bit;
    !        pn[0] = e->pnz + (cc * JNZC + ctx) * 64 + node; pn[1] = e->pnz2 + (cc * 13 + nzY) * 64 + node;
    !        ; bit = jcmixx(e, a, pn, 2, e->wn + (cc * 64 + node) * JWS, e->x2nz + (cc * JNZC + ctx) * JWS, e->anz + ((cc * 13 + nzY) * 64 + node) * 33, dec ? 0 : (nz7 >> i) & 1);
    !        node = node * 2 + bit;
    !      }
    !      if (dec) { nz7 = node - 64; if (nz7 > 49) { a->err = 1; return 0; } }
    !      /* 2. l'intérieur, dans l'ordre du zigzag, jusqu'au dernier non nul */
    !      rem = nz7; e->pcv = 0; e->pcv2 = 0;   /* (jc4) */
    !      { jci i2; for (i2 = 0; i2 < 8; i2++) { e->sU[i2] = 0; e->sV[i2] = 0; }   /* (jc4, 1) projections des blocs du dessus et de gauche sur le bord commun (comme paq8px) */
    !        if (qt) for (i2 = 0; i2 < 64; i2++) { jci n2 = e->ZZ[i2], u2 = n2 & 7, v2 = n2 >> 3;
    !          if (A && A[i2]) e->sU[u2] += (jcq)((v2 & 1) ? -1 : 1) * (v2 ? 16 * (16 + v2) : 185) * qt[i2] * A[i2];
    !          if (L && L[i2]) e->sV[v2] += (jcq)((u2 & 1) ? -1 : 1) * (u2 ? 16 * (16 + u2) : 185) * qt[i2] * L[i2]; }
    !      }
    !      for (k = 1; k < 64 && rem > 0; k++) {
    !        jci pk, mb, ib, rq, r4, z, v, qa, ql, ku = e->KUP[k], kl = e->KLE[k], pkmax, n0 = e->ZZ[k], yq = 12, cq = 12, sY = 0, sC = 0, xq1, xq2, xq3;
    !        jcp *ps[11];
    !        if (n0 < 8 || (n0 & 7) == 0) continue;
    !        v = dec ? 0 : b[k];
    !        if (A && L) pk = jcabs(A[k]) + jcabs(L[k]); else if (A) pk = 2 * jcabs(A[k]); else if (L) pk = 2 * jcabs(L[k]); else pk = 0;
    !        if (AL) pk += jcabs(AL[k]) >> 1;
    !        mb = jcqm(pk);
    !        ib = jcqm((ku < 64 ? 2 * jcabs(b[ku]) : 0) + (kl < 64 ? 2 * jcabs(b[kl]) : 0));
    !        rq = jcqrq(rem); r4 = jcqr4(rem);
    !        pkmax = A ? jcabs(A[k]) : 0;
    !        if (L && jcabs(L[k]) > pkmax) pkmax = jcabs(L[k]);
    !        if (pkmax > 2047) pkmax = 2047;
    !        qa = A ? jcabs(A[k]) : 0; if (qa > 15) qa = 15;
    !        ql = L ? jcabs(L[k]) : 0; if (ql > 15) ql = 15;
    !        ps[0] = e->pz1 + ((cc * 64 + k) * JRQ + rq) * JMB + mb;
    !        ps[1] = e->pz2 + ((cc * 64 + k) * JMB + ib) * 4 + r4;
    !        ps[2] = e->pz3 + (cc * 64 + k) * 256 + qa * 16 + ql;
    !        ps[3] = e->pz4 + ((cc * 64 + k) * 11 + jcqnz(nz7)) * JRQ + rq;
    !        { jci r0 = n0 >> 3, c0 = n0 & 7, ib2 = 0, nb2 = 0, kk2;
    !          if (r0 >= 2 && c0 >= 2) { kk2 = e->ZI[(r0 - 1) * 8 + c0 - 1]; if (kk2 < k) ib2 += 2 * jcabs(b[kk2]); }
    !          if (r0 >= 3) { kk2 = e->ZI[(r0 - 2) * 8 + c0]; if (kk2 < k) ib2 += jcabs(b[kk2]); }
    !          if (c0 >= 3) { kk2 = e->ZI[r0 * 8 + c0 - 2]; if (kk2 < k) ib2 += jcabs(b[kk2]); }
    !          if (A) { if (c0 >= 2) nb2 += jcabs(A[e->ZI[r0 * 8 + c0 - 1]]); if (c0 < 7) nb2 += jcabs(A[e->ZI[r0 * 8 + c0 + 1]]); if (r0 < 7) nb2 += jcabs(A[e->ZI[(r0 + 1) * 8 + c0]]); }
    !          if (L) { if (r0 >= 2) nb2 += jcabs(L[e->ZI[(r0 - 1) * 8 + c0]]); if (r0 < 7) nb2 += jcabs(L[e->ZI[(r0 + 1) * 8 + c0]]); if (c0 < 7) nb2 += jcabs(L[e->ZI[r0 * 8 + c0 + 1]]); }
    !          { const jcs *AA = by > 1 ? b - 2 * (jcq)c->bw * 64 : 0, *LL = bx > 1 ? b - 128 : 0; jci f2 = 0; if (AA) f2 += jcabs(AA[k]); if (LL) f2 += jcabs(LL[k]); xq3 = f2 == 0 ? 0 : f2 < 2 ? 1 : f2 < 4 ? 2 : 3; }
    !          xq1 = jcqm(ib2); xq2 = jcqm(nb2); }
    !        if (nY) { jci sm = 0, smv = 0, kY = e->ZI[((n0 >> 3) / sy) * 8 + (n0 & 7) / sx]; for (yi = 0; yi < nY; yi++) { sm += jcabs(Yb[yi][kY]); smv += Yb[yi][kY]; } yq = jcqm((2 * sm + nY / 2) / nY); sY = (sx == 1 && sy == 1) ? jcsg(smv) : 0; }
    !        if (Cb) { cq = jcqm(2 * jcabs(Cb[k])); sC = jcsg(Cb[k]); }
    !        ps[4] = e->pzx + ((cc * 64 + k) * 13 + yq) * 13 + cq;
    !        ps[5] = e->pz5 + ((cc * 64 + k) * 12 + jcqm(ssum)) * JRQ + rq;
    !        ps[6] = e->pz6 + ((cc * 64 + k) * 12 + xq1) * 12 + xq2;
    !        ps[7] = e->pz7 + ((cc * 64 + k) * 12 + mb) * 4 + xq3;
    !        { jcw hk = ((jcw)(cc * 64 + k) << 24) ^ 0x5bd1e995u;
    !          jci av = A ? A[k] : 9999, lv = L ? L[k] : 9999, alv = AL ? AL[k] : 9999, uv = ku < 64 ? b[ku] : 9999, lfv = kl < 64 ? b[kl] : 9999;
    !          jci aav = by > 1 ? (b - 2 * (jcq)c->bw * 64)[k] : 9999, llv = bx > 1 ? (b - 128)[k] : 9999;
    !          e->hx[0] = ((jcw)(((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 8) + (jcw)(0) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[1] = ((jcw)(((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 8 | ((jcw)((alv) == 9999 ? 255 : (alv) < -100 ? 0 : (alv) > 100 ? 200 : (alv) + 100)) << 16) + (jcw)(1) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[2] = ((jcw)(((jcw)((uv) == 9999 ? 255 : (uv) < -100 ? 0 : (uv) > 100 ? 200 : (uv) + 100)) | ((jcw)((lfv) == 9999 ? 255 : (lfv) < -100 ? 0 : (lfv) > 100 ? 200 : (lfv) + 100)) << 8) + (jcw)(2) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[3] = ((jcw)(((jcw)((uv) == 9999 ? 255 : (uv) < -100 ? 0 : (uv) > 100 ? 200 : (uv) + 100)) | ((jcw)((lfv) == 9999 ? 255 : (lfv) < -100 ? 0 : (lfv) > 100 ? 200 : (lfv) + 100)) << 8 | (jcw)rq << 16) + (jcw)(3) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[4] = ((jcw)(((jcw)((e->pcv) == 9999 ? 255 : (e->pcv) < -100 ? 0 : (e->pcv) > 100 ? 200 : (e->pcv) + 100)) | (jcw)jcqm(ssum) << 8 | (jcw)rq << 12) + (jcw)(4) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[5] = ((jcw)(((jcw)((e->pcv) == 9999 ? 255 : (e->pcv) < -100 ? 0 : (e->pcv) > 100 ? 200 : (e->pcv) + 100)) | ((jcw)((e->pcv2) == 9999 ? 255 : (e->pcv2) < -100 ? 0 : (e->pcv2) > 100 ? 200 : (e->pcv2) + 100)) << 8) + (jcw)(5) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[6] = ((jcw)((jcw)yq | (jcw)cq << 4 | (jcw)sY << 8 | (jcw)sC << 10 | (jcw)mb << 12) + (jcw)(6) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[7] = ((jcw)(((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) | ((jcw)((aav) == 9999 ? 255 : (aav) < -100 ? 0 : (aav) > 100 ? 200 : (aav) + 100)) << 8 | (jcw)rq << 16) + (jcw)(7) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[8] = ((jcw)(((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) | ((jcw)((llv) == 9999 ? 255 : (llv) < -100 ? 0 : (llv) > 100 ? 200 : (llv) + 100)) << 8 | (jcw)rq << 16) + (jcw)(8) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[9] = ((jcw)((jcw)mb | (jcw)ib << 4 | (jcw)xq1 << 8 | (jcw)xq2 << 12 | (jcw)xq3 << 16) + (jcw)(9) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[10] = ((jcw)((jcw)rem | (jcw)nz7 << 6) + (jcw)(10) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[11] = ((jcw)(((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 8 | ((jcw)((uv) == 9999 ? 255 : (uv) < -100 ? 0 : (uv) > 100 ? 200 : (uv) + 100)) << 16 | ((jcw)((lfv) == 9999 ? 255 : (lfv) < -100 ? 0 : (lfv) > 100 ? 200 : (lfv) + 100)) << 24) + (jcw)(11) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          { jci u = n0 & 7, v = n0 >> 3, apN = 0, apW = 0, apB = 0; jcq den = qt ? (jcq)qt[k] * 185 * (16 + v) * (16 + u) / 128 : 1; if (den < 1) den = 1;
    !            e->ipN = e->ipW = e->ipB = 0;
    !            if (qt) { apN = jcslg(2 * e->sU[u] / den); apW = jcslg(2 * e->sV[v] / den); apB = jcslg((e->sU[u] + e->sV[v]) / den); e->ipN = (jci)(2 * e->sU[u] / den); e->ipW = (jci)(2 * e->sV[v] / den); e->ipB = (jci)((e->sU[u] + e->sV[v]) / den); }
    !            e->hx[12] = ((jcw)((jcw)(apN / 12) & 0xFFFF | (jcw)jcqm(ssum) << 16) + (jcw)(12) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[13] = ((jcw)((jcw)(apW / 12) & 0xFFFF | (jcw)jcqm(ssum) << 16) + (jcw)(13) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[14] = ((jcw)(((jcw)(apN / 14) & 255) | ((jcw)(apW / 14) & 255) << 8) + (jcw)(14) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[15] = ((jcw)((jcw)(apB / 7) & 0xFFFF) + (jcw)(15) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[16] = ((jcw)(((jcw)(apN / 7) & 0xFFFF) | ((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) << 16) + (jcw)(16) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[17] = ((jcw)(((jcw)(apW / 7) & 0xFFFF) | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 16) + (jcw)(17) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[18] = ((jcw)(((jcw)(apB / 11) & 0xFFFF) | ((jcw)((e->pcv) == 9999 ? 255 : (e->pcv) < -100 ? 0 : (e->pcv) > 100 ? 200 : (e->pcv) + 100)) << 16) + (jcw)(18) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[19] = ((jcw)(((jcw)(apN / 28) & 255) | ((jcw)(apW / 28) & 255) << 8 | (jcw)rq << 16) + (jcw)(19) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hsel = (jcw)((apB < 0 ? -apB : apB) / 16) | (jcw)mb << 8;
    !            { jci lc[5], q5, du[5] = {1, 0, 2, 0, 1}, dv[5] = {0, 1, 0, 2, 1};   /* (jc4, 1) voisins du bloc à l'échelle (comme lcp de paq8px) */
    !              for (q5 = 0; q5 < 5; q5++) { jci uu = u - du[q5], vv = v - dv[q5]; lc[q5] = 9999;
    !                if (0 ? (uu >= 0 && vv >= 0) : (uu >= 1 && vv >= 1)) { jci kx = e->ZI[vv * 8 + uu]; lc[q5] = qt && qt[k] ? (jci)((jcq)b[kx] * qt[kx] / qt[k]) : b[kx]; } }
    !              e->hx[20] = ((jcw)((jcw)(bx >> 1) | (jcw)k << 16) + (jcw)(20) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->hx[21] = ((jcw)((jcw)(bx >> 3) | (jcw)(u + v > 7 ? 7 : u + v) << 12 | ((jcw)((lc[0] == 9999 ? 9999 : lc[0] / 10) == 9999 ? 255 : (lc[0] == 9999 ? 9999 : lc[0] / 10) < -100 ? 0 : (lc[0] == 9999 ? 9999 : lc[0] / 10) > 100 ? 200 : (lc[0] == 9999 ? 9999 : lc[0] / 10) + 100)) << 16 | ((jcw)((lc[1] == 9999 ? 9999 : lc[1] / 10) == 9999 ? 255 : (lc[1] == 9999 ? 9999 : lc[1] / 10) < -100 ? 0 : (lc[1] == 9999 ? 9999 : lc[1] / 10) > 100 ? 200 : (lc[1] == 9999 ? 9999 : lc[1] / 10) + 100)) << 24) + (jcw)(21) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->hx[22] = ((jcw)(((jcw)(apB / 17) & 255) | ((jcw)((lc[0] == 9999 ? 9999 : lc[0] / 24) == 9999 ? 255 : (lc[0] == 9999 ? 9999 : lc[0] / 24) < -100 ? 0 : (lc[0] == 9999 ? 9999 : lc[0] / 24) > 100 ? 200 : (lc[0] == 9999 ? 9999 : lc[0] / 24) + 100)) << 8 | ((jcw)((lc[1] == 9999 ? 9999 : lc[1] / 24) == 9999 ? 255 : (lc[1] == 9999 ? 9999 : lc[1] / 24) < -100 ? 0 : (lc[1] == 9999 ? 9999 : lc[1] / 24) > 100 ? 200 : (lc[1] == 9999 ? 9999 : lc[1] / 24) + 100)) << 16) + (jcw)(22) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->hx[23] = ((jcw)(((jcw)((e->pcv / 42) == 9999 ? 255 : (e->pcv / 42) < -100 ? 0 : (e->pcv / 42) > 100 ? 200 : (e->pcv / 42) + 100)) | ((jcw)((e->pcv2 / 34) == 9999 ? 255 : (e->pcv2 / 34) < -100 ? 0 : (e->pcv2 / 34) > 100 ? 200 : (e->pcv2 / 34) + 100)) << 8 | ((jcw)((lc[0] == 9999 ? 9999 : lc[0] / 60) == 9999 ? 255 : (lc[0] == 9999 ? 9999 : lc[0] / 60) < -100 ? 0 : (lc[0] == 9999 ? 9999 : lc[0] / 60) > 100 ? 200 : (lc[0] == 9999 ? 9999 : lc[0] / 60) + 100)) << 16 | ((jcw)((lc[1] == 9999 ? 9999 : lc[1] / 60) == 9999 ? 255 : (lc[1] == 9999 ? 9999 : lc[1] / 60) < -100 ? 0 : (lc[1] == 9999 ? 9999 : lc[1] / 60) > 100 ? 200 : (lc[1] == 9999 ? 9999 : lc[1] / 60) + 100)) << 24) + (jcw)(23) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->hx[24] = ((jcw)((jcw)v | ((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) << 4 | ((jcw)(apN / 28) & 255) << 12) + (jcw)(24) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->hx[25] = ((jcw)((jcw)u | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 4 | ((jcw)(apW / 28) & 255) << 12) + (jcw)(25) * 0x1000193u) * 0x6F4F2A35u + hk; }
    !          }
    !          e->nhx = 1 ? (1 ? 26 : 20) : 12;
    !          { jcw hk2 = ((jcw)(cc * 64 + k) << 24) ^ 0x5bd1e995u; jci fh = iok ? FH[k] : 0;   /* (3) la prédiction intra de ce coefficient */
    !            e->hx[e->nhx++] = (((jcw)(jcslg(fh) / 4) & 0xFFFF) | (jcw)(iok ? imode : 31) << 16 | 0x1000000u) * 0x6F4F2A35u + hk2;
    !            e->hx[e->nhx++] = (((jcw)(jcslg(fh) / 8) & 0xFFFF) | (jcw)(av == 9999 ? 255 : av < -100 ? 0 : av > 100 ? 200 : av + 100) << 16 | (jcw)(iok ? imode : 31) << 24 | 0x2000000u) * 0x6F4F2A35u + hk2;
    !            if (3) { jci f2 = iok ? FH2[k] : 0; e->hx[e->nhx++] = (((jcw)(jcslg(f2) / 4) & 0xFFFF) | ((jcw)(jcslg(fh) / 16) & 0xFFFF) << 16) * 0x6F4F2A35u + hk2 + 0x7f4a7c15u; }
    !            if (4 && ci > 0) { jci fc = pok ? PC[k] : 0;   /* (4) la chrominance prédite par la luminance */
    !              e->hx[e->nhx++] = (((jcw)(jcslg(fc) / 4) & 0xFFFF) | (jcw)(pok ? pconf : 7) << 16 | 0x4000000u) * 0x6F4F2A35u + hk2;
    !              e->hx[e->nhx++] = (((jcw)(jcslg(fc) / 8) & 0xFFFF) | ((jcw)(jcslg(fh) / 16) & 0xFFF) << 16 | 0x8000000u) * 0x6F4F2A35u + hk2; } }
    !          e->hcl = ((cc) * 64 + (k)); e->hsub = 0;
    !          }
    !        { jci zl = LEFT7[k] - rem; if (zl > 15) zl = 15; if (zl < 0) zl = 0;
    !          ps[8] = e->xp + XZ8 + ((cc * 64 + k) * 16 + zl) * 8 + rq; ps[9] = e->xp + XZ9 + ((cc * 64 + k) * 12 + ib) * 12 + mb; }
    !        ; z = jcmixx(e, a, ps, 10, e->wz + (cc * 64 + k) * JWS, e->x2z + ((cc * JMB + mb) * JRQ + rq) * JWS, e->az + ((cc * 64 + k) * 12 + ib) * 33, dec ? 0 : v != 0);
    !        if (!z) continue;
    !        rem--;
    !        {
    !          jci kz = jcqk(k), m = dec ? 0 : jcabs(v), n = dec ? 0 : jcbitlen((jcw)m), j;
    !          for (i = 1; i < 15; i++) {
    !            jci bit;
    !            ps[0] = e->pe1 + ((cc * JKZ + kz) * JMB + mb) * 16 + i;
    !            ps[1] = e->pe2 + ((cc * JKZ + kz) * JMB + ib) * 16 + i;
    !            ps[2] = e->pe3 + ((cc * 64 + k) * 4 + r4) * 16 + i;
    !            ps[3] = e->pe4 + ((cc * 64 + k) * 12 + jcbitlen((jcw)pkmax)) * 16 + i;
    !            ps[4] = e->pex + (((cc * JKZ + kz) * 13 + yq) * 13 + cq) * 16 + i;
    !            ps[5] = e->pe6 + (((cc * JKZ + kz) * 12 + xq1) * 12 + xq2) * 16 + i;
    !            ps[6] = e->xp + XE7 + ((cc * 64 + k) * 12 + jcqm(ssum)) * 16 + i; ps[7] = e->xp + XE8 + (((cc * JKZ + kz) * 11 + jcqnz(nz7)) * 8 + rq) * 16 + i;
    !            e->hcl = 128 + cc * 16 + i;   /* (jc4) */
    !            { jcw hk = 0x2545f491u ^ ((jcw)((cc) * 64 + (k)) << 20);
    !              e->hx[e->nhx++] = (((jcw)(jcpbq(iok ? FH[k] : 0, 16, (jcq)1 << i) + 16) | (jcw)(jcpbq(iok ? FH2[k] : 0, 16, (jcq)1 << i) + 16) << 6) + 0x1b873593u) * 0x6F4F2A35u + hk;
    !              e->hx[e->nhx++] = (((jcw)(jcpbq(e->ipB, 1, (jcq)1 << i) + 16) | (jcw)(jcpbq(e->ipN, 1, (jcq)1 << i) + 16) << 6 | (jcw)(jcpbq(e->ipW, 1, (jcq)1 << i) + 16) << 12) + 0x85ebca6bu) * 0x6F4F2A35u + hk;
    !              if (4 >= 3 && ci > 0) e->hx[e->nhx++] = (((jcw)(jcpbq(pok ? PC[k] : 0, 16, (jcq)1 << i) + 16) | (jcw)(pok ? pconf : 7) << 6) + 0x3c6ef372u) * 0x6F4F2A35u + hk; }
    !            ; bit = jcmixx(e, a, ps, 8, e->we + ((cc * JKZ + kz) * 16 + i) * JWS, e->x2e + ((cc * JMB + mb) * 16 + i) * JWS, e->ae + (((cc * JKZ + kz) * 13 + yq) * 16 + i) * 33, dec ? 0 : n > i);
    !            e->nhx -= 2 + (4 >= 3 && ci > 0);
    !            if (!bit) break;
    !          }
    !          if (dec) { n = i; m = 1; }
    !          for (j = n - 2; j >= 0; j--) {
    !            jci pos = n - 2 - j, bit, nn;
    !            if (pos > 15) pos = 15;
    !            nn = (n > 15 ? 15 : n) * 16 + pos;
    !            ps[0] = e->pm + ((cc * JKZ + kz) * JMB + mb) * 256 + nn;
    !            ps[1] = e->pm2 + (cc * 64 + k) * 256 + nn;
    !            ps[2] = e->pm3 + ((cc * JKZ + kz) * JMB + ib) * 256 + nn;
    !            e->hcl = 160 + cc * 16 + (pos > 15 ? 15 : pos); e->hsub = dec ? (jcw)m : (jcw)(m >> (j + 1));   /* (jc4) les bits déjà lus */
    !            { jcw hk = 0xc2b2ae35u ^ ((jcw)((cc) * 64 + (k)) << 20); jcq mid = ((jcq)2 * (dec ? m : m >> (j + 1)) + 1) << j;
    !              e->hx[e->nhx++] = (((jcw)(jcpbq(iok ? FH[k] : 0, 16, mid) + 16) | (jcw)(jcpbq(iok ? FH2[k] : 0, 16, mid) + 16) << 6 | (jcw)j << 12) + 0x1b873593u) * 0x6F4F2A35u + hk;
    !              e->hx[e->nhx++] = (((jcw)(jcpbq(e->ipB, 1, mid) + 16) | (jcw)(jcpbq(e->ipN, 1, mid) + 16) << 6 | (jcw)(jcpbq(e->ipW, 1, mid) + 16) << 12 | (jcw)j << 18) + 0x85ebca6bu) * 0x6F4F2A35u + hk;
    !              if (4 >= 3 && ci > 0) e->hx[e->nhx++] = (((jcw)(jcpbq(pok ? PC[k] : 0, 16, mid) + 16) | (jcw)(pok ? pconf : 7) << 6 | (jcw)j << 12) + 0x3c6ef372u) * 0x6F4F2A35u + hk; }
    !            ; bit = jcmixx(e, a, ps, 3, e->wm + (cc * 256 + nn) * JWS, e->x2m + ((cc * JKZ + kz) * 256 + nn) * JWS, e->am + ((cc * JMB + mb) * 256 + nn) * 33, dec ? 0 : (m >> j) & 1);
    !            e->nhx -= 2 + (4 >= 3 && ci > 0);
    !            if (dec) m = (m << 1) | bit;
    !          }
    !          {
    !            jci sA = A ? jcsg(A[k]) : 0, sL = L ? jcsg(L[k]) : 0, sb, sAL = AL ? jcsg(AL[k]) : 0;
    !            jci su = ku < 64 ? jcsg(b[ku]) : 0, sl = kl < 64 ? jcsg(b[kl]) : 0, nb = n > 3 ? 3 : n;
    !            ps[0] = e->ps + (cc * 64 + k) * 9 + sA * 3 + sL;
    !            ps[1] = e->ps2 + (cc * 64 + k) * 27 + sAL * 9 + sA * 3 + sL;
    !            ps[2] = e->ps3 + ((cc * 64 + k) * 9 + su * 3 + sl) * 4 + nb;
    !            ps[3] = e->psx + ((cc * 64 + k) * 3 + sY) * 9 + sC * 3 + (nY ? 1 + (yq > 3) : 0);
    !            e->hcl = 192 + ((cc) * 64 + (k)); e->hsub = 0 ? 1 + (jcw)(m > 31 ? 31 : m) : 0;   /* (jc4) ; (0) la grandeur déjà connue */
    !            { jci q8; jcw hk = 0x6a09e667u ^ ((jcw)((cc) * 64 + (k)) << 22);
    !              for (q8 = 0; q8 < 3; q8++) { jci pz = q8 == 0 ? e->ipN : q8 == 1 ? e->ipW : e->ipB, az = pz < 0 ? -pz : pz, mz = m < az ? m : az;
    !                e->hx[e->nhx++] = (((jcw)jcsg(pz) | (jcw)(jcslg(mz) / 8) << 2 | (jcw)q8 << 12) + 0x3c6ef372u) * 0x6F4F2A35u + hk; }
    !              if (4 && ci > 0) { jci fc = pok ? PC[k] : 0, ac = fc < 0 ? -fc : fc, mc = 16 * m < ac ? 16 * m : ac;
    !                e->hx[e->nhx++] = (((jcw)jcsg(fc) | (jcw)(jcslg(mc) / 8) << 2 | (jcw)(pok ? pconf : 7) << 12) + 0x6a09e667u) * 0x6F4F2A35u + hk; }
    !              { jci fz = iok ? FH[k] : 0, az = fz < 0 ? -fz : fz, mz = 16 * m < az ? 16 * m : az;
    !                e->hx[e->nhx++] = (((jcw)jcsg(fz) | (jcw)(jcslg(mz) / 8) << 2 | (jcw)(iok ? imode : 31) << 12) + 0x9e3779b9u) * 0x6F4F2A35u + hk; }
    !            }
    !            ; ; sb = jcmixx(e, a, ps, 4, e->ws + (cc * 64 + k) * JWS, e->x2s + (cc * 27 + sAL * 9 + sA * 3 + sL) * JWS, e->as + ((cc * 64 + k) * 3 + sY) * 33, dec ? 0 : v < 0);
    !            if (dec) b[k] = (jcs)(sb ? -m : m);
    !            e->pcv2 = e->pcv; e->pcv = sb ? -m : m;   /* (jc4) le coefficient d'avant */
    !            if (qt) { jci u3 = n0 & 7, v3 = n0 >> 3, val3 = sb ? -m : m; e->sU[u3] -= (jcq)(v3 ? 16 * (16 + v3) : 185) * qt[k] * val3; e->sV[v3] -= (jcq)(u3 ? 16 * (16 + u3) : 185) * qt[k] * val3; }
    !            e->nhx -= (3 ? 4 : 3) + (4 && 3 && ci > 0);
    !            ssum += m;
    !          }
    !        }
    !      }
    !      nz = nz7; e->nhx = 0;   /* (jc4) les bords et le DC : JpegCM3 seul */
    !      /* 3. les deux bords : première colonne F(v, 0) prédite par le bloc de gauche, première ligne F(0, u) par
    !         celui du dessus ; leur nombre de non nuls (0 à 7), puis les coefficients du plus bas au plus haut */
    !      { jci neb0 = 8;
    !      for (bord = 0; bord < 2; bord++) {
    !        const jcs *V = bord == 0 ? L : A;
    !        jci pq[8], okp[8], np = 0, ne = 0, t, eb = cc * 2 + bord;
    !        for (t = 1; t < 8; t++) {
    !          pq[t] = jcpredbord(e, b, V, qt, bord, t, &okp[t]);
    !          if (okp[t] && pq[t] != 0) np++;
    !          if (!dec) { jci kk = bord == 0 ? e->ZI[t * 8] : e->ZI[t]; ne += b[kk] != 0; }
    !        }
    !        e->nhx = 0; e->pcv = 0;   /* (jc4) */
    !        { jci neA = 0, neL = 0, sp = 0, tt, spq, nzq = jcqnz(nz7), neo = bord == 1 ? neb0 : 8;
    !          for (tt = 1; tt < 8; tt++) { jci kk3 = bord == 0 ? e->ZI[tt * 8] : e->ZI[tt]; if (A) neA += A[kk3] != 0; if (L) neL += L[kk3] != 0; if (okp[tt]) sp += jcabs(pq[tt]); }
    !          if (!A) neA = 8; if (!L) neL = 8; spq = jcqm(sp);
    !          { jcw hk = ((jcw)eb << 24) ^ 0x68e31da4u; jci t5, ni = 0, nb5 = 0; jcq sa = 0;
    !            for (t5 = 1; t5 < 8; t5++) { jci k5 = bord == 0 ? e->ZI[t5 * 8] : e->ZI[t5]; if (iok) { jci f5 = FH[k5] < 0 ? -FH[k5] : FH[k5]; ni += f5 >= 8; sa += f5; }
    !              if (okp[t5] && jcabs(pq[t5]) >= 1) nb5++; }
    !            e->hx[0] = (((jcw)np | (jcw)nzq << 4 | (jcw)neo << 8) + 0x1u) * 0x6F4F2A35u + hk;
    !            e->hx[1] = (((jcw)neA | (jcw)neL << 4 | (jcw)nzq << 8) + 0x2u) * 0x6F4F2A35u + hk;
    !            e->hx[2] = (((jcw)spq | (jcw)np << 4 | (jcw)nb5 << 8 | (jcw)neo << 12) + 0x3u) * 0x6F4F2A35u + hk;
    !            e->hx[3] = (((jcw)(iok ? ni : 15) | (jcw)(iok ? imode : 31) << 4 | (jcw)np << 10) + 0x4u) * 0x6F4F2A35u + hk;
    !            e->hx[4] = (((jcw)(jcslg(sa) / 8) | (jcw)nzq << 8 | (jcw)spq << 12) + 0x5u) * 0x6F4F2A35u + hk;
    !            e->hx[5] = (((jcw)(bx >> 1) | (jcw)np << 16) + 0x6u) * 0x6F4F2A35u + hk;
    !            e->nhx = 6; e->hcl = 656 + eb; e->hsub = 0; e->hsel = (jcw)np | (jcw)nzq << 4; e->hsel4 = 0;
    !            if (ci > 0) { jci nc = 0; jcq sc = 0;   /* (4 >= 2) ce que la luminance voit sur ce bord */
    !              if (pok) for (t5 = 1; t5 < 8; t5++) { jci k5 = bord == 0 ? e->ZI[t5 * 8] : e->ZI[t5], f5 = PC[k5] < 0 ? -PC[k5] : PC[k5]; nc += f5 >= 8; sc += f5; }
    !              e->hx[e->nhx++] = (((jcw)(pok ? nc : 15) | (jcw)(pok ? pconf : 7) << 4 | (jcw)np << 8) + 0x7u) * 0x6F4F2A35u + hk;
    !              e->hx[e->nhx++] = (((jcw)(jcslg(sc) / 8) | (jcw)nzq << 8 | (jcw)(pok ? pconf : 7) << 12) + 0x8u) * 0x6F4F2A35u + hk; }
    !            }
    !          node = 1;
    !          for (i = 2; i >= 0; i--) { jcp *pp[4]; jci bit;
    !            pp[0] = e->pen + ((eb * 11 + nzq) * 8 + np) * 8 + node;
    !            pp[1] = e->xp + XBN2 + ((eb * 9 + neA) * 9 + neL) * 8 + node;
    !            pp[2] = e->xp + XBN3 + ((eb * 12 + spq) * 8 + np) * 8 + node;
    !            pp[3] = e->xp + XBN4 + ((eb * 11 + nzq) * 9 + neo) * 8 + node;
    !            ; bit = jcmixx(e, a, pp, 4, e->xw + XWB1 + (eb * 8 + node) * JWS, e->xw + XWB2 + (eb * 8 + np) * JWS, e->xa + (XAB + (eb * 11 + nzq) * 8 + node) * 33, dec ? 0 : (ne >> i) & 1);
    !            node = node * 2 + bit; }
    !          e->nhx = 0;
    !          }
    !        if (dec) ne = node - 8;
    !        if (bord == 0) neb0 = ne;
    !        nz += ne;
    !        rem = ne;
    !        for (t = 1; t < 8 && rem > 0; t++) {
    !          jci kk = bord == 0 ? e->ZI[t * 8] : e->ZI[t], v = dec ? 0 : b[kk], z, pk, mb, pb, ap, rq;
    !          jcp *ps[8];
    !          ap = okp[t] ? jcabs(pq[t]) : 0;
    !          pb = okp[t] ? jcqm(ap) : 12;
    !          if (A && L) pk = jcabs(A[kk]) + jcabs(L[kk]); else if (A) pk = 2 * jcabs(A[kk]); else if (L) pk = 2 * jcabs(L[kk]); else pk = 0;
    !          mb = jcqm(pk);
    !          rq = jcqrq(rem);
    !          ps[0] = e->pez1 + (((eb * 8 + t) * 13 + pb) * 8 + rq);
    !          ps[1] = e->pez2 + (((eb * 8 + t) * 12 + mb) * 8 + rq);
    !          ps[2] = e->pez3 + (((eb * 8 + t) * 13 + pb) * 12 + mb);
    !          { jcw hk = ((jcw)(eb * 8 + t) << 24) ^ 0x7feb352du;
    !            jci pqv = okp[t] ? pq[t] : 9999, av = A ? A[kk] : 9999, lv = L ? L[kk] : 9999, sl = okp[t] ? jcslg(pq[t]) : 9999;
    !            jci nb = (0 || (0 && t == 1)) ? 9999 : bord == 0 ? b[e->ZI[t * 8 + 1]] : b[e->ZI[8 + t]], nb2 = (0 || (0 && t == 1)) ? 9999 : bord == 0 ? b[e->ZI[t * 8 + 2]] : b[e->ZI[16 + t]];
    !            e->hx[0] = ((jcw)(((jcw)sl & 0xFFFF) | (jcw)rq << 16) + (jcw)(0) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[1] = ((jcw)(((jcw)((pqv) == 9999 ? 255 : (pqv) < -100 ? 0 : (pqv) > 100 ? 200 : (pqv) + 100)) | ((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) << 8 | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 16) + (jcw)(1) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[2] = ((jcw)(((jcw)(sl / 4) & 0xFFFF) | ((jcw)((nb) == 9999 ? 255 : (nb) < -100 ? 0 : (nb) > 100 ? 200 : (nb) + 100)) << 16) + (jcw)(2) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[3] = ((jcw)(((jcw)((av) == 9999 ? 255 : (av) < -100 ? 0 : (av) > 100 ? 200 : (av) + 100)) | ((jcw)((lv) == 9999 ? 255 : (lv) < -100 ? 0 : (lv) > 100 ? 200 : (lv) + 100)) << 8 | ((jcw)((nb) == 9999 ? 255 : (nb) < -100 ? 0 : (nb) > 100 ? 200 : (nb) + 100)) << 16) + (jcw)(3) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[4] = ((jcw)(((jcw)((e->pcv) == 9999 ? 255 : (e->pcv) < -100 ? 0 : (e->pcv) > 100 ? 200 : (e->pcv) + 100)) | ((jcw)(sl / 8) & 0xFFFF) << 8) + (jcw)(4) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[5] = ((jcw)(((jcw)((pqv) == 9999 ? 255 : (pqv) < -100 ? 0 : (pqv) > 100 ? 200 : (pqv) + 100)) | (jcw)pb << 8 | (jcw)mb << 12) + (jcw)(5) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[6] = ((jcw)(((jcw)((nb) == 9999 ? 255 : (nb) < -100 ? 0 : (nb) > 100 ? 200 : (nb) + 100)) | ((jcw)((nb2) == 9999 ? 255 : (nb2) < -100 ? 0 : (nb2) > 100 ? 200 : (nb2) + 100)) << 8 | ((jcw)(sl / 16) & 255) << 16) + (jcw)(6) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            e->hx[7] = ((jcw)((jcw)jcqnz(nz7) | (jcw)rem << 4 | (jcw)np << 8) + (jcw)(7) * 0x1000193u) * 0x6F4F2A35u + hk;
    !            { /* (2) la ligne du haut (bord 1) prédite AUSSI par le bloc de gauche, sans le DC : en retranchant l'égalité du bord du
    !                 dessus (fréquence horizontale 0) de celle du bord de gauche (fréquence verticale 0), le DC disparaît ; la première
    !                 colonne (déjà codée) y entre. Les coefficients de la ligne pas encore codés comptent pour 0. */
    !              jci p2 = 9999;
    !              /* (2 2) les deux bords ; les coefficients de bord pas encore connus : leur prédiction de Lakhani de leur côté */
    !              if (A && L && qt) { jcq P2 = 0; jci i8, ok8;
    !                for (i8 = 0; i8 < 8; i8++) { jci kr = e->ZI[i8], kc = e->ZI[i8 * 8];   /* kr : ligne du haut (u = i8, v = 0) ; kc : colonne de gauche (u = 0, v = i8) */
    !                  P2 += (jcq)JCCOS[3][i8] * L[kr] * qt[kr] - (jcq)JCCOS[3][i8] * A[kc] * qt[kc];   /* L_0 - A_0 */
    !                  if (i8 == 0) continue;
    !                  { jcq vr, vc;   /* les valeurs (connues ou prédites) de la ligne et de la colonne */
    !                    if (bord == 1 ? i8 < t : 0) vr = b[kr]; else if (bord == 1 && i8 == t) vr = 0; else { vr = jcpredbord(e, b, A, qt, 1, i8, &ok8); if (!ok8) vr = 0; }
    !                    if (bord == 1 || i8 < t) vc = b[kc]; else if (i8 == t) vc = 0; else { vc = jcpredbord(e, b, L, qt, 0, i8, &ok8); if (!ok8) vc = 0; }
    !                    /* la ligne : c_t F(t,0) = L_0 - A_0 + somme c_v F(0,v) - somme (u != t) c_u F(u,0) ;
    !                       la colonne : c_t F(0,t) = A_0 - L_0 + somme c_u F(u,0) - somme (v != t) c_v F(0,v) */
    !                    P2 += (jcq)JCCOS[0][i8] * vc * qt[kc] - (jcq)JCCOS[0][i8] * vr * qt[kr]; } }
    !                if (bord == 0) P2 = -P2;
    !                { jci kt8 = bord == 1 ? e->ZI[t] : e->ZI[t * 8]; if (qt[kt8] > 0) p2 = jcdivr(P2, (jcq)JCCOS[0][t] * qt[kt8]); } }
    !              if (0 && t == 1) p2 = 9999;   /* (0, MESURE) */
    !              e->hx[8] = ((jcw)(((jcw)((p2) == 9999 ? 255 : (p2) < -100 ? 0 : (p2) > 100 ? 200 : (p2) + 100)) | (jcw)rq << 16) + (jcw)(8) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              e->pdcf = p2;
    !              e->hx[9] = ((jcw)(((jcw)(p2 == 9999 ? 0x7FFF : jcslg(p2)) & 0xFFFF) | ((jcw)sl & 0xFFFF) << 16) + (jcw)(9) * 0x1000193u) * 0x6F4F2A35u + hk;
    !              { /* (2) la moyenne des deux prédictions (du même côté et du côté opposé) */
    !                jci pc = (okp[t] && p2 != 9999) ? (pq[t] + p2) / 2 : okp[t] ? pq[t] : p2 != 9999 ? p2 : 0;
    !                e->hx[10] = ((jcw)(((jcw)jcslg(pc) & 0xFFFF) | (jcw)rq << 16) + (jcw)(10) * 0x1000193u) * 0x6F4F2A35u + hk;
    !                e->hx[11] = ((jcw)(((jcw)(jcslg(pc) / 4) & 0xFFFF) | ((jcw)((e->pcv) == 9999 ? 255 : (e->pcv) < -100 ? 0 : (e->pcv) > 100 ? 200 : (e->pcv) + 100)) << 16) + (jcw)(11) * 0x1000193u) * 0x6F4F2A35u + hk;
    !                { jci dd = (okp[t] && p2 != 9999) ? pq[t] - p2 : 9999;   /* (2 2) l'accord des deux prédictions */
    !                  e->hx[12] = ((jcw)(((jcw)(jcslg(pc) / 8) & 0xFFFF) | ((jcw)(dd == 9999 ? 0x7FF : jcslg(dd < 0 ? -dd : dd) / 16) & 0xFFFF) << 16) + (jcw)(12) * 0x1000193u) * 0x6F4F2A35u + hk; }
    !              }
    !            }
    !            e->nhx = (0 || 2) ? (2 >= 2 ? 13 : 2 ? 12 : 10) : 8; e->hcl = 320 + eb * 8 + t; e->hsub = 0; e->hsel = (jcw)pb | (jcw)mb << 8;
    !            { jci fh = iok ? FH[kk] : 0;   /* (3) la prédiction intra de ce coefficient de bord */
    !              e->hx[e->nhx++] = (((jcw)(jcslg(fh) / 4) & 0xFFFF) | (jcw)(iok ? imode : 31) << 16 | (jcw)rq << 20 | 0x1000000u) * 0x6F4F2A35u + hk;
    !              e->hx[e->nhx++] = (((jcw)(jcslg(fh) / 8) & 0xFFFF) | ((jcw)(sl / 8) & 0xFFFF) << 16) * 0x6F4F2A35u + hk + 0x3c6ef372u;
    !              if (3) { jci f2 = iok ? FH2[kk] : 0; e->hx[e->nhx++] = (((jcw)(jcslg(f2) / 4) & 0xFFFF) | ((jcw)(jcslg(fh) / 16) & 0xFFFF) << 16) * 0x6F4F2A35u + hk + 0x7f4a7c15u; }
    !              if (4 && ci > 0) { jci fc = pok ? PC[kk] : 0;   /* (4) */
    !                e->hx[e->nhx++] = (((jcw)(jcslg(fc) / 4) & 0xFFFF) | (jcw)(pok ? pconf : 7) << 16 | (jcw)rq << 20) * 0x6F4F2A35u + hk + 0x5be0cd19u;
    !                e->hx[e->nhx++] = (((jcw)(jcslg(fc) / 8) & 0xFFFF) | ((jcw)(sl / 8) & 0xFFF) << 16) * 0x6F4F2A35u + hk + 0x1f83d9abu; }
    !              if (2 & 4) { jci p3 = e->pdc3, p3b = p3 == 9999 ? 0 : p3, pz = okp[t] ? pq[t] : 0;
    !                e->hx[e->nhx++] = (((jcw)(p3 == 9999 ? 0x7FFF : jcslg(p3)) & 0xFFFF) | (jcw)rq << 16) * 0x6F4F2A35u + hk + 0x2545f491u;
    !                e->hx[e->nhx++] = (((jcw)(jcslg((p3b + pz) / 2) / 2) & 0xFFFF) | ((jcw)(jcslg(p3b - pz) / 16) & 0xFFFF) << 16) * 0x6F4F2A35u + hk + 0x4f1bbcdcu; } }
    !            }
    !          ; z = jcmixx(e, a, ps, 3, e->wbz + (eb * 8 + t) * JWS, e->x2bz + ((eb * 8 + t) * 13 + pb) * JWS, e->abz + ((eb * 8 + t) * 8 + rq) * 33, dec ? 0 : v != 0);
    !          if (!z) continue;
    !          rem--;
    !          {
    !            jci m = dec ? 0 : jcabs(v), n = dec ? 0 : jcbitlen((jcw)m), j, pn = jcbitlen((jcw)(ap > 32767 ? 32767 : ap));
    !            if (pn > 15) pn = 15;
    !            for (i = 1; i < 15; i++) {
    !              jci bit;
    !              ps[0] = e->pee1 + (((eb * 8 + t) * 16 + (okp[t] ? pn : 15)) * 16 + i);
    !              ps[1] = e->pee2 + (((eb * 8 + t) * 12 + mb) * 16 + i);
    !              ps[2] = e->pee3 + (((eb * 8 + t) * 8 + rq) * 16 + i);
    !              { jci pn2 = okp[t] ? 2 * pn + (pn >= 2 ? (ap >> (pn - 2)) & 1 : 0) : 31; if (pn2 > 31) pn2 = 31;
    !                ps[3] = e->xp + XEE4 + (((eb * 8 + t) * 32 + pn2) * 16 + i); ps[4] = e->xp + XEE5 + (((eb * 8 + t) * 11 + jcqnz(nz7)) * 16 + i); }
    !              e->hcl = 352 + eb * 16 + i;   /* (jc4) */
    !              { jci q1 = okp[t] ? pq[t] : 0, q2 = (2 && e->pdcf != 9999) ? e->pdcf : q1, qm = (q1 + q2) / 2, qf = iok ? FH[kk] : 0; jcw hk = 0x27d4eb2fu ^ ((jcw)(eb * 8 + t) << 22);
    !                e->hx[e->nhx++] = (((jcw)(jcpbq(q1, 1, (jcq)1 << i) + 16) | (jcw)(jcpbq(q2, 1, (jcq)1 << i) + 16) << 6) + 0x1b873593u) * 0x6F4F2A35u + hk;
    !                e->hx[e->nhx++] = (((jcw)(jcpbq(qm, 1, (jcq)1 << i) + 16) | (jcw)(jcpbq(qf, 16, (jcq)1 << i) + 16) << 6) + 0x85ebca6bu) * 0x6F4F2A35u + hk;
    !                if (4 >= 3 && ci > 0) e->hx[e->nhx++] = (((jcw)(jcpbq(pok ? PC[kk] : 0, 16, (jcq)1 << i) + 16) | (jcw)(pok ? pconf : 7) << 6) + 0x3c6ef372u) * 0x6F4F2A35u + hk; }
    !              ; bit = jcmixx(e, a, ps, 5, e->wbe + ((eb * 8 + t) * 16 + i) * JWS, e->x2be + (((eb * 8 + t) * 12 + mb) * 16 + i) * JWS, e->abe + (((eb * 8 + t) * 16 + (okp[t] ? pn : 15)) * 16 + i) * 33, dec ? 0 : n > i);
    !              e->nhx -= 2 + (4 >= 3 && ci > 0);
    !              if (!bit) break;
    !            }
    !            if (dec) { n = i; m = 1; }
    !            for (j = n - 2; j >= 0; j--) {
    !              jci pos = n - 2 - j, bit, nn, pbit;
    !              if (pos > 15) pos = 15;
    !              nn = (n > 15 ? 15 : n) * 16 + pos;
    !              pbit = (okp[t] && pn == n) ? (ap >> j) & 1 : 2;
    !              ps[0] = e->pem1 + (((eb * 8 + t) * 256 + nn) * 3 + pbit);
    !              ps[1] = e->pem2 + (((eb * 8 + t) * 12 + mb) * 256 + nn);
    !              e->hcl = 416 + eb * 16 + (pos > 15 ? 15 : pos); e->hsub = dec ? (jcw)m : (jcw)(m >> (j + 1));   /* (jc4) */
    !              { jci q1 = okp[t] ? pq[t] : 0, q2 = (2 && e->pdcf != 9999) ? e->pdcf : q1, qm = (q1 + q2) / 2, qf = iok ? FH[kk] : 0; jcw hk = 0x27d4eb2fu ^ ((jcw)(eb * 8 + t) << 22);
    !                jcq mid = ((jcq)2 * (dec ? m : m >> (j + 1)) + 1) << j;
    !                e->hx[e->nhx++] = (((jcw)(jcpbq(q1, 1, mid) + 16) | (jcw)(jcpbq(q2, 1, mid) + 16) << 6 | (jcw)j << 12) + 0x1b873593u) * 0x6F4F2A35u + hk;
    !                e->hx[e->nhx++] = (((jcw)(jcpbq(qm, 1, mid) + 16) | (jcw)(jcpbq(qf, 16, mid) + 16) << 6 | (jcw)j << 12) + 0x85ebca6bu) * 0x6F4F2A35u + hk;
    !                if (4 >= 3 && ci > 0) e->hx[e->nhx++] = (((jcw)(jcpbq(pok ? PC[kk] : 0, 16, mid) + 16) | (jcw)(pok ? pconf : 7) << 6 | (jcw)j << 12) + 0x3c6ef372u) * 0x6F4F2A35u + hk; }
    !              ; bit = jcmixx(e, a, ps, 2, e->wbm + (eb * 256 + nn) * JWS, e->x2bm + ((eb * 8 + t) * 256 + nn) * JWS, e->abm + (((eb * 8 + t) * 3 + pbit) * 256 + nn) * 33, dec ? 0 : (m >> j) & 1);
    !              e->nhx -= 2 + (4 >= 3 && ci > 0);
    !              if (dec) m = (m << 1) | bit;
    !            }
    !            {
    !              jci sp = okp[t] ? jcsg(pq[t]) : 0, sA = A ? jcsg(A[kk]) : 0, sL = L ? jcsg(L[kk]) : 0, sb;
    !              ps[0] = e->pes1 + (((eb * 8 + t) * 3 + sp) * 13 + pb);
    !              ps[1] = e->pes2 + ((eb * 8 + t) * 9 + sA * 3 + sL);
    !              e->hcl = 480 + eb * 8 + t; e->hsub = 0 ? 1 + (jcw)(m > 31 ? 31 : m) : 0;   /* (jc4) ; (0) */
    !              { jci ps1 = okp[t] ? pq[t] : 0, a1 = ps1 < 0 ? -ps1 : ps1, mn1 = m < a1 ? m : a1;
    !                jci ps2 = (2 && e->pdcf != 9999) ? e->pdcf : 0, a2 = ps2 < 0 ? -ps2 : ps2, mn2 = m < a2 ? m : a2;
    !                jcw hk = 0x51ed27u ^ ((jcw)(eb * 8 + t) << 24);
    !                e->hx[e->nhx++] = (((jcw)jcsg(ps1) | (jcw)(jcslg(mn1) / 8) << 2) + 0x3c6ef372u) * 0x6F4F2A35u + hk;
    !                e->hx[e->nhx++] = (((jcw)jcsg(ps2) | (jcw)(jcslg(mn2) / 8) << 2) + 0x78dde6e4u) * 0x6F4F2A35u + hk;
    !                e->hx[e->nhx++] = (((jcw)jcsg(ps1) | (jcw)jcsg(ps2) << 2 | (jcw)(jcslg(mn1) / 16) << 4 | (jcw)(jcslg(mn2) / 16) << 12) + 0xa54ff53au) * 0x6F4F2A35u + hk;
    !                if (4 && ci > 0) { jci fc = pok ? PC[kk] : 0, ac = fc < 0 ? -fc : fc, mc = 16 * m < ac ? 16 * m : ac;
    !                  e->hx[e->nhx++] = (((jcw)jcsg(fc) | (jcw)(jcslg(mc) / 8) << 2 | (jcw)(pok ? pconf : 7) << 12) + 0x6a09e667u) * 0x6F4F2A35u + hk; }
    !                { jci fz = iok ? FH[kk] : 0, az = fz < 0 ? -fz : fz, mz = 16 * m < az ? 16 * m : az;
    !                  e->hx[e->nhx++] = (((jcw)jcsg(fz) | (jcw)(jcslg(mz) / 8) << 2 | (jcw)(iok ? imode : 31) << 12) + 0x9e3779b9u) * 0x6F4F2A35u + hk; }
    !              }
    !              ; ; sb = jcmixx(e, a, ps, 2, e->wbs + (eb * 8 + t) * JWS, e->x2bs + ((eb * 8 + t) * 3 + sp) * JWS, e->abs_ + ((eb * 8 + t) * 13 + pb) * 33, dec ? 0 : v < 0);
    !              if (dec) b[kk] = (jcs)(sb ? -m : m);
    !              e->pcv = sb ? -m : m;   /* (jc4) */
    !              e->nhx -= (3 ? 4 : 3) + (4 && 3 && ci > 0);
    !            }
    !          }
    !        }
    !      } }
    !      e->nhx = 0;   /* (jc4) le DC : JpegCM3 seul */
    !      /* 4. le DC, après les AC du bloc : prédit par la continuité des bords avec le bloc de gauche et celui du
    !         dessus (coefficients déquantifiés), sinon par la médiane de A, L, A + L - AL */
    !      {
    !        jci a0 = A ? A[0] : (L ? L[0] : 0), l0 = L ? L[0] : a0, dctx, zc, rL = 0, rA = 0, dx, rnb, srn;
    !        pred = jcdcpred(e, ci, bx, by, qt, &dctx);
    !        if (L) rL = L[0] - jcdcpred(e, ci, bx - 1, by, qt, &dx);
    !        if (A) rA = A[0] - jcdcpred(e, ci, bx, by - 1, qt, &dx);
    !        rnb = jcqm(jcabs(rL) + jcabs(rA)); srn = jcsg(rL) * 3 + jcsg(rA);
    !        zc = nz == 0 ? 0 : nz < 3 ? 1 : nz < 6 ? 2 : nz < 10 ? 3 : nz < 16 ? 4 : nz < 24 ? 5 : nz < 36 ? 6 : 7;
    !        r = dec ? 0 : b[0] - pred;
    !        { jcw hk = ((jcw)cc << 24) ^ 0x2c1b3c6du;
    !          e->hx[0] = ((jcw)(((jcw)jcslg(rL) & 0xFFFF) | ((jcw)jcslg(rA) & 0xFFFF) << 16) + (jcw)(0) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[1] = ((jcw)(((jcw)((rL) == 9999 ? 255 : (rL) < -100 ? 0 : (rL) > 100 ? 200 : (rL) + 100)) | ((jcw)((rA) == 9999 ? 255 : (rA) < -100 ? 0 : (rA) > 100 ? 200 : (rA) + 100)) << 8 | (jcw)zc << 16) + (jcw)(1) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[2] = ((jcw)((jcw)dctx | (jcw)rnb << 4 | (jcw)zc << 8 | (jcw)srn << 12) + (jcw)(2) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[3] = ((jcw)(((jcw)(jcslg((jcq)rL + rA) / 4) & 0xFFFF) | (jcw)zc << 16) + (jcw)(3) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[4] = ((jcw)(((jcw)((b[1]) == 9999 ? 255 : (b[1]) < -100 ? 0 : (b[1]) > 100 ? 200 : (b[1]) + 100)) | ((jcw)((b[2]) == 9999 ? 255 : (b[2]) < -100 ? 0 : (b[2]) > 100 ? 200 : (b[2]) + 100)) << 8 | (jcw)dctx << 16) + (jcw)(4) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->hx[5] = ((jcw)(((jcw)(jcslg((jcq)a0 - pred) / 2) & 0xFFFF) | ((jcw)(jcslg((jcq)l0 - pred) / 2) & 0xFFFF) << 16) + (jcw)(5) * 0x1000193u) * 0x6F4F2A35u + hk;
    !          e->nhx = 6; e->hsub = 0; e->hsel = (jcw)rnb | (jcw)zc << 8; e->hsel4 = 0x2000u | (jcw)dctx | (jcw)rnb << 4;
    !          { /* (1) d'autres prédictions du DC : médiane des voisins, et l'écart du bloc du dessus-droite */
    !            jci al0 = AL ? AL[0] : (a0 + l0) / 2, mx = a0 > l0 ? a0 : l0, mn = a0 < l0 ? a0 : l0, g = a0 + l0 - al0, pm = al0 >= mx ? mn : al0 <= mn ? mx : g;
    !            const jcs *AR7 = (by > 0 && bx + 1 < c->bw) ? A + 64 : 0; jci rAR = 0, dx7;
    !            if (AR7) rAR = AR7[0] - jcdcpred(e, ci, bx + 1, by - 1, qt, &dx7);
    !            e->hx[e->nhx++] = (((jcw)(jcslg(pm - pred) / 2) & 0xFFFF) | (jcw)dctx << 16) * 0x6F4F2A35u + hk + 0x510e527fu;
    !            e->hx[e->nhx++] = (((jcw)(jcslg(rAR) / 2) & 0xFFFF) | ((jcw)(jcslg(rL + rA) / 4) & 0xFF) << 16) * 0x6F4F2A35u + hk + 0x9b05688cu;
    !            e->hx[e->nhx++] = (((jcw)(jcslg(AR7 ? AR7[0] - pred : 0) / 4) & 0xFFFF) | ((jcw)(jcslg(pm - pred) / 8) & 0xFF) << 16 | (jcw)zc << 24) * 0x6F4F2A35u + hk + 0x1f83d9abu; }
    !          { /* (3 & 2) le DC du bloc prédit (intra et plan) par rapport à la prédiction de JpegCM3 */
    !            jci d1 = iok ? (FH[0] + (FH[0] >= 0 ? 8 : -8)) / 16 - pred : 0, d2 = iok ? (FH2[0] + (FH2[0] >= 0 ? 8 : -8)) / 16 - pred : 0;
    !            e->hx[e->nhx++] = (((jcw)jcslg(d1) & 0xFFFF) | ((jcw)(jcslg(d2) / 2) & 0xFFFF) << 16) * 0x6F4F2A35u + hk + 0x7f4a7c15u;
    !            e->hx[e->nhx++] = (((jcw)(jcslg(d1) / 4) & 0xFFFF) | (jcw)dctx << 16 | (jcw)(iok ? imode : 31) << 20) * 0x6F4F2A35u + hk + 0x3c6ef372u;
    !            e->idc = d1; }
    !          { /* (4 >= 4) le DC de chrominance prédit par les voisins et l'écart de luminance, par rapport à la prédiction de JpegCM3 */
    !            jci d3 = (ci > 0 && pok) ? (PC[0] + (PC[0] >= 0 ? 8 : -8)) / 16 - pred : 0;
    !            if (ci > 0) {
    !              e->hx[e->nhx++] = (((jcw)jcslg(d3) & 0xFFFF) | (jcw)(pok ? pconf : 7) << 16) * 0x6F4F2A35u + hk + 0x6a09e667u;
    !              e->hx[e->nhx++] = (((jcw)(jcslg(d3) / 4) & 0xFFFF) | (jcw)dctx << 16 | ((jcw)(jcslg(e->idc) / 8) & 0xFF) << 20) * 0x6F4F2A35u + hk + 0xa54ff53au; }
    !            e->cdc = d3; }
    !        }
    !        {
    !          jcp *pd = e->pdz + ((cc * 12 + dctx) * 8 + zc) * 16;
    !          jci m = dec ? 0 : jcabs(r), n = dec ? 0 : jcbitlen((jcw)m);
    !          for (i = 0; i < 15; i++) { jcp *pp[2]; jci bit; pp[0] = pd + i; pp[1] = e->pdz2 + (cc * 12 + rnb) * 16 + i;
    !            e->hcl = 512 + cc * 16 + i; ; bit = jcmixx(e, a, pp, 2, e->x1d + (cc * 16 + i) * JWS, e->x2d + ((cc * 12 + dctx) * 16 + i) * JWS, e->ad + (((cc * 12 + rnb) * 8 + zc) * 16 + i) * 33, dec ? 0 : n > i); if (!bit) break; }
    !          if (dec) n = i;
    !          if (n > 0) {
    !            jci mm = 1, j;
    !            for (j = n - 2; j >= 0; j--) { jcp *pp[2]; jci bit, n2 = n > 15 ? 15 : n, ps2 = n - 2 - j > 15 ? 15 : n - 2 - j; pp[0] = e->pdm + (cc * 16 + n2) * 16 + ps2; pp[1] = e->pdm2 + ((cc * 12 + dctx) * 16 + n2) * 16 + ps2;
    !              e->hcl = 544 + cc * 16 + n2; e->hsub = (jcw)mm; ; bit = jcmixx(e, a, pp, 2, e->x1d + (2 * 16 + cc * 16 + n2) * JWS, e->x2d + (2 * 12 * 16 + cc * 16 + n2) * JWS, e->ad + (2 * 12 * 8 * 16 + (cc * 16 + n2) * 16 + ps2) * 33, dec ? 0 : (m >> j) & 1); mm = (mm << 1) | bit; }
    !            if (dec) m = mm;
    !            {
    !              jci sb;
    !              jcp *pp[2]; jci n3 = n > 3 ? 3 : n; pp[0] = e->pds + cc * 12 + n3 * 3 + jcsg(a0 - l0); pp[1] = e->pds2 + (cc * 4 + n3) * 9 + srn;
    !              e->hcl = 576 + cc * 4 + n3; e->hsub = (0 & 2) ? 1 + (jcw)(m > 31 ? 31 : m) : 0;
    !              { jci pL = pred, pA = pred, d1, a1, mn1; jcw hk = 0xbb67ae85u ^ ((jcw)cc << 24);   /* (7 & 4) le signe du DC : de quel côté est la prédiction de gauche */
    !                if (qt && qt[0] > 0 && A && L) { jcq den = (jcq)2896 * qt[0]; pL = jcdivr(jcdcbord(e, b, L, qt, 1), den); pA = jcdivr(jcdcbord(e, b, A, qt, 8), den); }
    !                d1 = pL - pred; a1 = d1 < 0 ? -d1 : d1; mn1 = m < a1 ? m : a1;
    !                e->hx[e->nhx++] = (((jcw)jcsg(d1) | (jcw)(jcslg(mn1) / 8) << 2) + 0x3c6ef372u) * 0x6F4F2A35u + hk;
    !                e->hx[e->nhx++] = (((jcw)jcsg(d1) | (jcw)(jcslg(mn1) / 16) << 2 | (jcw)srn << 8 | (jcw)(pA == pred ? 0 : 1) << 12) + 0x78dde6e4u) * 0x6F4F2A35u + hk;
    !                { jci di = e->idc, ai = di < 0 ? -di : di, mi = m < ai ? m : ai; e->hx[e->nhx++] = (((jcw)jcsg(di) | (jcw)(jcslg(mi) / 8) << 2) + 0x9e3779b9u) * 0x6F4F2A35u + hk; }
    !                if (ci > 0) { jci di = e->cdc, ai = di < 0 ? -di : di, mi = m < ai ? m : ai; e->hx[e->nhx++] = (((jcw)jcsg(di) | (jcw)(jcslg(mi) / 8) << 2 | (jcw)(pok ? pconf : 7) << 8) + 0x510e527fu) * 0x6F4F2A35u + hk; }
    !              }
    !              ; sb = jcmixx(e, a, pp, 2, e->x1d + (2 * 16 + 2 * 16 + cc * 4 + n3) * JWS, e->x2d + (2 * 12 * 16 + 2 * 16 + cc * 4 + n3) * JWS, e->ad + (2 * 12 * 8 * 16 + 2 * 16 * 16 + (cc * 4 + n3) * 3 + jcsg(a0 - l0)) * 33, dec ? 0 : r < 0);
    !              if (dec) r = sb ? -m : m;
    !              e->nhx -= ((3 && (3 & 2)) ? 3 : 2) + (3 && 4 >= 4 && ci > 0);
    !            }
    !          } else if (dec) r = 0;
    !        }
    !        if (dec) b[0] = (jcs)(pred + r);
    !      }
    !      if (a->err) return 0;
    !      if (++e->fait % 256 == 0) {
    !        if (e->prog_cpt) *e->prog_cpt = e->fait;
    !        if (e->stop && *e->stop) { e->err = 2; return 0; }
    !      }
    !    }
    !  }
    !  return 1;
    !}
    !/* ---------------------------------------------------------------- préparation */
    !jcq jcnombre(jcb *o, jcq p, jcu v) { do { jcb c = (jcb)(v & 127); v >>= 7; o[p++] = (jcb)(c | (v ? 128 : 0)); } while (v); return p; }
    !jcq jclire(const jcb *in, jcq n, jcq *p, jcu *v) { jcu r = 0; jci s = 0; while (*p < n && s < 63) { jcb c = in[(*p)++]; r |= (jcu)(c & 127) << s; s += 7; if (!(c & 128)) { *v = r; return 1; } } return 0; }
    !jcw jccontrole(const jcb *p, jcq n) { jcw a = 1, b = 0; jcq i; for (i = 0; i < n; i++) { a = (a + p[i]) % 65521u; b = (b + a) % 65521u; } return (b << 16) | a; }
    !char *jcprend(char **p, jcq n) { char *r = *p; *p += (n + 63) & ~(jcq)63; return r; }
    !jcq jcmodele_taille(void) { return (jcq)JCNPROB * (jcq)sizeof(jcp) + (jcq)JCNW * 4 + (jcq)JCNW2 * 4 + (jcq)JCNAPM * 33 * 2 + 64 * 16
    !  + (jcq)JCNX * (jcq)sizeof(jcp) + (jcq)JCNXW * 4 + (jcq)JCNXA * 33 * 2 + 3 * 64
    !  + (1 ? ((jcq)1 << 24) * 4 + (jcq)JMXC * JMXI * 4 + 128 + (1 ? ((jcq)1 << 12) * JMXI * 4 + 64 : 0) + (1 ? ((jcq)1 << 24) + 9 * 32 * 256 * (jcq)sizeof(jcp) + 128 : 0) + (0 ? (jcq)JMXC * 33 * 2 + 64 : 0) + (1 ? (jcq)JMXC * 4 + ((jcq)1 << 12) * 4 + 128 : 0) + (1 ? ((jcq)1 << 12) * (JMXI * 4 + 4) + 128 : 0) + (0 ? ((jcq)1 << 12) * (JMXI * 4 + 4) + 128 : 0) + (0 ? (jcq)JMXC * JFI * 4 + ((jcq)1 << 12) * JFI * 4 + 128 : 0) : 0) + (4 ? (jcq)4096 * 8 + 64 + (jcq)4096 * 65 * 4 + 64 : 0); }
    !void jcmodele(struct jcetat *e, char **p) {
    !  jcq i;
    !  jcp *t = (jcp *)jcprend(p, (jcq)JCNPROB * (jcq)sizeof(jcp));
    !  for (i = 0; i < JCNPROB; i++) { t[i].p = 32768; t[i].n = 0; }
    !  e->pnz = t; t += JCNNZ; e->pz1 = t; t += JCNZ1; e->pz2 = t; t += JCNZ2; e->pz3 = t; t += JCNZ3; e->pz4 = t; t += JCNZ4;
    !  e->pe1 = t; t += JCNE1; e->pe2 = t; t += JCNE2; e->pe3 = t; t += JCNE3; e->pe4 = t; t += JCNE4; e->pm = t; t += JCNM; e->pm2 = t; t += JCNM2; e->pm3 = t; t += JCNM3; e->ps = t; t += JCNS; e->ps2 = t; t += JCNS2; e->ps3 = t; t += JCNS3;
    !  e->pdz = t; t += JCNDZ; e->pdm = t; t += JCNDM; e->pds = t; t += JCNDS; e->praw = t; t += JCNRAW;
    !  e->pen = t; t += JCNEN; e->pez1 = t; t += JCNEZ1; e->pez2 = t; t += JCNEZ2; e->pez3 = t; t += JCNEZ3;
    !  e->pee1 = t; t += JCNEE1; e->pee2 = t; t += JCNEE2; e->pee3 = t; t += JCNEE3; e->pem1 = t; t += JCNEM1; e->pem2 = t; t += JCNEM2;
    !  e->pes1 = t; t += JCNES1; e->pes2 = t; t += JCNES2;
    !  e->pdz2 = t; t += JCNDZ2; e->pdm2 = t; t += JCNDM2; e->pds2 = t; t += JCNDS2; e->pz6 = t; t += JCNZ6; e->pe6 = t; t += JCNE6; e->pz7 = t; t += JCNZ7; e->pzx = t; t += JCNZX; e->pex = t; t += JCNEX; e->psx = t; t += JCNSX; e->pz5 = t; t += JCNZ5; e->pnz2 = t; t += JCNNZ2;
    !  {
    !    static const jcb zz[64] = {0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,26,33,40,48,41,34,27,20,13,6,7,14,21,28,
    !      35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63};
    !    jcb inv[64]; jci k, x;
    !    jci *w = (jci *)jcprend(p, (jcq)JCNW * 4);
    !    for (k = 0; k < 64; k++) inv[zz[k]] = (jcb)k;
    !    for (k = 0; k < 64; k++) { e->ZI[k] = inv[k]; e->ZZ[k] = zz[k]; }
    !    /* (pas le DC : il est codé après les AC du bloc) */
    !    for (k = 0; k < 64; k++) { jci n = zz[k]; e->KUP[k] = (n >= 16 && (n & 7)) ? inv[n - 8] : 64; e->KLE[k] = ((n & 7) >= 2 && n >= 8) ? inv[n - 1] : 64; }
    !    for (k = 0; k < JCNW; k++) w[k] = 65536 / 4;
    !    e->wz = w; e->we = w + JCMXZ * JWS; e->wm = w + (JCMXZ + JCMXE) * JWS; e->ws = w + (JCMXZ + JCMXE + JCMXM) * JWS;
    !    e->wbz = e->ws + JCMXS * JWS; e->wbe = e->wbz + JCMXBZ * JWS; e->wbm = e->wbe + JCMXBE * JWS; e->wbs = e->wbm + JCMXBM * JWS; e->wn = e->wbs + JCMXBS * JWS;
    !    { jci *w2 = (jci *)jcprend(p, (jcq)JCNW2 * 4); jch *ap = (jch *)jcprend(p, (jcq)JCNAPM * 33 * 2); jcq q2;
    !      for (q2 = 0; q2 < JCNW2; q2++) w2[q2] = 65536 / 4;
    !      for (q2 = 0; q2 < JCNAPM; q2++) { jci j2; for (j2 = 0; j2 <= 32; j2++) ap[q2 * 33 + j2] = (jch)(jcsquash((j2 - 16) * 128) * 16); }
    !      e->x2nz = w2; e->x2z = e->x2nz + JW2NZ * JWS; e->x2e = e->x2z + JW2Z * JWS; e->x2m = e->x2e + JW2E * JWS; e->x2s = e->x2m + JW2M * JWS;
    !      e->x2bz = e->x2s + JW2S * JWS; e->x2be = e->x2bz + JW2BZ * JWS; e->x2bm = e->x2be + JW2BE * JWS; e->x2bs = e->x2bm + JW2BM * JWS;
    !      e->anz = ap; e->az = e->anz + JANZ * 33; e->ae = e->az + JAZ * 33; e->am = e->ae + JAE * 33; e->as = e->am + JAM * 33;
    !      e->abz = e->as + JAS * 33; e->abe = e->abz + JABZ * 33; e->abm = e->abe + JABE * 33; e->abs_ = e->abm + JABM * 33; e->ad = e->abs_ + JABS * 33; e->x1d = e->x2bs + JW2BS * JWS; e->x2d = e->x1d + JW2D * JWS; }
    !    /* stretch = l'inverse de squash */
    !    { jci pi = 0; for (x = -2047; x <= 2047; x++) { jci v = jcsquash(x), j; for (j = pi; j <= v; j++) e->STR[j] = (jcs)x; pi = v + 1; } for (x = pi; x < 4096; x++) e->STR[x] = 2047; }
    !  }
    !  for (i = 0; i <= JCLIM; i++) e->RATE[i] = (jcw)(131072 / (2 * i + 3));
    !  e->xp = (jcp *)jcprend(p, (jcq)JCNX * (jcq)sizeof(jcp)); for (i = 0; i < JCNX; i++) { e->xp[i].p = 32768; e->xp[i].n = 0; }
    !  e->xw = (jci *)jcprend(p, (jcq)JCNXW * 4); for (i = 0; i < JCNXW; i++) e->xw[i] = 65536 / 4;
    !  e->xa = (jch *)jcprend(p, (jcq)JCNXA * 33 * 2); for (i = 0; i < JCNXA; i++) { jci j2; for (j2 = 0; j2 <= 32; j2++) e->xa[i * 33 + j2] = (jch)(jcsquash((j2 - 16) * 128) * 16); }
    !  e->nhx = 0; e->hcl = 0; e->hsub = 0; e->pcv = 0; e->pcv2 = 0; e->hxt = 0; e->mxw = 0;
    !  e->hxt = (jcw *)jcprend(p, ((jcq)1 << 24) * 4); for (i = 0; i < ((jcq)1 << 24); i++) e->hxt[i] = 0;
    !  e->mxw = (jci *)jcprend(p, (jcq)JMXC * JMXI * 4); for (i = 0; i < (jcq)JMXC * JMXI; i++) e->mxw[i] = (i % JMXI) == 3 ? 65536 - 2621 * 16 : (i % JMXI) > 3 ? 2621 : 0;
    !  e->mxw2 = (jci *)jcprend(p, ((jcq)1 << 12) * JMXI * 4); for (i = 0; i < ((jcq)1 << 12) * JMXI; i++) e->mxw2[i] = (i % JMXI) == 3 ? 65536 - 2621 * 16 : (i % JMXI) > 3 ? 2621 : 0;
    !  e->mxw3 = (jci *)jcprend(p, ((jcq)1 << 12) * JMXI * 4); for (i = 0; i < ((jcq)1 << 12) * JMXI; i++) e->mxw3[i] = (i % JMXI) == 3 ? 65536 - 2621 * 16 : (i % JMXI) > 3 ? 2621 : 0;
    !  e->mxn3 = (jcw *)jcprend(p, ((jcq)1 << 12) * 4); for (i = 0; i < ((jcq)1 << 12); i++) e->mxn3[i] = 0;
    !  e->hsel = 0; e->hsel4 = 0;
    !  e->mxn = (jcw *)jcprend(p, (jcq)JMXC * 4); for (i = 0; i < JMXC; i++) e->mxn[i] = 0;
    !  e->mxn2 = (jcw *)jcprend(p, ((jcq)1 << 12) * 4); for (i = 0; i < ((jcq)1 << 12); i++) e->mxn2[i] = 0;
    !  e->hst = (jcb *)jcprend(p, (jcq)1 << 24); for (i = 0; i < ((jcq)1 << 24); i++) e->hst[i] = 0;
    !  e->smp = (jcp *)jcprend(p, 9 * 32 * 256 * (jcq)sizeof(jcp)); for (i = 0; i < 9 * 32 * 256; i++) { jci s0 = (jci)(i & 255), n0 = JCSTN[s0][2], n1 = JCSTN[s0][3]; e->smp[i].p = (jch)(((jcq)(2 * n1 + 1) << 16) / (2 * (n0 + n1) + 2) > 65535 ? 65535 : ((jcq)(2 * n1 + 1) << 16) / (2 * (n0 + n1) + 2)); e->smp[i].n = 0; }
    !  e->lhk = (jcq *)jcprend(p, (jcq)4096 * 8); for (i = 0; i < 4096; i++) e->lhk[i] = 0;   /* (4) les LH gardés */
    !  e->lhv = (jci *)jcprend(p, (jcq)4096 * 65 * 4);
    !}
    !jcq jcetat_taille(void) { return ((jcq)sizeof(struct jcetat) + 63) & ~(jcq)63; }
    !jcq jcscan_taille(void) { return ((jcq)sizeof(jcscan) + 63) & ~(jcq)63; }
    !/* (v3) les octets bruts (en-têtes, métadonnées EXIF / XMP / Photoshop / ICC, ce qui suit la fin du JPEG) : des contextes
    !   (ordres 0 à 4 et 6, le mot en cours, ...) et la correspondance (la suite déjà vue la plus récente, dès 6 octets
    !   pareils), mélangés (plusieurs jeux de poids), puis des APM. Idées de lpaq1 (Matt Mahoney) et paq8px, GPL. La taille
    !   de la table dépend du nombre d'octets bruts (connu des deux côtés). */
    !enum { JRCMAX = 14, JRMINL = 6, JRHB = 20, JRNW2 = 17 * 8, JRWS = 32 };
    !jci jcrm_bits(jcq n) { jci b = 16; while (b < 24 && ((jcq)1 << b) < n * 16) b++; return b; }
    !jcq jcrm_taille(jcq n) { return (((jcq)sizeof(jcp) << jcrm_bits(n)) + 63) + (256 * JRWS * 4 + 63) + (JRNW2 * JRWS * 4 + 63) + (256 * JRWS * 4 + 63) + 2 * (65536 * 33 * 2 + 63) + (64 * (jcq)sizeof(jcp) + 63) + (((jcq)4 << JRHB) + 63) + 64; }
    !void jcrm_prep(struct jcetat *e, char **p, jcq n) {
    !  jci tb = jcrm_bits(n); jcq i; jci j;
    !  e->rm.t = (jcp *)jcprend(p, (jcq)sizeof(jcp) << tb); e->rm.tm = ((jcw)1 << tb) - 1;
    !  for (i = 0; i < ((jcq)1 << tb); i++) { e->rm.t[i].p = 32768; e->rm.t[i].n = 0; }
    !  e->rm.w1 = (jci *)jcprend(p, 256 * JRWS * 4); e->rm.w2 = (jci *)jcprend(p, JRNW2 * JRWS * 4); e->rm.w3 = (jci *)jcprend(p, 256 * JRWS * 4);
    !  for (i = 0; i < 256 * JRWS; i++) { e->rm.w1[i] = (65536/12); e->rm.w3[i] = (65536/12); }
    !  for (i = 0; i < JRNW2 * JRWS; i++) e->rm.w2[i] = (65536/12);
    !  e->rm.ap = (jch *)jcprend(p, 65536 * 33 * 2); e->rm.ap2 = (jch *)jcprend(p, 65536 * 33 * 2);
    !  { jch ap0[33]; for (j = 0; j <= 32; j++) ap0[j] = (jch)(jcsquash((j - 16) * 128) * 16); for (i = 0; i < 65536; i++) for (j = 0; j <= 32; j++) { e->rm.ap[i * 33 + j] = ap0[j]; e->rm.ap2[i * 33 + j] = ap0[j]; } }
    !  e->rm.mm = (jcp *)jcprend(p, 64 * (jcq)sizeof(jcp)); for (i = 0; i < 64; i++) { e->rm.mm[i].p = 32768; e->rm.mm[i].n = 0; }
    !  e->rm.mh = (jcw *)jcprend(p, (jcq)4 << JRHB); for (i = 0; i < ((jcq)1 << JRHB); i++) e->rm.mh[i] = 0;
    !}
    !jcw jcrh(jcw x) { x ^= x >> 16; x *= 0x7FEB352Du; x ^= x >> 15; x *= 0x846CA68Bu; x ^= x >> 16; return x; }
    !/* une décision des octets bruts : n entrées (et, si 0, n entrées linéaires), 2 ou 3 jeux de poids, 1 ou 2 APM */
    !jci jcmixr(struct jcetat *e, jcac *a, jcp **ps, jci n, jci *w, jci *w2, jci *w3, jch *ap, jch *ap2, jci bit, jci mxa) {
    !  jci st[2 * JRCMAX + 2], i, m = 0, s1, s2, s3, p1, p2, p3, sm, pm, u, j, f, pa, pf, err, j2 = 0, f2 = 0, pa2 = 0; jcq d1 = 0, d2 = 0, d3 = 0;
    !  for (i = 0; i < n; i++) st[m++] = e->STR[ps[i]->p >> 4];
    !  st[m++] = 256;
    !  for (i = 0; i < m; i++) { d1 += (jcq)w[i] * st[i]; d2 += (jcq)w2[i] * st[i]; d3 += (jcq)w3[i] * st[i]; }
    !  s1 = (jci)(d1 >> 16); s2 = (jci)(d2 >> 16); s3 = (jci)(d3 >> 16);
    !  if (s1 > 2047) s1 = 2047; if (s1 < -2047) s1 = -2047; if (s2 > 2047) s2 = 2047; if (s2 < -2047) s2 = -2047; if (s3 > 2047) s3 = 2047; if (s3 < -2047) s3 = -2047;
    !  p1 = jcsquash(s1); p2 = jcsquash(s2); p3 = jcsquash(s3);
    !  sm = (s1 + s2 + s3) / 3;
    !  pm = jcsquash(sm);
    !  u = sm + 2048; if (u < 0) u = 0; if (u > 4095) u = 4095; j = u >> 7; f = u & 127;
    !  pa = ((jci)ap[j] * (128 - f) + (jci)ap[j + 1] * f) >> 7;
    !  pf = ((pm << 4) * JAPW1 + pa * JAPW2) >> 2;
    !  bit = jccode(a, pf, bit);
    !  err = ((bit << 12) - p1) * mxa >> 6; for (i = 0; i < m; i++) w[i] += (st[i] * err) >> 10;
    !  err = ((bit << 12) - p2) * mxa >> 6; for (i = 0; i < m; i++) w2[i] += (st[i] * err) >> 10;
    !  err = ((bit << 12) - p3) * mxa >> 6; for (i = 0; i < m; i++) w3[i] += (st[i] * err) >> 10;
    !  { jci g = bit ? 65535 : 0; ap[j] = (jch)((jci)ap[j] + ((((g - (jci)ap[j]) * (128 - f)) >> 7) >> JAPR)); ap[j + 1] = (jch)((jci)ap[j + 1] + ((((g - (jci)ap[j + 1]) * f) >> 7) >> JAPR));
    !  }
    !  for (i = 0; i < n; i++) {
    !    jcp *p = ps[i];
    !    p->p = (jch)((jci)p->p + (jci)((((jcq)(bit ? 65535 : 0) - (jcq)p->p) * (jcq)e->RATE[p->n]) >> 16));
    !    if (p->n < 20) p->n++;
    !  }
    !  (void)pa2; (void)f2; (void)j2;
    !  return bit;
    !}
    !jci jcraw(struct jcetat *e, jcac *a, jcb *raw, jcq n) {
    !  jcq i, mp = 0; jci ml = 0, k, nc, rl = 0, rlc = 0; jcw h[JRCMAX], wd = 0, wd1 = 0; jcq rpos[256], rdist[256];
    !  for (k = 0; k < 256; k++) { rpos[k] = -1; rdist[k] = 0; }
    !  for (i = 0; i < n; i++) {
    !    jcw c1 = i > 0 ? raw[i - 1] : 0, c2 = i > 1 ? raw[i - 2] : 0, c3 = i > 2 ? raw[i - 3] : 0, c4 = i > 3 ? raw[i - 4] : 0;
    !    jcw c5 = i > 4 ? raw[i - 5] : 0, c6 = i > 5 ? raw[i - 6] : 0;
    !    jci c0 = 1, j, c = a->dec ? 0 : raw[i], pb = -1, mlq;
    !    /* la correspondance : l'octet d'avant était-il le prévu ? sinon, en chercher une */
    !    if (ml > 0) { if (raw[mp] == (jcb)c1) { ml++; mp++; if (ml > 65535) ml = 65535; } else ml = 0; }
    !    if (i >= JRMINL) {
    !      jcw hm = jcrh((c1 | c2 << 8 | c3 << 16 | c4 << 24) * 0x9E3779B1u + (c5 | c6 << 8) * 0x85EBCA6Bu) >> (32 - JRHB);
    !      if (ml == 0) { jcq cand = e->rm.mh[hm]; if (cand > 0 && cand < i) { jci L = 0; while (L < 64 && cand - 1 - L >= 0 && raw[cand - 1 - L] == raw[i - 1 - L]) L++; if (L >= JRMINL) { ml = L; mp = cand; } } }
    !      e->rm.mh[hm] = (jcw)i;
    !    }
    !    if (ml > 0) pb = raw[mp];
    !    nc = 0;
    !    h[nc++] = 0x3C6EF372u;
    !    h[nc++] = jcrh(c1 + 0x100u);
    !    h[nc++] = jcrh((c1 | c2 << 8) + 0x2000000u);
    !    h[nc++] = jcrh((c1 | c2 << 8 | c3 << 16) * 3 + 0x5000001u);
    !    h[nc++] = jcrh((c1 | c2 << 8 | c3 << 16 | c4 << 24) * 5 + 7);
    !    h[nc++] = jcrh(jcrh(c1 | c2 << 8 | c3 << 16 | c4 << 24) * 11 + (c5 | c6 << 8) + 0x1234567u);
    !    h[nc++] = jcrh(wd * 13 + 0x7654321u);
    !    if (60 & 1) h[nc++] = jcrh(wd * 17 + wd1 * 0x2F0B4E7Bu + 0x13579BDu);
    !    if (60 & 2) h[nc++] = jcrh(jcrh(c1 | c2 << 8 | c3 << 16 | c4 << 24) * 19 + c5 + 0x2468ACEu);
    !    if (60 & 4) { jci w1v = (jci)(c2 << 8 | c1), w2v = (jci)(c4 << 8 | c3), pr = 2 * w1v - w2v, w1b = (jci)(c3 << 8 | c2), w2b = (jci)(c5 << 8 | c4), prb = 2 * w1b - w2b - (jci)(c1 << 8);
    !      h[nc++] = jcrh(((jcw)(pr >> 8) & 0x1FF) * 23 + 0x3141592u); h[nc++] = jcrh(((jcw)prb & 0x3FF) * 29 + 0x2718281u); }
    !    if (60 & 8) { h[nc++] = jcrh((c2 | c3 << 8) * 31 + 0x1414213u); h[nc++] = jcrh((c2 | c4 << 8) * 37 + 0x1732050u); }
    !    if (60 & 32) { jcw a1 = rl && i >= rl ? raw[i - rl] : 0, a2 = rl && i >= 2 * rl ? raw[i - 2 * rl] : 0;
    !      h[nc++] = jcrh((a1 | a2 << 8 | (jcw)(rl < 4096 ? rl : 4095) << 16) * 43 + 0x3605551u); h[nc++] = jcrh((a1 | c1 << 8 | (jcw)(rl < 4096 ? rl : 4095) << 16) * 47 + 0x2449489u); }
    !    if (60 & 16) { jcw r1 = i >= 12 ? raw[i - 12] : 0, r2 = i >= 24 ? raw[i - 24] : 0; h[nc++] = jcrh((r1 | r2 << 8 | c1 << 16) * 41 + 0x2236067u); }
    !    mlq = ml == 0 ? 0 : ml < 16 ? ml : 16;
    !    { jci mxa;
    !      mxa = 40 + (jci)((jcq)56 * 16384 / (16384 + i));
    !    for (j = 7; j >= 0; j--) {
    !      jcp *ps[JRCMAX + 1]; jci bit, eb = -1;
    !      for (k = 0; k < nc; k++) ps[k] = e->rm.t + (jcrh(h[k] + (jcw)c0 * 0x9E3779B9u) & e->rm.tm);
    !      if (pb >= 0 && ((pb | 256) >> (j + 1)) == c0) eb = (pb >> j) & 1;
    !      ps[nc] = eb < 0 ? e->rm.mm : e->rm.mm + ((ml < 31 ? ml : 31) * 2 + eb);
    !      bit = jcmixr(e, a, ps, nc + 1, e->rm.w1 + c0 * JRWS, e->rm.w2 + ((eb < 0 ? 0 : mlq) * 8 + j) * JRWS, e->rm.w3 + c1 * JRWS,
    !                   e->rm.ap + (((jcw)c0 | c1 << 8) & 0xFFFF) * 33, e->rm.ap2 + ((jcrh((jcw)c0 | c1 << 8 | c2 << 16) >> 16) & 0xFFFF) * 33, a->dec ? 0 : (c >> j) & 1, mxa);
    !      c0 = c0 * 2 + bit;
    !    } }
    !    c = c0 - 256;
    !    if (a->dec) raw[i] = (jcb)c;
    !    if (60 & 32) { /* la longueur d'enregistrement : la même distance deux fois de suite entre deux octets pareils */
    !      if (rpos[c] >= 0) { jcq d = i - rpos[c]; if (d >= 2 && d < 4096 && d == rdist[c]) { if (d == rl) rlc++; else if (rlc > 0) rlc--; else { rl = (jci)d; rlc = 1; } } rdist[c] = d; }
    !      rpos[c] = i; }
    !    if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c >= 128) wd = (wd + (jcw)(c >= 'A' && c <= 'Z' ? c + 32 : c) + 1) * 0x3D4D51CBu; else if (wd) { wd1 = wd; wd = 0; }
    !    if (a->err) return 0;
    !  }
    !  return 1;
    !}
    !/* la trame d'un fichier JPEG, sans mémoire (pour savoir combien de blocs) ; 0 si pas lu ici */
    !jci jctrame(const jcb *in, jcq nin, struct jcetat *t) {
    !  jcq pos = 2, i;
    !  char *z = (char *)t;
    !  for (i = 0; i < (jcq)sizeof(struct jcetat); i++) z[i] = 0;
    !  t->mode = 1;
    !  if (nin < 4 || in[0] != 0xFF || in[1] != 0xD8) return 0;
    !  for (;;) {
    !    jci m, L;
    !    if (pos + 3 >= nin || in[pos] != 0xFF) return 0;
    !    while (pos + 1 < nin && in[pos + 1] == 0xFF) pos++;
    !    m = in[pos + 1]; pos += 2;
    !    if (pos + 2 > nin) return 0;
    !    L = jcbe16(in + pos);
    !    if (L < 2 || pos + L > nin) return 0;
    !    if (m == 0xC0 || m == 0xC1 || m == 0xC2) return jcframe(t, in + pos + 2, L - 2, m, 0, 0);
    !    if ((m >= 0xC3 && m <= 0xCF && m != 0xC4 && m != 0xCC) || m == 0xDA || m == 0xD9 || (m >= 0xD0 && m <= 0xD8)) return 0;
    !    pos += L;
    !  }
    !}
    !/* ---------------------------------------------------------------- les opérations */
    !jcq jpegcm_op(jci op, jcq *b) {
    !  char *mem = (char *)(((jcq)b[0] + 63) & ~(jcq)63), *p, *fin;
    !  const jcb *in = (const jcb *)b[2]; jcq nin = b[3];
    !  jcb *out = (jcb *)b[4]; jcq maxout = b[5];
    !  struct jcetat *e; jcbr rd; jcbw wr; jcac ac;
    !  if (op == 0) {
    !    /* taille pour compresser : la trame lue sans mémoire */
    !    struct jcetat t;
    !    if (!jctrame(in, nin, &t)) return -1;
    !    return 64 + jcetat_taille() + jcmodele_taille() + t.nbt * 128 + jcscan_taille() + 2 * nin + 4096 + jcrm_taille(nin);
    !  }
    !  if (op == 4) {
    !    /* blocs du fichier JPEG (l'avancement de la compression va de 0 à ce nombre) */
    !    struct jcetat t;
    !    if (!jctrame(in, nin, &t)) return -1;
    !    return t.nbt;
    !  }
    !  if (op == 3) {
    !    jcq q = 1; jcu F, R, NB;
    !    if (nin < 8 || in[0] != JCVER) return -1;
    !    if (!jclire(in, nin, &q, &F) || !jclire(in, nin, &q, &R) || !jclire(in, nin, &q, &NB)) return -1;
    !    if (F > ((jcu)1 << 40) || R > F || NB > ((jcu)1 << 23)) return -1;
    !    return 64 + jcetat_taille() + jcmodele_taille() + (jcq)NB * 128 + jcscan_taille() + (jcq)R + 4096 + jcrm_taille((jcq)R);
    !  }
    !  if (op == 5) {
    !    /* blocs du flux (l'avancement de la relecture va de 0 à ce nombre) */
    !    jcq q = 1; jcu F, R, NB;
    !    if (nin < 8 || in[0] != JCVER) return -1;
    !    if (!jclire(in, nin, &q, &F) || !jclire(in, nin, &q, &R) || !jclire(in, nin, &q, &NB)) return -1;
    !    if (F > ((jcu)1 << 40) || R > F || NB > ((jcu)1 << 23)) return -1;
    !    return (jcq)NB;
    !  }
    !  p = mem; fin = (char *)b[0] + b[1];
    !  e = (struct jcetat *)jcprend(&p, (jcq)sizeof(struct jcetat));
    !  { char *z = (char *)e; jcq i; for (i = 0; i < (jcq)sizeof(struct jcetat); i++) z[i] = 0; }
    !  e->prog_cpt = (jcq *)b[6]; e->stop = (volatile jcq *)b[7];
    !  jcmodele(e, &p);
    !  if (p > fin) return -1;
    !  if (op == 1) {
    !    /* 1. le fichier lu : en-têtes gardés, coefficients */
    !    char *coefs = p;
    !    jcq reste = fin - p, place, q;
    !    jcb *refait;
    !    /* (la trame dit combien de coefficients : on la lit d'abord sans mémoire) */
    !    {
    !      struct jcetat t;
    !      if (!jctrame(in, nin, &t)) return -1;
    !      e->nbt = t.nbt;
    !    }
    !    place = e->nbt * 128 + jcscan_taille();
    !    if (place + 2 * nin + 1024 + jcrm_taille(nin) > reste) return -1;
    !    e->raw = (jcb *)(coefs + place); e->maxraw = nin; e->nraw = 0;
    !    refait = e->raw + nin;
    !    e->mode = 0;
    !    if (!jcparse(e, in, nin, coefs, e->nbt * 128, &rd)) return e->err == 2 ? -2 : -1;
    !    /* 2. refait au bit près ? */
    !    wr.p = refait; wr.n = 0; wr.max = nin + 512; wr.acc = 0; wr.nb = 0; wr.err = 0;
    !    e->w = &wr; e->mode = 2;
    !    {
    !      jcq nraw = e->nraw;
    !      if (!jcparse(e, e->raw, nraw, coefs, e->nbt * 128, &rd)) return e->err == 2 ? -2 : -1;
    !      if (wr.err || wr.n != nin) return -1;
    !      for (q = 0; q < nin; q++) if (refait[q] != in[q]) return -1;
    !      e->nraw = nraw;
    !    }
    !    /* 3. le flux */
    !    if (maxout < 32) return -1;
    !    q = 0; out[q++] = JCVER;
    !    q = jcnombre(out, q, (jcu)nin); q = jcnombre(out, q, (jcu)e->nraw); q = jcnombre(out, q, (jcu)e->nbt);
    !    { jcw k = jccontrole(in, nin); out[q++] = (jcb)(k >> 24); out[q++] = (jcb)(k >> 16); out[q++] = (jcb)(k >> 8); out[q++] = (jcb)k; }
    !    ac.x1 = 0; ac.x2 = 0xFFFFFFFFu; ac.x = 0; ac.out = out + q; ac.nout = 0; ac.max = maxout - q; ac.dec = 0; ac.err = 0;
    !    e->fait = 0;
    !    { char *pr = (char *)(((jcq)(refait + nin + 512) + 63) & ~(jcq)63); jcrm_prep(e, &pr, e->nraw); if (pr > fin) return -1; }
    !    if (!jcraw(e, &ac, e->raw, e->nraw)) return -1;
    !    if (!jccoefs(e, &ac)) return e->err == 2 ? -2 : -1;
    !    { jci i; for (i = 0; i < 4; i++) { if (ac.nout < ac.max) ac.out[ac.nout] = (jcb)(ac.x1 >> 24); else ac.err = 1; ac.nout++; ac.x1 <<= 8; } }
    !    if (ac.err) return -1;
    !    return q + ac.nout;
    !  }
    !  if (op == 2) {
    !    jcq q = 1; jcu F, R, NB; jcw k;
    !    char *coefs;
    !    if (nin < 8 || in[0] != JCVER) return 0;
    !    if (!jclire(in, nin, &q, &F) || !jclire(in, nin, &q, &R) || !jclire(in, nin, &q, &NB)) return 0;
    !    if (q + 4 > nin) return 0;
    !    k = ((jcw)in[q] << 24) | ((jcw)in[q + 1] << 16) | ((jcw)in[q + 2] << 8) | in[q + 3]; q += 4;
    !    if ((jcq)F > maxout) return -1;
    !    coefs = p;
    !    if ((jcq)NB * 128 + jcscan_taille() + (jcq)R + 64 + jcrm_taille((jcq)R) > fin - p) return -1;
    !    e->raw = (jcb *)(coefs + (jcq)NB * 128 + jcscan_taille()); e->nraw = (jcq)R; e->maxraw = (jcq)R;
    !    { char *pr = (char *)(((jcq)(e->raw + R + 64) + 63) & ~(jcq)63); jcrm_prep(e, &pr, (jcq)R); }
    !    ac.x1 = 0; ac.x2 = 0xFFFFFFFFu; ac.x = 0; ac.in = in + q; ac.nin = nin - q; ac.pin = 0; ac.dec = 1; ac.err = 0;
    !    { jci i; for (i = 0; i < 4; i++) { ac.x = (ac.x << 8) | (ac.pin < ac.nin ? ac.in[ac.pin] : 0); ac.pin++; } }
    !    if (!jcraw(e, &ac, e->raw, e->nraw)) return 0;
    !    e->mode = 1;
    !    if (!jcparse(e, e->raw, e->nraw, 0, 0, &rd)) return 0;
    !    if ((jcu)e->nbt != NB) return 0;
    !    /* les coefficients (la trame relue avec la mémoire, à zéro) */
    !    e->mode = 0;
    !    {
    !      jci i; jcq off = 0, nn = e->nbt * 64; jcs *z = (jcs *)coefs;
    !      for (i = 0; i < e->nc; i++) { e->c[i].coef = (jcs *)(coefs + off); off += e->c[i].nb * 128; }
    !      for (off = 0; off < nn; off++) z[off] = 0;
    !    }
    !    e->fait = 0;
    !    if (!jccoefs(e, &ac)) return e->err == 2 ? -2 : 0;
    !    if (ac.pin > ac.nin + 4) return 0;
    !    /* le fichier refait */
    !    wr.p = out; wr.n = 0; wr.max = maxout; wr.acc = 0; wr.nb = 0; wr.err = 0;
    !    e->w = &wr; e->mode = 2;
    !    {
    !      /* jcparse en mode 2 relit la trame : les coefficients ne doivent pas être remis à zéro (mode 2) */
    !      if (!jcparse(e, e->raw, e->nraw, coefs, e->nbt * 128, &rd)) return e->err == 2 ? -2 : 0;
    !    }
    !    if (wr.err || (jcu)wr.n != F) return 0;
    !    if (jccontrole(out, wr.n) != k) return 0;
    !    return wr.n;
    !  }
    !  return -1;
    !}
    !{ v_r = jpegcm_op((jci)v_op, (jcq *)p_b); }
  CompilerEndIf
  ProcedureReturn r
EndProcedure
EnableDebugger
