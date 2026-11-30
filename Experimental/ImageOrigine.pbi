; ImageOrigine.pbi : les plans d'origine d'une image sortie d'un Photo CD Kodak ou d'un JPEG (bêta 10.0, 19 novembre 2026)
; Fabriqué par fait_pbi.py à partir de ImageOrigine_corps.inc (ne pas modifier à la main). Backend C de PureBasic obligatoire.
; Interface : *b pointe sur 16 nombres .q (voir le commentaire du C, juste dessous, et AppelOrigine dans
; PB-SuperImageCompressor.pb). Résultat : op 0 taille de la mémoire de travail ; op 1 : 1 = image Photo CD, 0 = non,
; -1 = mémoire trop petite ; op 2 : 1 = image refaite, 0 = flux abîmé ; op 3 : 1 = peut-être une image Photo CD, 0 = non.
; Plusieurs appels en même temps sur des fils différents : oui. Aucune macro C ne reste définie à la fin du fichier.
; Fichier en UTF-8 avec BOM, fins de ligne LF.

Procedure.q ImageOrigine(op.q, *b)
  Protected r.q
  r = -1
! /* ImageOrigine (bêta 9.9, 19 nov. 2026) : les plans d'origine d'une image sortie d'un Photo CD Kodak.
!    Une telle image (les 24 images « kodim », par exemple) a été fabriquée à partir de trois plans : Y en pleine taille, C1 et
!    C2 en demi-taille. On retrouve ces plans (op 1) pour les ranger à la place du rouge, vert, bleu, et on refait l'image à
!    l'identique (op 2). Les rares pixels que la formule ne rend pas sont notés à part (exceptions).
!    La formule, en dix-millièmes, [ ] = partie entière vers le bas :
!      L = 13584 Y ; a = 18215 (C2 - 137) ; b = 22179 (C1 - 156)
!      R = [(L + a) / 10000] ; B = [(L + b) / 10000] ; G = [(L - 1940 [b / 10000] - 5090 [a / 10000] - 1) / 10000] ; bornés à 0..255
!    Les couleurs agrandies : sur l'échantillon, sa valeur ; entre deux, (s + t + 1) >> 1 ; entre quatre, (s + t + u + v + 2) >> 2 ;
!    au bord, l'échantillon manquant est le dernier présent. Les échantillons sont aux pixels (2 i + py, 2 j + px).
!    Opérations (b : 16 nombres de 64 bits) :
!      0 : taille de la mémoire de travail de l'op 1 (b[1] = W, b[2] = H)
!      1 : retrouver. b[0] = image (W x H x 3, R G B), b[1] = W, b[2] = H, b[3] = Y (W x H octets, écrit), b[4] = couleurs
!          (2 octets par échantillon : C2 puis C1, écrit ; au plus ((W + 1) / 2) x ((H + 1) / 2) échantillons), b[5] = flux des
!          exceptions (écrit), b[6] = sa place, b[12] = mémoire de travail, b[13] = sa taille.
!          Rend 1 (image Photo CD : b[7] = largeur et b[8] = hauteur des plans de couleur, b[9] = sens (py | px << 1),
!          b[10] = octets du flux des exceptions, b[11] = nombre d'exceptions), 0 (pas une image Photo CD), -1 (mémoire trop petite).
!      3 : premier examen, sans mémoire (b[0] = image, b[1] = W, b[2] = H) : 1 = peut-être une image Photo CD, 0 = non.
!      2 : refaire. b[0] = image (écrite), b[1] = W, b[2] = H, b[3] = Y, b[4] = couleurs, b[5] = flux des exceptions,
!          b[6] = sa taille, b[9] = sens, b[11] = nombre d'exceptions. Rend 1, ou 0 si le flux des exceptions est abîmé.
!      (bêta 10.0) Image sortie d'un JPEG (plans Y, Cb, Cr en pleine taille, à la place des pixels) :
!      7 : premier examen, sans mémoire (b[0] = image, b[1] = W, b[2] = H) : 1 = peut-être, 0 = non.
!      4 : taille de la mémoire de travail de l'op 5 (b[1] = W, b[2] = H).
!      5 : transformer. b[0] = image R G B (remplacée sur place par Cb, Y, Cr si le résultat est 1), b[1] = W, b[2] = H,
!          b[5] = flux des exceptions (écrit), b[6] = sa place, b[12] = mémoire de travail, b[13] = sa taille.
!          Rend 1 (b[9] = variante (0), b[10] = octets des exceptions, b[11] = nombre d'exceptions), 0 (pas une image
!          sortie d'un JPEG : l'image n'est pas touchée), -1 (mémoire trop petite).
!      6 : revenir. b[0] = image Cb, Y, Cr (remplacée sur place par R G B), b[1] = W, b[2] = H, b[5] = flux des
!          exceptions, b[6] = sa taille, b[9] = variante, b[11] = nombre d'exceptions. Rend 1, ou 0 (flux abîmé).
!    Pas d'allocation ; seules __builtin_memset et __builtin_memcpy sont appelées (comme dans les autres codeurs). */
! #ifndef PC_LIBRE
! #define PC_LIBRE 4
! #endif
! #ifndef PC_DEFAIRE
! #define PC_DEFAIRE 2000
! #endif
! #ifndef PC_REGARD
! #define PC_REGARD 16
! #endif
! #ifndef PC_TOURS
! #define PC_TOURS 40
! #endif
! enum { PCMAXC = 2048 };
! typedef unsigned char pcb; typedef int pci; typedef long long pcq;
! static pci PT_A[256], PT_B[256], PT_FA[256], PT_FB[256]; static short PT_IFA[800], PT_IFB[800]; static pci pt_pret;
! inline __attribute__((always_inline)) pci pc_abs(pci a) { return a < 0 ? -a : a; }
! pci pc_fd(pci a, pci b) { pci r = a / b; if ((a % b) != 0 && (a < 0)) r--; return r; }   /* b > 0 */
! pci pc_cd(pci a, pci b) { return -pc_fd(-a, b); }
! void pc_tables(void) {
!   pci c;
!   if (pt_pret) return;
!   for (c = 0; c < 800; c++) { PT_IFA[c] = -1; PT_IFB[c] = -1; }
!   for (c = 0; c < 256; c++) { PT_A[c] = 18215 * (c - 137); PT_B[c] = 22179 * (c - 156); PT_FA[c] = pc_fd(PT_A[c], 10000); PT_FB[c] = pc_fd(PT_B[c], 10000); PT_IFA[PT_FA[c] + 400] = (short)c; PT_IFB[PT_FB[c] + 400] = (short)c; }
!   pt_pret = 1;
! }
! /* le pixel p (R, G, B) peut-il sortir des couleurs (c1, c2) ? Si oui, *y0 .. *y1 sont les Y qui le donnent */
! inline __attribute__((always_inline)) pci pc_valide(const pcb *p, pci c1, pci c2, pci *y0, pci *y1) {
!   const pci k[3] = { PT_A[c2], -1940 * PT_FB[c1] - 5090 * PT_FA[c2] - 1, PT_B[c1] }; pci lo = 0, hi = 13584 * 255, z, m;
!   for (z = 0; z < 3; z++) { const pci t = p[z];
!     if (t > 0) { m = t * 10000 - k[z]; if (m > lo) lo = m; }
!     if (t < 255) { m = t * 10000 + 9999 - k[z]; if (m < hi) hi = m; } }
!   if (lo > hi) return 0;
!   *y0 = (lo + 13583) / 13584; *y1 = hi / 13584;
!   return *y0 <= *y1;
! }
! /* (Y, c1, c2) -> R, G, B */
! inline __attribute__((always_inline)) void pc_avant(pci Y, pci c1, pci c2, pcb *p) {
!   const pci L = 13584 * Y; pci v[3], z;
!   v[0] = pc_fd(L + PT_A[c2], 10000); v[1] = pc_fd(L - 1940 * PT_FB[c1] - 5090 * PT_FA[c2] - 1, 10000); v[2] = pc_fd(L + PT_B[c1], 10000);
!   for (z = 0; z < 3; z++) p[z] = (pcb)(v[z] < 0 ? 0 : v[z] > 255 ? 255 : v[z]);
! }
! /* toutes les couleurs (c1, c2) possibles du pixel p, quand on sait les énumérer : au plus max ; -1 = trop libre (deux
!    couleurs écrêtées ou plus, ou R et B écrêtés) */
! pci pc_enumere(const pcb *p, pcb *l1, pcb *l2, pci max) {
!   const pci R = p[0], G = p[1], B = p[2], er = (R == 0 || R == 255), eg = (G == 0 || G == 255), eb = (B == 0 || B == 255); pci n = 0, Y, ya = 0, yb = 255, y0, y1, c1, c2, f, f0, f1;
!   if (er + eg + eb >= 2 || (er && eb)) return -1;
!   if (!er && !eb) {   /* c2 par R, c1 par B ; G vérifie */
!     pci e = (pci)((G + 0.194 * B + 0.509 * R) / (1.703 * 1.3584));
!     if (!eg) { ya = e - 3; yb = e + 3; } else if (G == 255) ya = e - 3; else yb = e + 3;
!     if (ya < 0) ya = 0; if (yb > 255) yb = 255;
!     for (Y = ya; Y <= yb; Y++) { const pci L = 13584 * Y;
!       c2 = pc_cd(R * 10000 - L, 18215) + 137; c1 = pc_cd(B * 10000 - L, 22179) + 156;
!       if (c1 < 0 || c1 > 255 || c2 < 0 || c2 > 255) continue;
!       if (L + PT_A[c2] > R * 10000 + 9999 || L + PT_B[c1] > B * 10000 + 9999) continue;
!       if (pc_valide(p, c1, c2, &y0, &y1) && n < max) { l1[n] = (pcb)c1; l2[n] = (pcb)c2; n++; } }
!     return n;
!   }
!   if (er) {   /* R écrêté : c1 par B, c2 par G */
!     for (Y = 0; Y <= 255; Y++) { const pci L = 13584 * Y;
!       c1 = pc_cd(B * 10000 - L, 22179) + 156; if (c1 < 0 || c1 > 255 || L + PT_B[c1] > B * 10000 + 9999) continue;
!       f0 = pc_cd(L - 1940 * PT_FB[c1] - 1 - G * 10000 - 9999, 5090); f1 = pc_fd(L - 1940 * PT_FB[c1] - 1 - G * 10000, 5090);
!       for (f = f0; f <= f1; f++) { if (f < -400 || f >= 400) continue; c2 = PT_IFA[f + 400]; if (c2 < 0) continue;
!         if (pc_valide(p, c1, c2, &y0, &y1) && n < max) { l1[n] = (pcb)c1; l2[n] = (pcb)c2; n++; } } }
!     return n;
!   }
!   for (Y = 0; Y <= 255; Y++) { const pci L = 13584 * Y;   /* B écrêté : c2 par R, c1 par G */
!     c2 = pc_cd(R * 10000 - L, 18215) + 137; if (c2 < 0 || c2 > 255 || L + PT_A[c2] > R * 10000 + 9999) continue;
!     f0 = pc_cd(L - 5090 * PT_FA[c2] - 1 - G * 10000 - 9999, 1940); f1 = pc_fd(L - 5090 * PT_FA[c2] - 1 - G * 10000, 1940);
!     for (f = f0; f <= f1; f++) { if (f < -400 || f >= 400) continue; c1 = PT_IFB[f + 400]; if (c1 < 0) continue;
!       if (pc_valide(p, c1, c2, &y0, &y1) && n < max) { l1[n] = (pcb)c1; l2[n] = (pcb)c2; n++; } } }
!   return n;
! }
! struct pcs { unsigned int alea; pci hasard; pci w, h, py, px, w2, h2; const pcb *rgb; pcb *s1, *s2, *dec, *hors; pci *cnt, *suiv, *prec, tete[9], *file, nfile, *trace, ntrace; pcb *enfile; pcq nrevers, ndefaits; unsigned short *vu; unsigned short gen; pcq nmorts, nretours, nchoix, nforces; };
! /* les échantillons porteurs du pixel (y, x) : 1, 2 ou 4 numéros */
! inline __attribute__((always_inline)) pci pc_porteurs(const struct pcs *S, pci y, pci x, pci *id) {
!   const pci ty = y - S->py, tx = x - S->px; pci i0 = ty >> 1, i1 = (ty & 1) ? i0 + 1 : i0, j0 = tx >> 1, j1 = (tx & 1) ? j0 + 1 : j0, n = 0;
!   if (i0 < 0) i0 = 0; if (i1 > S->h2 - 1) i1 = S->h2 - 1; if (i0 > i1) i0 = i1; if (j0 < 0) j0 = 0; if (j1 > S->w2 - 1) j1 = S->w2 - 1; if (j0 > j1) j0 = j1;
!   id[n++] = i0 * S->w2 + j0; if (tx & 1) id[n++] = i0 * S->w2 + j1;
!   if (ty & 1) { id[n++] = i1 * S->w2 + j0; if (tx & 1) id[n++] = i1 * S->w2 + j1; }
!   return n;
! }
! /* les couleurs agrandies du pixel (y, x) ; 0 si un porteur n'est pas encore décidé */
! inline __attribute__((always_inline)) pci pc_coul(const struct pcs *S, pci y, pci x, pci *c1, pci *c2) {
!   pci id[4], n = pc_porteurs(S, y, x, id), a = 0, b = 0, z;
!   for (z = 0; z < n; z++) { if (!S->dec[id[z]]) return 0; a += S->s1[id[z]]; b += S->s2[id[z]]; }
!   if (n == 1) { *c1 = a; *c2 = b; } else if (n == 2) { *c1 = (a + 1) >> 1; *c2 = (b + 1) >> 1; } else { *c1 = (a + 2) >> 2; *c2 = (b + 2) >> 2; }
!   return 1;
! }
! /* l'échantillon e prenant (c1, c2) : nombre de pixels de son carré 3 x 3 (aux porteurs tous décidés) que la formule ne rend plus */
! pci pc_faux(struct pcs *S, pci e, pci c1, pci c2) {
!   const pci i = e / S->w2, j = e % S->w2, yc = 2 * i + S->py, xc = 2 * j + S->px; const pcb o1 = S->s1[e], o2 = S->s2[e], od = S->dec[e]; pci dy, dx, n = 0, a, b, y0, y1;
!   S->s1[e] = (pcb)c1; S->s2[e] = (pcb)c2; S->dec[e] = 2;
!   for (dy = -1; dy <= 1; dy++) for (dx = -1; dx <= 1; dx++) { const pci y = yc + dy, x = xc + dx;
!     if (y < 0 || y >= S->h || x < 0 || x >= S->w || S->hors[(pcq)y * S->w + x]) continue;
!     if (!pc_coul(S, y, x, &a, &b)) continue;
!     if (!pc_valide(S->rgb + ((pcq)y * S->w + x) * 3, a, b, &y0, &y1)) n++; }
!   S->s1[e] = o1; S->s2[e] = o2; S->dec[e] = od;
!   return n;
! }
! /* les candidats de l'échantillon e (non décidé), d'après son pixel et ses voisins décidés ; rend leur nombre */
! pci pc_candidats(struct pcs *S, pci e, pcb *l1, pcb *l2) {
!   const pci i = e / S->w2, j = e % S->w2, y = 2 * i + S->py, x = 2 * j + S->px; pci n, di, dj, d1, d2, m, z, q;
!   static const pci V4[4][2] = { {0, 1}, {0, -1}, {1, 0}, {-1, 0} };
!   n = S->hors[(pcq)y * S->w + x] ? -1 : pc_enumere(S->rgb + ((pcq)y * S->w + x) * 3, l1, l2, PCMAXC);
!   if (n >= 0) return n;
!   n = 0; if (++S->gen == 0) { __builtin_memset(S->vu, 0, 65536 * sizeof(unsigned short)); S->gen = 1; }
!   for (di = -1; di <= 1; di++) for (dj = -1; dj <= 1; dj++) { const pci ii = i + di, jj = j + dj; pci v;
!     if ((!di && !dj) || ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2) continue;
!     v = ii * S->w2 + jj; if (!S->dec[v]) continue;
!     for (d1 = -PC_LIBRE; d1 <= PC_LIBRE; d1++) for (d2 = -PC_LIBRE; d2 <= PC_LIBRE; d2++) { const pci c1 = S->s1[v] + d1, c2 = S->s2[v] + d2;
!       if (c1 < 0 || c1 > 255 || c2 < 0 || c2 > 255 || S->vu[c1 * 256 + c2] == S->gen || n >= PCMAXC) continue;
!       S->vu[c1 * 256 + c2] = S->gen; l1[n] = (pcb)c1; l2[n] = (pcb)c2; n++; } }
!   for (q = 0; q < 4; q++) { const pci ii = i + V4[q][0], jj = j + V4[q][1], ym = y + V4[q][0], xm = x + V4[q][1]; pci v; pcb m1[PCMAXC], m2[PCMAXC];   /* par le pixel du milieu */
!     if (ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2 || ym < 0 || ym >= S->h || xm < 0 || xm >= S->w) continue;
!     v = ii * S->w2 + jj; if (!S->dec[v] || S->hors[(pcq)ym * S->w + xm]) continue;
!     m = pc_enumere(S->rgb + ((pcq)ym * S->w + xm) * 3, m1, m2, PCMAXC); if (m <= 0) continue;
!     for (z = 0; z < m; z++) for (d1 = 0; d1 <= 1; d1++) for (d2 = 0; d2 <= 1; d2++) { const pci c1 = 2 * m1[z] - S->s1[v] - d1, c2 = 2 * m2[z] - S->s2[v] - d2;
!       if (c1 < 0 || c1 > 255 || c2 < 0 || c2 > 255 || S->vu[c1 * 256 + c2] == S->gen || n >= PCMAXC) continue;
!       S->vu[c1 * 256 + c2] = S->gen; l1[n] = (pcb)c1; l2[n] = (pcb)c2; n++; } }
!   return n;
! }
! /* le meilleur candidat de e : d'abord le moins de pixels faux, puis le plus proche de la moyenne des voisins décidés.
!    Rend le nombre de pixels faux du meilleur (0 = bon) ; *nb0 = nombre de candidats sans pixel faux ; les range dans b1, b2 (max nbmax) si b1 */
! pci pc_meilleur(struct pcs *S, pci e, pci *r1, pci *r2, pci *nb0, pcb *b1, pcb *b2, pci nbmax) {
!   const pci i = e / S->w2, j = e % S->w2; pcb l1[PCMAXC], l2[PCMAXC]; pci n = pc_candidats(S, e, l1, l2), z, di, dj, t1 = 0, t2 = 0, nv = 0, bf = 99, bd = 1 << 30, k0 = 0, neg = 0;
!   for (di = -1; di <= 1; di++) for (dj = -1; dj <= 1; dj++) { const pci ii = i + di, jj = j + dj;
!     if ((!di && !dj) || ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2 || !S->dec[ii * S->w2 + jj]) continue;
!     t1 += S->s1[ii * S->w2 + jj]; t2 += S->s2[ii * S->w2 + jj]; nv++; }
!   if (!nv) { t1 = 156; t2 = 137; nv = 1; }
!   *r1 = (t1 + nv / 2) / nv; *r2 = (t2 + nv / 2) / nv;
!   if (n == 0) { l1[0] = (pcb)*r1; l2[0] = (pcb)*r2; n = 1; }
!   for (z = 0; z < n; z++) { const pci f = pc_faux(S, e, l1[z], l2[z]); pci d = l1[z] * nv - t1, d2 = l2[z] * nv - t2; if (d < 0) d = -d; if (d2 < 0) d2 = -d2; d += d2;
!     if (f == 0) { if (b1 && k0 < nbmax) { b1[k0] = l1[z]; b2[k0] = l2[z]; } k0++; }
!     if (S->hasard) { if (f < bf) { bf = f; neg = 1; *r1 = l1[z]; *r2 = l2[z]; } else if (f == bf) { neg++; S->alea = S->alea * 1664525u + 1013904223u; if ((S->alea >> 8) % (unsigned int)neg == 0) { *r1 = l1[z]; *r2 = l2[z]; } } }
!     else if (f < bf || (f == bf && d < bd)) { bf = f; bd = d; *r1 = l1[z]; *r2 = l2[z]; } }
!   *nb0 = k0;
!   return bf;
! }
! /* les non décidés du front sont rangés par nombre de candidats sans faute (cnt : 0 à 8 ; 8 = huit ou plus) */
! void pc_delie(struct pcs *S, pci e) { const pci k = S->cnt[e];
!   if (S->suiv[e] == -2) return;
!   if (S->prec[e] >= 0) S->suiv[S->prec[e]] = S->suiv[e]; else if (S->tete[k] == e) S->tete[k] = S->suiv[e];
!   if (S->suiv[e] >= 0) S->prec[S->suiv[e]] = S->prec[e];
!   S->prec[e] = S->suiv[e] = -2; }
! void pc_lie(struct pcs *S, pci e, pci k) { S->cnt[e] = k; S->prec[e] = -1; S->suiv[e] = S->tete[k]; if (S->tete[k] >= 0) S->prec[S->tete[k]] = e; S->tete[k] = e; }
! /* e est décidé : ses voisins non décidés sont à revoir */
! void pc_decide(struct pcs *S, pci e, pci c1, pci c2, pci sorte) {
!   const pci i = e / S->w2, j = e % S->w2; pci di, dj;
!   pc_delie(S, e);
!   S->s1[e] = (pcb)c1; S->s2[e] = (pcb)c2; S->dec[e] = (pcb)sorte; if (sorte == 2) S->trace[S->ntrace++] = e;
!   for (di = -1; di <= 1; di++) for (dj = -1; dj <= 1; dj++) { const pci ii = i + di, jj = j + dj; pci v;
!     if ((!di && !dj) || ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2) continue;
!     v = ii * S->w2 + jj; if (S->dec[v]) continue;
!     pc_delie(S, v);
!     if (!S->enfile[v]) { S->enfile[v] = 1; S->file[S->nfile++] = v; } }
! }
! /* e a-t-il un voisin décidé ? */
! pci pc_front(const struct pcs *S, pci e) {
!   const pci i = e / S->w2, j = e % S->w2; pci di, dj;
!   for (di = -1; di <= 1; di++) for (dj = -1; dj <= 1; dj++) { const pci ii = i + di, jj = j + dj;
!     if ((!di && !dj) || ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2) continue;
!     if (S->dec[ii * S->w2 + jj]) return 1; }
!   return 0;
! }
! /* défait les décisions prises depuis la position pos de la trace ; elles et leurs voisins sont à revoir */
! void pc_defait(struct pcs *S, pci pos) {
!   pci t, di, dj;
!   for (t = S->ntrace - 1; t >= pos; t--) S->dec[S->trace[t]] = 0;
!   for (t = S->ntrace - 1; t >= pos; t--) { const pci e = S->trace[t], i = e / S->w2, j = e % S->w2;
!     for (di = -1; di <= 1; di++) for (dj = -1; dj <= 1; dj++) { const pci ii = i + di, jj = j + dj; pci v;
!       if (ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2) continue;
!       v = ii * S->w2 + jj; if (S->dec[v]) continue;
!       pc_delie(S, v);
!       if (!S->enfile[v]) { S->enfile[v] = 1; S->file[S->nfile++] = v; } } }
!   S->ndefaits += S->ntrace - pos; S->ntrace = pos;
! }
! /* e prenant (c1, c2) : un voisin non décidé se retrouve-t-il sans aucun candidat ? (regard d'un pas en avant) */
! pci pc_bloque(struct pcs *S, pci e, pci c1, pci c2) {
!   const pci i = e / S->w2, j = e % S->w2; const pcb o1 = S->s1[e], o2 = S->s2[e]; pci di, dj, r = 0, t1, t2, nb0;
!   S->s1[e] = (pcb)c1; S->s2[e] = (pcb)c2; S->dec[e] = 2;
!   for (di = -1; di <= 1 && !r; di++) for (dj = -1; dj <= 1 && !r; dj++) { const pci ii = i + di, jj = j + dj; pci v;
!     if ((!di && !dj) || ii < 0 || ii >= S->h2 || jj < 0 || jj >= S->w2) continue;
!     v = ii * S->w2 + jj; if (S->dec[v]) continue;
!     if (pc_meilleur(S, v, &t1, &t2, &nb0, 0, 0, 0) > 0) r = 1; }
!   S->s1[e] = o1; S->s2[e] = o2; S->dec[e] = 0;
!   return r;
! }
! /* cherche le sens : (py, px) où les pixels du milieu ont bien la moyenne de leurs deux voisins. Rend 1 et le sens, ou 0
!    (pas une image Photo CD). u1, u2, na : la couleur de chaque pixel net quand elle est unique (na = 1). */
! pci pc_sens(pci w, pci h, const pcb *u1, const pcb *u2, const pcb *na, pci *py, pci *px) {
!   pcq bon[4] = { 0, 0, 0, 0 }, tot[4] = { 0, 0, 0, 0 }; pci y, x, k, b = 0;
!   for (y = 1; y + 1 < h; y++) for (x = 1; x + 1 < w; x++) { const pcq p = (pcq)y * w + x;
!     if (na[p] != 1) continue;
!     if (na[p - 1] == 1 && na[p + 1] == 1) { k = (y & 1) * 2 + !(x & 1);   /* milieu horizontal : ligne d'échantillons (py = y & 1), colonne entre deux (px = l'autre parité) */
!       tot[k]++; if (u1[p] == ((u1[p - 1] + u1[p + 1] + 1) >> 1) && u2[p] == ((u2[p - 1] + u2[p + 1] + 1) >> 1)) bon[k]++; }
!     if (na[p - w] == 1 && na[p + w] == 1) { k = !(y & 1) * 2 + (x & 1);   /* milieu vertical */
!       tot[k]++; if (u1[p] == ((u1[p - w] + u1[p + w] + 1) >> 1) && u2[p] == ((u2[p - w] + u2[p + w] + 1) >> 1)) bon[k]++; } }
!   for (k = 1; k < 4; k++) if (bon[k] * (tot[b] + 1) > bon[b] * (tot[k] + 1)) b = k;
!   *py = b >> 1; *px = b & 1;
!   return tot[b] >= 64 && bon[b] * 1000 >= tot[b] * 990;
! }
!
! /* ---------- le petit codeur des exceptions (codeur arithmétique binaire, probabilités sur 16 bits qui s'adaptent) ---------- */
! struct pcx { unsigned int x1, x2, x; pcb *buf; pcq n, max; pci dec, err; unsigned short pu[40], pm[40][2], pmode[2], po[3][256]; };
! void pcx_debut(struct pcx *c, pcb *buf, pcq max, pci dec) {
!   pci i, k;
!   c->x1 = 0; c->x2 = 0xFFFFFFFFu; c->x = 0; c->buf = buf; c->n = 0; c->max = max; c->dec = dec; c->err = 0;
!   for (i = 0; i < 40; i++) { c->pu[i] = 32768; c->pm[i][0] = c->pm[i][1] = 32768; }
!   c->pmode[0] = c->pmode[1] = 32768; for (k = 0; k < 3; k++) for (i = 0; i < 256; i++) c->po[k][i] = 32768;
!   if (dec) for (i = 0; i < 4; i++) { c->x = (c->x << 8) | (c->n < c->max ? c->buf[c->n] : 0); c->n++; }
! }
! /* code ou lit un bit ; *p = probabilité du 1 (0 : bit sans modèle, une chance sur deux) */
! pci pcx_bit(struct pcx *c, unsigned short *p, pci bit) {
!   const unsigned int p16 = p ? *p : 32768, xm = c->x1 + (unsigned int)(((unsigned long long)(c->x2 - c->x1) * p16) >> 16);
!   if (c->dec) bit = c->x <= xm;
!   if (bit) c->x2 = xm; else c->x1 = xm + 1;
!   while (((c->x1 ^ c->x2) & 0xFF000000u) == 0) {
!     if (c->dec) { c->x = (c->x << 8) | (c->n < c->max ? c->buf[c->n] : 0); c->n++; if (c->n > c->max + 8) c->err = 1; }
!     else { if (c->n < c->max) c->buf[c->n] = (pcb)(c->x2 >> 24); else c->err = 1; c->n++; }
!     c->x1 <<= 8; c->x2 = (c->x2 << 8) | 255; }
!   if (p) { pci v = *p; v += ((bit << 16) - v) / 16; if (v < 64) v = 64; if (v > 65472) v = 65472; *p = (unsigned short)v; }
!   return bit;
! }
! void pcx_fin(struct pcx *c) { pci i; if (c->dec) return; for (i = 0; i < 4; i++) { if (c->n < c->max) c->buf[c->n] = (pcb)(c->x1 >> 24); else c->err = 1; c->n++; c->x1 <<= 8; } }
! /* un nombre g >= 0 : la longueur de g + 1 en unaire, puis ses bits (les deux premiers avec un modèle) */
! pcq pcx_nombre(struct pcx *c, pcq g) {
!   unsigned long long v = (unsigned long long)g + 1; pci nb = 0, i;
!   if (!c->dec) { while ((v >> nb) > 1) nb++; }
!   for (i = 0; i < 39; i++) { if (!pcx_bit(c, &c->pu[i], c->dec ? 0 : i < nb)) break; }
!   if (c->dec) { nb = i; v = 1; }
!   for (i = nb - 1; i >= 0; i--) { const pci t = pcx_bit(c, nb - 1 - i < 2 ? &c->pm[nb][nb - 1 - i] : 0, c->dec ? 0 : (pci)((v >> i) & 1)); if (c->dec) v = (v << 1) | (unsigned long long)t; }
!   return (pcq)(v - 1);
! }
! /* un octet du canal k, bit par bit */
! pci pcx_octet(struct pcx *c, pci k, pci val) {
!   pci n = 1, i;
!   for (i = 7; i >= 0; i--) n = n * 2 + pcx_bit(c, &c->po[k][n], c->dec ? 0 : (val >> i) & 1);
!   return n & 255;
! }
! /* Les exceptions, dans l'ordre des pixels : l'écart depuis la précédente, puis un mode (1 = la même couleur que l'exception
!    d'avant, comme une ligne noire au bord), sinon les trois différences (couleur vraie - couleur de la formule).
!    vrai : l'image (codage : lue ; relecture : corrigée sur place), ref : l'image de la formule (codage seulement). */
! pcq pc_exceptions(struct pcx *c, pcb *vrai, const pcb *ref, const pcb *exc, pcq np, pcq nexc) {
!   pcq p = -1, k, fait = 0; pcb prec[3] = { 0, 0, 0 }; pci mprec = 0, z;
!   for (k = 0; k < nexc; k++) { pcq g = 0; pci mode;
!     if (!c->dec) { pcq q = p + 1; while (q < np && !exc[q]) q++; if (q >= np) { c->err = 1; break; } g = q - p - 1; }
!     g = pcx_nombre(c, g); p += g + 1; if (p < 0 || p >= np || c->err) { c->err = 1; break; }
!     mode = pcx_bit(c, &c->pmode[mprec], c->dec ? 0 : (vrai[p * 3] == prec[0] && vrai[p * 3 + 1] == prec[1] && vrai[p * 3 + 2] == prec[2])); mprec = mode;
!     for (z = 0; z < 3; z++) {
!       if (mode) { if (c->dec) vrai[p * 3 + z] = prec[z]; }
!       else if (c->dec) vrai[p * 3 + z] = (pcb)(vrai[p * 3 + z] + pcx_octet(c, z, 0));
!       else pcx_octet(c, z, (vrai[p * 3 + z] - ref[p * 3 + z]) & 255);
!       prec[z] = vrai[p * 3 + z]; }
!     fait++; }
!   return fait;
! }
! /* ---------- retrouver les plans ---------- */
! /* Premier examen, sans mémoire : un pixel net (sans 0 ni 255) sur 16 est-il sur le treillis du Photo CD ? Une image
!    ordinaire y a une chance sur dix par couleur : on demande 99,5 % des pixels et au moins 32 couleurs différentes
!    (une image unie dont la couleur tombe par hasard sur le treillis ne compte pas). Rend 1 = peut-être, 0 = non. */
! pci pc_apercu(const pcb *rgb, pci w, pci h) {
!   const pcq np = (pcq)w * h; pcq p, nt = 0, nb = 0; pci vues[32], nv = 0, z;
!   pc_tables();
!   if (w < 8 || h < 8) return 0;
!   for (p = 0; p < np; p += 16) { const pcb *q = rgb + p * 3; pcb a[8], b[8];
!     if (q[0] == 0 || q[0] == 255 || q[1] == 0 || q[1] == 255 || q[2] == 0 || q[2] == 255) continue;
!     nt++;
!     if (pc_enumere(q, a, b, 8) > 0) { nb++;
!       if (nv < 32) { const pci c = q[0] | (q[1] << 8) | (q[2] << 16); for (z = 0; z < nv && vues[z] != c; z++) ; if (z == nv) vues[nv++] = c; } }
!     if (nt == 512 && nb < 256) return 0; }
!   return nt >= 256 && nb * 1000 >= nt * 995 && nv >= 32;
! }
! /* Rend le nombre d'exceptions (exc[p] = 1 pour ces pixels), -1 si l'image n'est pas une image Photo CD, -2 si la mémoire de
!    travail est trop petite. s1, s2 : les plans de couleur (un octet par échantillon). */
! pcq pc_retrouve(const pcb *rgb, pci w, pci h, pcb *Y, pcb *s1, pcb *s2, pci *py, pci *px, pcb *exc, char *mem, pcq taille) {
!   struct pcs S; const pcq np = (pcq)w * h; pcb *u1, *u2, *na; pcq p, nt = 0, nb = 0, nexc = 0; pci e, k, y, x, ne, tour; char *m = mem;
!   pc_tables(); __builtin_memset(&S, 0, sizeof S); S.w = w; S.h = h; S.rgb = rgb;
!   if (w < 8 || h < 8) return -1;
!   /* 1. l'image est-elle sur le treillis ? */
!   if (!pc_apercu(rgb, w, h)) return -1;
!   ne = ((h + 1) / 2) * ((w + 1) / 2);
!   if (taille < np * 4 + (pcq)ne * 24 + 65536 * 2 + 4096) return -2;
!   u1 = (pcb *)m; m += np; u2 = (pcb *)m; m += np; na = (pcb *)m; m += np; S.hors = (pcb *)m; m += np; m += (8 - ((pcq)m & 7)) & 7;
!   S.cnt = (pci *)m; m += (pcq)ne * 4; S.suiv = (pci *)m; m += (pcq)ne * 4; S.prec = (pci *)m; m += (pcq)ne * 4; S.file = (pci *)m; m += (pcq)ne * 4; S.trace = (pci *)m; m += (pcq)ne * 4;
!   S.vu = (unsigned short *)m; m += 65536 * 2; S.dec = (pcb *)m; m += ne; S.enfile = (pcb *)m; m += ne;
!   for (p = 0; p < np; p++) { const pcb *q = rgb + p * 3; pcb a[8], b[8]; pci n; S.hors[p] = 0;
!     if (q[0] == 0 || q[0] == 255 || q[1] == 0 || q[1] == 255 || q[2] == 0 || q[2] == 255) { na[p] = 255; u1[p] = u2[p] = 0; continue; }
!     n = pc_enumere(q, a, b, 8); na[p] = (pcb)(n > 2 ? 2 : n); u1[p] = a[0]; u2[p] = b[0]; nt++; if (n == 0) { S.hors[p] = 1; nb++; } }
!   if (nb * 200 > nt) return -1;   /* plus de 0,5 % des pixels nets hors du treillis */
!   if (!pc_sens(w, h, u1, u2, na, &S.py, &S.px)) return -1;
!   S.h2 = (h - S.py + 1) / 2; S.w2 = (w - S.px + 1) / 2; ne = S.h2 * S.w2; S.s1 = s1; S.s2 = s2;
!   __builtin_memset(S.vu, 0, 65536 * 2); S.gen = 0; S.nfile = 0; S.ntrace = 0;
!   for (k = 0; k < 9; k++) S.tete[k] = -1;
!   for (e = 0; e < ne; e++) { S.suiv[e] = S.prec[e] = -2; S.cnt[e] = 0; S.dec[e] = 0; S.enfile[e] = 0; s1[e] = 156; s2[e] = 137; }
!   /* 2. les échantillons sûrs : pixel net à couleur unique */
!   for (e = 0; e < ne; e++) { p = (pcq)(2 * (e / S.w2) + S.py) * w + 2 * (e % S.w2) + S.px; if (na[p] == 1) pc_decide(&S, e, u1[p], u2[p], 1); }
!   /* 3. les autres. Tant qu'un échantillon du front n'a qu'un candidat sans faute, il est forcé. Sinon on prend celui qui
!      en a le moins et on essaie son candidat le plus proche de ses voisins (hypothèse) ; si un échantillon se retrouve
!      ensuite sans aucun candidat, l'hypothèse était fausse : on défait ce qui en découlait et on essaie le candidat suivant. */
!   { pci niv_e = -1, niv_pos = 0, niv_i = 0, niv_n = 0; pcq niv_def = 0; pcb nz1[PC_REGARD], nz2[PC_REGARD];
!   for (;;) { pci c1, c2, f, nb0;
!     while (S.nfile > 0) { e = S.file[--S.nfile]; S.enfile[e] = 0; if (S.dec[e]) continue;
!       if (!pc_front(&S, e)) { pc_delie(&S, e); continue; }
!       f = pc_meilleur(&S, e, &c1, &c2, &nb0, 0, 0, 0);
!       if (f == 0 && nb0 == 1) { S.nforces++; pc_decide(&S, e, c1, c2, 2); continue; }
!       if (f > 0 && niv_e >= 0 && niv_n > 1) {   /* contradiction : l'hypothèse en cours est mise en doute */
!         const pci suite = niv_i + 1 < niv_n && S.ndefaits - niv_def < PC_DEFAIRE, ee = niv_e;
!         pc_defait(&S, niv_pos); S.nrevers++;
!         if (suite) niv_i++; else { niv_i = 0; niv_e = -1; }   /* toutes essayées : on revient à la première, pour de bon */
!         pc_decide(&S, ee, nz1[niv_i], nz2[niv_i], 2); continue; }
!       pc_delie(&S, e); pc_lie(&S, e, f > 0 ? 0 : nb0 > 8 ? 8 : nb0); }
!     for (k = 1; k <= 8 && S.tete[k] < 0; k++) ;
!     if (k > 8) { k = 0; if (S.tete[0] < 0) break; }   /* les impasses en dernier : leurs voisins auront été décidés au mieux */
!     e = S.tete[k]; S.nchoix++; niv_e = -1;
!     if (k > 0) { pcb z1[64], z2[64]; pci nz, z, y, d[64], m1, m2, nb = 0;
!       pc_meilleur(&S, e, &c1, &c2, &nz, z1, z2, 64); if (nz > 64) nz = 64;
!       m1 = c1; m2 = c2;   /* le plus proche des voisins */
!       if (nz <= PC_REGARD) { for (z = 0; z < nz; z++) d[z] = pc_abs(z1[z] - m1) + pc_abs(z2[z] - m2) + (pc_bloque(&S, e, z1[z], z2[z]) ? 100000 : 0);   /* ceux qui bloquent un voisin : en dernier */
!         for (z = 0; z < nz; z++) { pci b = z; pcb t; for (y = z + 1; y < nz; y++) if (d[y] < d[b]) b = y;
!           y = d[b]; d[b] = d[z]; d[z] = y; t = z1[b]; z1[b] = z1[z]; z1[z] = t; t = z2[b]; z2[b] = z2[z]; z2[z] = t; nz1[nb] = z1[z]; nz2[nb] = z2[z]; nb++; }
!         niv_e = e; niv_pos = S.ntrace; niv_i = 0; niv_n = nb; niv_def = S.ndefaits; c1 = nz1[0]; c2 = nz2[0]; }
!       pc_decide(&S, e, c1, c2, 2);
!     } else {   /* impasse : on reprend un voisin choisi (pas un sûr) */
!       const pci i = e / S.w2, j = e % S.w2; pci di, dj, fait = 0; S.nmorts++;
!       f = pc_meilleur(&S, e, &c1, &c2, &nb0, 0, 0, 0);
!       for (di = -1; di <= 1 && !fait && f > 0; di++) for (dj = -1; dj <= 1 && !fait; dj++) { const pci ii = i + di, jj = j + dj; pci v, z, nz, t1, t2, o1, o2, g1, g2, gf, gn; pcb z1[64], z2[64];
!         if ((!di && !dj) || ii < 0 || ii >= S.h2 || jj < 0 || jj >= S.w2) continue;
!         v = ii * S.w2 + jj; if (S.dec[v] != 2) continue;
!         o1 = S.s1[v]; o2 = S.s2[v]; S.dec[v] = 0;
!         pc_meilleur(&S, v, &t1, &t2, &nz, z1, z2, 64); if (nz > 64) nz = 64;
!         for (z = 0; z < nz && !fait; z++) { if (z1[z] == o1 && z2[z] == o2) continue;
!           S.s1[v] = z1[z]; S.s2[v] = z2[z]; S.dec[v] = 2;
!           gf = pc_meilleur(&S, e, &g1, &g2, &gn, 0, 0, 0);
!           if (gf == 0) { c1 = g1; c2 = g2; f = 0; fait = 1; S.nretours++; } else S.dec[v] = 0; }
!         if (!fait) { S.s1[v] = (pcb)o1; S.s2[v] = (pcb)o2; S.dec[v] = 2; } }
!       pc_decide(&S, e, c1, c2, 2);
!     }
!   } }
!   for (e = 0; e < ne; e++) if (!S.dec[e]) S.dec[e] = 2;   /* (image sans aucun échantillon sûr : ne devrait pas arriver) */
!   /* 4. retouches : les échantillons choisis qui portent un pixel faux sont revus, tous leurs voisins étant décidés ;
!      à égalité de pixels faux on change quand même, au hasard, pour sortir des impasses */
!   { pci nf0 = -1, stagne = 0; S.alea = 12345u;
!   for (tour = 0; tour < PC_TOURS; tour++) { pci chg = 0, nf = 0;
!     S.hasard = tour >= 2;
!     for (y = 0; y < h; y++) for (x = 0; x < w; x++) { pci a = 156, b = 137, y0, y1, id[4], n, z; p = (pcq)y * w + x;
!       if (S.hors[p]) continue;
!       pc_coul(&S, y, x, &a, &b); if (pc_valide(rgb + p * 3, a, b, &y0, &y1)) continue;
!       nf++; n = pc_porteurs(&S, y, x, id);
!       for (z = 0; z < n; z++) { pci c1, c2, nb0, f0, f1; const pci v = id[z]; if (S.dec[v] != 2) continue;
!         f0 = pc_faux(&S, v, S.s1[v], S.s2[v]); if (f0 == 0) continue;
!         S.dec[v] = 0; f1 = pc_meilleur(&S, v, &c1, &c2, &nb0, 0, 0, 0); S.dec[v] = 2;
!         if (f1 < f0 || (S.hasard && f1 == f0)) { S.s1[v] = (pcb)c1; S.s2[v] = (pcb)c2; chg++; } } }
!     if (!nf) break;
!     if (nf0 >= 0 && nf >= nf0) stagne++; else { stagne = 0; }
!     if (nf0 < 0 || nf < nf0) nf0 = nf;
!     if (!chg && S.hasard) break; if (stagne > 40) break; }
!   S.hasard = 0; }
!   /* 5. Y de chaque pixel (le plus proche du voisin de gauche quand plusieurs conviennent) et les exceptions */
!   for (y = 0; y < h; y++) for (x = 0; x < w; x++) { pci a = 156, b = 137, y0, y1, v; const pci ref = x > 0 ? Y[(pcq)y * w + x - 1] : y > 0 ? Y[(pcq)(y - 1) * w] : 128; p = (pcq)y * w + x;
!     pc_coul(&S, y, x, &a, &b);
!     if (pc_valide(rgb + p * 3, a, b, &y0, &y1)) { v = ref < y0 ? y0 : ref > y1 ? y1 : ref; exc[p] = 0; }
!     else { pci bv = 0, bd = 1 << 30, t; pcb q[3];
!       for (t = 0; t < 256; t++) { pci d; pc_avant(t, a, b, q); d = pc_abs(q[0] - rgb[p * 3]) + pc_abs(q[1] - rgb[p * 3 + 1]) + pc_abs(q[2] - rgb[p * 3 + 2]); if (d < bd) { bd = d; bv = t; } }
!       v = bv; exc[p] = 1; nexc++; }
!     Y[p] = (pcb)v; }
!   *py = S.py; *px = S.px;
!   return nexc;
! }
! /* Refait l'image (sans les exceptions). c : 2 octets par échantillon (C2 puis C1). */
! void pc_refait(const pcb *Y, const pcb *c, pci w, pci h, pci py, pci px, pcb *rgb) {
!   struct pcs S; pci y, x, a, b;
!   pc_tables(); __builtin_memset(&S, 0, sizeof S); S.w = w; S.h = h; S.py = py; S.px = px; S.h2 = (h - py + 1) / 2; S.w2 = (w - px + 1) / 2;
!   for (y = 0; y < h; y++) for (x = 0; x < w; x++) { pci id[4], n = pc_porteurs(&S, y, x, id), z; a = b = 0;
!     for (z = 0; z < n; z++) { a += c[(pcq)id[z] * 2 + 1]; b += c[(pcq)id[z] * 2]; }
!     if (n == 2) { a = (a + 1) >> 1; b = (b + 1) >> 1; } else if (n == 4) { a = (a + 2) >> 2; b = (b + 2) >> 2; }
!     pc_avant(Y[(pcq)y * w + x], a, b, rgb + ((pcq)y * w + x) * 3); }
! }
! /* ---------- (bêta 10.0) image sortie d'un JPEG : ses plans Y, Cb, Cr ----------
!    Un PNG fait à partir d'un JPEG a été calculé, pixel par pixel, à partir de trois nombres Y, Cb, Cr par la conversion de
!    la bibliothèque libjpeg (nombres entiers, tables ci-dessous). On retrouve ces trois nombres et on les met à la place du
!    rouge, vert, bleu, dans l'ordre Cb, Y, Cr ; ici les trois plans sont en pleine taille (un triplet par pixel). */
! static pci PJ_RR[256], PJ_BB[256], PJ_RG[256], PJ_BG[256]; static pci pj_pret;
! void pj_tables(void) {
!   pci i;
!   if (pj_pret) return;
!   for (i = 0; i < 256; i++) { const pci x = i - 128;
!     PJ_RR[i] = (91881 * x + 32768) >> 16; PJ_BB[i] = (116130 * x + 32768) >> 16; PJ_RG[i] = -46802 * x; PJ_BG[i] = -22554 * x + 32768; }
!   pj_pret = 1;
! }
! /* (Y, Cb, Cr) -> R, G, B */
! inline __attribute__((always_inline)) void pj_avant(pci Y, pci cb, pci cr, pcb *p) {
!   pci v[3], z;
!   v[0] = Y + PJ_RR[cr]; v[1] = Y + ((PJ_BG[cb] + PJ_RG[cr]) >> 16); v[2] = Y + PJ_BB[cb];
!   for (z = 0; z < 3; z++) p[z] = (pcb)(v[z] < 0 ? 0 : v[z] > 255 ? 255 : v[z]);
! }
! /* R, G, B -> le triplet (Y, Cb, Cr) qui le rend, le plus proche du calcul direct ; 0 si aucun (alors le calcul direct arrondi) */
! pci pj_arriere(const pcb *p, pci *rY, pci *rcb, pci *rcr) {
!   const pci R = p[0], G = p[1], B = p[2], net = R > 0 && R < 255 && G > 0 && G < 255 && B > 0 && B < 255;
!   const pci y0 = (19595 * R + 38470 * G + 7471 * B + 32768) >> 16;
!   pci cb0 = (-11058 * R - 21710 * G + 32768 * B + 8388608 + 32768) >> 16, cr0 = (32768 * R - 27439 * G - 5329 * B + 8388608 + 32768) >> 16, ray, bd = 1 << 30, cb, cr, k, Y, d; pcb q[3];
!   if (cb0 < 0) cb0 = 0; if (cb0 > 255) cb0 = 255; if (cr0 < 0) cr0 = 0; if (cr0 > 255) cr0 = 255;
!   *rY = y0 > 255 ? 255 : y0; *rcb = cb0; *rcr = cr0;
!   for (ray = 1; ray <= 9; ray = ray == 1 ? 3 : 9) {
!     for (cb = cb0 - ray; cb <= cb0 + ray; cb++) for (cr = cr0 - ray; cr <= cr0 + ray; cr++) { pci ya, yb;
!       if (cb < 0 || cb > 255 || cr < 0 || cr > 255) continue;
!       if (R > 0 && R < 255) ya = yb = R - PJ_RR[cr]; else if (B > 0 && B < 255) ya = yb = B - PJ_BB[cb]; else if (G > 0 && G < 255) ya = yb = G - ((PJ_BG[cb] + PJ_RG[cr]) >> 16); else { ya = y0 - ray; yb = y0 + ray; }
!       for (Y = ya; Y <= yb; Y++) { if (Y < 0 || Y > 255) continue;
!         pj_avant(Y, cb, cr, q); if (q[0] != R || q[1] != G || q[2] != B) continue;
!         d = pc_abs(Y - y0) + pc_abs(cb - cb0) + pc_abs(cr - cr0); if (d < bd) { bd = d; *rY = Y; *rcb = cb; *rcr = cr; } } }
!     if (bd < (1 << 30)) return 1;
!     if (ray == 9 || (net && ray == 3)) return 0; }   /* rayon 9 : seulement pour un pixel écrêté */
!   (void)k;
!   return 0;
! }
! /* Premier examen, sans mémoire : un pixel net sur 16 a-t-il un triplet ? (une image ordinaire : une chance sur quatre par
!    couleur ; les gris en ont toujours un : on demande donc 32 couleurs différentes qui ne soient pas grises) */
! pci pj_apercu(const pcb *rgb, pci w, pci h) {
!   const pcq np = (pcq)w * h; pcq p, nt = 0, nb = 0; pci vues[32], nv = 0, z, Y, cb, cr;
!   pj_tables();
!   if (w < 8 || h < 8) return 0;
!   for (p = 0; p < np; p += 16) { const pcb *q = rgb + p * 3;
!     if (q[0] == 0 || q[0] == 255 || q[1] == 0 || q[1] == 255 || q[2] == 0 || q[2] == 255) continue;
!     nt++;
!     if (pj_arriere(q, &Y, &cb, &cr)) { nb++;
!       if (nv < 32 && (q[0] != q[1] || q[1] != q[2])) { const pci c = q[0] | (q[1] << 8) | (q[2] << 16); for (z = 0; z < nv && vues[z] != c; z++) ; if (z == nv) vues[nv++] = c; } }
!     if (nt == 512 && nb < 384) return 0; }
!   return nt >= 256 && nb * 1000 >= nt * 990 && nv >= 32;
! }
! /* les opérations */
! {
!   pcq *b = (pcq *)p_b;
!   v_r = -1;
!   if (v_op == 0) { const pcq np = b[1] * b[2], ne = ((b[1] + 1) / 2) * ((b[2] + 1) / 2);
!     v_r = (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000) ? -1 : np * 4 + ne * 24 + 65536 * 2 + 4096 + np * 4 + ne * 2 + 64; }   /* + l'image de la formule, la carte des exceptions, les deux plans */
!   else if (v_op == 1) { const pci w = (pci)b[1], h = (pci)b[2]; const pcq np = (pcq)w * h, ne = (pcq)((w + 1) / 2) * ((h + 1) / 2); pci py = 0, px = 0; pcq r, e;
!     char *mem = (char *)b[12]; pcq taille = b[13]; const pcb *rgb = (const pcb *)b[0]; pcb *Y = (pcb *)b[3], *C = (pcb *)b[4], *s1, *s2, *exc, *ref;
!     if (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000 || taille < np * 4 + ne * 2 + 64) v_r = -1;
!     else { ref = (pcb *)mem; mem += np * 3; exc = (pcb *)mem; mem += np; s1 = (pcb *)mem; mem += ne; s2 = (pcb *)mem; mem += ne; mem += 32; taille -= np * 4 + ne * 2 + 32;
!       r = pc_retrouve(rgb, w, h, Y, s1, s2, &py, &px, exc, mem, taille);
!       if (r == -2) v_r = -1; else if (r < 0 || r > np / 100) v_r = 0;   /* plus de 1 % d'exceptions : pas la peine */
!       else { struct pcx X; const pci w2 = (w - px + 1) / 2, h2 = (h - py + 1) / 2;
!         for (e = 0; e < (pcq)w2 * h2; e++) { C[e * 2] = s2[e]; C[e * 2 + 1] = s1[e]; }
!         pc_refait(Y, C, w, h, py, px, ref);
!         for (e = 0; e < np; e++) if (!exc[e] && (ref[e * 3] != rgb[e * 3] || ref[e * 3 + 1] != rgb[e * 3 + 1] || ref[e * 3 + 2] != rgb[e * 3 + 2])) break;
!         if (e < np) v_r = 0;   /* (ne devrait pas arriver : la formule refaite ne rend pas un pixel jugé bon) */
!         else { pcx_debut(&X, (pcb *)b[5], b[6], 0); pc_exceptions(&X, (pcb *)rgb, ref, exc, np, r); pcx_fin(&X);
!           if (X.err) v_r = 0;   /* le flux des exceptions ne tient pas dans sa place : pas la peine */
!           else { b[7] = w2; b[8] = h2; b[9] = py | (px << 1); b[10] = X.n; b[11] = r; v_r = 1; } } } } }
!   else if (v_op == 3) v_r = (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000) ? 0 : pc_apercu((const pcb *)b[0], (pci)b[1], (pci)b[2]);
!   else if (v_op == 7) v_r = (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000) ? 0 : pj_apercu((const pcb *)b[0], (pci)b[1], (pci)b[2]);
!   else if (v_op == 4) v_r = (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000) ? -1 : b[1] * b[2] * 7 + 64;
!   else if (v_op == 5) { const pcq np = b[1] * b[2]; pcb *rgb = (pcb *)b[0], *T = (pcb *)b[12], *ref, *exc; pcq p, nexc = 0; struct pcx X;
!     if (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000 || b[13] < np * 7) v_r = -1;
!     else if (!pj_apercu(rgb, (pci)b[1], (pci)b[2])) v_r = 0;
!     else { ref = T + np * 3; exc = ref + np * 3;
!       for (p = 0; p < np; p++) { pci Y, cb, cr; exc[p] = (pcb)!pj_arriere(rgb + p * 3, &Y, &cb, &cr); nexc += exc[p];
!         T[p * 3] = (pcb)cb; T[p * 3 + 1] = (pcb)Y; T[p * 3 + 2] = (pcb)cr; pj_avant(Y, cb, cr, ref + p * 3); }
!       if (nexc > np / 200) v_r = 0;   /* plus de 0,5 % de pixels sans triplet : pas la peine */
!       else { for (p = 0; p < np; p++) if (!exc[p] && (ref[p * 3] != rgb[p * 3] || ref[p * 3 + 1] != rgb[p * 3 + 1] || ref[p * 3 + 2] != rgb[p * 3 + 2])) break;
!         if (p < np) v_r = 0;
!         else { pcx_debut(&X, (pcb *)b[5], b[6], 0); pc_exceptions(&X, rgb, ref, exc, np, nexc); pcx_fin(&X);
!           if (X.err) v_r = 0;
!           else { __builtin_memcpy(rgb, T, np * 3); b[9] = 0; b[10] = X.n; b[11] = nexc; v_r = 1; } } } } }
!   else if (v_op == 6) { const pcq np = b[1] * b[2]; pcb *px = (pcb *)b[0]; pcq p; struct pcx X;
!     if (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000 || b[9] != 0 || b[11] < 0 || b[11] > np) v_r = 0;
!     else { pj_tables();
!       for (p = 0; p < np; p++) pj_avant(px[p * 3 + 1], px[p * 3], px[p * 3 + 2], px + p * 3);
!       pcx_debut(&X, (pcb *)b[5], b[6], 1);
!       v_r = (pc_exceptions(&X, px, 0, 0, np, b[11]) == b[11] && !X.err) ? 1 : 0; } }
!   else if (v_op == 2) { const pci w = (pci)b[1], h = (pci)b[2], py = (pci)(b[9] & 1), px = (pci)((b[9] >> 1) & 1); struct pcx X;
!     if (b[1] < 1 || b[2] < 1 || b[1] > 1000000 || b[2] > 1000000 || b[11] < 0 || b[11] > (pcq)w * h) v_r = 0;
!     else { pc_refait((const pcb *)b[3], (const pcb *)b[4], w, h, py, px, (pcb *)b[0]);
!       pcx_debut(&X, (pcb *)b[5], b[6], 1);
!       v_r = (pc_exceptions(&X, (pcb *)b[0], 0, 0, (pcq)w * h, b[11]) == b[11] && !X.err) ? 1 : 0; } }
! }
! #undef PC_LIBRE
! #undef PC_DEFAIRE
! #undef PC_REGARD
! #undef PC_TOURS
  ProcedureReturn r
EndProcedure
