; JpegCM3.pbi — pour PB-SuperImageCompressor (7 novembre 2026).
; JpegCM3 : le recompresseur JPEG sans perte (le .jpg exact rendu), suite de JpegCM2 (Compresseur PB v12.7 de David),
; flux de VERSION 3 (son premier octet : 3 ; JpegCM2 ne le relit pas, et JpegCM3 ne relit pas la version 2 : garder
; JpegCM2.pbi pour les anciens fichiers). En plus de JpegCM2 : les octets bruts (en-têtes, métadonnées EXIF / XMP /
; Photoshop / ICC, ce qui suit la fin du JPEG) par un mélange de contextes (ordres 0 à 6, mot, mots de 16 bits,
; enregistrements, correspondance ; idées de lpaq1 et paq8px) ; le compte des non-nuls d'un bord mélangé ; plus
; d'entrées pour les exposants. Mêmes opérations et mêmes nombres *b que JpegCM2. Licence GPL ; idées de paq8px,
; packJPG, Lepton et lpaq1. C tiré de essai_c/jc3/jpegcm3_corps.c par outils/gen_jc3pbi.py.
; Fichier en UTF-8 avec BOM, fins de ligne LF.

DisableDebugger
Procedure.q JpegCM3(op, *b)
  Protected r.q
  r = -1
  CompilerIf #PB_Compiler_Backend = #PB_Backend_C
    !typedef long long jcq; typedef unsigned long long jcu; typedef int jci; typedef unsigned int jcw;
    !typedef unsigned short jch; typedef unsigned char jcb; typedef short jcs;
    !enum { JCVER = 3, JCMAXC = 4, JCCORR = 1000, JCLIM = 255 };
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
    !/* probabilités sur 12 bits : squash (logistique) et son inverse stretch (comme lpaq) */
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
    !      /* 1. le nombre de coefficients non nuls de l'intérieur (0 à 49 ; 6 bits, arbre) */
    !      node = 1;
    !      for (i = 5; i >= 0; i--) {
    !        jcp *pn[2]; jci bit;
    !        pn[0] = e->pnz + (cc * JNZC + ctx) * 64 + node; pn[1] = e->pnz2 + (cc * 13 + nzY) * 64 + node;
    !        bit = jcmixx(e, a, pn, 2, e->wn + (cc * 64 + node) * JWS, e->x2nz + (cc * JNZC + ctx) * JWS, e->anz + ((cc * 13 + nzY) * 64 + node) * 33, dec ? 0 : (nz7 >> i) & 1);
    !        node = node * 2 + bit;
    !      }
    !      if (dec) { nz7 = node - 64; if (nz7 > 49) { a->err = 1; return 0; } }
    !      /* 2. l'intérieur, dans l'ordre du zigzag, jusqu'au dernier non nul */
    !      rem = nz7;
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
    !        { jci zl = LEFT7[k] - rem; if (zl > 15) zl = 15; if (zl < 0) zl = 0;
    !          ps[8] = e->xp + XZ8 + ((cc * 64 + k) * 16 + zl) * 8 + rq; ps[9] = e->xp + XZ9 + ((cc * 64 + k) * 12 + ib) * 12 + mb; }
    !        z = jcmixx(e, a, ps, 10, e->wz + (cc * 64 + k) * JWS, e->x2z + ((cc * JMB + mb) * JRQ + rq) * JWS, e->az + ((cc * 64 + k) * 12 + ib) * 33, dec ? 0 : v != 0);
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
    !            bit = jcmixx(e, a, ps, 8, e->we + ((cc * JKZ + kz) * 16 + i) * JWS, e->x2e + ((cc * JMB + mb) * 16 + i) * JWS, e->ae + (((cc * JKZ + kz) * 13 + yq) * 16 + i) * 33, dec ? 0 : n > i);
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
    !            bit = jcmixx(e, a, ps, 3, e->wm + (cc * 256 + nn) * JWS, e->x2m + ((cc * JKZ + kz) * 256 + nn) * JWS, e->am + ((cc * JMB + mb) * 256 + nn) * 33, dec ? 0 : (m >> j) & 1);
    !            if (dec) m = (m << 1) | bit;
    !          }
    !          {
    !            jci sA = A ? jcsg(A[k]) : 0, sL = L ? jcsg(L[k]) : 0, sb, sAL = AL ? jcsg(AL[k]) : 0;
    !            jci su = ku < 64 ? jcsg(b[ku]) : 0, sl = kl < 64 ? jcsg(b[kl]) : 0, nb = n > 3 ? 3 : n;
    !            ps[0] = e->ps + (cc * 64 + k) * 9 + sA * 3 + sL;
    !            ps[1] = e->ps2 + (cc * 64 + k) * 27 + sAL * 9 + sA * 3 + sL;
    !            ps[2] = e->ps3 + ((cc * 64 + k) * 9 + su * 3 + sl) * 4 + nb;
    !            ps[3] = e->psx + ((cc * 64 + k) * 3 + sY) * 9 + sC * 3 + (nY ? 1 + (yq > 3) : 0);
    !            sb = jcmixx(e, a, ps, 4, e->ws + (cc * 64 + k) * JWS, e->x2s + (cc * 27 + sAL * 9 + sA * 3 + sL) * JWS, e->as + ((cc * 64 + k) * 3 + sY) * 33, dec ? 0 : v < 0);
    !            if (dec) b[k] = (jcs)(sb ? -m : m);
    !            ssum += m;
    !          }
    !        }
    !      }
    !      nz = nz7;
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
    !        { jci neA = 0, neL = 0, sp = 0, tt, spq, nzq = jcqnz(nz7), neo = bord == 1 ? neb0 : 8;
    !          for (tt = 1; tt < 8; tt++) { jci kk3 = bord == 0 ? e->ZI[tt * 8] : e->ZI[tt]; if (A) neA += A[kk3] != 0; if (L) neL += L[kk3] != 0; if (okp[tt]) sp += jcabs(pq[tt]); }
    !          if (!A) neA = 8; if (!L) neL = 8; spq = jcqm(sp);
    !          node = 1;
    !          for (i = 2; i >= 0; i--) { jcp *pp[4]; jci bit;
    !            pp[0] = e->pen + ((eb * 11 + nzq) * 8 + np) * 8 + node;
    !            pp[1] = e->xp + XBN2 + ((eb * 9 + neA) * 9 + neL) * 8 + node;
    !            pp[2] = e->xp + XBN3 + ((eb * 12 + spq) * 8 + np) * 8 + node;
    !            pp[3] = e->xp + XBN4 + ((eb * 11 + nzq) * 9 + neo) * 8 + node;
    !            bit = jcmixx(e, a, pp, 4, e->xw + XWB1 + (eb * 8 + node) * JWS, e->xw + XWB2 + (eb * 8 + np) * JWS, e->xa + (XAB + (eb * 11 + nzq) * 8 + node) * 33, dec ? 0 : (ne >> i) & 1);
    !            node = node * 2 + bit; } }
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
    !          z = jcmixx(e, a, ps, 3, e->wbz + (eb * 8 + t) * JWS, e->x2bz + ((eb * 8 + t) * 13 + pb) * JWS, e->abz + ((eb * 8 + t) * 8 + rq) * 33, dec ? 0 : v != 0);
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
    !              bit = jcmixx(e, a, ps, 5, e->wbe + ((eb * 8 + t) * 16 + i) * JWS, e->x2be + (((eb * 8 + t) * 12 + mb) * 16 + i) * JWS, e->abe + (((eb * 8 + t) * 16 + (okp[t] ? pn : 15)) * 16 + i) * 33, dec ? 0 : n > i);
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
    !              bit = jcmixx(e, a, ps, 2, e->wbm + (eb * 256 + nn) * JWS, e->x2bm + ((eb * 8 + t) * 256 + nn) * JWS, e->abm + (((eb * 8 + t) * 3 + pbit) * 256 + nn) * 33, dec ? 0 : (m >> j) & 1);
    !              if (dec) m = (m << 1) | bit;
    !            }
    !            {
    !              jci sp = okp[t] ? jcsg(pq[t]) : 0, sA = A ? jcsg(A[kk]) : 0, sL = L ? jcsg(L[kk]) : 0, sb;
    !              ps[0] = e->pes1 + (((eb * 8 + t) * 3 + sp) * 13 + pb);
    !              ps[1] = e->pes2 + ((eb * 8 + t) * 9 + sA * 3 + sL);
    !              sb = jcmixx(e, a, ps, 2, e->wbs + (eb * 8 + t) * JWS, e->x2bs + ((eb * 8 + t) * 3 + sp) * JWS, e->abs_ + ((eb * 8 + t) * 13 + pb) * 33, dec ? 0 : v < 0);
    !              if (dec) b[kk] = (jcs)(sb ? -m : m);
    !            }
    !          }
    !        }
    !      } }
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
    !        {
    !          jcp *pd = e->pdz + ((cc * 12 + dctx) * 8 + zc) * 16;
    !          jci m = dec ? 0 : jcabs(r), n = dec ? 0 : jcbitlen((jcw)m);
    !          for (i = 0; i < 15; i++) { jcp *pp[2]; jci bit; pp[0] = pd + i; pp[1] = e->pdz2 + (cc * 12 + rnb) * 16 + i;
    !            bit = jcmixx(e, a, pp, 2, e->x1d + (cc * 16 + i) * JWS, e->x2d + ((cc * 12 + dctx) * 16 + i) * JWS, e->ad + (((cc * 12 + rnb) * 8 + zc) * 16 + i) * 33, dec ? 0 : n > i); if (!bit) break; }
    !          if (dec) n = i;
    !          if (n > 0) {
    !            jci mm = 1, j;
    !            for (j = n - 2; j >= 0; j--) { jcp *pp[2]; jci bit, n2 = n > 15 ? 15 : n, ps2 = n - 2 - j > 15 ? 15 : n - 2 - j; pp[0] = e->pdm + (cc * 16 + n2) * 16 + ps2; pp[1] = e->pdm2 + ((cc * 12 + dctx) * 16 + n2) * 16 + ps2;
    !              bit = jcmixx(e, a, pp, 2, e->x1d + (2 * 16 + cc * 16 + n2) * JWS, e->x2d + (2 * 12 * 16 + cc * 16 + n2) * JWS, e->ad + (2 * 12 * 8 * 16 + (cc * 16 + n2) * 16 + ps2) * 33, dec ? 0 : (m >> j) & 1); mm = (mm << 1) | bit; }
    !            if (dec) m = mm;
    !            {
    !              jci sb;
    !              jcp *pp[2]; jci n3 = n > 3 ? 3 : n; pp[0] = e->pds + cc * 12 + n3 * 3 + jcsg(a0 - l0); pp[1] = e->pds2 + (cc * 4 + n3) * 9 + srn;
    !              sb = jcmixx(e, a, pp, 2, e->x1d + (2 * 16 + 2 * 16 + cc * 4 + n3) * JWS, e->x2d + (2 * 12 * 16 + 2 * 16 + cc * 4 + n3) * JWS, e->ad + (2 * 12 * 8 * 16 + 2 * 16 * 16 + (cc * 4 + n3) * 3 + jcsg(a0 - l0)) * 33, dec ? 0 : r < 0);
    !              if (dec) r = sb ? -m : m;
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
    !  + (jcq)JCNX * (jcq)sizeof(jcp) + (jcq)JCNXW * 4 + (jcq)JCNXA * 33 * 2 + 3 * 64; }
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
    !  for (i = 0; i < 256 * JRWS; i++) { e->rm.w1[i] = (65536 / 12); e->rm.w3[i] = (65536 / 12); }
    !  for (i = 0; i < JRNW2 * JRWS; i++) e->rm.w2[i] = (65536 / 12);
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
