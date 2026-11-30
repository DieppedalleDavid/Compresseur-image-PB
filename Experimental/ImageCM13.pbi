; ImageCM13.pbi (bêta 10.1) : le codeur maximum de la bêta 10.0 (c82), avec en plus l'étage final du Quatuor (21 nov.
; 2026) : quand le bloc commun du Duo est préparé par l'appel 13, le maître mêle sa probabilité, celle de ClaudeImg2
; (l'esclave du Duo) et les deux de la 4e voix (VoixQ.pbi, son propre bloc) par 4 mélangeurs, au lieu du petit mélangeur
; du Duo. Sans l'appel 13 : exactement le codeur de la 10.0 (mêmes fichiers). Étage final en nombres à virgule, sans
; la bibliothèque du système (exp, log refaits ici) ; appel 14 : son empreinte (façon de compter). Fabriqué par
; outils/fait_quatuor_pb.py à partir de l'ImageCM13.pbi de la bêta 10.0 (ne pas modifier à la main).
; (bêta 10.6) Modifié par outils/fait_c13_106.py : le maître du duo mesure ses attentes et les écrit dans le bloc du Duo
; (octets 152 à 183 après l'alignement). Aucun calcul ne change : mêmes fichiers.
; (bêta 10.7) Modifié par outils/fait_c13_107.py : attente active du duo plus longue quand le programme la demande
; (octet 8 du bloc du Duo) ; temps des attentes longues du maître (octets 72 et 80). Mêmes fichiers.
; (bêta 10.8) Modifié par outils/fait_c13_108.py : mesure des arrêts du maître (plus de 0,6 ms entre deux bits) et de
; ce qu'il attendait alors (octets 16 à 63 et 96) ; le fil des moindres carrés attend activement quand l'attente
; active est demandée. Mêmes fichiers.
; (bêta 10.9) Modifié par outils/fait_b109_c.py : appel 13, b[3] = 1 : la façon de compter 1 de l'étage final (9
; mélangeurs : les 4 d'avant + 5 avec d'autres contextes ; apprentissage 0,025 / (1 + n / 400), au moins 0,0015), avec
; la voix seulement ; b[3] = 0 : exactement la façon 0 (bêta 10.1 à 10.8). Appel 14, b[3] = 1 : l'empreinte de la façon 1.
; Interface : *b pointe sur 16 nombres .q (voir PB-SuperImageCompressor.pb). Résultat : taille (op 0, 1),
; 1 (op 2) ; -1 = échec ; -2 = arrêté.

Procedure.q ImageCM13(op.q, *b)
  Protected r.q
  r = -1
! int icbig = 0, icmem = 0;   /* (v3, essai bigmem) ; (c56) icmem : code mémoire de la version 4 (0 à 7) */
! typedef long long icq; typedef unsigned long long icu; typedef int ici; typedef unsigned int icw; typedef unsigned short ich; typedef unsigned char icb;
! #ifndef SPRQ
! #define SPRQ spr[q] > 31 ? 31 : spr[q]
! #endif
! #ifndef MIXLR
! #define MIXLR 112
! #endif
! #ifndef MIDP
! #define MIDP ((df + df2 + df3 + dcmb) >> 2)
! #endif
! #ifndef MIDW0
! #define MIDW0 (1 << 12)
! #endif
! #ifndef MIDW1
! #define MIDW1 (1 << 12)
! #endif
! #ifndef NWAY
! #define NWAY 4
! #endif
! #ifndef ADMC
! #define ADMC 3
! #endif
! #ifndef PSKIP
! #define PSKIP 0x70001F8002104ull
! #endif
! #define PSKM(m) ((m) == 0 ? PSKIP : (m) == 1 ? 0x705E1FA002764ull : (m) == 2 ? 0ull : 0x705E1FA00277Cull)
! #ifndef ICBBITSG
! #define ICBBITSG 24
! #endif
! #ifndef ICPARP
! #define ICPARP 5
! #endif
! #ifndef ICPREF
! #define ICPREF 1
! #endif
! #ifndef ICPREFH
! #define ICPREFH 1
! #endif
! #ifndef ICPREFHMAX
! #define ICPREFHMAX 128
! #endif
! #ifndef ICPREFLMAX
! #define ICPREFLMAX 512
! #endif
! #ifndef WPS
! #define WPS 13
! #endif
! #ifndef CALMODE
! #define CALMODE 1
! #endif
! #ifndef TMR
! #define TMR 8
! #endif
! #ifndef NNVER
! #define NNVER 10
! #endif
! #ifndef NNEXT
! #define NNEXT 1
! #endif
! #ifndef NNH1
! #define NNH1 32
! #endif
! #ifndef NNH2
! #define NNH2 32
! #endif
! #ifndef NNK
! #define NNK 48   /* (c61 final) */
! #endif
! #ifndef NNB
! #define NNB 512   /* (c61 final) */
! #endif
! #ifndef NNFEN
! #define NNFEN 64
! #endif
! #ifndef NNLR
! #define NNLR 0.004f
! #endif
! #ifndef SSEM
! #define SSEM 10923
! #endif
! #ifndef OLSS0
! #define OLSS0 5
! #endif
! #ifndef OLSS1
! #define OLSS1 3
! #endif
! #ifndef OLSS2
! #define OLSS2 2
! #endif
! #ifndef OLSNU
! #define OLSNU 1
! #endif
! #ifndef W0F
! #define W0F 16
! #endif
! #ifndef BOA
! #define BOA 512
! #endif
! #ifndef MIXLRB
! #define MIXLRB 96      /* (c57) l'esclave du duo (mlh) */
! #endif
! #ifndef MIXLR2B
! #define MIXLR2B 160
! #endif
! #ifndef HSHB
! #define HSHB 32000     /* (c57) l'esclave du duo : histogrammes des prédicteurs divisés par 2 à ce total (sinon 65000) */
! #endif
! #ifndef MIXLR2
! #define MIXLR2 192
! #endif
! #ifndef BOA2
! #define BOA2 256
! #endif
! #ifndef BOD
! #define BOD 256
! #endif
! #ifndef FSH
! #define FSH 17
! #endif
! #ifndef APMXN
! #define APMXN 8192    /* (c63) */
! #endif
! #ifndef APMXL
! #define APMXL 4096    /* (c63) */
! #endif
! #ifndef APMXD
! #define APMXD 1       /* (c63) vitesse qui baisse avec les mises à jour */
! #endif
! #ifndef APMXW
! #define APMXW 128     /* (essai apmmix) part de la moyenne d'avant, sur 256 */
! #endif
! #ifndef APMXSH
! #define APMXSH MIDSH  /* (essai apmmix) vitesse du petit mélangeur */
! #endif
! #ifndef MIDSH
! #define MIDSH 17
! #endif
! #ifndef FLSH
! #define FLSH 15
! #endif
! #ifndef OLSNUD
! #define OLSNUD 6
! #endif
! #ifndef OFFW
! #define OFFW 1024
! #endif
! #ifndef DETSH
! #define DETSH 0
! #endif
! #ifndef APMN
! #define APMN 1023
! #endif
! #ifndef NCAP
! #define NCAP 255
! #endif
! enum { ICDMAX = 4095, ICNPMAX = 320, ICNCTX = 64, ICNIN = 1408, ICNLN = 20, ICNLM = 3, ICBBITS = 20, ICBBITS2 = 22, ICTBITS = 20, ICMTB = 20, ICNMX = 17, ICNCTX2 = 62 };
! typedef struct { ich p; icb n; icb c; } icslot;
! typedef struct { ich chk; ich pad; icslot s[15]; } icbucket;
! typedef struct { ici *w; short *ws; icw *cnt; ici n, nsets, sh, lr, boa, zm; } icmixer;   /* (c55) zm : zone morte (-1 : aucune) */
! typedef struct { ici *t; } icapm;
! struct icaide;
!
! #define ICOLSN 32
! #define ICOLSS 8
! #define ICOI(e, i) ((e)->transp == 0 ? (i) : (e)->transp == 1 ? ((i) % (e)->W) * (e)->H + (i) / (e)->W : ((i) % (e)->W) * (e)->H + ((e)->H - 1 - (i) / (e)->W))   /* (c64) place dans upx du pixel i codé ; (c65) 2 : quart de tour à gauche */
! typedef struct { icq A[ICOLSN * ICOLSN]; icq b[ICOLSN]; icq w[ICOLSN]; ici x[ICOLSN]; ici base, ok; icq sn, npos; } icols;   /* (c49) sn : somme d'avance du pixel npos - 1 (0 : aucun) */
! icq icisqrt64(icq v) {   /* partie entière de la racine carrée (v >= 0) */
!   icq r = 0, b = (icq)1 << 62;
!   while (b > v) b >>= 2;
!   while (b) { if (v >= r + b) { v -= r + b; r = (r >> 1) + b; } else r >>= 1; b >>= 2; }
!   return r;
! }
! /* (A + nu I) w = b, w en 1/65536 (borné) ; renvoie 0 si le système ne se résout pas (on garde l'ancien w) */
! ici icols_resout(icols *o, ici n, icq nu) {
!   icq L[ICOLSN * ICOLSN], y[ICOLSN], w[ICOLSN]; ici i, j, k;
!   for (j = 0; j < n; j++) {
!     icq d = (o->A[j * ICOLSN + j] + nu) << 20;
!     for (k = 0; k < j; k++) d -= L[j * ICOLSN + k] * L[j * ICOLSN + k];
!     if (d <= 0) return 0;
!     L[j * ICOLSN + j] = icisqrt64(d);
!     if (L[j * ICOLSN + j] == 0) return 0;
!     for (i = j + 1; i < n; i++) {
!       icq s = o->A[i * ICOLSN + j] << 20;
!       for (k = 0; k < j; k++) s -= L[i * ICOLSN + k] * L[j * ICOLSN + k];
!       L[i * ICOLSN + j] = s / L[j * ICOLSN + j];
!     }
!   }
!   for (i = 0; i < n; i++) { icq s = o->b[i] << 20; for (k = 0; k < i; k++) s -= L[i * ICOLSN + k] * y[k]; y[i] = s / L[i * ICOLSN + i]; }
!   for (i = n - 1; i >= 0; i--) {
!     icq s = y[i] << 16; for (k = i + 1; k < n; k++) s -= L[k * ICOLSN + i] * w[k];
!     s /= L[i * ICOLSN + i]; if (s > ((icq)1 << 24)) s = (icq)1 << 24; if (s < -((icq)1 << 24)) s = -((icq)1 << 24); w[i] = s;
!   }
!   for (i = 0; i < n; i++) o->w[i] = w[i];
!   return 1;
! }
! static const ici ICOLS_NB[ICOLSS] = {32, 12, 15, 10, 14, 8, 18, 18}, ICOLS_SH[ICOLSS] = {6, 3, 3, 2, 3, 2, 7, 10};
! static const ici ICOLS_OFF[ICOLSS][32][2] = {
!   {{6, 0}, {5, 0}, {4, 0}, {3, 0}, {2, 0}, {1, 0}, {4, 1}, {3, 1}, {2, 1}, {1, 1}, {0, 1}, {-1, 1}, {-2, 1}, {-3, 1}, {-4, 1}, {3, 2}, {2, 2}, {1, 2}, {0, 2}, {-1, 2}, {-2, 2}, {-3, 2}, {2, 3}, {1, 3}, {0, 3}, {-1, 3}, {-2, 3}, {1, 4}, {0, 4}, {-1, 4}, {0, 5}, {0, 6}},
!   {{3, 0}, {2, 0}, {1, 0}, {2, 1}, {1, 1}, {0, 1}, {-1, 1}, {-2, 1}, {1, 2}, {0, 2}, {-1, 2}, {0, 3}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{0, 1}, {-1, 1}, {-2, 1}, {-3, 1}, {-4, 1}, {0, 2}, {-1, 2}, {-2, 2}, {-3, 2}, {0, 3}, {-1, 3}, {-2, 3}, {0, 4}, {-1, 4}, {0, 5}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{0, 1}, {-1, 1}, {-2, 1}, {-3, 1}, {0, 2}, {-1, 2}, {-2, 2}, {0, 3}, {-1, 3}, {0, 4}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{4, 0}, {3, 0}, {2, 0}, {1, 0}, {3, 1}, {2, 1}, {1, 1}, {0, 1}, {2, 2}, {1, 2}, {0, 2}, {1, 3}, {0, 3}, {0, 4}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{3, 0}, {2, 0}, {1, 0}, {0, 3}, {0, 2}, {0, 1}, {99, 0}, {98, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{1, 0}, {0, 1}, {1, 1}, {-1, 1}, {2, 0}, {0, 2}, {99, 0}, {201, 0}, {200, 1}, {201, 1}, {199, 1}, {202, 0}, {200, 2}, {98, 0}, {301, 0}, {300, 1}, {301, 1}, {299, 1}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}},
!   {{1, 0}, {0, 1}, {1, 1}, {-1, 1}, {2, 0}, {0, 2}, {99, 0}, {201, 0}, {200, 1}, {201, 1}, {199, 1}, {202, 0}, {200, 2}, {98, 0}, {301, 0}, {300, 1}, {301, 1}, {299, 1}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}}};
!
! struct icetat {
!   ici hshl;                           /* (c57) total auquel les histogrammes des prédicteurs sont divisés par 2 */
!   void *duo; ici drole, dctx, dxa, dxb, dset, dpm; icq dt; ici dw[33 * 16 * 3];   /* (c57) duo : bloc commun, rôle (1 = esclave), contexte du bit, mélangeur du maître */
!   icq dwa, dwv, dt0, dlg;   /* (bêta 10.6) le maître : cycles d'attente de l'esclave, de la voix, début, attentes longues (esclave | voix << 32) */
!   icq dspin, dts, dlga, dlgv;   /* (bêta 10.7) attente active demandée (cycles, 0 : comme avant), début de l'attente en cours ; cycles des attentes longues (esclave, voix) */
!   icq gwp, gwo, gwa, dgt, dgn, dgp, dgo, dga, dwp, dwo, dlast;   /* (bêta 10.8) attentes depuis le dernier bit (réserve, moindres carrés, esclave + voix) ; arrêts de plus de 0,6 ms : temps, nombre, et ces attentes pendant eux ; totaux (réserve, moindres carrés) ; heure du dernier bit */
!   /* image */
!   ici W, H, NC, kA, kG, ord[4], tr, off[2], prof; icb *px, *upx;     /* px : copie dans l'ordre de codage (A, G, R, B) ; upx : pixels du programme */
!   /* tables */
!   ici SQ[2 * ICDMAX + 1], STR[4096], COUT[4097], RATE[256], DT[1024]; icq INV2[256]; icb R32[ICNPMAX], R48[ICNPMAX]; ici RUN[128];
!   /* mémoires */
!   icbucket *BK; icslot *T; ich *rmA, *rmB, *rmC; icw *MT2; icb *perr; ich *ploss; icb *pflag; short *pxv; ici vue2;   /* (c66) la 2e vue (1 : oui) et ses valeurs */ icq md2, md1, md3; ici rl, hpa;   /* (c68) hpa : l'a priori des histogrammes des écarts (1 ou 4) ; (c67) rl : les longues répétitions ; md : le déplacement de la dernière copie longue (2D, 1D, colonne) */
!   icbucket SCR[128]; ici scri;   /* (v3, essai adm) cases de brouillon */
!   icmixer mx[ICNMX], mf, mf2, mf3, mfl, mm[ICNMX], mc; icapm a1, a2, a5, a6, afl, acal, a7; ici ia7, w7;   /* (essai apmm) */ icapm a9; ici ia9, w9, apx_tout;   /* (essai apmx2) */ icmixer ma; ici xa[9], pmx, sma;   /* (essai apmmix) */ icapm a10; ici ia10, w10;   /* (essai nnmix) */ ici *smst, SMR[1024];   /* (essai etat) */
!   icq nlw[ICNLM][4][ICNLN] __attribute__((aligned(64)));   /* (c73) de nlw à ojobk : écrits par le fil de préparation quand il y en a un, donc sur leurs propres lignes de cache */
!   icols ols[ICOLSS][4];
!   icq bsx[4][16], bsy[4][16]; ici bmx[4], bmy[4];   /* (c56, essai blocs3) frontières des blocs */
!   icq ojob, ojobk[4];                 /* (v3, essai olsfil) envois aux fils des moindres carrés ; (c73) rangés ici */
!   /* état */
!   ici mlen __attribute__((aligned(64))), mact, runW; icq mpos;
!   /* (c59) correspondances des flux 6 et 7 : 1D (MT1), colonne (MT3), approchée lointaine (MT4), copies tournées (MTR,
!      place + 1 et transformation << 29) ; mcb : bits de leurs tables ; mcs : confiance apprise [2D, 1D, colonne,
!      approchée, tournée][classe][couleur][bit] ; mrb : bits de la table des copies tournées (7 clés par place) */
!   icw *MT1, *MT3, *MT4, *MTR, m1h, m3h, m4h; icq m1pos, m3pos, m4pos, m6pos; ici m1len, m1act, m3len, m3act, m4q, m6o, m6len, m6act, mcb, mrb;
!   icslot mcs[5][16][4][8];
!   ici msk, lrs, ext; unsigned long long pskip;   /* (c54) ext : Extrême */
!     /* (v3, essai pmask) masque des contextes ignorés (profil 0) */
!   ici bbits, tbits, mtb;              /* tailles des tables (selon la taille de l'image) */
!   ici ver, nctx, nmx, nols, transp;   /* (c64) moindres carrés : 6 ou 8 ; image transposée */                 /* (v11.6) version du flux (1 ou 2), nombre de contextes hachés, de mélangeurs */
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
!   void *nnl, *nnmem; short *nnm; ici nnin, nnon;   /* (c63, nnerr) nnm : moyennes prévues par le réseau (x 8) */   /* (c62) nnon : le réseau sert */          /* (c61) le réseau appris en ligne (0 : aucun), sa mémoire, l'entrée du bit en cours */
!   const icb *attendu;                 /* (v12.6) relecture de vérification : les pixels d'origine (ordre du programme), 0 sinon */
!   struct icaide *ofil;                /* (v3, essai olsfil) moindres carrés sur un autre cœur (0 : non) */
!   struct icpool *pool;                /* (v3, essai par) les fils qui se partagent chaque bit (0 : aucun) */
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
!   icq ojob; char q1[56]; icq ofait; char q2[56]; ici mode, jk[8], jv[8]; icq tols; icq jp[8]; ici pre;
!   char q3[64]; icq ofait2; char q4[56]; ici nfo, roles; icq tols2;   /* (c50) 2e fil des moindres carrés : ses travaux faits, nombre de fils (1 ou 2), rangs pris, son temps */   /* (v3, essai olsfil) envois, faits, file */
! };
!
! /* ---------- (v3, essai par) le travail de chaque bit partagé entre plusieurs fils (MÊMES OCTETS) ---------- */
! #define ICGMAX 16
! #ifndef ICPREFCMAX
! #define ICPREFCMAX 8                 /* (c51) préchargement des paquets du demi-octet bas : parts de 8 contextes au plus */
! #endif
! #define ICPA 15                      /* (c51) sommes partielles dans la 1re ligne (avec le numéro d'étape sur 32 bits) */
! struct icjr {                        /* (c78) de quoi défaire une mise à jour faite sur un bit deviné : les cases, états et APM des contextes d'un groupe, les bornes de ses histogrammes, les repères du bit en cours */
!   icslot *s[ICNCTX]; icslot sv[ICNCTX]; ici cci[ICNCTX], ccw[ICNCTX], smi[ICNCTX], smv[ICNCTX], apm[ICNCTX][2];
!   ici hlo[3 * ICNPMAX + 8] __attribute__((aligned(32))), hGlo[3 * ICNPMAX + 8] __attribute__((aligned(32))), hGhi[3 * ICNPMAX + 8] __attribute__((aligned(32))), hGm[3 * ICNPMAX + 8] __attribute__((aligned(32)));
! };
! struct icgrp {                       /* un groupe : un fil (le 0 : le fil principal) */
!   icw fait; ici part[ICPA];         /* 1re ligne : dernière étape finie (modulo 2^32), sommes 0 à 14 (modulo 2^32) */
!   icw fait2; ici part2[ICNMX - ICPA]; ici pad2; icq dur; icq t0w; char r1[64 - 4 * (ICNMX - ICPA) - 24];   /* (c52) t0w : heure de prise de sa dernière étape */   /* (c51) 2e ligne : le même numéro, sommes 15 et 16 ; (c50) durée de sa dernière étape */
!   ici cA, cB, qA[4], qB[4], nh[4], off[4], len[4];   /* contextes, prédicteurs (par couleur), place des entrées */
!   ici setb[3][ICNMX];               /* (c74) les jeux de poids : du bit qui attend la mise à jour de ses poids (tampon bi), et l'autre */
!   ici bi, laf, dfb; icw dfm;        /* (c74) tampon en cours ; 1 : les entrées du bit suivant sont déjà dans l'autre tampon (et les cases à jour) ; poids remis à après les sommes : tampon, masque des mélangeurs */
!   icq tTrav;                        /* (mesure) cycles passés à travailler (écrit par le fil du groupe) */
!   icq tph[5], tq;                   /* (c70, mesure) ses cycles phase par phase : mise à jour, histogrammes et paquets, contextes, entrées des histogrammes, sommes ; tq : repère (0 : pas de mesure) */
!   icbucket *bk[ICNCTX]; icslot *s[ICNCTX]; ici cci[ICNCTX], ccw[ICNCTX]; icw hbv[ICNCTX]; ici smi[ICNCTX];   /* (essai etat) */
!   ich *hu[3 * ICNPMAX + 8];
!   ici hlo[3 * ICNPMAX + 8] __attribute__((aligned(32))), hT[3 * ICNPMAX + 8] __attribute__((aligned(32))), hGlo[3 * ICNPMAX + 8] __attribute__((aligned(32)));
!   ici hGhi[3 * ICNPMAX + 8] __attribute__((aligned(32))), hGm[3 * ICNPMAX + 8] __attribute__((aligned(32))), hS[3 * ICNPMAX + 8] __attribute__((aligned(32)));
!   ici hA[3 * ICNPMAX + 8] __attribute__((aligned(32))), hI[3 * ICNPMAX + 8] __attribute__((aligned(32)));
!   short xb[3][ICNIN] __attribute__((aligned(64)));   /* (c74) deux tampons d'entrées */
!   /* (c76) relecture : les entrées du bit suivant pour les deux valeurs du bit en cours */
!   icq spn, spr;                        /* (mesure) étapes où elles ont servi ; où elles ont été refusées (ne doit pas arriver) */
!   ici spv, spj, spc; icw spd[2];       /* 1 : prêtes ; pour le bit spj, préfixe spc avant le bit en cours ; spd[b] : mélangeurs dont la somme est déjà faite */
!   ici spt[2][ICNMX + 3], sps[2][ICNMX];   /* ces sommes ; les jeux */
!   icslot *spS[2][ICNCTX]; ici spcci[2][ICNCTX], spccw[2][ICNCTX], spsmi[2][ICNCTX];
!   ici sphG[2][3 * ICNPMAX + 8] __attribute__((aligned(32))), sphl[3 * ICNPMAX + 8] __attribute__((aligned(32)));
!   short spx[2][ICNIN] __attribute__((aligned(64)));
!   icbucket scr[2][ICNCTX] __attribute__((aligned(64)));
!   /* (c78) relecture : jr[jx] : l'état d'avant l'étape partie sur un pari (jbi : son tampon, jk : sa couleur, jwm et jw : ses lignes de poids changées) ;
!      jr[jx ^ 1] : l'état d'avant l'avance locale (avf : faite, pour le bit avj supposé valoir avb après le préfixe avc ; avt : ses 17 sommes) */
!   ici jx, jbi, jk, jpf; icw jwm; ici avf, avb, avj, avc, avn, avt[ICNMX + 3];   /* jpf : la dernière étape faite est partie sur un pari ; avn : le tampon d'entrées de l'avance */
!   struct icjr jr[2];
!   short jw[ICNMX][ICNIN] __attribute__((aligned(64)));
!   icq nnfait __attribute__((aligned(64)));   /* (c61) dernière étape d'apprentissage faite par ce fil */   /* cases de brouillon de ses contextes (bits 7 à 4, 3 à 0) */
! } __attribute__((aligned(64)));
! struct icetape {                     /* une étape : UNE ligne de cache (2 places : la publiée et la suivante) */
!   icq seq;                          /* numéro de l'étape (écrit en dernier) */
!   short e16[ICNMX];                 /* erreurs des 17 grands mélangeurs (après le bit jf) */
!   icb sorte, jf, bit, solo, cti; signed char jn; ich c0n;   /* sorte 1 : début de couleur ; 2 : après le bit jf */
!   icb pari;                         /* (c78) relecture : bit 0 : étape partie sur un pari (le bit n'est pas encore décodé : garder de quoi la défaire) ; bit 1 : défaire d'abord l'étape d'avant (pari perdu) */
!   icb la, bn;                       /* (c74) la bit 0 : l'étape suivante n'est pas « seul » (le report des poids est permis) ; bit 1 : compression, la valeur du bit jn est bn (entrées d'avance) */
! } __attribute__((aligned(64)));
! struct icentete {                    /* une couleur (2 places) */
!   ici k, npred, qL, qa, flst, best, eb, dirq, x, y, o1, o2, pv[4], mv, mlen, qLh;
!   ici mv1, m1l, mv3, m3l, mv4, m4q, mv6, m6l;   /* (c59) valeurs prévues et longueurs des correspondances */
!   short mcx[5][8];                  /* (c74) confiances des 5 correspondances pour chaque bit (étirées), lues par le fil principal au début de la couleur */   /* (c56) qLh : cas du 2e jeu d'histogrammes */
!   icw hc[ICNCTX];
!   icb pred[ICNPMAX + 1], ea[ICNPMAX + 1], sq[ICNPMAX + 1];
!   ici dir[12]; ici v2a, v2b;   /* (c66) les prédicteurs de la 2e vue : un seul histogramme */
! } __attribute__((aligned(64)));
! #define ICPRN 32                     /* (c73) places de l'anneau des couleurs préparées d'avance */
! struct icpre {                       /* (c73) une couleur préparée d'avance : ce qui ne dépend que des pixels */
!   ici npred, nplan, best, v2a, v2b, bfx, bfy, r0;
!   icb pred[ICNPMAX + 32], ea[ICNPMAX + 32], sq[ICNPMAX + 32];   /* comme dans l'en-tête : prédictions, erreurs moyennes et écarts bornés à 31 */
! } __attribute__((aligned(64)));
! struct icprep {                      /* (c73) chaque compteur sur sa ligne de cache */
!   icq mode; char r0[56];            /* 1 : le dernier fil de la réserve prépare d'avance (fixé avant pret) */
!   icq etat; char r1[56];            /* écrit par le fil principal : 0 attendre, 1 préparer (les pixels sont prêts), 2 arrêter */
!   icq pris; char r2[56];            /* couleurs prises par le fil principal (publié toutes les 8) */
!   icq fait, arrete, tTrav, tOls, tAtt; char r3[24];   /* écrits par le fil de préparation : couleurs prêtes ; 1 quand il a fini ; ses cycles de travail, d'attente des moindres carrés, d'attente d'une place */
!   struct icpre r[ICPRN];
! } __attribute__((aligned(64)));
! /* (c79) une aide de préparation (relecture) : un fil de la réserve qui fait une part de la préparation d'une couleur pendant que le fil
!    principal fait le reste. jn : numéro du travail, écrit en dernier par le fil principal ; rn : numéro du dernier travail fini ; rnT : de la
!    dernière recherche des places finie. Le fil principal n'écrit un travail que quand rn == jn. Chaque sens sur ses lignes de cache.
!    jsorte : 1 la recherche des places (16 : seulement sa 1re moitié, puis la réunir à la 2e moitié faite par l'autre aide, travail jw) ;
!    2 la 2e vue ; 4 les filtres et moindres carrés ; 8 la 2e moitié de la recherche des places. */
! struct icpaide {
!   icq jn __attribute__((aligned(64))); icq jpi, jw; ici jsorte, jx, jy, jk;
!   icq rnT __attribute__((aligned(64))); ici tmn, tms[8]; icq tmc[8];
!   icq rn __attribute__((aligned(64))); icq tols, tTrav; ici nv2, np2, nln, nlbase, nsp, sp[16], nlu[ICNLN];
!   ici pv2[ICNPMAX] __attribute__((aligned(64))), sv2[ICNPMAX];
!   /* (c81) les aides d'avance : sq : les sommes partielles des filtres et des moindres carrés (sans les termes de la couleur d'avant) ;
!      tsad, twb : pour chaque place de la fenêtre, dans l'ordre de la recherche, son écart sans le terme de la dernière couleur du pixel de
!      gauche (0x7FFF : place hors jeu) et l'octet de ce terme */
!   icq sq[16] __attribute__((aligned(64))); ich tsad[576] __attribute__((aligned(64))); icb twb[576];
! };
! /* (c80) la préparation en deux temps (relecture). icqa : la part d'une couleur qui ne dépend pas de la couleur d'avant, calculée par le fil
!    principal pendant qu'il attend les autres au début de la couleur d'avant : voisins, prédicteurs du plan, ceux du plan de la 2e vue (np2 ;
!    -1 : pas de 2e vue), erreurs moyennes et poids du prédicteur pondéré (npg : le nombre de prédicteurs supposé, celui de la même couleur
!    au pixel codé d'avant ; -1 : pas faits ; un poids = whi ? 2^32 : wlo). pi, k : la couleur préparée (pi = -1 : aucune).
!    icmj : les mises à jour d'une couleur, remises à l'attente du début de la couleur suivante (att : il y en a une). */
! struct icqa { icq pi, sw; ici k, nplan, np2, npg, best, nb[16];
!   ici pred[ICNPMAX] __attribute__((aligned(64))), spr[ICNPMAX], pv2[ICNPMAX], sv2[ICNPMAX], eavg[ICNPMAX]; icw wlo[ICNPMAX], whi[ICNPMAX]; };
! struct icmj { icq pi, ri; ici att, x, y, k, v, npred, nln, nlbase, Wv, Nv, nlu[ICNLN]; ici pred[ICNPMAX] __attribute__((aligned(64))); };
! struct icpool {
!   icq pret; char r1[56];            /* 0 : pas encore ; 1 : en marche ; 2 : fin */
!   /* fixé pour tout le calcul (lu par tous les fils) */
!   struct icetat *e; icbucket *BK; ich *rmA, *rmB, *rmC; short *ws[ICNMX]; icapm acal; unsigned long long pskip; ici ng, simd, bbits, prof, rn, W, cum[ICGMAX + 1]; icq spinc; ici lay, sk[ICNMX]; ici gsp, g0v, sansla, veutg, deux, partr, xst, nopref, chr, nha, an;   /* (c74) gsp : le groupe qui a les entrées « du fil principal » (0 : lui) ; g0v : le groupe 0 est vide ; sansla : ni report ni entrées d'avance */
!   /* écrit par le fil principal seulement (sur d'autres lignes) */
!   icq go __attribute__((aligned(64))); icq ncoul; icw gen; ici nprev, npk[4], pp; icq tAtt, tG0, nSolo, tPrep, tSer, tApres, tOls; icq tpub, tdone, xpar[9], xser[9], xwm[9], xcnt[9]; ici typ;   /* (c77) chr : l'horloge est lue (des mesures sont demandées) */ icq xpk[9], xpm[9], xpa[9], xdl[9], xpw[ICGMAX]; icq xsec[17], tsec, xat[9]; icq xq[6], tq9;   /* (c76, mesure) */ icq pvvu, tpv;   /* (c73) couleurs préparées déjà vues ; attente d'une couleur préparée */   /* (c70) préparation partie par partie, attente par étape */   /* (c52) mesures de l'échange ; sans préchargement */   /* (mesure) attente et travail du fil principal, étapes solo */ icw prev[ICNCTX + 8], tk[1024], tg[1024];   /* (c51) prev complété par ICHVIDE (tk, tg : plus utilisés) */
!   /* (c78) le pari et l'avance locale (relecture ; fil principal seulement) : pok : possibles ; pmode, amode : réglages demandés (b[14] bits 36 à 38, 39 et 40) ;
!      pcur, acur : réglages gardés ; pses, avl : ceux de la tranche en cours ; pess : rang de l'essai en cours (-1 : aucun) ; ptc : heure du début de la tranche ;
!      pacc, pmax : cycles des essais par réglage (somme, pire tranche) ; pnex : tranches servies par réglage du pari ; pnav : tranches avec l'avance ;
!      npe, npr : étapes parties sur un pari, perdues.
!      (c78) xst, nopref et chr sont rangés plus haut, avec ce qui ne change pas pendant le calcul : tous les fils les lisent, et la ligne de typ est écrite à chaque bit pendant les mesures */
!   ici pok, pmode, pcur, pses, amode, acur, avl, pess; icq ptc, pacc[4], pmax[4], pnex[4], npe, npr, pnav;
!   /* (c79) les aides de préparation (relecture) : nha (plus haut) : combien de fils de la réserve le sont (0 ou 2 : rangs 1 et 2) ; aok : elles
!      peuvent servir (pas avec le réseau) ; hmode : b[14] bits 41 et 42 (0 réglage automatique, 1 jamais, 2 toujours) ; hcur : réglage gardé ;
!      aon : celui de la tranche en cours ; pdim : dimension de l'essai en cours ; ause : ce qui est en route pour la couleur que le fil principal
!      prépare (1 la recherche des places, 2 la 2e vue, 4 les filtres et moindres carrés) ; ajpi, ajv0 : le pixel dont la recherche est lancée
!      d'avance, avec la 2e vue de sa première couleur ; najT, najV, najS : résultats pris ; tAj : attente du fil principal ; pnai : tranches
!      avec les aides ; xta, xtn : cycles et nombre des tranches d'essai, par dimension et par réglage */
!   /* (c80) la préparation en deux temps : dok : permise (relecture, b[14] bits 43 et 44 pas à 1) ; dph : en service (pas en duo, pas avec le
!      réseau, au moins 2 couleurs) ; qnp : le nombre de prédicteurs de chaque couleur au dernier pixel codé ; nqa : parts préparées d'avance ;
!      nqp : prises ; nqe : prises avec les erreurs moyennes ; nmj : mises à jour remises ; tqa : temps passé à tout cela pendant l'attente ;
!      tAjk : l'attente des aides, par sorte (places, 2e vue, filtres) */
!   ici dok, dph, dmode, qnp[4]; icq nqa, nqp, nqe, nmj, tqa, tAjk[3]; struct icqa qa; struct icmj mj;
!   /* (c81) les aides d'avance (an, plus haut : permises, b[14] bit 45 à 0) : ajsp, ajsk : le pixel et la couleur dont les filtres sont lancés
!      d'avance (-1 : aucun) ; ajtp : le pixel dont les écarts des places sont lancés d'avance ; ajt2 : la recherche attendue (ajpi) est celle-là ;
!      najS2, najT2 : résultats pris. ause : 8 = filtres d'avance, 16 = places d'avance */
!   ici ajsk, ajt2; icq ajsp, ajtp, najS2, najT2;
!   ici aok, aon, hmode, hcur, pdim, ause, ajv0, pxvf; icq ajpi, najT, najV, najS, tAj, pnai, xta[3][4], xtn[3][4];   /* pxvf : la 2e vue de la couleur est déjà écrite (icpx_maj ne la récrit pas : une aide la lit) */
!   ich htamp[4096]; ich hgen; ici ncix, cix[ICNCTX];   /* (c54) table à tampons des heurts ; les contextes non ignorés */
!   struct icetape et[2]; struct icentete ct[2];
!   struct icgrp g[ICGMAX];
!   icq nnjob __attribute__((aligned(64)));   /* (c61) étapes d'apprentissage du réseau publiées */
!   struct icprep pv;                 /* (c73) la préparation d'avance */
!   struct icpaide pa[2];             /* (c79) les aides de préparation (relecture) */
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
!   for (n = 0; n < 256; n++) e->RATE[n] = 655360 / (10 * n + 16);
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
! inline __attribute__((always_inline)) ici icring(ici a) { a &= 255; return a > 128 ? 256 - a : a; }   /* (v3, essai ring) */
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
! inline __attribute__((always_inline)) icbucket *icbuck(struct icetat *e, icw h, icw h2) {
!   icbucket *b = &e->BK[h >> (32 - e->bbits)]; ich c = (ich)(h2 >> 16); ici i;   /* (v3, essai chk2) */
!   if (e->ver >= 2) {                   /* (v11.6) deux places voisines ; sinon on remplace la moins vue */
!     b = &e->BK[(h >> (32 - e->bbits)) & ~(icw)(NWAY - 1)];   /* (v3, essai assoc) NWAY places voisines */
!     if (c == 0) c = 1;
!     { ici w, wm = 0; for (w = 0; w < NWAY; w++) if (b[w].chk == c) { if (b[w].pad < ADMC) b[w].pad++; return &b[w]; }   /* (v3, essai adm) */
!       for (w = 1; w < NWAY; w++) if (b[w].pad < b[wm].pad || (b[w].pad == b[wm].pad && b[w].s[0].n < b[wm].s[0].n)) wm = w;
!       if (b[wm].pad) { b[wm].pad--; b = &e->SCR[e->scri++ & 127]; c = 0; }
!       else b += wm; }
!     { icw *u = (icw *)b->s; b->chk = c; for (i = 0; i < 15; i++) u[i] = 32768u; }
!     return b;
!   }
!   if (b->chk != c) { icw *u = (icw *)b->s; b->chk = c; for (i = 0; i < 15; i++) u[i] = 32768u; }   /* p = 32768, n = 0, c = 0 */
!   return b;
! }
! inline __attribute__((always_inline)) icbucket *icscr(struct icetat *e) {   /* (v3, essai skip0) case de brouillon neuve */
!   icbucket *b = &e->SCR[e->scri++ & 127]; icw *u = (icw *)b->s; ici i; b->chk = 0; for (i = 0; i < 15; i++) u[i] = 32768u; return b;
! }
! inline __attribute__((always_inline)) icslot *icslotT(struct icetat *e, icw h) {
!   icslot *s = &e->T[h >> (32 - e->tbits)]; icb c = (icb)(h & 255);
!   if (s->c != c) { s->c = c; s->p = 32768; s->n = 0; }
!   return s;
! }
! /* (essai etat) états d'historique de bits : [état][bit] -> état suivant ; [état][2], [état][3] : comptes de 0 et de 1
!    (table d'états de paq8px, GPL, sans le pas au hasard) */
! static const icb ICNEX[256][4] = {
!   {1, 2, 0, 0}, {3, 5, 1, 0}, {4, 6, 0, 1}, {7, 10, 2, 0}, {8, 12, 1, 1}, {9, 13, 1, 1}, {11, 14, 0, 2}, {15, 19, 3, 0},
!   {16, 23, 2, 1}, {17, 24, 2, 1}, {18, 25, 2, 1}, {20, 27, 1, 2}, {21, 28, 1, 2}, {22, 29, 1, 2}, {26, 30, 0, 3}, {31, 33, 4, 0},
!   {32, 35, 3, 1}, {32, 35, 3, 1}, {32, 35, 3, 1}, {32, 35, 3, 1}, {34, 37, 2, 2}, {34, 37, 2, 2}, {34, 37, 2, 2}, {34, 37, 2, 2},
!   {34, 37, 2, 2}, {34, 37, 2, 2}, {36, 39, 1, 3}, {36, 39, 1, 3}, {36, 39, 1, 3}, {36, 39, 1, 3}, {38, 40, 0, 4}, {41, 43, 5, 0},
!   {42, 45, 4, 1}, {42, 45, 4, 1}, {44, 47, 3, 2}, {44, 47, 3, 2}, {46, 49, 2, 3}, {46, 49, 2, 3}, {48, 51, 1, 4}, {48, 51, 1, 4},
!   {50, 52, 0, 5}, {53, 43, 6, 0}, {54, 57, 5, 1}, {54, 57, 5, 1}, {56, 59, 4, 2}, {56, 59, 4, 2}, {58, 61, 3, 3}, {58, 61, 3, 3},
!   {60, 63, 2, 4}, {60, 63, 2, 4}, {62, 65, 1, 5}, {62, 65, 1, 5}, {50, 66, 0, 6}, {67, 55, 7, 0}, {68, 57, 6, 1}, {68, 57, 6, 1},
!   {70, 73, 5, 2}, {70, 73, 5, 2}, {72, 75, 4, 3}, {72, 75, 4, 3}, {74, 77, 3, 4}, {74, 77, 3, 4}, {76, 79, 2, 5}, {76, 79, 2, 5},
!   {62, 81, 1, 6}, {62, 81, 1, 6}, {64, 82, 0, 7}, {83, 69, 8, 0}, {84, 71, 7, 1}, {84, 71, 7, 1}, {86, 73, 6, 2}, {86, 73, 6, 2},
!   {44, 59, 5, 3}, {44, 59, 5, 3}, {58, 61, 4, 4}, {58, 61, 4, 4}, {60, 49, 3, 5}, {60, 49, 3, 5}, {76, 89, 2, 6}, {76, 89, 2, 6},
!   {78, 91, 1, 7}, {78, 91, 1, 7}, {80, 92, 0, 8}, {93, 69, 9, 0}, {94, 87, 8, 1}, {94, 87, 8, 1}, {96, 45, 7, 2}, {96, 45, 7, 2},
!   {48, 99, 2, 7}, {48, 99, 2, 7}, {88, 101, 1, 8}, {88, 101, 1, 8}, {80, 102, 0, 9}, {103, 69, 10, 0}, {104, 87, 9, 1}, {104, 87, 9, 1},
!   {106, 57, 8, 2}, {106, 57, 8, 2}, {62, 109, 2, 8}, {62, 109, 2, 8}, {88, 111, 1, 9}, {88, 111, 1, 9}, {80, 112, 0, 10}, {113, 85, 11, 0},
!   {114, 87, 10, 1}, {114, 87, 10, 1}, {116, 57, 9, 2}, {116, 57, 9, 2}, {62, 119, 2, 9}, {62, 119, 2, 9}, {88, 121, 1, 10}, {88, 121, 1, 10},
!   {90, 122, 0, 11}, {123, 85, 12, 0}, {124, 97, 11, 1}, {124, 97, 11, 1}, {126, 57, 10, 2}, {126, 57, 10, 2}, {62, 129, 2, 10}, {62, 129, 2, 10},
!   {98, 131, 1, 11}, {98, 131, 1, 11}, {90, 132, 0, 12}, {133, 85, 13, 0}, {134, 97, 12, 1}, {134, 97, 12, 1}, {136, 57, 11, 2}, {136, 57, 11, 2},
!   {62, 139, 2, 11}, {62, 139, 2, 11}, {98, 141, 1, 12}, {98, 141, 1, 12}, {90, 142, 0, 13}, {143, 95, 14, 0}, {144, 97, 13, 1}, {144, 97, 13, 1},
!   {68, 57, 12, 2}, {68, 57, 12, 2}, {62, 81, 2, 12}, {62, 81, 2, 12}, {98, 147, 1, 13}, {98, 147, 1, 13}, {100, 148, 0, 14}, {149, 95, 15, 0},
!   {150, 107, 14, 1}, {150, 107, 14, 1}, {108, 151, 1, 14}, {108, 151, 1, 14}, {100, 152, 0, 15}, {153, 95, 16, 0}, {154, 69, 15, 1}, {80, 155, 1, 15},
!   {100, 156, 0, 16}, {157, 95, 17, 0}, {158, 69, 16, 1}, {80, 159, 1, 16}, {100, 160, 0, 17}, {161, 95, 18, 0}, {162, 69, 17, 1}, {80, 163, 1, 17},
!   {100, 164, 0, 18}, {165, 95, 19, 0}, {166, 69, 18, 1}, {80, 167, 1, 18}, {100, 168, 0, 19}, {169, 95, 20, 0}, {170, 69, 19, 1}, {80, 171, 1, 19},
!   {100, 172, 0, 20}, {173, 95, 21, 0}, {174, 69, 20, 1}, {80, 175, 1, 20}, {100, 176, 0, 21}, {177, 95, 22, 0}, {178, 69, 21, 1}, {80, 179, 1, 21},
!   {100, 180, 0, 22}, {181, 95, 23, 0}, {182, 69, 22, 1}, {80, 183, 1, 22}, {100, 184, 0, 23}, {185, 95, 24, 0}, {186, 69, 23, 1}, {80, 187, 1, 23},
!   {100, 188, 0, 24}, {189, 95, 25, 0}, {190, 69, 24, 1}, {80, 191, 1, 24}, {100, 192, 0, 25}, {193, 95, 26, 0}, {194, 69, 25, 1}, {80, 195, 1, 25},
!   {100, 196, 0, 26}, {197, 95, 27, 0}, {198, 69, 26, 1}, {80, 199, 1, 26}, {100, 200, 0, 27}, {201, 95, 28, 0}, {202, 69, 27, 1}, {80, 203, 1, 27},
!   {100, 204, 0, 28}, {205, 95, 29, 0}, {206, 69, 28, 1}, {80, 207, 1, 28}, {100, 208, 0, 29}, {209, 95, 30, 0}, {210, 69, 29, 1}, {80, 211, 1, 29},
!   {100, 212, 0, 30}, {213, 95, 31, 0}, {214, 69, 30, 1}, {80, 215, 1, 30}, {100, 216, 0, 31}, {217, 95, 32, 0}, {218, 69, 31, 1}, {80, 219, 1, 31},
!   {100, 220, 0, 32}, {221, 95, 33, 0}, {222, 69, 32, 1}, {80, 223, 1, 32}, {100, 224, 0, 33}, {225, 95, 34, 0}, {226, 69, 33, 1}, {80, 227, 1, 33},
!   {100, 228, 0, 34}, {229, 95, 35, 0}, {230, 69, 34, 1}, {80, 231, 1, 34}, {100, 232, 0, 35}, {233, 95, 36, 0}, {234, 69, 35, 1}, {80, 235, 1, 35},
!   {100, 236, 0, 36}, {237, 95, 37, 0}, {238, 69, 36, 1}, {80, 239, 1, 36}, {100, 240, 0, 37}, {241, 95, 38, 0}, {242, 69, 37, 1}, {80, 243, 1, 37},
!   {100, 244, 0, 38}, {245, 95, 39, 0}, {246, 69, 38, 1}, {80, 247, 1, 38}, {100, 248, 0, 39}, {249, 95, 40, 0}, {250, 69, 39, 1}, {80, 251, 1, 39},
!   {100, 252, 0, 40}, {249, 95, 41, 0}, {250, 69, 40, 1}, {80, 251, 1, 40}, {100, 252, 0, 41}, {1, 2, 0, 0}, {1, 2, 0, 0}, {1, 2, 0, 0}
! };
! #ifndef SMN
! #define SMN 1023
! #endif
! inline __attribute__((always_inline)) void icsm_upd(const struct icetat *e, ici *t, ici bit) {   /* (essai etat) p += (bit - p) / (n + 1,5) */
!   ici v = *t, pv = v & 0x3FFFFF, nv = (ici)((icw)v >> 22);
!   pv += (ici)((((icq)((bit ? 65535 << 6 : 0) - pv)) * e->SMR[nv]) >> 16); if (pv < 0) pv = 0; if (pv > (65535 << 6)) pv = 65535 << 6;
!   if (nv < SMN) nv++; *t = (ici)((icw)nv << 22 | (icw)pv);
! }
! /* case d'un contexte haché : p (et n) comme icslot_upd ; c = dernier bit (bit 7) et nombre de fois de suite (0 à 127) */
! inline __attribute__((always_inline)) void icslotB_upd(struct icetat *e, icslot *s, ici bit) {
!   ici f = s->c, r = f & 127; if (e->ver >= 8) s->c = ICNEX[f][bit]; else { if (s->n && (f >> 7) == bit) { if (r < 127) r++; } else r = 1; s->c = (icb)(bit << 7 | r); }   /* (essai etat) */
!   { ici p = s->p; p += (ici)((((icq)(bit << 16) - p) * e->RATE[s->n]) >> 16); if (p < 32) p = 32; if (p > 65504) p = 65504; s->p = (ich)p; if (s->n < NCAP) s->n++; }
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
!   if (err <= m->zm && err >= -m->zm) return;   /* (c55, essai zm2) zone morte */
!   if (decroit) { icw c = m->cnt[set]; if (c < 65535) m->cnt[set] = c + 1; err = (ici)(((icq)err * (256 + (768 * 1024) / (1024 + (ici)c))) >> 8); }
!   for (i = 0; i < n; i++) w[i] += (ici)(((icq)x[i] * err) >> m->sh);
! }
! typedef ici icv8i __attribute__((vector_size(32)));
! typedef icw icv8u __attribute__((vector_size(32)));
! inline __attribute__((always_inline)) ici icapm_p(const struct icetat *e, icapm *a, ici p16, ici ctx, ici *idx, ici *wt) {
!   ici d = icstretch(e, p16) + 16 * 256, j, f;
!   if (d < 0) d = 0; if (d > 32 * 256 - 1) d = 32 * 256 - 1;
!   j = d >> 8; f = d & 255; *idx = ctx * 33 + j; *wt = f;
!   return (ici)((((icq)(a->t[*idx] & 0x3FFFFF) * (256 - f) + (icq)(a->t[*idx + 1] & 0x3FFFFF) * f) >> 8) >> 6);
! }
! static const ici ICI3[1024] = {   /* (c78) 131072 / (2 n + 3), n de 0 à 1023 : la vitesse des APM sans division */
!   43690, 26214, 18724, 14563, 11915, 10082, 8738, 7710, 6898, 6241, 5698, 5242, 4854, 4519, 4228, 3971,
!   3744, 3542, 3360, 3196, 3048, 2912, 2788, 2674, 2570, 2473, 2383, 2299, 2221, 2148, 2080, 2016,
!   1956, 1899, 1846, 1795, 1747, 1702, 1659, 1618, 1579, 1542, 1506, 1472, 1440, 1409, 1379, 1351,
!   1323, 1297, 1272, 1248, 1224, 1202, 1180, 1159, 1139, 1120, 1101, 1083, 1065, 1048, 1032, 1016,
!   1000, 985, 970, 956, 942, 929, 916, 903, 891, 879, 868, 856, 845, 834, 824, 814,
!   804, 794, 784, 775, 766, 757, 748, 740, 732, 724, 716, 708, 700, 693, 686, 679,
!   672, 665, 658, 652, 645, 639, 633, 627, 621, 615, 609, 604, 598, 593, 587, 582,
!   577, 572, 567, 562, 557, 553, 548, 543, 539, 534, 530, 526, 522, 518, 514, 510,
!   506, 502, 498, 494, 490, 487, 483, 480, 476, 473, 469, 466, 463, 459, 456, 453,
!   450, 447, 444, 441, 438, 435, 432, 429, 426, 424, 421, 418, 416, 413, 410, 408,
!   405, 403, 400, 398, 395, 393, 391, 388, 386, 384, 382, 379, 377, 375, 373, 371,
!   369, 367, 365, 363, 361, 359, 357, 355, 353, 351, 349, 347, 345, 344, 342, 340,
!   338, 336, 335, 333, 331, 330, 328, 326, 325, 323, 322, 320, 318, 317, 315, 314,
!   312, 311, 309, 308, 306, 305, 304, 302, 301, 299, 298, 297, 295, 294, 293, 291,
!   290, 289, 288, 286, 285, 284, 283, 281, 280, 279, 278, 277, 275, 274, 273, 272,
!   271, 270, 269, 268, 266, 265, 264, 263, 262, 261, 260, 259, 258, 257, 256, 255,
!   254, 253, 252, 251, 250, 249, 248, 247, 246, 245, 244, 244, 243, 242, 241, 240,
!   239, 238, 237, 237, 236, 235, 234, 233, 232, 231, 231, 230, 229, 228, 227, 227,
!   226, 225, 224, 224, 223, 222, 221, 221, 220, 219, 218, 218, 217, 216, 215, 215,
!   214, 213, 213, 212, 211, 211, 210, 209, 209, 208, 207, 207, 206, 205, 205, 204,
!   203, 203, 202, 201, 201, 200, 200, 199, 198, 198, 197, 197, 196, 195, 195, 194,
!   194, 193, 193, 192, 191, 191, 190, 190, 189, 189, 188, 188, 187, 186, 186, 185,
!   185, 184, 184, 183, 183, 182, 182, 181, 181, 180, 180, 179, 179, 178, 178, 177,
!   177, 176, 176, 175, 175, 174, 174, 174, 173, 173, 172, 172, 171, 171, 170, 170,
!   170, 169, 169, 168, 168, 167, 167, 166, 166, 166, 165, 165, 164, 164, 164, 163,
!   163, 162, 162, 162, 161, 161, 160, 160, 160, 159, 159, 158, 158, 158, 157, 157,
!   156, 156, 156, 155, 155, 155, 154, 154, 154, 153, 153, 152, 152, 152, 151, 151,
!   151, 150, 150, 150, 149, 149, 149, 148, 148, 148, 147, 147, 147, 146, 146, 146,
!   145, 145, 145, 144, 144, 144, 143, 143, 143, 142, 142, 142, 142, 141, 141, 141,
!   140, 140, 140, 139, 139, 139, 138, 138, 138, 138, 137, 137, 137, 136, 136, 136,
!   136, 135, 135, 135, 134, 134, 134, 134, 133, 133, 133, 133, 132, 132, 132, 131,
!   131, 131, 131, 130, 130, 130, 130, 129, 129, 129, 129, 128, 128, 128, 128, 127,
!   127, 127, 127, 126, 126, 126, 126, 125, 125, 125, 125, 124, 124, 124, 124, 124,
!   123, 123, 123, 123, 122, 122, 122, 122, 121, 121, 121, 121, 121, 120, 120, 120,
!   120, 119, 119, 119, 119, 119, 118, 118, 118, 118, 117, 117, 117, 117, 117, 116,
!   116, 116, 116, 116, 115, 115, 115, 115, 115, 114, 114, 114, 114, 114, 113, 113,
!   113, 113, 113, 112, 112, 112, 112, 112, 111, 111, 111, 111, 111, 110, 110, 110,
!   110, 110, 110, 109, 109, 109, 109, 109, 108, 108, 108, 108, 108, 108, 107, 107,
!   107, 107, 107, 106, 106, 106, 106, 106, 106, 105, 105, 105, 105, 105, 105, 104,
!   104, 104, 104, 104, 104, 103, 103, 103, 103, 103, 103, 102, 102, 102, 102, 102,
!   102, 102, 101, 101, 101, 101, 101, 101, 100, 100, 100, 100, 100, 100, 99, 99,
!   99, 99, 99, 99, 99, 98, 98, 98, 98, 98, 98, 98, 97, 97, 97, 97,
!   97, 97, 97, 96, 96, 96, 96, 96, 96, 96, 95, 95, 95, 95, 95, 95,
!   95, 94, 94, 94, 94, 94, 94, 94, 93, 93, 93, 93, 93, 93, 93, 93,
!   92, 92, 92, 92, 92, 92, 92, 91, 91, 91, 91, 91, 91, 91, 91, 90,
!   90, 90, 90, 90, 90, 90, 90, 89, 89, 89, 89, 89, 89, 89, 89, 88,
!   88, 88, 88, 88, 88, 88, 88, 88, 87, 87, 87, 87, 87, 87, 87, 87,
!   86, 86, 86, 86, 86, 86, 86, 86, 86, 85, 85, 85, 85, 85, 85, 85,
!   85, 85, 84, 84, 84, 84, 84, 84, 84, 84, 84, 83, 83, 83, 83, 83,
!   83, 83, 83, 83, 83, 82, 82, 82, 82, 82, 82, 82, 82, 82, 81, 81,
!   81, 81, 81, 81, 81, 81, 81, 81, 80, 80, 80, 80, 80, 80, 80, 80,
!   80, 80, 79, 79, 79, 79, 79, 79, 79, 79, 79, 79, 79, 78, 78, 78,
!   78, 78, 78, 78, 78, 78, 78, 77, 77, 77, 77, 77, 77, 77, 77, 77,
!   77, 77, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 75, 75, 75,
!   75, 75, 75, 75, 75, 75, 75, 75, 75, 74, 74, 74, 74, 74, 74, 74,
!   74, 74, 74, 74, 74, 73, 73, 73, 73, 73, 73, 73, 73, 73, 73, 73,
!   73, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 71, 71, 71,
!   71, 71, 71, 71, 71, 71, 71, 71, 71, 71, 70, 70, 70, 70, 70, 70,
!   70, 70, 70, 70, 70, 70, 70, 69, 69, 69, 69, 69, 69, 69, 69, 69,
!   69, 69, 69, 69, 69, 68, 68, 68, 68, 68, 68, 68, 68, 68, 68, 68,
!   68, 68, 68, 67, 67, 67, 67, 67, 67, 67, 67, 67, 67, 67, 67, 67,
!   67, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66,
!   65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 65, 64,
!   64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 64, 63
! };
! inline __attribute__((always_inline)) void icapm_upd(icapm *a, ici idx, ici wt, ici bit) {
!   ici g = bit ? 65535 << 6 : 0, z;
!   for (z = 0; z < 2; z++) {   /* (v3, essai apmc) vitesse 1 / (n + 1,5) */
!     ici v = a->t[idx + z], pv = v & 0x3FFFFF, nv = (ici)((icw)v >> 22), w = z ? wt : 256 - wt;
!     pv += (ici)((((icq)(g - pv)) * w * (icq)ICI3[nv]) >> 24);   /* (c78) nv <= 1023 (10 bits) */
!     if (pv < 0) pv = 0; if (pv > (65535 << 6)) pv = 65535 << 6;
!     if (nv < APMN && w >= 128) nv++;
!     a->t[idx + z] = (ici)((icw)nv << 22 | (icw)pv);
!   }
! }
! /* Histogrammes des écarts : s = sommes cumulées (s[i] = nombre d'écarts de case <= i, cases en cercle) ; nombre de
!    cases <= i, pour i de 0 à 767 : G(i) = (i >> 8) * s[255] + s[i & 255]. Pour la décision j d'un canal, les valeurs
!    possibles ont des cases dans [lo + 1, lo + 2 range] (lo : au départ 191 - pred, à 256 près) ; « bit = 1 » : la
!    seconde moitié. p12 = (2 n1 + 1) / (2 n + 2) par une table d'inverses ; les bornes G(lo) et G(lo + 2 range) restent
!    d'une décision à la suivante (une seule lecture par décision). */
! typedef unsigned short icv16 __attribute__((vector_size(32)));
! typedef short icv16s __attribute__((vector_size(32)));
! /* un écart de plus dans la case (192 + v - pred) & 255 : + 1 aux sommes cumulées de cette case à 255 (16 à la fois) */
! inline __attribute__((always_inline)) void icrm_upd(ich *s, ici v, ici pred, ici lim) {
!   ici bin = (192 + v - pred) & 255, k = bin & ~15;
!   const icv16s lane = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
!   *(icv16 *)(s + k) -= (icv16)(lane >= (short)(bin & 15));       /* - (-1) dans les cases >= bin du premier bloc */
!   for (k += 16; k < 256; k += 16) *(icv16 *)(s + k) += 1;
!   if (s[255] >= lim) for (k = 0; k < 256; k += 16) *(icv16 *)(s + k) >>= 1;   /* (c57) lim : 65000, ou HSHB pour l'esclave du duo */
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
!   return icclampd(((ici)t) >> WPS);
! }
! inline __attribute__((always_inline)) void icmixv_upd(icmixer *m, const short *x, ici set, ici err, ici n, const ici simd) {
!   short *w = m->ws + set * m->n; icw c = m->cnt[set]; ici i, e16;
!   if (c < 65535) m->cnt[set] = c + 1;
!   if (err <= m->zm && err >= -m->zm) return;   /* (c55, essai zm) zone morte */
!   err = (ici)(((icq)err * (256 + (m->boa * BOD) / (BOD + (ici)c))) >> 8);   /* (v3, essai lrsel) */
!   e16 = ((err >> (18 - WPS)) * m->lr) >> 8; if (e16 > 32767) e16 = 32767; if (e16 < -32767) e16 = -32767;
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
! void icattente_t(ici *q, icq *h0, icq lim) {   /* (bêta 10.8) attente active pendant lim cycles (si lim), puis comme icattente */
! #if defined(__x86_64__) || defined(__i386__)
!   if (lim > 0) {
!     if (*q == 0) { *h0 = ictemps(); *q = 1; __builtin_ia32_pause(); return; }
!     if (*q == 1) { if (ictemps() - *h0 < lim) { __builtin_ia32_pause(); return; } *q = 2; }
!   }
! #endif
!   icattente(q);
! }
! /* (v3, essai olsfil) les moindres carrés : mise à jour et résolution après la couleur k (valeur v) */
! void icols_maj_r(struct icetat *e, ici k, ici v, ici s0, ici s1) {   /* (c50) les ensembles [s0, s1) */
!   ici so;
!   for (so = s0; so < s1; so++) {
!     icols *o = &e->ols[so][k]; ici nn = ICOLS_NB[so], sh = ICOLS_SH[so], i2, j2, t = v - o->base;
!     for (i2 = 0; i2 < nn; i2++) {
!       icq xi = o->x[i2];
!       for (j2 = 0; j2 <= i2; j2++) { icq a = o->A[i2 * ICOLSN + j2]; a += ((xi * o->x[j2]) << 8) - (a >> sh); o->A[i2 * ICOLSN + j2] = a; o->A[j2 * ICOLSN + i2] = a; }
!       o->b[i2] += ((xi * t) << 8) - (o->b[i2] >> sh);
!     }
!     icols_resout(o, nn, ((icq)OLSNU << (sh + 8)) >> OLSNUD);
!   }
! }
! void icols_maj(struct icetat *e, ici k, ici v) { icols_maj_r(e, k, v, 0, e->nols); }
! void icols_poster(struct icetat *e, ici k, ici v, icq pi) {   /* envoi au fil d'aide (file de 8 places) */
!   struct icaide *a = e->ofil; icq n = e->ojob, h0 = 0; ici q = 0;
!   while (n - __atomic_load_n(&a->ofait, __ATOMIC_ACQUIRE) >= 8 || (a->nfo == 2 && n - __atomic_load_n(&a->ofait2, __ATOMIC_ACQUIRE) >= 8)) { if (!h0) h0 = ictemps() | 1; icattente(&q); }
!   if (h0) { icq h1 = ictemps() - h0; e->gwo += h1; e->dwo += h1; }   /* (bêta 10.8) mesurée */
!   a->jk[n & 7] = k; a->jv[n & 7] = v; a->jp[n & 7] = pi; e->ojob = n + 1; e->ojobk[k] = n + 1;
!   __atomic_store_n(&a->ojob, n + 1, __ATOMIC_RELEASE);
! }
! void icols_attendre(struct icetat *e, ici k) {   /* avant de prédire la couleur k : son dernier envoi doit être fait */
!   ici q = 0; icq h0 = 0;
!   if (!e->ofil) return;
!   while (__atomic_load_n(&e->ofil->ofait, __ATOMIC_ACQUIRE) < e->ojobk[k]) { if (!h0) h0 = ictemps() | 1; icattente(&q); }
!   if (e->ofil->nfo == 2) while (__atomic_load_n(&e->ofil->ofait2, __ATOMIC_ACQUIRE) < e->ojobk[k]) { if (!h0) h0 = ictemps() | 1; icattente(&q); }   /* (c50) */
!   if (h0) { icq h1 = ictemps() - h0; e->gwo += h1; e->dwo += h1; }   /* (bêta 10.8) mesurée */
! }
! auto void icols_suivant(struct icetat *e, ici k, icq np, ici s0, ici s1);   /* (c49) plus bas, après icP ; (c50) les ensembles [s0, s1) */
! void icols_boucle(struct icaide *a, ici role) {   /* op 3, mode «moindres carrés» : jusqu'à pret = 2 ; (c50) rang 0 ou 1 */
!   struct icetat *e = a->e; icq fait = 0, *tt = role ? &a->tols2 : &a->tols, *fa = role ? &a->ofait2 : &a->ofait; ici q = 0, s0, s1;
!   icq h0 = 0, lim = (e->duo && e->dspin > 0) ? ((icq)1 << 21) : 0;   /* (bêta 10.8) attente active demandée : jusqu'à environ 0,6 ms (l'intervalle entre deux couleurs) */
!   if (a->nfo == 2) { s0 = role ? 1 : 0; s1 = role ? e->nols : 1; } else { s0 = 0; s1 = e->nols; }
!   for (;;) {
!     if (__atomic_load_n(&a->ojob, __ATOMIC_ACQUIRE) > fait) {
!       { icq t0 = ictemps(); if (role || a->nfo != 2) s1 = e->nols;   /* (c64) lu à chaque envoi */
!         icols_maj_r(e, a->jk[fait & 7], a->jv[fait & 7], s0, s1); if (a->pre) icols_suivant(e, a->jk[fait & 7], a->jp[fait & 7] + 1, s0, s1); *tt += ictemps() - t0; } fait++; __atomic_store_n(fa, fait, __ATOMIC_RELEASE); q = 0; continue;
!     }
!     if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 2) return;
!     icattente_t(&q, &h0, lim);   /* (bêta 10.8) */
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
!     n1 = (icw)(Ghi[q] - Gm[q]); t = (icw)(Ghi[q] - Glo[q]) + e->hpa;
!     if (t > 1023) sh = 22 - __builtin_clz(t);
!     nd->v[q] = (short)e->STR[(ici)((((icu)(2 * n1 + e->hpa) >> sh) * e->DT[t >> sh]) >> 18)];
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
!     ici im = hlo[q] + range, Gm = (im >> 8) * hT[q] + hh[q][im & 255], sh = 0; icw n1 = (icw)(hGhi[q] - Gm), t = (icw)(hGhi[q] - hGlo[q]) + e->hpa;
!     hGm[q] = Gm;
!     if (t > 1023) sh = 22 - __builtin_clz(t);
!     xo[q] = (short)e->STR[(ici)((((icu)(2 * n1 + e->hpa) >> sh) * e->DT[t >> sh]) >> 18)];
!   } else {
!     for (q = 0; q < nh; q++) hS[q] = hh[q][(hlo[q] + range) & 255];
!     for (q = 0; q < nh8; q += 8) {
!       icv8i im = *(const icv8i *)(hlo + q) + range, gm = *(icv8i *)(hS + q) + (im >> 8) * *(const icv8i *)(hT + q), ghi = *(const icv8i *)(hGhi + q);
!       icv8i n1 = ghi - gm, t = ghi - *(const icv8i *)(hGlo + q) + e->hpa, sh;
!       sh = -((t > 1023) + (t > 2047) + (t > 4095) + (t > 8191) + (t > 16383) + (t > 32767));
!       *(icv8i *)(hGm + q) = gm;
!       *(icv8u *)(hA + q) = (icv8u)(2 * n1 + e->hpa) >> (icv8u)sh;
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
!       hsA[q] = e->rmA + ((icq)((q * 4 + k) * 64 + ea)) * 256 + (icq)q * 32;   /* (c56) disposition doublée (fil d'aide : sans les frontières) */
!       hsB[q] = e->rmB + ((icq)((q * 4 + k) * 32 + qL)) * 256 + (icq)q * 32;   /* (c72) décalés d'une ligne par prédicteur */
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
!     { ici v = c0 - 256; for (q = 0; q < nrmq; q++) { ici r = rmq[q]; icrm_upd(hsA[r], v, pred[r], e->hshl); icrm_upd(hsB[r], v, pred[r], e->hshl); } }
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
! /* (c57) «duo» : deux codages complets du même flux (le maître avec Extrême, l'esclave sans), mélangés bit par bit */
! #ifndef ICDUOSH
! #define ICDUOSH 11      /* (c57) poids sur 2^24 (1,0 = 16 777 216) : avec 2^16, les petites corrections arrondies à 0 faisaient perdre (salon512 : 84 600 contre 84 579) */
! #endif
! #ifndef ICDUOLONG
! #define ICDUOLONG 2097152   /* (bêta 10.6) une attente « longue » du maître : plus de 2^21 cycles de l'horloge (environ 0,6 ms à 3,4 GHz) */
! #endif
! enum { ICDUOR = 65536 };
! struct icduo { volatile icq tp; char z0[56]; volatile icq tc; char z1[56]; volatile icq fin; char z2[56]; ich pr[ICDUOR]; icb bt[ICDUOR];
!   int qon, qni, qctx, qv, qnk, qs[9], qC[9][1024]; void *qvb; icq qmt; double qx[5], qz[9], qW[9][1024][5]; };   /* (bêta 10.9) qv : façon de compter ; qnk : mélangeurs */   /* (Quatuor) */
! struct icvb { volatile icq tp; char z0[56]; volatile icq tc; char z1[56]; volatile icq fin; char z2[56]; ich pr[65536]; icb bt[65536]; ich pr2[65536]; };   /* (Quatuor) le bloc de la voix */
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
! double icq_st(ici p16) { double p; if (p16 < 1) p16 = 1; if (p16 > 65535) p16 = 65535; p = p16 / 65536.0; return qm_log(p / (1 - p)); }
! double icq_sq(double x) { return 1 / (1 + qm_exp(-x)); }
! ici icq_qa(double x) { x = __builtin_fabs(x); return x < 1 ? 0 : x < 2.5 ? 1 : x < 5 ? 2 : 3; }
! ici icq_qd(double x) { x = __builtin_fabs(x); return x < 0.5 ? 0 : x < 1.5 ? 1 : x < 3 ? 2 : 3; }
! void icq_init(struct icduo *d, void *vb, ici v) { ici k, s, j; d->qon = 1; d->qvb = vb; d->qmt = 0; d->qv = vb ? v : 0; d->qnk = d->qv ? 9 : 4; for (k = 0; k < 9; k++) for (s = 0; s < 1024; s++) { for (j = 0; j < 5; j++) d->qW[k][s][j] = j < 2 ? 0.5 : 0; d->qC[k][s] = 0; } }
! ici icduo_arret(struct icetat *e, struct icduo *d, ici *n) {   /* attente : quelques pauses, puis on laisse la main (PC chargé) ; (bêta 10.7) d'abord active pendant dspin cycles si demandé */
!   if (__atomic_load_n(&d->fin, __ATOMIC_ACQUIRE) || (e->stop && *e->stop)) { e->err = 1; return 1; }
! #if defined(__x86_64__) || defined(__i386__)
!   if (e->dspin > 0) {   /* *n : 0 début, 1 attente active, 2 et plus comme icattente */
!     if (*n == 0) { e->dts = ictemps(); *n = 1; __builtin_ia32_pause(); return 0; }
!     if (*n == 1) { if (ictemps() - e->dts < e->dspin) { __builtin_ia32_pause(); return 0; } *n = 2; }
!   }
! #endif
!   icattente(n); return 0;
! }
! ici icduo_esclave(struct icetat *e, ici p16, ici bit) {   /* l'esclave : donne sa probabilité ; au décodage, reçoit le bit */
!   struct icduo *d = (struct icduo *)e->duo; icq t = e->dt++; ici r = (ici)(t & (ICDUOR - 1));
!   ici n = 0;
!   while (t - __atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) >= ICDUOR) if (icduo_arret(e, d, &n)) return bit;
!   d->pr[r] = (ich)p16; __atomic_store_n(&d->tp, t + 1, __ATOMIC_RELEASE);
!   if (!e->dec) return bit;
!   n = 0; while (__atomic_load_n(&d->tc, __ATOMIC_ACQUIRE) <= t) if (icduo_arret(e, d, &n)) return 0;
!   return d->bt[r];
! }
! ici icduo_q(ici v) { if (v < 0) v = -v; return v < 64 ? 0 : v < 256 ? 1 : v < 768 ? 2 : 3; }
! ici icduo_st(const struct icetat *e, ici p) {   /* étirement fin (interpolé entre les cases) : sans perdre la précision des probabilités extrêmes */
!   ici u = p - 8, i, f, a, d;
!   if (u < 0) u = 0; i = u >> 4; f = u & 15;
!   if (i >= 4095) { a = e->STR[4095]; d = a - e->STR[4094]; f = u - 4095 * 16; } else { a = e->STR[i]; d = e->STR[i + 1] - a; }
!   if (i == 0 && p < 8) { d = e->STR[1] - e->STR[0]; f = p - 8; a = e->STR[0]; }
!   a += (d * f) >> 4; return a < -ICDMAX ? -ICDMAX : a > ICDMAX ? ICDMAX : a;
! }
! ici icduo_p(struct icetat *e, ici p16) {   /* le maître : la probabilité mélangée, ou -1 (arrêt) */
!   struct icduo *d = (struct icduo *)e->duo; icq t = e->dt, sm; ici pb, xa, xb, *w, n = 0;
!   if (__atomic_load_n(&d->tp, __ATOMIC_ACQUIRE) <= t) { icq h0 = ictemps(), h1;   /* (bêta 10.6) l'attente de l'esclave, mesurée */
!     while (__atomic_load_n(&d->tp, __ATOMIC_ACQUIRE) <= t) if (icduo_arret(e, d, &n)) return -1;
!     h1 = ictemps() - h0; e->dwa += h1; e->gwa += h1; if (h1 >= ICDUOLONG) { e->dlg += 1; e->dlga += h1; } }   /* (bêta 10.7) et leur temps ; (bêta 10.8) gwa */
!   pb = d->pr[t & (ICDUOR - 1)]; if (pb < 1) pb = 1;
!   if (d->qon) {   /* (Quatuor) les 4 mélangeurs ; la voix attendue sur son bloc */
!     struct icvb *V = (struct icvb *)d->qvb; double pv = 0.5, pl = 0.5, z, sz = 0; ici k, j, c, p16q; icq tv = d->qmt;
!     if (V) { n = 0; if (__atomic_load_n(&V->tp, __ATOMIC_ACQUIRE) <= tv) { icq h0 = ictemps(), h1;   /* (bêta 10.6) l'attente de la voix, mesurée */
!         while (__atomic_load_n(&V->tp, __ATOMIC_ACQUIRE) <= tv) { if (__atomic_load_n(&V->fin, __ATOMIC_ACQUIRE)) { e->err = 1; return -1; } if (icduo_arret(e, d, &n)) return -1; }
!         h1 = ictemps() - h0; e->dwv += h1; e->gwa += h1; if (h1 >= ICDUOLONG) { e->dlg += (icq)1 << 32; e->dlgv += h1; } }   /* (bêta 10.7) et leur temps ; (bêta 10.8) gwa */
!       pv = V->pr[tv & 65535]; pl = V->pr2[tv & 65535]; }
!     c = d->qctx = e->dctx & 63; d->qx[0] = icq_st(p16); d->qx[1] = icq_st(pb);
!     if (V) { d->qx[2] = icq_st((ici)pv); d->qx[3] = icq_st((ici)pl); d->qx[4] = 0.3; d->qni = 5; } else { d->qx[2] = 0.3; d->qni = 3; }
!     d->qs[0] = (c * 4 + icq_qa(d->qx[0])) * 4 + icq_qd(d->qx[0] - d->qx[1]);
!     d->qs[1] = (c * 4 + icq_qa(d->qx[1])) * 4 + (V ? icq_qd(d->qx[1] - d->qx[2]) : icq_qd(d->qx[0] - d->qx[1]));
!     d->qs[2] = V ? (c * 4 + icq_qa(d->qx[2])) * 4 + icq_qd(d->qx[0] - d->qx[2]) : c;
!     d->qs[3] = (c * 4 + icq_qd(d->qx[0] - d->qx[1])) * 4 + (V ? icq_qd(d->qx[1] - d->qx[2]) : 0);
!     if (d->qv) {   /* (bêta 10.9) façon 1 : 5 mélangeurs de plus (la voix est là) */
!       d->qs[4] = (c * 4 + icq_qd(d->qx[2] - d->qx[3])) * 4 + icq_qa(d->qx[3]);
!       d->qs[5] = (c * 4 + icq_qa(d->qx[1])) * 4 + icq_qa(d->qx[2]);
!       d->qs[6] = (c * 4 + icq_qd(d->qx[0] - d->qx[2])) * 4 + icq_qd(d->qx[1] - d->qx[3]);
!       d->qs[7] = (c * 4 + icq_qa(d->qx[0])) * 4 + icq_qa(d->qx[1]);
!       d->qs[8] = (c * 4 + icq_qa(d->qx[3])) * 4 + icq_qd(d->qx[0] - d->qx[3]); }
!     for (k = 0; k < d->qnk; k++) { z = 0; for (j = 0; j < d->qni; j++) z += d->qW[k][d->qs[k]][j] * d->qx[j]; if (z > 15) z = 15; if (z < -15) z = -15; d->qz[k] = z; sz += z; }
!     p16q = (ici)(icq_sq(sz / d->qnk) * 65536 + 0.5); if (p16q < 16) p16q = 16; if (p16q > 65520) p16q = 65520;
!     e->dpm = p16q; return p16q; }
!   xa = icduo_st(e, p16); xb = icduo_st(e, pb);
!   e->dset = (e->dctx * 4 + icduo_q(xa)) * 4 + icduo_q(xa - xb); w = e->dw + e->dset * 3;
!   sm = ((icq)w[0] * xa + (icq)w[1] * xb + (icq)w[2] * 256) >> 24;
!   if (sm < -ICDMAX) sm = -ICDMAX; if (sm > ICDMAX) sm = ICDMAX;
!   e->dxa = xa; e->dxb = xb; e->dpm = icsquash(e, (ici)sm);
!   return e->dpm;
! }
! void icduo_maj(struct icetat *e, ici bit) {   /* le maître, après le bit : apprendre, puis donner le bit à l'esclave */
!   struct icduo *d = (struct icduo *)e->duo; icq t = e->dt++; ici *w = e->dw + e->dset * 3, er = (bit << 16) - e->dpm;
!   { icq t9 = ictemps(); if (e->dlast) { icq g9 = t9 - e->dlast; if (g9 >= ICDUOLONG) { e->dgt += g9; e->dgn++; e->dgp += e->gwp; e->dgo += e->gwo; e->dga += e->gwa; } }   /* (bêta 10.8) un arrêt : et ce qu'il attendait pendant */
!     e->dlast = t9; e->gwp = 0; e->gwo = 0; e->gwa = 0; }
!   if (d->qon) {   /* (Quatuor) apprendre, donner le bit à la voix, puis à l'esclave */
!     struct icvb *V = (struct icvb *)d->qvb; ici k, j;
!     for (k = 0; k < d->qnk; k++) { double pk = icq_sq(d->qz[k]), l = d->qv ? 0.025 / (1 + d->qC[k][d->qs[k]] / 400.0) : 0.01 / (1 + d->qC[k][d->qs[k]] / 1000.0); if (l < (d->qv ? 0.0015 : 0.001)) l = d->qv ? 0.0015 : 0.001; d->qC[k][d->qs[k]]++;
!       for (j = 0; j < d->qni; j++) d->qW[k][d->qs[k]][j] += l * (bit - pk) * d->qx[j]; }
!     if (V) { V->bt[d->qmt & 65535] = (icb)bit; __atomic_store_n(&V->tc, d->qmt + 1, __ATOMIC_RELEASE); }
!     d->qmt++;
!     d->bt[t & (ICDUOR - 1)] = (icb)bit; __atomic_store_n(&d->tc, t + 1, __ATOMIC_RELEASE); return; }
!   w[0] += (ici)(((icq)er * e->dxa + ((icq)1 << (ICDUOSH - 1))) >> ICDUOSH);   /* arrondi au plus proche : tronquer ferait dériver les poids vers le bas */
!   w[1] += (ici)(((icq)er * e->dxb + ((icq)1 << (ICDUOSH - 1))) >> ICDUOSH); w[2] += (ici)(((icq)er * 256 + ((icq)1 << (ICDUOSH - 1))) >> ICDUOSH);
!   d->bt[t & (ICDUOR - 1)] = (icb)bit; __atomic_store_n(&d->tc, t + 1, __ATOMIC_RELEASE);
! }
! inline __attribute__((always_inline)) ici iccode(struct icetat *e, ici p16, ici bit) {
!   icw xm;
!   if (e->duo) { if (e->drole) return icduo_esclave(e, p16, bit); p16 = icduo_p(e, p16); if (p16 < 0) return bit; }   /* (c57) duo */
!   xm = e->x1 + (icw)(((icu)(e->x2 - e->x1) * (icw)p16) >> 16);
!   if (e->dec) bit = e->x <= xm;
!   if (bit) e->x2 = xm; else e->x1 = xm + 1;
!   while (((e->x1 ^ e->x2) & 0xFF000000u) == 0) {
!     if (e->dec) { if (e->pin >= e->nvu) icsuivre(e); e->x = (e->x << 8) | (e->pin < e->nin ? e->in[e->pin] : 0); e->pin++; }
!     else { if (e->nout < e->maxout) e->out[e->nout] = (icb)(e->x2 >> 24); else e->err = 1; e->nout++; }
!     e->x1 <<= 8; e->x2 = (e->x2 << 8) | 255;
!   }
!   if (e->duo) icduo_maj(e, bit);   /* (c57) duo */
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
! /* ---------- (c59) correspondances : copies tournées ou retournées, confiance apprise ---------- */
! #define ICMCL(l) ((l) < 8 ? (l) : 8 + (icqlog(l) - 4 > 7 ? 7 : icqlog(l) - 4))   /* classe de longueur (0 à 15) */
! static const ici ICROT_D[6][2] = {{-1, 0}, {0, -1}, {-1, -1}, {1, -1}, {-2, 0}, {0, -2}};   /* W, N, NW, NE, WW, NN */
! /* la transformation o (0 : identité ; 1 à 3 : quarts de tour ; 4, 5 : miroirs ; 6, 7 : transposées) d'un décalage */
! inline __attribute__((always_inline)) void icrot_t(ici o, ici dx, ici dy, ici *tx, ici *ty) {
!   switch (o) { case 0: *tx = dx; *ty = dy; break; case 1: *tx = -dy; *ty = dx; break; case 2: *tx = -dx; *ty = -dy; break;
!     case 3: *tx = dy; *ty = -dx; break; case 4: *tx = -dx; *ty = dy; break; case 5: *tx = dx; *ty = -dy; break;
!     case 6: *tx = dy; *ty = dx; break; default: *tx = -dy; *ty = -dx; break; }
! }
! /* clé du voisinage de (x, y) lu à travers o ; 0 si un voisin sort de l'image */
! icw icrot_cle(const struct icetat *e, ici x, ici y, ici o) {
!   icw h = 0x6A09E667u; ici i, c, tx, ty;
!   for (i = 0; i < 6; i++) {
!     icrot_t(o, ICROT_D[i][0], ICROT_D[i][1], &tx, &ty); tx += x; ty += y;
!     if (tx < 0 || ty < 0 || tx >= e->W || ty >= e->H) return 0;
!     for (c = 0; c < e->NC; c++) h = (h ^ e->px[((icq)ty * e->W + tx) * e->NC + c]) * 0x01000193u;
!   }
!   h ^= h >> 15; h *= 0x2C1B3C6Du; h ^= h >> 12;
!   return h | 1;
! }
! /* range les places de la ligne yq sous les 7 clés transformées (toutes les lignes jusqu'à yq + 2 sont codées) */
! void icrot_ranger(struct icetat *e, ici yq) {
!   ici x, o; icw h;
!   for (x = 0; x < e->W; x++) for (o = 1; o < 8; o++) { h = icrot_cle(e, x, yq, o); if (h) e->MTR[h >> (32 - e->mrb)] = (icw)(((icq)yq * e->W + x + 1) & 0x1FFFFFFF) | (icw)o << 29; }
! }
! /* (c67) la longueur déjà commune en arrière entre la source s et le pixel pi (pixels déjà codés), au plus RLCAP */
! #define RLCAP 255
! inline __attribute__((always_inline)) ici icrl_arriere(const struct icetat *e, icq s, icq pi) {
!   ici n = 0, NC = e->NC, z;
!   while (n < RLCAP && s - 1 - n >= 0) {
!     const icb *a = e->px + (s - 1 - n) * NC, *b = e->px + (pi - 1 - n) * NC;
!     for (z = 0; z < NC; z++) if (a[z] != b[z]) return n;
!     n++;
!   }
!   return n;
! }
! /* (c67) les tables des copies à MTW places par case : ranger (la plus récente d'abord) */
! #define MTW 16
! inline __attribute__((always_inline)) void icmt_ranger(icw *T, icq i, icw v) {
!   icw *c = T + (i & ~(icq)(MTW - 1)); ici w; for (w = MTW - 1; w > 0; w--) c[w] = c[w - 1]; c[0] = v;
! }
! /* (c67) le candidat s a-t-il vraiment le même voisinage que pi (celui qui a fait l'empreinte) ? typ 0 : 2D (les 6 voisins
!    de l'empreinte), 1 : 1D (les 3 pixels de gauche : l = la longueur commune en arrière), 2 : colonne (les 3 au-dessus) */
! inline __attribute__((always_inline)) ici icmt_ctx(const struct icetat *e, icq s, icq pi, ici typ, ici l) {
!   if (typ == 1) return l >= 3;
!   if (typ == 2) { ici W = e->W, d; for (d = 1; d <= 3; d++) { if (s - (icq)d * W < 0 || pi - (icq)d * W < 0) return 0; if (!iceqp(e, s - (icq)d * W, pi - (icq)d * W)) return 0; } return 1; }
!   { ici W = e->W, x = (ici)(pi % W), y = (ici)(pi / W), xs = (ici)(s % W), ys = (ici)(s / W), q; icq a, b;
!     static const ici D[6][2] = {{1, 0}, {2, 0}, {1, 1}, {0, 1}, {-1, 1}, {-2, 1}};
!     for (q = 0; q < 6; q++) { a = icPI(e, x, y, D[q][0], D[q][1]); b = icPI(e, xs, ys, D[q][0], D[q][1]); if ((a < 0) != (b < 0)) return 0; if (a >= 0 && !iceqp(e, a, b)) return 0; }
!     return 1; }
! }
! /* (c67) chercher : parmi les MTW places de la case (elles viennent de plusieurs empreintes voisines) et le candidat
!    « même déplacement » dep (0 : aucun), d'abord ceux qui ont vraiment le même voisinage (le candidat dep l'est
!    d'office), puis la plus longue longueur commune en arrière avec pi (à égalité : la plus récente) ; 0 si aucune place ;
!    *lg : sa longueur commune */
! inline __attribute__((always_inline)) icw icmt_choisir(const struct icetat *e, const icw *T, icq i, icq pi, ici *lg, icq dep, ici typ) {
!   const icw *c = T + (i & ~(icq)(MTW - 1)); icw best = 0; ici bl = -1, w, l, sc;
!   for (w = 0; w <= MTW; w++) {
!     icw m = w < MTW ? c[w] : (dep > 0 && pi - dep >= 0 ? (icw)(pi - dep + 1) : 0);
!     if (!m || (icq)m - 1 >= pi) continue;
!     l = icrl_arriere(e, (icq)m - 1, pi); sc = (w == MTW || icmt_ctx(e, (icq)m - 1, pi, typ, l)) ? 65536 + l : l;
!     if (sc > bl) { bl = sc; best = m; }
!   }
!   *lg = bl < 0 ? 0 : (bl & 65535); return best;
! }
! /* au début d'un pixel : les 4 correspondances (la suite si la précédente a eu raison, sinon la recherche) */
! void icmc_debut(struct icetat *e, ici x, ici y, icq pi) {
!   ici W = e->W, NC = e->NC, sh = 32 - e->mcb;
!   {   /* 1D : les 3 pixels de gauche */
!     e->m1h = 0;
!     if (x >= 3) { ici z; icw h = 0x3C6EF372u; for (z = 1; z <= 3; z++) h = ichash(h, icpixh(e, pi - z)); e->m1h = h | 1; }
!     if (e->m1len > 0 && e->m1pos + 1 < pi) { e->m1pos++; e->m1act = 1; }
!     else { ici lg = 0; icw m = e->m1h ? (e->rl ? icmt_choisir(e, e->MT1, e->m1h >> sh, pi, &lg, e->md1, 1) : e->MT1[e->m1h >> sh]) : 0; if (m) { e->m1pos = m - 1; e->m1act = 1; } else e->m1act = 0; e->m1len = e->rl ? lg : 0; }   /* (c67) */
!   }
!   {   /* colonne : les 3 pixels au-dessus */
!     e->m3h = 0;
!     if (y >= 3) { icw h = 0x7F4A7C15u; h = ichash(h, icpixh(e, pi - W)); h = ichash(h, icpixh(e, pi - 2 * (icq)W)); h = ichash(h, icpixh(e, pi - 3 * (icq)W)); e->m3h = h | 1; }
!     if (e->m3len > 0 && e->m3pos + 1 < pi) { e->m3pos++; e->m3act = 1; }
!     else { ici lg = 0; icw m = e->m3h ? (e->rl ? icmt_choisir(e, e->MT3, e->m3h >> sh, pi, &lg, e->md3, 2) : e->MT3[e->m3h >> sh]) : 0; if (m) { e->m3pos = m - 1; e->m3act = 1; } else e->m3act = 0; e->m3len = e->rl ? lg : 0; }   /* (c67) */
!   }
!   {   /* approchée lointaine : le gabarit arrondi */
!     static const ici FX[6] = {1, 0, 1, -1, 2, 0}, FY[6] = {0, 1, 1, 1, 0, 2};
!     e->m4h = 0; e->m4pos = -1; e->m4q = 15;
!     if (x >= 2 && y >= 2 && x + 1 < W) {
!       icw h = 0x2545F491u; ici i4, c4; icw m;
!       for (i4 = 0; i4 < 6; i4++) for (c4 = 0; c4 < NC; c4++) h = (h ^ (icw)(e->px[((icq)(y - FY[i4]) * W + x - FX[i4]) * NC + c4] >> 2)) * 0x9E3779B1u;
!       e->m4h = (h ^ (h >> 15)) | 1; m = e->MT4[e->m4h >> sh];
!       if (m) { icq q = (icq)m - 1; ici sad = 0; icq yq = q / W, xq = q - yq * W;
!         if (yq >= 2 && xq >= 2 && xq + 1 < W) { for (i4 = 0; i4 < 6; i4++) for (c4 = 0; c4 < NC; c4++) sad += icabs((ici)e->px[((yq - FY[i4]) * W + xq - FX[i4]) * NC + c4] - (ici)e->px[((icq)(y - FY[i4]) * W + x - FX[i4]) * NC + c4]);
!           e->m4pos = q; e->m4q = icqlog(sad); } }
!     }
!   }
!   {   /* copie tournée ou retournée : la suite dans la source, sinon la recherche */
!     ici okr = 0;
!     if (e->m6len > 0 && e->m6pos >= 0) { ici tx, ty; icq yq = e->m6pos / W, xq = e->m6pos - yq * W, q2; icrot_t(e->m6o, 1, 0, &tx, &ty); xq += tx; yq += ty; q2 = yq * W + xq;
!       if (xq >= 0 && yq >= 0 && xq < W && yq < e->H && q2 < pi) { e->m6pos = q2; okr = 1; } }
!     if (!okr) { icw h = (x >= 2 && y >= 2 && x + 1 < W) ? icrot_cle(e, x, y, 0) : 0, m = h ? e->MTR[h >> (32 - e->mrb)] : 0; e->m6len = 0;
!       if (m && (m & 0x1FFFFFFF) - 1 < (icw)pi) { e->m6pos = (icq)(m & 0x1FFFFFFF) - 1; e->m6o = (ici)(m >> 29); okr = 1; } }
!     e->m6act = okr;
!   }
! }
! /* à la fin d'un pixel (toutes ses couleurs connues) : longueurs, tables ; en fin de ligne, la ligne y - 2 rangée pour
!    les copies tournées */
! void icmc_fin(struct icetat *e, ici x, ici y, icq pi) {
!   ici NC = e->NC, sh = 32 - e->mcb, z, ok;
!   if (e->m1act) { ok = 1; for (z = 0; z < NC; z++) if (e->px[e->m1pos * NC + z] != e->px[pi * NC + z]) ok = 0; if (ok) e->m1len++; else e->m1len = 0; if (e->rl && e->m1len >= 16) e->md1 = pi - e->m1pos; }   /* (c67) */
!   if (e->m1h) { if (e->rl) icmt_ranger(e->MT1, e->m1h >> sh, (icw)pi + 1); else e->MT1[e->m1h >> sh] = (icw)pi + 1; }   /* (c67) */
!   if (e->m3act) { ok = 1; for (z = 0; z < NC; z++) if (e->px[e->m3pos * NC + z] != e->px[pi * NC + z]) ok = 0; if (ok) e->m3len++; else e->m3len = 0; if (e->rl && e->m3len >= 16) e->md3 = pi - e->m3pos; }   /* (c67) */
!   if (e->m3h) { if (e->rl) icmt_ranger(e->MT3, e->m3h >> sh, (icw)pi + 1); else e->MT3[e->m3h >> sh] = (icw)pi + 1; }   /* (c67) */
!   if (e->m4h) e->MT4[e->m4h >> sh] = (icw)pi + 1;
!   if (e->m6act) { ok = 1; for (z = 0; z < NC; z++) if (e->px[e->m6pos * NC + z] != e->px[pi * NC + z]) ok = 0; if (ok) e->m6len++; else e->m6len = 0; }
!   if (x == e->W - 1 && y >= 4) icrot_ranger(e, y - 2);
! }
! /* la valeur prévue de la couleur k par chaque correspondance (-1 : aucune) */
! inline __attribute__((always_inline)) ici icmc_v(const struct icetat *e, ici t, ici k) {
!   switch (t) { case 1: return e->m1act ? e->px[e->m1pos * e->NC + k] : -1; case 2: return e->m3act ? e->px[e->m3pos * e->NC + k] : -1;
!     case 3: return e->m4pos >= 0 ? e->px[e->m4pos * e->NC + k] : -1; default: return e->m6act ? e->px[e->m6pos * e->NC + k] : -1; }
! }
! /* la case de confiance de la correspondance t (0 : 2D, valeur mv, longueur l ; 3 : la qualité, telle quelle) pour le
!    bit j de la couleur k après le préfixe c0, ou 0 si elle ne prévoit rien ; *b : le bit prévu */
! inline __attribute__((always_inline)) icslot *icmc_case(struct icetat *e, ici t, ici mv, ici l, ici k, ici j, ici c0, ici *b) {
!   if (mv < 0 || ((mv | 256) >> (j + 1)) != c0) return 0;
!   *b = (mv >> j) & 1;
!   return &e->mcs[t][t == 3 ? l : ICMCL(l)][k][j];
! }
! /* les 6 entrées du bit j (rampe de la 1D, puis la confiance des 5 correspondances) */
! inline __attribute__((always_inline)) void icmc_entrees(struct icetat *e, ici mv, ici mlen, ici mv1, ici m1l, ici mv3, ici m3l, ici mv4, ici m4q, ici mv6, ici m6l, ici k, ici j, ici c0, short *x) {
!   ici b = 0, st, s; icslot *c;
!   st = (m1l + 1) * 32; if (st > 2047) st = 2047;
!   x[0] = (short)((mv1 >= 0 && ((mv1 | 256) >> (j + 1)) == c0) ? (((mv1 >> j) & 1) ? st : -st) : 0);
!   c = icmc_case(e, 0, mv, mlen, k, j, c0, &b); s = c ? icstretch(e, c->p) : 0; x[1] = (short)(b ? s : -s);
!   c = icmc_case(e, 1, mv1, m1l, k, j, c0, &b); s = c ? icstretch(e, c->p) : 0; x[2] = (short)(b ? s : -s);
!   c = icmc_case(e, 2, mv3, m3l, k, j, c0, &b); s = c ? icstretch(e, c->p) : 0; x[3] = (short)(b ? s : -s);
!   c = icmc_case(e, 3, mv4, m4q, k, j, c0, &b); s = c ? icstretch(e, c->p) : 0; x[4] = (short)(b ? s : -s);
!   c = icmc_case(e, 4, mv6, m6l, k, j, c0, &b); s = c ? icstretch(e, c->p) : 0; x[5] = (short)(b ? s : -s);
! }
! /* (essai apmm) le cas de l'étage final des correspondances pour le bit j de la couleur k */
! inline __attribute__((always_inline)) ici icmc_apmcas(struct icetat *e, ici mv, ici k, ici j, ici c0) {
!   ici t, v, l;
!   for (t = 0; t < 5; t++) {
!     v = t == 0 ? mv : icmc_v(e, t, k);
!     if (v < 0 || ((v | 256) >> (j + 1)) != c0) continue;
!     l = t == 0 ? ICMCL(e->mlen) : t == 1 ? ICMCL(e->m1len) : t == 2 ? ICMCL(e->m3len) : t == 3 ? e->m4q : ICMCL(e->m6len);
!     return (((t * 16 + l) * 2 + ((v >> j) & 1)) * 4 + k) * 8 + j;
!   }
!   return 5 * 16 * 2 * 4 * 8 + k * 8 + j;
! }
! /* après le bit : chaque case de confiance utilisée apprend si son bit prévu était le bon */
! inline __attribute__((always_inline)) void icmc_maj(struct icetat *e, ici mv, ici k, ici j, ici c0, ici bit) {
!   ici b = 0; icslot *c;
!   c = icmc_case(e, 0, mv, e->mlen, k, j, c0, &b); if (c) icslot_upd(e, c, bit == b);
!   c = icmc_case(e, 1, icmc_v(e, 1, k), e->m1len, k, j, c0, &b); if (c) icslot_upd(e, c, bit == b);
!   c = icmc_case(e, 2, icmc_v(e, 2, k), e->m3len, k, j, c0, &b); if (c) icslot_upd(e, c, bit == b);
!   c = icmc_case(e, 3, icmc_v(e, 3, k), e->m4q, k, j, c0, &b); if (c) icslot_upd(e, c, bit == b);
!   c = icmc_case(e, 4, icmc_v(e, 4, k), e->m6len, k, j, c0, &b); if (c) icslot_upd(e, c, bit == b);
! }
! /* indices des tableaux par pixel gardés sur 3 lignes */
! inline __attribute__((always_inline)) icq icrow(const struct icetat *e, ici x, ici y) { return (icq)(y % 3) * e->W + x; }
! /* (v12.4) quasi sans perte : ce que la recherche lit du canal en cours (rempli au début du canal) */
! struct icnear {
!   struct icetat *e; icbucket **bk; const icw *hc; const ici *hT; const ich **hh;
!   ici k, x, y, nctx, nmx, nh, qa, flst, qL, best, eab, dirq, simd, mv, jreal, c0at3, tol, pv1, pv2, pv3, pv4, aid;   /* (v12.6) aid : au fil d'aide */
!   icbucket *bk7[ICNCTX]; ici hlo0[4 * ICNPMAX], dirc[12];   /* (c53) était 2 * ICNPMAX : trop petit (nh jusqu'à 3 * npred) */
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
!       else { icw h = ichash(n->hc[cc], (icw)c04); icbucket *b2 = &e->BK[(h >> (32 - e->bbits)) & ~(icw)(NWAY - 1)]; ich ck = (ich)(ichash(n->hc[cc] ^ 0x6A09E667u, (icw)c04) >> 16); if (ck == 0) ck = 1; { ici w; bb = 0; for (w = 0; w < NWAY; w++) if (b2[w].chk == ck) { bb = &b2[w]; break; } } } }
!     if (bb) { icslot *t = &bb->s[partp - 1]; ici f = t->c, a = e->RUN[f & 127]; xp[np + cc] = t->n ? icstretch(e, t->p) : 0;
!       xp[np + nctx + cc] = e->ver >= 8 ? (f ? icstretch(e, (e->smst[((cc * 4 + k) << 8) | f] & 0x3FFFFF) >> 6) : 0) : t->n == 0 ? 0 : (f >> 7) ? a : -a; }   /* (essai etat) */
!     else { xp[np + cc] = 0; xp[np + nctx + cc] = 0; }
!   }
!   np += 2 * nctx;
!   if (n->aid) { icaide_noeud(e, c0p, xp + np, n->nh); np += n->nh; }   /* (v12.6) calculées par le fil d'aide */
!   else for (qq = 0; qq < n->nh; qq++) {
!     ici lo2 = n->hlo0[qq] + basev, T2 = n->hT[qq], sh2 = 0; const ich *hq = n->hh[qq];
!     ici Glo2 = (lo2 >> 8) * T2 + hq[lo2 & 255], Gm2 = ((lo2 + rg) >> 8) * T2 + hq[(lo2 + rg) & 255], Ghi2 = ((lo2 + 2 * rg) >> 8) * T2 + hq[(lo2 + 2 * rg) & 255];
!     icw n12 = (icw)(Ghi2 - Gm2), t2 = (icw)(Ghi2 - Glo2) + e->hpa;
!     if (t2 > 1023) sh2 = 22 - __builtin_clz(t2);
!     xp[np++] = e->STR[(ici)((((icu)(2 * n12 + e->hpa) >> sh2) * e->DT[t2 >> sh2]) >> 18)];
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
!   { ici dv3 = e->W >> 9, dv19 = e->W >> 8; if (dv3 < 3) dv3 = 3; if (dv19 < 19) dv19 = 19;
!     setp[8] = k * 512 + ((n->x / dv3) & 511); setp[9] = k * 256 + ((n->x / dv19) & 255); setp[10] = k * 256 + (((n->x + n->y) >> 5) & 255); }
!   { icq pp = (icq)n->y * e->W + n->x; ici o1 = k >= 1 ? e->px[pp * e->NC + k - 1] : 0, o2 = k >= 2 ? e->px[pp * e->NC + k - 2] : 0;
!     setp[11] = ((k * 8 + (o1 >> 5)) * 8 + (o2 >> 5)) * 4 + ((7 - jj) >> 1); }
!   setp[12] = 0; setp[13] = 0; setp[14] = 0; setp[15] = 0; setp[16] = 0;
!   for (mm = 0; mm < nmx; mm++) { dp[mm] = icmixv_dot(&e->mx[mm], xp, setp[mm], np, n->simd); xfp[mm] = dp[mm]; }
!   xfp[nmx] = 0; xfp[nmx + 1] = 0; xfp[nmx + 2] = 256;
!   dfp = icmix_dot(e, &e->mf, xfp, ((k * 8 + (7 - jj)) * 3 + n->flst) << 2, nmx + 3);   /* (essai nnmf) */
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
! /* (v3, essai ctx4) écart quantifié en 4 bits (0 au milieu, plus fin près de 0) */
! icw ic4q(ici d) { ici a = d < 0 ? -d : d, q = a == 0 ? 0 : a < 2 ? 1 : a < 4 ? 2 : a < 8 ? 3 : a < 16 ? 4 : a < 32 ? 5 : a < 64 ? 6 : 7; return (icw)(d < 0 ? 8 + q : q); }
!
! #ifndef ICOCT_DEF
! #define ICOCT_DEF
! /* (c54, essai grpab) l'octet dd places avant la couleur k du pixel (x - a, y - b) dans la suite de codage (0 hors image) */
! inline __attribute__((always_inline)) ici icoct(const struct icetat *e, ici x, ici y, ici a, ici b, ici k, ici dd) {
!   ici xx = x - a, yy = y - b; icq s;
!   if (yy < 0 || xx < 0 || xx >= e->W) return 0;
!   s = ((icq)yy * e->W + xx) * e->NC + k - dd;
!   return s < 0 ? 0 : e->px[s];
! }
! #endif
! /* ---------- (essai nnl) réseau de neurones appris EN LIGNE (rien dans le flux) ---------- */
! typedef float icf8 __attribute__((vector_size(32)));
! enum { NNNI = 40, NNNO = 16 };   /* (c63, nnerr) */
! struct icnnp { float w1[NNNI * NNH1] __attribute__((aligned(32))); float b1[NNH1] __attribute__((aligned(32))); float w2[NNH1 * NNH2] __attribute__((aligned(32)));
!   float b2[NNH2] __attribute__((aligned(32))); float w3[NNH2 * NNNO] __attribute__((aligned(32))); float b3[NNNO] __attribute__((aligned(32))); };
! enum { NNCH = 8 };   /* (c61) l'apprentissage en 8 parts fixes */
! struct icnn { struct icnnp p[3], m[3], v[3], g[3], gch[NNCH][3]; icw spos[NNB]; ici y0; float t1, t2, c1, c2; icw rng; float pi[3][4], mu[3][4], s[3][4], Flo[4], Glo[4], Fhi[4], Ghi[4], Fm[4], Gm[4]; double cout; icq npx; };
! /* exponentielle en flottants, toujours le même calcul (Cephes : réduction par ln 2 en deux parties, polynôme de degré 6) */
! __attribute__((optimize("fp-contract=off"))) float icnexp(float x) {
!   float n, r, p; union { float f; icw u; } t;
!   if (x < -87.0f) x = -87.0f; if (x > 88.0f) x = 88.0f;
!   n = (float)(ici)(x * 1.44269504f + (x >= 0 ? 0.5f : -0.5f));
!   r = x - n * 0.693359375f; r = r + n * 2.12194440e-4f;
!   p = 1.9875691500e-4f; p = p * r + 1.3981999507e-3f; p = p * r + 8.3334519073e-3f; p = p * r + 4.1665795894e-2f; p = p * r + 1.6666665459e-1f; p = p * r + 5.0000001201e-1f;
!   p = p * (r * r) + r + 1.0f;
!   t.u = (icw)((ici)n + 127) << 23;
!   return p * t.f;
! }
! /* les entrées du réseau du plan k au pixel (x, y) */
! __attribute__((optimize("fp-contract=off"))) void icnn_entrees(const struct icetat *e, ici x, ici y, ici k, float *in, float *anc) {
!   static const signed char OFF[24][2] = {{1, 0}, {2, 0}, {3, 0}, {0, 1}, {0, 2}, {0, 3}, {1, 1}, {-1, 1}, {2, 1}, {-2, 1}, {1, 2}, {-1, 2}, {2, 2}, {-2, 2},
!     {3, 1}, {-3, 1}, {1, 3}, {-1, 3}, {4, 0}, {0, 4}, {3, 2}, {-3, 2}, {2, 3}, {-2, 3}};
!   ici Wv = icP(e, x, y, 1, 0, k), Nv = icP(e, x, y, 0, 1, k), a = (Wv + Nv + 1) >> 1, i, c2, n = 24;
!   for (i = 0; i < 24; i++) in[i] = (float)(icP(e, x, y, OFF[i][0], OFF[i][1], k) - a) * 0.03125f;
!   for (c2 = 0; c2 < k && c2 < 2; c2++) {
!     ici W2 = icP(e, x, y, 1, 0, c2), N2 = icP(e, x, y, 0, 1, c2), a2 = (W2 + N2 + 1) >> 1;
!     in[n++] = (float)(e->px[((icq)y * e->W + x) * e->NC + c2] - a2) * 0.03125f; in[n++] = (float)(W2 - a2) * 0.03125f;
!     if (e->ver >= 14) { in[n++] = (float)(icP(e, x, y, 1, 1, c2) - a2) * 0.03125f; in[n++] = (float)(icP(e, x, y, -1, 1, c2) - a2) * 0.03125f; }   /* (c63, nncr) */
!     else in[n++] = (float)(N2 - a2) * 0.03125f;
!   }
!   if (e->ver >= 14) {   /* (c63, nnerr) les erreurs du réseau en W, N, NW, NE, puis celles des couleurs déjà codées du pixel */
!     static const signed char EO[4][2] = {{1, 0}, {0, 1}, {1, 1}, {-1, 1}}; ici q2;
!     for (q2 = 0; q2 < 4; q2++) { ici xx = x - EO[q2][0], yy = y - EO[q2][1];
!       in[n++] = (xx < 0 || xx >= e->W || yy < 0) ? 0.0f : (float)((ici)e->px[((icq)yy * e->W + xx) * e->NC + k] * 8 - (ici)e->nnm[((icq)yy * e->W + xx) * 3 + k]) * 0.00390625f; }
!     for (c2 = 0; c2 < k && c2 < 2; c2++) in[n++] = (float)((ici)e->px[((icq)y * e->W + x) * e->NC + c2] * 8 - (ici)e->nnm[((icq)y * e->W + x) * 3 + c2]) * 0.00390625f; }
!   for (; n < NNNI; n++) in[n] = 0;
!   *anc = (float)a;
! }
! __attribute__((optimize("fp-contract=off"))) float icnn_tanh(float z) { return 1.0f - 2.0f / (1.0f + icnexp(2.0f * z)); }
! /* passe avant : h1, h2 (tanh), o (16 sorties, les 12 premières servent) */
! __attribute__((optimize("fp-contract=off"))) void icnn_avant(const struct icnnp *P, const float *x, float *h1, float *h2, float *o) {
!   ici i, j;
!   for (j = 0; j < NNH1; j += 8) { icf8 a = *(const icf8 *)(P->b1 + j); for (i = 0; i < NNNI; i++) a += x[i] * *(const icf8 *)(P->w1 + i * NNH1 + j); *(icf8 *)(h1 + j) = a; }
!   for (j = 0; j < NNH1; j++) h1[j] = icnn_tanh(h1[j]);
!   for (j = 0; j < NNH2; j += 8) { icf8 a = *(const icf8 *)(P->b2 + j); for (i = 0; i < NNH1; i++) a += h1[i] * *(const icf8 *)(P->w2 + i * NNH2 + j); *(icf8 *)(h2 + j) = a; }
!   for (j = 0; j < NNH2; j++) h2[j] = icnn_tanh(h2[j]);
!   for (j = 0; j < NNNO; j += 8) { icf8 a = *(const icf8 *)(P->b3 + j); for (i = 0; i < NNH2; i++) a += h2[i] * *(const icf8 *)(P->w3 + i * NNNO + j); *(icf8 *)(o + j) = a; }
! }
! /* le mélange (poids, centres, échelles) depuis les sorties */
! __attribute__((optimize("fp-contract=off"))) void icnn_melange(const float *o, float anc, float *pi, float *mu, float *s) {
!   float mx = o[8], sm = 0; ici q;
!   for (q = 1; q < 4; q++) if (o[8 + q] > mx) mx = o[8 + q];
!   for (q = 0; q < 4; q++) { pi[q] = icnexp(o[8 + q] - mx); sm += pi[q]; }
!   for (q = 0; q < 4; q++) { float ls = o[4 + q] < -3.0f ? -3.0f : o[4 + q] > 5.0f ? 5.0f : o[4 + q]; pi[q] = pi[q] / sm; mu[q] = anc + 32.0f * o[q]; s[q] = icnexp(ls); }
! }
! /* F = sigma(z) et G = 1 - F calculés séparément (pas de perte de précision dans les queues) */
! __attribute__((optimize("fp-contract=off"))) void icnn_fg(float z, float *F, float *G) { float ez = icnexp(-z); *F = 1.0f / (1.0f + ez); *G = ez / (1.0f + ez); }
! /* le gradient de -ln P(v) par rapport aux 12 sorties */
! __attribute__((optimize("fp-contract=off"))) void icnn_grad_sortie(const float *o, float anc, ici v, float *go) {
!   float pi[4], mu[4], s[4], Pk[4], dmu[4], dls[4], P = 0; ici q;
!   icnn_melange(o, anc, pi, mu, s);
!   for (q = 0; q < 4; q++) {
!     float inv = 1.0f / s[q], a = ((float)v - 0.5f - mu[q]) * inv, b = ((float)v + 0.5f - mu[q]) * inv, Fa = 0.0f, Ga = 1.0f, Fb = 1.0f, Gb = 0.0f, da, db;
!     if (v > 0) icnn_fg(a, &Fa, &Ga);
!     if (v < 255) icnn_fg(b, &Fb, &Gb);
!     da = v <= 0 ? 0.0f : Fa * Ga; db = v >= 255 ? 0.0f : Fb * Gb;
!     Pk[q] = (v > 0 && a > 0.0f) ? Ga - Gb : Fb - Fa; dmu[q] = (da - db) * inv; dls[q] = a * da - b * db; P += pi[q] * Pk[q];
!   }
!   if (P < 1e-30f) P = 1e-30f;
!   for (q = 0; q < 4; q++) {
!     float w = pi[q] / P;
!     go[8 + q] = pi[q] - w * Pk[q]; go[q] = -w * dmu[q] * 32.0f; go[4 + q] = (o[4 + q] > -3.0f && o[4 + q] < 5.0f) ? -w * dls[q] : 0.0f;
!   }
!   for (q = 12; q < NNNO; q++) go[q] = 0;
! }
! /* passe arrière : ajoute le gradient de cet exemple dans G */
! __attribute__((optimize("fp-contract=off"))) void icnn_arriere(const struct icnnp *P, struct icnnp *G, const float *x, const float *h1, const float *h2, const float *go) {
!   float gz2[NNH2] __attribute__((aligned(32))), gz1[NNH1] __attribute__((aligned(32))); ici i, j;
!   for (i = 0; i < NNH2; i++) for (j = 0; j < NNNO; j += 8) *(icf8 *)(G->w3 + i * NNNO + j) += h2[i] * *(const icf8 *)(go + j);
!   for (j = 0; j < NNNO; j += 8) *(icf8 *)(G->b3 + j) += *(const icf8 *)(go + j);
!   for (i = 0; i < NNH2; i++) { float sg = 0; for (j = 0; j < 12; j++) sg += P->w3[i * NNNO + j] * go[j]; gz2[i] = sg * (1.0f - h2[i] * h2[i]); }
!   for (i = 0; i < NNH1; i++) for (j = 0; j < NNH2; j += 8) *(icf8 *)(G->w2 + i * NNH2 + j) += h1[i] * *(const icf8 *)(gz2 + j);
!   for (j = 0; j < NNH2; j += 8) *(icf8 *)(G->b2 + j) += *(const icf8 *)(gz2 + j);
!   for (i = 0; i < NNH1; i++) { icf8 a = {0, 0, 0, 0, 0, 0, 0, 0}; float sg;
!     for (j = 0; j < NNH2; j += 8) a += *(const icf8 *)(P->w2 + i * NNH2 + j) * *(const icf8 *)(gz2 + j);
!     sg = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7])); gz1[i] = sg * (1.0f - h1[i] * h1[i]); }
!   for (i = 0; i < NNNI; i++) for (j = 0; j < NNH1; j += 8) *(icf8 *)(G->w1 + i * NNH1 + j) += x[i] * *(const icf8 *)(gz1 + j);
!   for (j = 0; j < NNH1; j += 8) *(icf8 *)(G->b1 + j) += *(const icf8 *)(gz1 + j);
! }
! /* un pas d'Adam sur le plan k (gradient moyen du lot), puis le gradient remis à zéro */
! __attribute__((optimize("fp-contract=off"))) void icnn_adam(struct icnn *N, ici k, float lr, float invB) {
!   float *w = (float *)&N->p[k], *m = (float *)&N->m[k], *v = (float *)&N->v[k], *g = (float *)&N->g[k]; ici i, n = (ici)(sizeof(struct icnnp) / 4);
!   for (i = 0; i < n; i++) { float gi = g[i] * invB; m[i] = 0.9f * m[i] + 0.1f * gi; v[i] = 0.999f * v[i] + 0.001f * (gi * gi);
!     w[i] = w[i] - lr * (m[i] / N->c1) / (__builtin_sqrtf(v[i] / N->c2) + 1e-8f); g[i] = 0; }
! }
! /* le réseau neuf (dans la mémoire du codeur) : poids tirés au hasard (tirage fixé, loi uniforme de même variance que la
!    normale de l'essai JAX) */
! void icnn_init(struct icnn *N, ici ver) {   /* (c63) ver : le tirage de départ suit le nombre d'entrées */
!   ici k, i, j; icw r = 0x9E3779B9u; char *z = (char *)N; icq zi;
!   for (zi = 0; zi < (icq)sizeof(struct icnn); zi++) z[zi] = 0;
! #define ICNNALEA(sc) (r ^= r << 13, r ^= r >> 17, r ^= r << 5, ((float)(r >> 8) * (1.0f / 16777216.0f) * 2.0f - 1.0f) * (sc))
!   for (k = 0; k < 3; k++) { ici ni = ver >= 14 ? 28 + 5 * k : 24 + 3 * k;   /* (c63, nncr, nnerr) */ float s1 = 1.7320508f / __builtin_sqrtf((float)ni), s2 = 1.7320508f / __builtin_sqrtf((float)NNH1), s3 = 1.7320508f / __builtin_sqrtf((float)NNH2);
!     for (i = 0; i < ni; i++) for (j = 0; j < NNH1; j++) N->p[k].w1[i * NNH1 + j] = ICNNALEA(s1);
!     for (i = 0; i < NNH1; i++) for (j = 0; j < NNH2; j++) N->p[k].w2[i * NNH2 + j] = ICNNALEA(s2);
!     for (i = 0; i < NNH2; i++) for (j = 0; j < 12; j++) N->p[k].w3[i * NNNO + j] = ICNNALEA(s3); }
! #undef ICNNALEA
!   N->t1 = 1; N->t2 = 1; N->rng = 0x2545F491u;
! }
! /* (c61) une part c de l'étape d'apprentissage : les exemples c NNB / NNCH à (c + 1) NNB / NNCH - 1, dans l'ordre, leur
!    gradient dans gch[c] ; mêmes calculs quel que soit le fil qui la fait */
! __attribute__((optimize("fp-contract=off"))) void icnn_part_g(struct icetat *e, ici c) {
!   struct icnn *N = (struct icnn *)e->nnl; ici s, k, s0 = c * (NNB / NNCH), s1 = s0 + NNB / NNCH;
!   float in[NNNI] __attribute__((aligned(32))), h1[NNH1] __attribute__((aligned(32))), h2[NNH2] __attribute__((aligned(32))), o[NNNO] __attribute__((aligned(32))), go[NNNO] __attribute__((aligned(32))), anc;
!   { float *z = (float *)&N->gch[c][0]; ici i, n = 3 * (ici)(sizeof(struct icnnp) / 4); for (i = 0; i < n; i++) z[i] = 0; }
!   for (s = s0; s < s1; s++) {
!     icw q = N->spos[s]; ici ys = N->y0 + (ici)(q / (icw)e->W), xs = (ici)(q % (icw)e->W);
!     for (k = 0; k < 3; k++) { icnn_entrees(e, xs, ys, k, in, &anc); icnn_avant(&N->p[k], in, h1, h2, o); icnn_grad_sortie(o, anc, e->px[((icq)ys * e->W + xs) * 3 + k], go); icnn_arriere(&N->p[k], &N->gch[c][k], in, h1, h2, go); }
!   }
! }
! /* (essai nnavx2) la chaîne d'un exemple en copie AVX2 (x86-64 seulement) */
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! __attribute__((optimize("fp-contract=off"), target("avx2"))) float icnexp_a(float x) {
!   float n, r, p; union { float f; icw u; } t;
!   if (x < -87.0f) x = -87.0f; if (x > 88.0f) x = 88.0f;
!   n = (float)(ici)(x * 1.44269504f + (x >= 0 ? 0.5f : -0.5f));
!   r = x - n * 0.693359375f; r = r + n * 2.12194440e-4f;
!   p = 1.9875691500e-4f; p = p * r + 1.3981999507e-3f; p = p * r + 8.3334519073e-3f; p = p * r + 4.1665795894e-2f; p = p * r + 1.6666665459e-1f; p = p * r + 5.0000001201e-1f;
!   p = p * (r * r) + r + 1.0f;
!   t.u = (icw)((ici)n + 127) << 23;
!   return p * t.f;
! }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) float icnn_tanh_a(float z) { return 1.0f - 2.0f / (1.0f + icnexp_a(2.0f * z)); }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_entrees_a(const struct icetat *e, ici x, ici y, ici k, float *in, float *anc) {
!   static const signed char OFF[24][2] = {{1, 0}, {2, 0}, {3, 0}, {0, 1}, {0, 2}, {0, 3}, {1, 1}, {-1, 1}, {2, 1}, {-2, 1}, {1, 2}, {-1, 2}, {2, 2}, {-2, 2},
!     {3, 1}, {-3, 1}, {1, 3}, {-1, 3}, {4, 0}, {0, 4}, {3, 2}, {-3, 2}, {2, 3}, {-2, 3}};
!   ici Wv = icP(e, x, y, 1, 0, k), Nv = icP(e, x, y, 0, 1, k), a = (Wv + Nv + 1) >> 1, i, c2, n = 24;
!   for (i = 0; i < 24; i++) in[i] = (float)(icP(e, x, y, OFF[i][0], OFF[i][1], k) - a) * 0.03125f;
!   for (c2 = 0; c2 < k && c2 < 2; c2++) {
!     ici W2 = icP(e, x, y, 1, 0, c2), N2 = icP(e, x, y, 0, 1, c2), a2 = (W2 + N2 + 1) >> 1;
!     in[n++] = (float)(e->px[((icq)y * e->W + x) * e->NC + c2] - a2) * 0.03125f; in[n++] = (float)(W2 - a2) * 0.03125f;
!     if (e->ver >= 14) { in[n++] = (float)(icP(e, x, y, 1, 1, c2) - a2) * 0.03125f; in[n++] = (float)(icP(e, x, y, -1, 1, c2) - a2) * 0.03125f; }   /* (c63, nncr) */
!     else in[n++] = (float)(N2 - a2) * 0.03125f;
!   }
!   if (e->ver >= 14) {   /* (c63, nnerr) les erreurs du réseau en W, N, NW, NE, puis celles des couleurs déjà codées du pixel */
!     static const signed char EO[4][2] = {{1, 0}, {0, 1}, {1, 1}, {-1, 1}}; ici q2;
!     for (q2 = 0; q2 < 4; q2++) { ici xx = x - EO[q2][0], yy = y - EO[q2][1];
!       in[n++] = (xx < 0 || xx >= e->W || yy < 0) ? 0.0f : (float)((ici)e->px[((icq)yy * e->W + xx) * e->NC + k] * 8 - (ici)e->nnm[((icq)yy * e->W + xx) * 3 + k]) * 0.00390625f; }
!     for (c2 = 0; c2 < k && c2 < 2; c2++) in[n++] = (float)((ici)e->px[((icq)y * e->W + x) * e->NC + c2] * 8 - (ici)e->nnm[((icq)y * e->W + x) * 3 + c2]) * 0.00390625f; }
!   for (; n < NNNI; n++) in[n] = 0;
!   *anc = (float)a;
! }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_avant_a(const struct icnnp *P, const float *x, float *h1, float *h2, float *o) {
!   ici i, j;
!   for (j = 0; j < NNH1; j += 8) { icf8 a = *(const icf8 *)(P->b1 + j); for (i = 0; i < NNNI; i++) a += x[i] * *(const icf8 *)(P->w1 + i * NNH1 + j); *(icf8 *)(h1 + j) = a; }
!   for (j = 0; j < NNH1; j++) h1[j] = icnn_tanh_a(h1[j]);
!   for (j = 0; j < NNH2; j += 8) { icf8 a = *(const icf8 *)(P->b2 + j); for (i = 0; i < NNH1; i++) a += h1[i] * *(const icf8 *)(P->w2 + i * NNH2 + j); *(icf8 *)(h2 + j) = a; }
!   for (j = 0; j < NNH2; j++) h2[j] = icnn_tanh_a(h2[j]);
!   for (j = 0; j < NNNO; j += 8) { icf8 a = *(const icf8 *)(P->b3 + j); for (i = 0; i < NNH2; i++) a += h2[i] * *(const icf8 *)(P->w3 + i * NNNO + j); *(icf8 *)(o + j) = a; }
! }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_melange_a(const float *o, float anc, float *pi, float *mu, float *s) {
!   float mx = o[8], sm = 0; ici q;
!   for (q = 1; q < 4; q++) if (o[8 + q] > mx) mx = o[8 + q];
!   for (q = 0; q < 4; q++) { pi[q] = icnexp_a(o[8 + q] - mx); sm += pi[q]; }
!   for (q = 0; q < 4; q++) { float ls = o[4 + q] < -3.0f ? -3.0f : o[4 + q] > 5.0f ? 5.0f : o[4 + q]; pi[q] = pi[q] / sm; mu[q] = anc + 32.0f * o[q]; s[q] = icnexp_a(ls); }
! }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_fg_a(float z, float *F, float *G) { float ez = icnexp_a(-z); *F = 1.0f / (1.0f + ez); *G = ez / (1.0f + ez); }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_grad_sortie_a(const float *o, float anc, ici v, float *go) {
!   float pi[4], mu[4], s[4], Pk[4], dmu[4], dls[4], P = 0; ici q;
!   icnn_melange_a(o, anc, pi, mu, s);
!   for (q = 0; q < 4; q++) {
!     float inv = 1.0f / s[q], a = ((float)v - 0.5f - mu[q]) * inv, b = ((float)v + 0.5f - mu[q]) * inv, Fa = 0.0f, Ga = 1.0f, Fb = 1.0f, Gb = 0.0f, da, db;
!     if (v > 0) icnn_fg_a(a, &Fa, &Ga);
!     if (v < 255) icnn_fg_a(b, &Fb, &Gb);
!     da = v <= 0 ? 0.0f : Fa * Ga; db = v >= 255 ? 0.0f : Fb * Gb;
!     Pk[q] = (v > 0 && a > 0.0f) ? Ga - Gb : Fb - Fa; dmu[q] = (da - db) * inv; dls[q] = a * da - b * db; P += pi[q] * Pk[q];
!   }
!   if (P < 1e-30f) P = 1e-30f;
!   for (q = 0; q < 4; q++) {
!     float w = pi[q] / P;
!     go[8 + q] = pi[q] - w * Pk[q]; go[q] = -w * dmu[q] * 32.0f; go[4 + q] = (o[4 + q] > -3.0f && o[4 + q] < 5.0f) ? -w * dls[q] : 0.0f;
!   }
!   for (q = 12; q < NNNO; q++) go[q] = 0;
! }
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_arriere_a(const struct icnnp *P, struct icnnp *G, const float *x, const float *h1, const float *h2, const float *go) {
!   float gz2[NNH2] __attribute__((aligned(32))), gz1[NNH1] __attribute__((aligned(32))); ici i, j;
!   for (i = 0; i < NNH2; i++) for (j = 0; j < NNNO; j += 8) *(icf8 *)(G->w3 + i * NNNO + j) += h2[i] * *(const icf8 *)(go + j);
!   for (j = 0; j < NNNO; j += 8) *(icf8 *)(G->b3 + j) += *(const icf8 *)(go + j);
!   for (i = 0; i < NNH2; i++) { float sg = 0; for (j = 0; j < 12; j++) sg += P->w3[i * NNNO + j] * go[j]; gz2[i] = sg * (1.0f - h2[i] * h2[i]); }
!   for (i = 0; i < NNH1; i++) for (j = 0; j < NNH2; j += 8) *(icf8 *)(G->w2 + i * NNH2 + j) += h1[i] * *(const icf8 *)(gz2 + j);
!   for (j = 0; j < NNH2; j += 8) *(icf8 *)(G->b2 + j) += *(const icf8 *)(gz2 + j);
!   for (i = 0; i < NNH1; i++) { icf8 a = {0, 0, 0, 0, 0, 0, 0, 0}; float sg;
!     for (j = 0; j < NNH2; j += 8) a += *(const icf8 *)(P->w2 + i * NNH2 + j) * *(const icf8 *)(gz2 + j);
!     sg = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7])); gz1[i] = sg * (1.0f - h1[i] * h1[i]); }
!   for (i = 0; i < NNNI; i++) for (j = 0; j < NNH1; j += 8) *(icf8 *)(G->w1 + i * NNH1 + j) += x[i] * *(const icf8 *)(gz1 + j);
!   for (j = 0; j < NNH1; j += 8) *(icf8 *)(G->b1 + j) += *(const icf8 *)(gz1 + j);
! }
! /* (c61) une part c de l'étape d'apprentissage : les exemples c NNB / NNCH à (c + 1) NNB / NNCH - 1, dans l'ordre, leur
!    gradient dans gch[c] ; mêmes calculs quel que soit le fil qui la fait */
! __attribute__((optimize("fp-contract=off"), target("avx2"))) void icnn_part_a(struct icetat *e, ici c) {
!   struct icnn *N = (struct icnn *)e->nnl; ici s, k, s0 = c * (NNB / NNCH), s1 = s0 + NNB / NNCH;
!   float in[NNNI] __attribute__((aligned(32))), h1[NNH1] __attribute__((aligned(32))), h2[NNH2] __attribute__((aligned(32))), o[NNNO] __attribute__((aligned(32))), go[NNNO] __attribute__((aligned(32))), anc;
!   { float *z = (float *)&N->gch[c][0]; ici i, n = 3 * (ici)(sizeof(struct icnnp) / 4); for (i = 0; i < n; i++) z[i] = 0; }
!   for (s = s0; s < s1; s++) {
!     icw q = N->spos[s]; ici ys = N->y0 + (ici)(q / (icw)e->W), xs = (ici)(q % (icw)e->W);
!     for (k = 0; k < 3; k++) { icnn_entrees_a(e, xs, ys, k, in, &anc); icnn_avant_a(&N->p[k], in, h1, h2, o); icnn_grad_sortie_a(o, anc, e->px[((icq)ys * e->W + xs) * 3 + k], go); icnn_arriere_a(&N->p[k], &N->gch[c][k], in, h1, h2, go); }
!   }
! }
! #else
! void icnn_part_a(struct icetat *e, ici c) { icnn_part_g(e, c); }
! #endif
! void icnn_part(struct icetat *e, ici c) { if (e->avx2) icnn_part_a(e, c); else icnn_part_g(e, c); }   /* (essai nnavx2) */
! /* au début de la ligne y : NNK pas d'apprentissage sur des exemples des NNFEN lignes d'avant (toutes codées) */
! __attribute__((optimize("fp-contract=off"))) void icnn_apprend(struct icetat *e, ici y) {
!   struct icnn *N = (struct icnn *)e->nnl; ici st, s, k, y0 = y - NNFEN < 0 ? 0 : y - NNFEN; icw tot = (icw)(y - y0) * (icw)e->W;
!   struct icpool *P = e->pool; ici ng = P ? P->ng : 1, c;
!   N->y0 = y0;
!   for (st = 0; st < NNK; st++) {
!     for (s = 0; s < NNB; s++) { N->rng ^= N->rng << 13; N->rng ^= N->rng >> 17; N->rng ^= N->rng << 5; N->spos[s] = N->rng % tot; }
!     if (ng > 1) {   /* (c61) les parts partagées entre les fils de la réserve (part c : le fil c modulo ng) */
!       icq job = P->nnjob + 1; ici g, qq = 0;
!       __atomic_store_n(&P->nnjob, job, __ATOMIC_RELEASE);
!       for (c = 0; c < NNCH; c++) if (c % ng == 0) icnn_part(e, c);
!       for (g = 1; g < ng; g++) while (__atomic_load_n(&P->g[g].nnfait, __ATOMIC_ACQUIRE) < job) icattente(&qq);
!     } else for (c = 0; c < NNCH; c++) icnn_part(e, c);
!     for (k = 0; k < 3; k++) {   /* (c61) la somme des parts, toujours dans le même ordre */
!       float *g = (float *)&N->g[k]; ici i, n = (ici)(sizeof(struct icnnp) / 4);
!       for (i = 0; i < n; i++) { float t = 0; for (c = 0; c < NNCH; c++) t += ((const float *)&N->gch[c][k])[i]; g[i] = t; }
!     }
!     N->t1 *= 0.9f; N->t2 *= 0.999f; N->c1 = 1.0f - N->t1; N->c2 = 1.0f - N->t2;
!     for (k = 0; k < 3; k++) icnn_adam(N, k, NNLR, 1.0f / (float)NNB);
!   }
! }
! /* F et G de chaque composante du mélange du plan k à la borne t (valeurs < t) */
! __attribute__((optimize("fp-contract=off"))) void icnn_borne(const struct icnn *N, ici k, ici t, float *F, float *G) {
!   ici q;
!   for (q = 0; q < 4; q++) {
!     if (t <= 0) { F[q] = 0.0f; G[q] = 1.0f; } else if (t >= 256) { F[q] = 1.0f; G[q] = 0.0f; }
!     else icnn_fg((((float)t - 0.5f) - N->mu[k][q]) / N->s[k][q], &F[q], &G[q]);
!   }
! }
! /* la probabilité du mélange entre deux bornes (borne du bas à droite du centre : par les G, sinon par les F) */
! __attribute__((optimize("fp-contract=off"))) float icnn_entre(const struct icnn *N, ici k, const float *Fa, const float *Ga, const float *Fb, const float *Gb) {
!   float c = 0; ici q;
!   for (q = 0; q < 4; q++) c += N->pi[k][q] * (Fa[q] > 0.5f ? Ga[q] - Gb[q] : Fb[q] - Fa[q]);
!   return c;
! }
! /* au début de la couleur k : le mélange du pixel, l'intervalle [0, 256), et la moyenne (prédicteur) */
! __attribute__((optimize("fp-contract=off"))) ici icnn_pixel(struct icetat *e, ici x, ici y, ici k) {
!   struct icnn *N = (struct icnn *)e->nnl; float in[NNNI] __attribute__((aligned(32))), h1[NNH1] __attribute__((aligned(32))), h2[NNH2] __attribute__((aligned(32))), o[NNNO] __attribute__((aligned(32))), anc, m = 0; ici q, r;
!   icnn_entrees(e, x, y, k, in, &anc); icnn_avant(&N->p[k], in, h1, h2, o); icnn_melange(o, anc, N->pi[k], N->mu[k], N->s[k]);
!   for (q = 0; q < 4; q++) m += N->pi[k][q] * N->mu[k][q];
!   { float mc = m < -500.0f ? -500.0f : m > 750.0f ? 750.0f : m; e->nnm[((icq)y * e->W + x) * 3 + k] = (short)(ici)(mc * 8.0f + (mc >= 0.0f ? 0.5f : -0.5f)); }   /* (c63, nnerr) */
!   for (q = 0; q < 4; q++) { N->Flo[q] = 0.0f; N->Glo[q] = 1.0f; N->Fhi[q] = 1.0f; N->Ghi[q] = 0.0f; }
!   r = (ici)(m + 0.5f); return r < 0 ? 0 : r > 255 ? 255 : r;
! }
! /* (c61) l'entrée du bit j de la couleur k (préfixe c0) : la probabilité du bit selon le réseau, ramenée aux valeurs encore
!    possibles, étirée ; garde F et G de la borne du milieu pour la mise à jour */
! /* (essai nnmf) la confiance du réseau pour le bit en cours : 0 (pas de réseau), 1, 2, 3 */
! inline __attribute__((always_inline)) ici icnnq(const struct icetat *e, ici v) { ici a = v < 0 ? -v : v; return !e->nnl ? 0 : a < 256 ? 1 : a < 768 ? 2 : 3; }
! __attribute__((optimize("fp-contract=off"))) ici icnn_bit(struct icetat *e, ici k, ici j, ici c0) {
!   struct icnn *N = (struct icnn *)e->nnl; ici b0 = (c0 << (j + 1)) - 256, p16; float den, p1;
!   icnn_borne(N, k, b0 + (1 << j), N->Fm, N->Gm); den = icnn_entre(N, k, N->Flo, N->Glo, N->Fhi, N->Ghi);
!   p1 = den > 1e-30f ? icnn_entre(N, k, N->Fm, N->Gm, N->Fhi, N->Ghi) / den : 0.5f;
!   p16 = (ici)(p1 * 65536.0f + 0.5f); if (p16 < 1) p16 = 1; if (p16 > 65535) p16 = 65535;
!   return icstretch(e, p16);
! }
! /* (c61) après le bit : le nouvel intervalle des valeurs possibles */
! void icnn_maj(struct icetat *e, ici bit) {
!   struct icnn *N = (struct icnn *)e->nnl; ici q;
!   if (bit) for (q = 0; q < 4; q++) { N->Flo[q] = N->Fm[q]; N->Glo[q] = N->Gm[q]; } else for (q = 0; q < 4; q++) { N->Fhi[q] = N->Fm[q]; N->Ghi[q] = N->Gm[q]; }
! }
! /* ---------- un pixel (codage ou décodage selon e->dec) ---------- */
! /* (c66) la 2e vue : la valeur de la couleur k du pixel pi (les couleurs avant k sont codées) */
! inline __attribute__((always_inline)) ici icvaleur2(const struct icetat *e, icq pi, ici k, ici v) {
!   if (e->NC < 3 || k <= e->kG) return v;
!   if (e->tr & 8) return (e->px[pi * e->NC + e->kG] - v + e->off[k - e->kG - 1]) & 255;
!   return v - e->px[pi * e->NC + k - 1];
! }
! /* (c66) voisins dans la 2e vue (mêmes règles que icP et icoct) */
! inline __attribute__((always_inline)) ici icPS(const struct icetat *e, const short *px, ici x, ici y, ici dx, ici dy, ici k) {
!   ici xx = x - dx, yy = y - dy;
!   if (dy == 0) {
!     if (xx < 0) return y > 0 ? px[((icq)(y - 1) * e->W) * e->NC + k] : 128;
!     return px[((icq)y * e->W + xx) * e->NC + k];
!   }
!   if (yy < 0) {
!     if (y == 0) return x > 0 ? px[((icq)x - 1) * e->NC + k] : 128;
!     yy = 0;
!   }
!   if (xx < 0) xx = 0; if (xx >= e->W) xx = e->W - 1;
!   return px[((icq)yy * e->W + xx) * e->NC + k];
! }
! inline __attribute__((always_inline)) ici icoctS(const struct icetat *e, const short *px, ici x, ici y, ici a, ici b, ici k, ici dd) {
!   ici xx = x - a, yy = y - b; icq s;
!   if (yy < 0 || xx < 0 || xx >= e->W) return 0;
!   s = ((icq)yy * e->W + xx) * e->NC + k - dd;
!   return s < 0 ? 0 : px[s];
! }
! /* (c66) tous les prédicteurs dans la 2e vue (valeurs de la vue, mêmes formules que icpixel) ; *nplanp : combien du plan
!    seul ; TRV : la façon de coder vue de la 2e vue (sous-pixels seulement en vue brute) */
! ici icvue2t(struct icetat *e, const short *PXV, ici x, ici y, ici k, icq pi, ici TRV, ici tmn, icq *tmc, ici *tms, ici *pred, ici *spr, ici *nplanp) {
!   ici W = e->W, NC = e->NC, npred = 0, nplan, ref = k > e->kG ? k - 1 : -1;
!     ici Wv = icPS(e, PXV, x, y, 1, 0, k), WWv = icPS(e, PXV, x, y, 2, 0, k), WWWv = icPS(e, PXV, x, y, 3, 0, k), Nv = icPS(e, PXV, x, y, 0, 1, k), NNv = icPS(e, PXV, x, y, 0, 2, k), NNNv = icPS(e, PXV, x, y, 0, 3, k);
!     ici NWv = icPS(e, PXV, x, y, 1, 1, k), NEv = icPS(e, PXV, x, y, -1, 1, k), NEEv = icPS(e, PXV, x, y, -2, 1, k), NWWv = icPS(e, PXV, x, y, 2, 1, k), NNEv = icPS(e, PXV, x, y, -1, 2, k), NNWv = icPS(e, PXV, x, y, 1, 2, k);
!     ici NNEEv = icPS(e, PXV, x, y, -2, 2, k), NNWWv = icPS(e, PXV, x, y, 2, 2, k), NEEEv = icPS(e, PXV, x, y, -3, 1, k), NNNEEv = icPS(e, PXV, x, y, -2, 3, k);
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
!     {   /* (v3, essai p2) prédicteurs de plus ; spr : l'écart de la paire de pixels qui donne la tendance */
!       ici W4 = icPS(e, PXV, x, y, 4, 0, k), W5 = icPS(e, PXV, x, y, 5, 0, k), W6 = icPS(e, PXV, x, y, 6, 0, k), N4 = icPS(e, PXV, x, y, 0, 4, k), N5 = icPS(e, PXV, x, y, 0, 5, k), N6 = icPS(e, PXV, x, y, 0, 6, k);
!       ici N3W3 = icPS(e, PXV, x, y, 3, 3, k), N2W4 = icPS(e, PXV, x, y, 4, 2, k), N4E2 = icPS(e, PXV, x, y, -2, 4, k), N6E2 = icPS(e, PXV, x, y, -2, 6, k), N2E4 = icPS(e, PXV, x, y, -4, 2, k), N3E = icPS(e, PXV, x, y, -1, 3, k);
!       ici N2E3 = icPS(e, PXV, x, y, -3, 2, k), N3E3 = icPS(e, PXV, x, y, -3, 3, k), N4W2 = icPS(e, PXV, x, y, 2, 4, k), NW3 = icPS(e, PXV, x, y, 3, 1, k), N3W4 = icPS(e, PXV, x, y, 4, 3, k), N3W2 = icPS(e, PXV, x, y, 2, 3, k);
!       ici N3W = icPS(e, PXV, x, y, 1, 3, k), N4W = icPS(e, PXV, x, y, 1, 4, k), N4E = icPS(e, PXV, x, y, -1, 4, k), NE4 = icPS(e, PXV, x, y, -4, 1, k), NE5 = icPS(e, PXV, x, y, -5, 1, k), NE6 = icPS(e, PXV, x, y, -6, 1, k);
!       ici NE7 = icPS(e, PXV, x, y, -7, 1, k), NW4 = icPS(e, PXV, x, y, 4, 1, k), N4W4 = icPS(e, PXV, x, y, 4, 4, k), N4E4 = icPS(e, PXV, x, y, -4, 4, k), N2W3 = icPS(e, PXV, x, y, 3, 2, k);
!       ici lo4 = Nv, hi4 = Nv, t;
!       if (Wv < lo4) lo4 = Wv; if (Wv > hi4) hi4 = Wv; if (NEv < lo4) lo4 = NEv; if (NEv > hi4) hi4 = NEv; if (NWv < lo4) lo4 = NWv; if (NWv > hi4) hi4 = NWv;
! #define P2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define P2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define P2A(a, b) do { spr[npred] = icabs((a) - (b)); pred[npred++] = ((a) + (b) + 1) >> 1; } while (0)
! #define P2C(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2S(Wv, NNEv, NEv); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       t = 3 * Nv - 3 * NNv + NNNv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       t = 3 * Wv - 3 * WWv + WWWv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       if (e->ver >= 3) P2C(0);   /* (c55, essai pk0) */
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(Wv, NEEv, NEEEv); P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       {   /* GAP (CALIC) */
!         ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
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
! #undef P2S
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     spr[0] = icabs(Wv - WWv); spr[1] = icabs(Nv - NNv); spr[2] = icabs(NWv - NNWWv); spr[3] = icabs(NEv - NNEEv); spr[4] = icabs(Nv - NWv);
!     spr[5] = icabs(Wv - Nv); spr[6] = icabs(Wv - Nv); spr[7] = icabs(NEv - NNEv); spr[8] = icabs(Wv - WWv); spr[9] = icabs(Nv - NNv);
!     spr[10] = icabs(NEv - Nv); spr[11] = icabs(Wv - NEv); spr[12] = icabs(NWv - NNWv); spr[13] = icabs(Wv - NWWv); spr[14] = 0;
!     spr[15] = 0; spr[16] = icabs(NEEv - NEv); spr[17] = icabs(Wv - NEEv); spr[18] = 0; spr[19] = 0; spr[20] = 0; spr[21] = 0;
!     spr[22] = 0; spr[23] = icabs(NEv - NWv); spr[24] = 0; spr[25] = 0; spr[26] = icabs(NNEv - NNv); spr[27] = icabs(NEEEv - Wv);
!     if (ref >= 0) {
!       ici c = PXV[pi * NC + ref];
!       ici Wr = icPS(e, PXV, x, y, 1, 0, ref), Nr = icPS(e, PXV, x, y, 0, 1, ref), NWr = icPS(e, PXV, x, y, 1, 1, ref), NEr = icPS(e, PXV, x, y, -1, 1, ref);
!       ici WWr = icPS(e, PXV, x, y, 2, 0, ref), NNr = icPS(e, PXV, x, y, 0, 2, ref), NNEr = icPS(e, PXV, x, y, -1, 2, ref), NNWr = icPS(e, PXV, x, y, 1, 2, ref);
!       pred[npred++] = c;
!       pred[npred++] = Wv + c - Wr; pred[npred++] = Nv + c - Nr; pred[npred++] = NWv + c - NWr; pred[npred++] = NEv + c - NEr;
!       pred[npred++] = icavg2(Wv, Wv + c - Wr); pred[npred++] = icavg2(Nv, Nv + c - Nr);
!       pred[npred++] = (Wv + Nv - NWv) + c - (Wr + Nr - NWr);
!       pred[npred++] = (Nv + NEv - NNEv) + c - (Nr + NEr - NNEr);
!       pred[npred++] = icmed(Wv, Nv, NWv) + c - icmed(Wr, Nr, NWr);
!       pred[npred++] = (2 * Wv - WWv) + c - (2 * Wr - WWr); pred[npred++] = (2 * Nv - NNv) + c - (2 * Nr - NNr);
!       pred[npred++] = (Wv + NEv - Nv) + c - (Wr + NEr - Nr); pred[npred++] = NNv + c - NNr; pred[npred++] = WWv + c - WWr;
!       pred[npred++] = (Nv + NWv - NNWv) + c - (Nr + NWr - NNWr);
!       { ici b0 = nplan;
!         spr[b0] = icabs((Wv - Wr) - (Nv - Nr)); spr[b0 + 1] = icabs(c - Wr); spr[b0 + 2] = icabs(c - Nr); spr[b0 + 3] = icabs(c - NWr); spr[b0 + 4] = icabs(c - NEr);
!         spr[b0 + 5] = icabs(c - Wr); spr[b0 + 6] = icabs(c - Nr); spr[b0 + 7] = icabs(c - (Wr + Nr - NWr)); spr[b0 + 8] = icabs(c - (Nr + NEr - NNEr));
!         spr[b0 + 9] = icabs(c - icmed(Wr, Nr, NWr)); spr[b0 + 10] = icabs(c - (2 * Wr - WWr)); spr[b0 + 11] = icabs(c - (2 * Nr - NNr));
!         spr[b0 + 12] = icabs(c - (Wr + NEr - Nr)); spr[b0 + 13] = icabs(c - NNr); spr[b0 + 14] = icabs(c - WWr); spr[b0 + 15] = icabs(c - (Nr + NWr - NNWr)); }
!       if (k - 2 >= e->kG) {
!         ici c2 = PXV[pi * NC + k - 2];
!         ici W2 = icPS(e, PXV, x, y, 1, 0, k - 2), N2 = icPS(e, PXV, x, y, 0, 1, k - 2), NW2 = icPS(e, PXV, x, y, 1, 1, k - 2), NE2 = icPS(e, PXV, x, y, -1, 1, k - 2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!         spr[npred - 4] = icabs(c2 - W2); spr[npred - 3] = icabs(c2 - N2); spr[npred - 2] = icabs(c2 - (W2 + N2 - NW2)); spr[npred - 1] = icabs(c2 - NE2);
!       }
!     }
!     if (ref >= 0) {   /* (v3, essai x2) */
!       ici c = PXV[pi * NC + ref];
!       ici Wr = icPS(e, PXV, x, y, 1, 0, ref), Nr = icPS(e, PXV, x, y, 0, 1, ref), NWr = icPS(e, PXV, x, y, 1, 1, ref), NEr = icPS(e, PXV, x, y, -1, 1, ref);
!       ici WWr = icPS(e, PXV, x, y, 2, 0, ref), NNr = icPS(e, PXV, x, y, 0, 2, ref);
!       ici NNNr = icPS(e, PXV, x, y, 0, 3, ref), WWWr = icPS(e, PXV, x, y, 3, 0, ref), NEEr = icPS(e, PXV, x, y, -2, 1, ref), NNEEr = icPS(e, PXV, x, y, -2, 2, ref), NWWr = icPS(e, PXV, x, y, 2, 1, ref);
! #define X2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define X2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define X2P(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org); } while (0)
!       X2P(c, Nr, Nv); X2P(c, Wr, Wv); X2P(c, NEr, NEv); X2P(c, NNr, NNv); X2P(c, NWr, NWv); X2P(c, WWr, WWv);
!       X2S(c, NWr, NWv); X2S(c, NNEEr, NEv);
!       X2T(c, (-3 * WWr + 8 * Wr + (NEEr * 2 - NNEEr)) / 6, (-3 * WWv + 8 * Wv + (NEEv * 2 - NNEEv)) / 6);
!       X2T(c, (WWr + NEEr * 2 - NNEEr + 1) >> 1, (WWv + NEEv * 2 - NNEEv + 1) >> 1);
!       X2T(c, Nr + NNr - NNNr, Nv + NNv - NNNv); X2T(c, Wr + WWr - WWWr, Wv + WWv - WWWv); X2T(c, Wr + NEEr - NEr, Wv + NEEv - NEv);
!       X2T(c, NEr + NWr - NNr, NEv + NWv - NNv); X2T(c, NWr + Wr - NWWr, NWv + Wv - NWWv);
!       if (k - 2 >= e->kG) {
!         ici c2 = PXV[pi * NC + k - 2];
!         ici W2 = icPS(e, PXV, x, y, 1, 0, k - 2), N2 = icPS(e, PXV, x, y, 0, 1, k - 2), NW2 = icPS(e, PXV, x, y, 1, 1, k - 2), NE2 = icPS(e, PXV, x, y, -1, 1, k - 2);
!         ici WW2 = icPS(e, PXV, x, y, 2, 0, k - 2), NN2 = icPS(e, PXV, x, y, 0, 2, k - 2), NNEE2 = icPS(e, PXV, x, y, -2, 2, k - 2);
!         spr[npred] = 0; pred[npred++] = c2;
!         X2S(c2, N2, Nv); X2S(c2, W2, Wv); X2S(c2, NW2, NWv); X2T(c2, NN2, NNv); X2T(c2, WW2, WWv); X2T(c2, NW2, NWv); X2S(c2, NNEE2, NEv);
!         X2T(c2, 2 * N2 - NN2, 2 * Nv - NNv); X2T(c2, 2 * W2 - WW2, 2 * Wv - WWv);
!         X2P(c2, N2, Nv); X2P(c2, W2, Wv); X2P(c2, NE2, NEv);
!       }
! #undef X2T
! #undef X2S
! #undef X2P
!     }
!     if (NC >= 3 && k >= e->kG) {   /* (v3, essai ctp) sous-pixels */
!       ici pos[3], v2, sv, kk2;
!       for (kk2 = e->kG; kk2 < NC && kk2 < e->kG + 3; kk2++) pos[e->ord[kk2]] = kk2;
!       for (v2 = 0; v2 < 2; v2++) {   /* v2 = 0 : R G B de gauche à droite ; 1 : B G R */
!         ici X = e->ord[k], s0 = v2 ? 2 - X : X, L1 = -1, L2 = -1, R1 = -1, pr = Wv, d2;
!         if (!(TRV & 8)) {
!           for (d2 = -2; d2 <= 1; d2++) {
!             ici sp = s0 + d2, po = sp < 0 ? -1 - ((-sp - 1) / 3) : sp / 3, sc = sp - 3 * po, id = v2 ? 2 - sc : sc, vv = -1, kq = pos[id];
!             if (d2 == 0) continue;
!             if (po < 0) vv = icPS(e, PXV, x, y, -po, 0, kq);
!             else if (po == 0 && kq < k) vv = PXV[pi * NC + kq];
!             if (d2 == -1) L1 = vv; else if (d2 == -2) L2 = vv; else R1 = vv;
!           }
!           if (L1 >= 0 && R1 >= 0) pr = (L1 + R1 + 1) >> 1; else if (L1 >= 0 && L2 >= 0) pr = 2 * L1 - L2; else if (L1 >= 0) pr = L1;
!         }
!         sv = L1 >= 0 && R1 >= 0 ? icabs(L1 - R1) : L1 >= 0 && L2 >= 0 ? icabs(L1 - L2) : 0;
!         spr[npred] = sv; pred[npred++] = pr;
!       }
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c53, essai grpab0) groupes A et B de paq8px pour la 1re couleur */
!       ici K1 = NC - 1, K2 = NC - 2;
! #define BP(a, b, kk) icPS(e, PXV, x, y, (a) + 1, (b), kk)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (NC >= 3 && k > e->kG && e->ext) {   /* (c54, Extrême, essai grpab) groupes A et B de paq8px pour les 2e et 3e couleurs */
!       ici K1 = 1, K2 = 2;
! #define BP(a, b, dd) icoctS(e, PXV, x, y, (a), (b), k, dd)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c55, essai grpn0) */
!       ici cc;
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
!       for (cc = 1; cc <= 2; cc++) {
!         ici K = NC - cc, Nc = icPS(e, PXV, x, y, 0, 1, K), NWc = icPS(e, PXV, x, y, 1, 1, K), NNc = icPS(e, PXV, x, y, 0, 2, K), NEc = icPS(e, PXV, x, y, -1, 1, K);
!         ici NNEc = icPS(e, PXV, x, y, -1, 2, K), NNWc = icPS(e, PXV, x, y, 1, 2, K);
!         GT(Wv, Nc, NWc); GS(Wv, Nc, NWc); GT(Nv, Nc, NNc); GS(Nv, Nc, NNc); GT(NEv, NEc, NNEc); GT(NWv, NWc, NNWc);
!         GT(Wv + Nv - NWv, Nc, NWc);
!       }
! #undef GT
! #undef GS
!     }
!     if (e->ver >= 3 && npred + 4 <= ICNPMAX - 8) {   /* (c55, essai tm) */
!       ici i2, c2;
!       if (0) {
!         static const ici OX[6] = {1, 0, 1, -1, 2, 0}, OY[6] = {0, 1, 1, 1, 0, 2};
!         ici tv[24], dx, dy, R2 = e->ext ? 16 : 12; tmn = 0;   /* (c55) fenêtre : Extrême, Maxi */
!         for (i2 = 0; i2 < 6; i2++) for (c2 = 0; c2 < NC; c2++) tv[i2 * NC + c2] = icPS(e, PXV, x, y, OX[i2], OY[i2], c2);
!         for (dy = 0; dy <= R2; dy++) for (dx = -R2; dx <= R2; dx++) {
!           ici cx = x - dx, cy = y - dy, sad = 0, lim = tmn < 8 ? 1 << 30 : tms[7];
!           if ((dy == 0 && dx < 1) || cx < 2 || cx + 1 >= W || cy < 2) continue;
!           for (i2 = 0; i2 < 6 && sad < lim; i2++) { const short *pp = PXV + ((icq)(cy - OY[i2]) * W + cx - OX[i2]) * NC; for (c2 = 0; c2 < NC; c2++) sad += icabs((ici)pp[c2] - tv[i2 * NC + c2]); }
!           if (sad >= lim) continue;
!           { ici j2 = tmn < 8 ? tmn++ : 7; while (j2 > 0 && tms[j2 - 1] > sad) { tms[j2] = tms[j2 - 1]; tmc[j2] = tmc[j2 - 1]; j2--; } tms[j2] = sad; tmc[j2] = (icq)cy * W + cx; }
!         }
!       }
!       if (tmn >= 2) {
!         ici a = PXV[tmc[0] * NC + k], b = PXV[tmc[1] * NC + k], sq = tms[0] / (2 * NC);
!         spr[npred] = sq; pred[npred++] = a;
!         spr[npred] = tms[1] / (2 * NC); pred[npred++] = b;
!         spr[npred] = icabs(a - b); pred[npred++] = (a + b + 1) >> 1;
!         if (k > 0) {   /* la place dont les couleurs déjà codées du pixel ressemblent le plus */
!           ici bj = 0, bd = 1 << 30;
!           for (i2 = 0; i2 < tmn; i2++) { ici d2 = 0; for (c2 = 0; c2 < k; c2++) d2 += icabs((ici)PXV[tmc[i2] * NC + c2] - (ici)PXV[pi * NC + c2]); d2 = d2 * 8 + tms[i2]; if (d2 < bd) { bd = d2; bj = i2; } }
!           spr[npred] = bd / (8 * NC); pred[npred++] = PXV[tmc[bj] * NC + k];
!         } else { spr[npred] = sq; pred[npred++] = a; }
!       } else { for (i2 = 0; i2 < 4; i2++) { spr[npred] = 31; pred[npred++] = Wv; } }   /* (bords) toujours 4 prédicteurs */
!     }
!     if (0) {   /* (c56, essai clip) la couleur d'origine X à 0 ou à 255 (v = G + décalage - X) */
!       ici Gq = PXV[pi * NC + e->kG], of = e->off[k - e->kG - 1];
!       spr[npred] = 0; pred[npred++] = Gq + of;
!       spr[npred] = 0; pred[npred++] = Gq + of - 255;
!     }
!   *nplanp = nplan; return npred;
! }
! /* (c80) la 2e vue en deux parts. icvue2a : ses prédicteurs du plan (ils ne lisent que la couleur k des pixels d'avant) ; rend leur nombre.
!    icvue2b : la suite, à partir de nplan0 prédicteurs déjà rangés dans pred et spr. Les deux à la suite = icvue2t. */
! ici icvue2a(struct icetat *e, const short *PXV, ici x, ici y, ici k, ici *pred, ici *spr) {
!   ici W = e->W, NC = e->NC, npred = 0, nplan, ref = k > e->kG ? k - 1 : -1;
!     ici Wv = icPS(e, PXV, x, y, 1, 0, k), WWv = icPS(e, PXV, x, y, 2, 0, k), WWWv = icPS(e, PXV, x, y, 3, 0, k), Nv = icPS(e, PXV, x, y, 0, 1, k), NNv = icPS(e, PXV, x, y, 0, 2, k), NNNv = icPS(e, PXV, x, y, 0, 3, k);
!     ici NWv = icPS(e, PXV, x, y, 1, 1, k), NEv = icPS(e, PXV, x, y, -1, 1, k), NEEv = icPS(e, PXV, x, y, -2, 1, k), NWWv = icPS(e, PXV, x, y, 2, 1, k), NNEv = icPS(e, PXV, x, y, -1, 2, k), NNWv = icPS(e, PXV, x, y, 1, 2, k);
!     ici NNEEv = icPS(e, PXV, x, y, -2, 2, k), NNWWv = icPS(e, PXV, x, y, 2, 2, k), NEEEv = icPS(e, PXV, x, y, -3, 1, k), NNNEEv = icPS(e, PXV, x, y, -2, 3, k);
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
!     {   /* (v3, essai p2) prédicteurs de plus ; spr : l'écart de la paire de pixels qui donne la tendance */
!       ici W4 = icPS(e, PXV, x, y, 4, 0, k), W5 = icPS(e, PXV, x, y, 5, 0, k), W6 = icPS(e, PXV, x, y, 6, 0, k), N4 = icPS(e, PXV, x, y, 0, 4, k), N5 = icPS(e, PXV, x, y, 0, 5, k), N6 = icPS(e, PXV, x, y, 0, 6, k);
!       ici N3W3 = icPS(e, PXV, x, y, 3, 3, k), N2W4 = icPS(e, PXV, x, y, 4, 2, k), N4E2 = icPS(e, PXV, x, y, -2, 4, k), N6E2 = icPS(e, PXV, x, y, -2, 6, k), N2E4 = icPS(e, PXV, x, y, -4, 2, k), N3E = icPS(e, PXV, x, y, -1, 3, k);
!       ici N2E3 = icPS(e, PXV, x, y, -3, 2, k), N3E3 = icPS(e, PXV, x, y, -3, 3, k), N4W2 = icPS(e, PXV, x, y, 2, 4, k), NW3 = icPS(e, PXV, x, y, 3, 1, k), N3W4 = icPS(e, PXV, x, y, 4, 3, k), N3W2 = icPS(e, PXV, x, y, 2, 3, k);
!       ici N3W = icPS(e, PXV, x, y, 1, 3, k), N4W = icPS(e, PXV, x, y, 1, 4, k), N4E = icPS(e, PXV, x, y, -1, 4, k), NE4 = icPS(e, PXV, x, y, -4, 1, k), NE5 = icPS(e, PXV, x, y, -5, 1, k), NE6 = icPS(e, PXV, x, y, -6, 1, k);
!       ici NE7 = icPS(e, PXV, x, y, -7, 1, k), NW4 = icPS(e, PXV, x, y, 4, 1, k), N4W4 = icPS(e, PXV, x, y, 4, 4, k), N4E4 = icPS(e, PXV, x, y, -4, 4, k), N2W3 = icPS(e, PXV, x, y, 3, 2, k);
!       ici lo4 = Nv, hi4 = Nv, t;
!       if (Wv < lo4) lo4 = Wv; if (Wv > hi4) hi4 = Wv; if (NEv < lo4) lo4 = NEv; if (NEv > hi4) hi4 = NEv; if (NWv < lo4) lo4 = NWv; if (NWv > hi4) hi4 = NWv;
! #define P2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define P2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define P2A(a, b) do { spr[npred] = icabs((a) - (b)); pred[npred++] = ((a) + (b) + 1) >> 1; } while (0)
! #define P2C(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2S(Wv, NNEv, NEv); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       t = 3 * Nv - 3 * NNv + NNNv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       t = 3 * Wv - 3 * WWv + WWWv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       if (e->ver >= 3) P2C(0);   /* (c55, essai pk0) */
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(Wv, NEEv, NEEEv); P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       {   /* GAP (CALIC) */
!         ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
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
! #undef P2S
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     spr[0] = icabs(Wv - WWv); spr[1] = icabs(Nv - NNv); spr[2] = icabs(NWv - NNWWv); spr[3] = icabs(NEv - NNEEv); spr[4] = icabs(Nv - NWv);
!     spr[5] = icabs(Wv - Nv); spr[6] = icabs(Wv - Nv); spr[7] = icabs(NEv - NNEv); spr[8] = icabs(Wv - WWv); spr[9] = icabs(Nv - NNv);
!     spr[10] = icabs(NEv - Nv); spr[11] = icabs(Wv - NEv); spr[12] = icabs(NWv - NNWv); spr[13] = icabs(Wv - NWWv); spr[14] = 0;
!     spr[15] = 0; spr[16] = icabs(NEEv - NEv); spr[17] = icabs(Wv - NEEv); spr[18] = 0; spr[19] = 0; spr[20] = 0; spr[21] = 0;
!     spr[22] = 0; spr[23] = icabs(NEv - NWv); spr[24] = 0; spr[25] = 0; spr[26] = icabs(NNEv - NNv); spr[27] = icabs(NEEEv - Wv);
!     (void)W; (void)NC; (void)ref; return nplan;
! }
! ici icvue2b(struct icetat *e, const short *PXV, ici x, ici y, ici k, icq pi, ici TRV, ici tmn, icq *tmc, ici *tms, ici *pred, ici *spr, ici *nplanp, ici nplan0) {
!   ici W = e->W, NC = e->NC, npred = 0, nplan, ref = k > e->kG ? k - 1 : -1;
!     ici Wv = icPS(e, PXV, x, y, 1, 0, k), WWv = icPS(e, PXV, x, y, 2, 0, k), WWWv = icPS(e, PXV, x, y, 3, 0, k), Nv = icPS(e, PXV, x, y, 0, 1, k), NNv = icPS(e, PXV, x, y, 0, 2, k), NNNv = icPS(e, PXV, x, y, 0, 3, k);
!     ici NWv = icPS(e, PXV, x, y, 1, 1, k), NEv = icPS(e, PXV, x, y, -1, 1, k), NEEv = icPS(e, PXV, x, y, -2, 1, k), NWWv = icPS(e, PXV, x, y, 2, 1, k), NNEv = icPS(e, PXV, x, y, -1, 2, k), NNWv = icPS(e, PXV, x, y, 1, 2, k);
!     ici NNEEv = icPS(e, PXV, x, y, -2, 2, k), NNWWv = icPS(e, PXV, x, y, 2, 2, k), NEEEv = icPS(e, PXV, x, y, -3, 1, k), NNNEEv = icPS(e, PXV, x, y, -2, 3, k);
!     nplan = npred = nplan0;   /* (c80) le plan est déjà fait */
!     if (ref >= 0) {
!       ici c = PXV[pi * NC + ref];
!       ici Wr = icPS(e, PXV, x, y, 1, 0, ref), Nr = icPS(e, PXV, x, y, 0, 1, ref), NWr = icPS(e, PXV, x, y, 1, 1, ref), NEr = icPS(e, PXV, x, y, -1, 1, ref);
!       ici WWr = icPS(e, PXV, x, y, 2, 0, ref), NNr = icPS(e, PXV, x, y, 0, 2, ref), NNEr = icPS(e, PXV, x, y, -1, 2, ref), NNWr = icPS(e, PXV, x, y, 1, 2, ref);
!       pred[npred++] = c;
!       pred[npred++] = Wv + c - Wr; pred[npred++] = Nv + c - Nr; pred[npred++] = NWv + c - NWr; pred[npred++] = NEv + c - NEr;
!       pred[npred++] = icavg2(Wv, Wv + c - Wr); pred[npred++] = icavg2(Nv, Nv + c - Nr);
!       pred[npred++] = (Wv + Nv - NWv) + c - (Wr + Nr - NWr);
!       pred[npred++] = (Nv + NEv - NNEv) + c - (Nr + NEr - NNEr);
!       pred[npred++] = icmed(Wv, Nv, NWv) + c - icmed(Wr, Nr, NWr);
!       pred[npred++] = (2 * Wv - WWv) + c - (2 * Wr - WWr); pred[npred++] = (2 * Nv - NNv) + c - (2 * Nr - NNr);
!       pred[npred++] = (Wv + NEv - Nv) + c - (Wr + NEr - Nr); pred[npred++] = NNv + c - NNr; pred[npred++] = WWv + c - WWr;
!       pred[npred++] = (Nv + NWv - NNWv) + c - (Nr + NWr - NNWr);
!       { ici b0 = nplan;
!         spr[b0] = icabs((Wv - Wr) - (Nv - Nr)); spr[b0 + 1] = icabs(c - Wr); spr[b0 + 2] = icabs(c - Nr); spr[b0 + 3] = icabs(c - NWr); spr[b0 + 4] = icabs(c - NEr);
!         spr[b0 + 5] = icabs(c - Wr); spr[b0 + 6] = icabs(c - Nr); spr[b0 + 7] = icabs(c - (Wr + Nr - NWr)); spr[b0 + 8] = icabs(c - (Nr + NEr - NNEr));
!         spr[b0 + 9] = icabs(c - icmed(Wr, Nr, NWr)); spr[b0 + 10] = icabs(c - (2 * Wr - WWr)); spr[b0 + 11] = icabs(c - (2 * Nr - NNr));
!         spr[b0 + 12] = icabs(c - (Wr + NEr - Nr)); spr[b0 + 13] = icabs(c - NNr); spr[b0 + 14] = icabs(c - WWr); spr[b0 + 15] = icabs(c - (Nr + NWr - NNWr)); }
!       if (k - 2 >= e->kG) {
!         ici c2 = PXV[pi * NC + k - 2];
!         ici W2 = icPS(e, PXV, x, y, 1, 0, k - 2), N2 = icPS(e, PXV, x, y, 0, 1, k - 2), NW2 = icPS(e, PXV, x, y, 1, 1, k - 2), NE2 = icPS(e, PXV, x, y, -1, 1, k - 2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!         spr[npred - 4] = icabs(c2 - W2); spr[npred - 3] = icabs(c2 - N2); spr[npred - 2] = icabs(c2 - (W2 + N2 - NW2)); spr[npred - 1] = icabs(c2 - NE2);
!       }
!     }
!     if (ref >= 0) {   /* (v3, essai x2) */
!       ici c = PXV[pi * NC + ref];
!       ici Wr = icPS(e, PXV, x, y, 1, 0, ref), Nr = icPS(e, PXV, x, y, 0, 1, ref), NWr = icPS(e, PXV, x, y, 1, 1, ref), NEr = icPS(e, PXV, x, y, -1, 1, ref);
!       ici WWr = icPS(e, PXV, x, y, 2, 0, ref), NNr = icPS(e, PXV, x, y, 0, 2, ref);
!       ici NNNr = icPS(e, PXV, x, y, 0, 3, ref), WWWr = icPS(e, PXV, x, y, 3, 0, ref), NEEr = icPS(e, PXV, x, y, -2, 1, ref), NNEEr = icPS(e, PXV, x, y, -2, 2, ref), NWWr = icPS(e, PXV, x, y, 2, 1, ref);
! #define X2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define X2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define X2P(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org); } while (0)
!       X2P(c, Nr, Nv); X2P(c, Wr, Wv); X2P(c, NEr, NEv); X2P(c, NNr, NNv); X2P(c, NWr, NWv); X2P(c, WWr, WWv);
!       X2S(c, NWr, NWv); X2S(c, NNEEr, NEv);
!       X2T(c, (-3 * WWr + 8 * Wr + (NEEr * 2 - NNEEr)) / 6, (-3 * WWv + 8 * Wv + (NEEv * 2 - NNEEv)) / 6);
!       X2T(c, (WWr + NEEr * 2 - NNEEr + 1) >> 1, (WWv + NEEv * 2 - NNEEv + 1) >> 1);
!       X2T(c, Nr + NNr - NNNr, Nv + NNv - NNNv); X2T(c, Wr + WWr - WWWr, Wv + WWv - WWWv); X2T(c, Wr + NEEr - NEr, Wv + NEEv - NEv);
!       X2T(c, NEr + NWr - NNr, NEv + NWv - NNv); X2T(c, NWr + Wr - NWWr, NWv + Wv - NWWv);
!       if (k - 2 >= e->kG) {
!         ici c2 = PXV[pi * NC + k - 2];
!         ici W2 = icPS(e, PXV, x, y, 1, 0, k - 2), N2 = icPS(e, PXV, x, y, 0, 1, k - 2), NW2 = icPS(e, PXV, x, y, 1, 1, k - 2), NE2 = icPS(e, PXV, x, y, -1, 1, k - 2);
!         ici WW2 = icPS(e, PXV, x, y, 2, 0, k - 2), NN2 = icPS(e, PXV, x, y, 0, 2, k - 2), NNEE2 = icPS(e, PXV, x, y, -2, 2, k - 2);
!         spr[npred] = 0; pred[npred++] = c2;
!         X2S(c2, N2, Nv); X2S(c2, W2, Wv); X2S(c2, NW2, NWv); X2T(c2, NN2, NNv); X2T(c2, WW2, WWv); X2T(c2, NW2, NWv); X2S(c2, NNEE2, NEv);
!         X2T(c2, 2 * N2 - NN2, 2 * Nv - NNv); X2T(c2, 2 * W2 - WW2, 2 * Wv - WWv);
!         X2P(c2, N2, Nv); X2P(c2, W2, Wv); X2P(c2, NE2, NEv);
!       }
! #undef X2T
! #undef X2S
! #undef X2P
!     }
!     if (NC >= 3 && k >= e->kG) {   /* (v3, essai ctp) sous-pixels */
!       ici pos[3], v2, sv, kk2;
!       for (kk2 = e->kG; kk2 < NC && kk2 < e->kG + 3; kk2++) pos[e->ord[kk2]] = kk2;
!       for (v2 = 0; v2 < 2; v2++) {   /* v2 = 0 : R G B de gauche à droite ; 1 : B G R */
!         ici X = e->ord[k], s0 = v2 ? 2 - X : X, L1 = -1, L2 = -1, R1 = -1, pr = Wv, d2;
!         if (!(TRV & 8)) {
!           for (d2 = -2; d2 <= 1; d2++) {
!             ici sp = s0 + d2, po = sp < 0 ? -1 - ((-sp - 1) / 3) : sp / 3, sc = sp - 3 * po, id = v2 ? 2 - sc : sc, vv = -1, kq = pos[id];
!             if (d2 == 0) continue;
!             if (po < 0) vv = icPS(e, PXV, x, y, -po, 0, kq);
!             else if (po == 0 && kq < k) vv = PXV[pi * NC + kq];
!             if (d2 == -1) L1 = vv; else if (d2 == -2) L2 = vv; else R1 = vv;
!           }
!           if (L1 >= 0 && R1 >= 0) pr = (L1 + R1 + 1) >> 1; else if (L1 >= 0 && L2 >= 0) pr = 2 * L1 - L2; else if (L1 >= 0) pr = L1;
!         }
!         sv = L1 >= 0 && R1 >= 0 ? icabs(L1 - R1) : L1 >= 0 && L2 >= 0 ? icabs(L1 - L2) : 0;
!         spr[npred] = sv; pred[npred++] = pr;
!       }
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c53, essai grpab0) groupes A et B de paq8px pour la 1re couleur */
!       ici K1 = NC - 1, K2 = NC - 2;
! #define BP(a, b, kk) icPS(e, PXV, x, y, (a) + 1, (b), kk)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (NC >= 3 && k > e->kG && e->ext) {   /* (c54, Extrême, essai grpab) groupes A et B de paq8px pour les 2e et 3e couleurs */
!       ici K1 = 1, K2 = 2;
! #define BP(a, b, dd) icoctS(e, PXV, x, y, (a), (b), k, dd)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c55, essai grpn0) */
!       ici cc;
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
!       for (cc = 1; cc <= 2; cc++) {
!         ici K = NC - cc, Nc = icPS(e, PXV, x, y, 0, 1, K), NWc = icPS(e, PXV, x, y, 1, 1, K), NNc = icPS(e, PXV, x, y, 0, 2, K), NEc = icPS(e, PXV, x, y, -1, 1, K);
!         ici NNEc = icPS(e, PXV, x, y, -1, 2, K), NNWc = icPS(e, PXV, x, y, 1, 2, K);
!         GT(Wv, Nc, NWc); GS(Wv, Nc, NWc); GT(Nv, Nc, NNc); GS(Nv, Nc, NNc); GT(NEv, NEc, NNEc); GT(NWv, NWc, NNWc);
!         GT(Wv + Nv - NWv, Nc, NWc);
!       }
! #undef GT
! #undef GS
!     }
!     if (e->ver >= 3 && npred + 4 <= ICNPMAX - 8) {   /* (c55, essai tm) */
!       ici i2, c2;
!       if (0) {
!         static const ici OX[6] = {1, 0, 1, -1, 2, 0}, OY[6] = {0, 1, 1, 1, 0, 2};
!         ici tv[24], dx, dy, R2 = e->ext ? 16 : 12; tmn = 0;   /* (c55) fenêtre : Extrême, Maxi */
!         for (i2 = 0; i2 < 6; i2++) for (c2 = 0; c2 < NC; c2++) tv[i2 * NC + c2] = icPS(e, PXV, x, y, OX[i2], OY[i2], c2);
!         for (dy = 0; dy <= R2; dy++) for (dx = -R2; dx <= R2; dx++) {
!           ici cx = x - dx, cy = y - dy, sad = 0, lim = tmn < 8 ? 1 << 30 : tms[7];
!           if ((dy == 0 && dx < 1) || cx < 2 || cx + 1 >= W || cy < 2) continue;
!           for (i2 = 0; i2 < 6 && sad < lim; i2++) { const short *pp = PXV + ((icq)(cy - OY[i2]) * W + cx - OX[i2]) * NC; for (c2 = 0; c2 < NC; c2++) sad += icabs((ici)pp[c2] - tv[i2 * NC + c2]); }
!           if (sad >= lim) continue;
!           { ici j2 = tmn < 8 ? tmn++ : 7; while (j2 > 0 && tms[j2 - 1] > sad) { tms[j2] = tms[j2 - 1]; tmc[j2] = tmc[j2 - 1]; j2--; } tms[j2] = sad; tmc[j2] = (icq)cy * W + cx; }
!         }
!       }
!       if (tmn >= 2) {
!         ici a = PXV[tmc[0] * NC + k], b = PXV[tmc[1] * NC + k], sq = tms[0] / (2 * NC);
!         spr[npred] = sq; pred[npred++] = a;
!         spr[npred] = tms[1] / (2 * NC); pred[npred++] = b;
!         spr[npred] = icabs(a - b); pred[npred++] = (a + b + 1) >> 1;
!         if (k > 0) {   /* la place dont les couleurs déjà codées du pixel ressemblent le plus */
!           ici bj = 0, bd = 1 << 30;
!           for (i2 = 0; i2 < tmn; i2++) { ici d2 = 0; for (c2 = 0; c2 < k; c2++) d2 += icabs((ici)PXV[tmc[i2] * NC + c2] - (ici)PXV[pi * NC + c2]); d2 = d2 * 8 + tms[i2]; if (d2 < bd) { bd = d2; bj = i2; } }
!           spr[npred] = bd / (8 * NC); pred[npred++] = PXV[tmc[bj] * NC + k];
!         } else { spr[npred] = sq; pred[npred++] = a; }
!       } else { for (i2 = 0; i2 < 4; i2++) { spr[npred] = 31; pred[npred++] = Wv; } }   /* (bords) toujours 4 prédicteurs */
!     }
!     if (0) {   /* (c56, essai clip) la couleur d'origine X à 0 ou à 255 (v = G + décalage - X) */
!       ici Gq = PXV[pi * NC + e->kG], of = e->off[k - e->kG - 1];
!       spr[npred] = 0; pred[npred++] = Gq + of;
!       spr[npred] = 0; pred[npred++] = Gq + of - 255;
!     }
!   *nplanp = nplan; return npred;
! }
! /* ---------- (c55, essai tm ; c69) les 8 places de la fenêtre dont les 6 voisins ressemblent le plus à ceux du pixel ----------
!    tms : la somme des écarts (les 6 voisins, toutes les couleurs), de la plus petite à la plus grande ; tmc : la place.
!    Fenêtre : dy de 0 à R2 lignes au-dessus, dx de -R2 à R2 (12, ou 16 en Extrême), dans cet ordre ; à égalité la première
!    trouvée reste devant. (c69) Loin des bords et avec AVX2, les écarts de toute une ligne de la fenêtre sont calculés
!    ensemble : pour chacun des 6 voisins, les octets des places de la ligne se suivent en mémoire ; acc[o] reçoit l'écart
!    de l'octet o, la somme d'une place est celle de ses NC octets. Même résultat à l'octet près (mêmes sommes, même ordre). */
! inline __attribute__((always_inline)) void ictm_range(icq *tmc, ici *tms, ici *tmn, ici sad, icq place) {
!   ici j2 = *tmn < 8 ? (*tmn)++ : 7;
!   while (j2 > 0 && tms[j2 - 1] > sad) { tms[j2] = tms[j2 - 1]; tmc[j2] = tmc[j2 - 1]; j2--; }
!   tms[j2] = sad; tmc[j2] = place;
! }
! #if defined(__x86_64__) && !defined(ICSANSAVX2)
! typedef unsigned char ictmv32 __attribute__((vector_size(32), may_alias, aligned(1)));
! typedef char ictmv32c __attribute__((vector_size(32)));
! typedef char ictmv16c __attribute__((vector_size(16)));
! typedef long long ictmv4q __attribute__((vector_size(32)));
! typedef unsigned short ictmv16 __attribute__((vector_size(32), may_alias));
! __attribute__((target("avx2"))) ici ictm_cherche_a(const struct icetat *e, ici x, ici y, icq *tmc, ici *tms, const ici *tv, ici R2, ici dy0, ici dy1) {   /* (c79) les lignes dy0 à dy1 */
!   static const ici OX[6] = {1, 0, 1, -1, 2, 0}, OY[6] = {0, 1, 1, 1, 0, 2};
!   icb pat[6][160] __attribute__((aligned(32))); unsigned short acc[160] __attribute__((aligned(32)));
!   ici W = e->W, NC = e->NC, tmn = 0, i2, dy, b, c, c2;
!   for (i2 = 0; i2 < 6; i2++) {   /* le voisin i2 du pixel, répété : 12 octets (multiple de NC), puis doublés */
!     for (b = 0; b < 12; b++) pat[i2][b] = (icb)tv[i2 * NC + b % NC];
!     __builtin_memcpy(pat[i2] + 12, pat[i2], 12); __builtin_memcpy(pat[i2] + 24, pat[i2], 24); __builtin_memcpy(pat[i2] + 48, pat[i2], 48); __builtin_memcpy(pat[i2] + 96, pat[i2], 64);
!   }
!   for (dy = dy0; dy <= dy1; dy++) {
!     ici cy = y - dy, clo = x - R2, n = dy ? 2 * R2 + 1 : R2, nb = (n * NC + 31) & ~31;   /* places clo à clo + n - 1 (sur la ligne du pixel : avant lui) */
!     for (b = 0; b < nb; b += 32) { *(ictmv16 *)(acc + b) = (ictmv16){0}; *(ictmv16 *)(acc + b + 16) = (ictmv16){0}; }
!     for (i2 = 0; i2 < 6; i2++) {
!       const icb *run = e->px + ((icq)(cy - OY[i2]) * W + clo - OX[i2]) * NC, *pt = pat[i2];
!       for (b = 0; b < nb; b += 32) {
!         ictmv32c a = (ictmv32c)*(const ictmv32 *)(run + b), t = *(const ictmv32c *)(pt + b);
!         ictmv32c d = __builtin_ia32_psubusb256(a, t) | __builtin_ia32_psubusb256(t, a);   /* |a - t| */
!         *(ictmv16 *)(acc + b) += (ictmv16)__builtin_ia32_pmovzxbw256((ictmv16c)__builtin_ia32_extract128i256((ictmv4q)d, 0));
!         *(ictmv16 *)(acc + b + 16) += (ictmv16)__builtin_ia32_pmovzxbw256((ictmv16c)__builtin_ia32_extract128i256((ictmv4q)d, 1));
!       }
!     }
!     for (c = n - 1; c >= 0; c--) {   /* dx croissant = de la droite vers la gauche */
!       ici sad = 0, lim = tmn < 8 ? 1 << 30 : tms[7];
!       for (c2 = 0; c2 < NC; c2++) sad += acc[c * NC + c2];
!       if (sad >= lim) continue;
!       ictm_range(tmc, tms, &tmn, sad, (icq)cy * W + clo + c);
!     }
!   }
!   return tmn;
! }
! #else
! ici ictm_cherche_a(const struct icetat *e, ici x, ici y, icq *tmc, ici *tms, const ici *tv, ici R2, ici dy0, ici dy1) { return 0; }
! #endif
! /* (c79) part : 0 toute la fenêtre ; 1 ses lignes 0 à R2 / 2 ; 2 les suivantes. Les deux moitiés, réunies dans l'ordre (icaj_fusion), donnent
!    la même liste : chaque moitié garde ses 8 meilleures, à écart égal la première trouvée d'abord. */
! ici ictm_cherche_p(const struct icetat *e, ici x, ici y, icq *tmc, ici *tms, ici simd, ici part) {
!   static const ici OX[6] = {1, 0, 1, -1, 2, 0}, OY[6] = {0, 1, 1, 1, 0, 2};
!   ici W = e->W, NC = e->NC, tv[24], dx, dy, i2, c2, R2 = e->ext ? 16 : 12, tmn = 0;   /* (c55) fenêtre : Extrême, Maxi */
!   const ici dy0 = part == 2 ? R2 / 2 + 1 : 0, dy1 = part == 1 ? R2 / 2 : R2;
!   for (i2 = 0; i2 < 6; i2++) for (c2 = 0; c2 < NC; c2++) tv[i2 * NC + c2] = icP(e, x, y, OX[i2], OY[i2], c2);
!   /* (c69) toute la fenêtre dans l'image, ses voisins aussi, et de quoi lire 32 octets d'un coup sans sortir de la ligne */
!   if (simd && x - R2 >= 2 && y - R2 >= 2 && x + R2 + 2 + 32 / NC < W) return ictm_cherche_a(e, x, y, tmc, tms, tv, R2, dy0, dy1);
!   for (dy = dy0; dy <= dy1; dy++) for (dx = -R2; dx <= R2; dx++) {
!     ici cx = x - dx, cy = y - dy, sad = 0, lim = tmn < 8 ? 1 << 30 : tms[7];
!     if ((dy == 0 && dx < 1) || cx < 2 || cx + 1 >= W || cy < 2) continue;
!     for (i2 = 0; i2 < 6 && sad < lim; i2++) { const icb *pp = e->px + ((icq)(cy - OY[i2]) * W + cx - OX[i2]) * NC; for (c2 = 0; c2 < NC; c2++) sad += icabs((ici)pp[c2] - tv[i2 * NC + c2]); }
!     if (sad >= lim) continue;
!     ictm_range(tmc, tms, &tmn, sad, (icq)cy * W + cx);
!   }
!   return tmn;
! }
! ici ictm_cherche(const struct icetat *e, ici x, ici y, icq *tmc, ici *tms, ici simd) { return ictm_cherche_p(e, x, y, tmc, tms, simd, 0); }
! inline __attribute__((always_inline)) void icpixel(struct icetat *e, ici x, ici y, const ici simd) {
!   ici W = e->W, NC = e->NC, k, q, j, aid = e->amode;   /* (v12.5) aid : les histogrammes sont au fil d'aide (ligne en cours) */
!   if (e->nnl && x == 0 && y > 0) icnn_apprend(e, y);   /* (c61) */
!   icq pi = (icq)y * W + x, ri = icrow(e, x, y);
!   icw ph;
!   ici mok = 1, fl = 2, flst = 0; ici flcost = 0;
!   icq tmc[8]; ici tms[8], tmn = -1;   /* (c55, essai tm) les 8 meilleures places et leurs écarts */
!   if (e->ver >= 6) icmc_debut(e, x, y, pi);   /* (c59) */
!   /* correspondance 2D */
!   ph = ichash(ichash(icpixh(e, icPI(e, x, y, 1, 0)), icpixh(e, icPI(e, x, y, 2, 0))),
!               ichash(icpixh(e, icPI(e, x, y, 1, 1)) ^ icpixh(e, icPI(e, x, y, 0, 1)) * 7, icpixh(e, icPI(e, x, y, -1, 1)) ^ icpixh(e, icPI(e, x, y, -2, 1)) * 13));
!   if (e->mlen > 0 && e->mpos + 1 < pi) { e->mpos++; e->mact = 1; }
!   else {
!     ici lg = 0; icw m = (x >= 2 && y >= 1) ? (e->rl ? icmt_choisir(e, e->MT2, ph >> (32 - e->mtb), pi, &lg, e->md2, 0) : e->MT2[ph >> (32 - e->mtb)]) : 0;   /* (c67) */
!     if (m) { e->mpos = m - 1; e->mact = 1; } else e->mact = 0;
!     e->mlen = e->rl ? lg : 0;   /* (c67) la longueur déjà commune en arrière */
!   }
!   /* décisions « égal à W », « égal à N » dans un voisinage uni */
!   if (x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN, iWW = x > 1 ? pi - 2 : iW, iNN = y > 1 ? pi - 2 * W : iN;
!     ici eq = iceqp(e, iW, iNW) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2 | iceqp(e, iW, iWW) << 3 | iceqp(e, iN, iNN) << 4 | iceqp(e, iW, iN) << 5;
!     icq iNEE = x + 2 < W ? pi - W + 2 : iNE, iNE3 = x + 3 < W ? pi - W + 3 : iNEE, iNNE = (y > 1 && x + 1 < W) ? pi - 2 * W + 1 : iNE;   /* (v3, essai flx) */
!     ici eq2 = iceqp(e, iNE, iNEE) | iceqp(e, iNEE, iNE3) << 1 | iceqp(e, iNE, iNNE) << 2;
!     if (e->prof && ((eq & 7) == 7 || (eq & 33) == 33)) {
!       ici fW = e->pflag[iW], fN = e->pflag[iN], fNW = e->pflag[iNW], fNE = x + 1 < W ? e->pflag[iNE] : 3, dcs;
!       ici rq = e->runW == 0 ? 0 : e->runW < 2 ? 1 : e->runW < 4 ? 2 : e->runW < 8 ? 3 : e->runW < 16 ? 4 : e->runW < 64 ? 5 : 6;
!       ici mlq0 = e->mlen == 0 ? 0 : e->mlen < 4 ? 1 : e->mlen < 16 ? 2 : 3;
!       flst = 1;
!       for (dcs = 0; dcs < 2; dcs++) {
!         icq iref = dcs == 0 ? iW : iN; icw hf[12], cd = 0x51ED27u + dcs * 977; icslot *sf[12]; ici xf[15], c, bitf, mref, setf, df, pf, ia, wa, pa, pfin;
!         ici fn2 = fN > 2 ? 2 : fN, fw2 = fW > 2 ? 2 : fW, fnw2 = fNW > 2 ? 2 : fNW, fne2 = fNE > 2 ? 2 : fNE;
!         if (dcs == 1 && (eq & 32)) break;            /* N = W : déjà refusé */
!         mref = e->mact ? iceqp(e, e->mpos, iref) : 2;
!         hf[0] = ichash(cd + 1, eq | eq2 << 6);
!         hf[1] = ichash(cd + 2, fW | fN << 2 | fNW << 4 | fNE << 6);
!         hf[2] = ichash(cd + 3, rq | (eq & 0x24) << 4);
!         hf[3] = ichash(cd + 4, mref | mlq0 << 2 | (e->ver >= 6 ? ((e->m1act ? iceqp(e, e->m1pos, iref) : 2) << 4 | (e->m1len == 0 ? 0 : e->m1len < 4 ? 1 : e->m1len < 16 ? 2 : 3) << 6) : 0));   /* (c59) */
!         hf[4] = ichash(cd + 5, icpixh(e, iref));
!         hf[5] = ichash(cd + 6, ichash(icpixh(e, iW), icpixh(e, iN)));
!         hf[6] = ichash(cd + 7, ichash(icpixh(e, iNE), icpixh(e, iNW)) ^ icpixh(e, iref));
!         hf[7] = ichash(cd + 8, eq | (fW | fN << 2) << 7 | eq2 << 11);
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
!         e->dctx = 32; bitf = iccode(e, pfin, bitf);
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
!       e->px[pi * NC + k] = e->px[src * NC + k]; if (e->vue2) e->pxv[pi * NC + k] = e->pxv[src * NC + k];   /* (c66) */
!       for (q = 0; q < ICNPMAX; q++) e->perr[(ri * NC + k) * ICNPMAX + q] = 0;
!       e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16);
!       if (e->mact && e->px[e->mpos * NC + k] != e->px[pi * NC + k]) mok = 0;
!     }
!     if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!     if (e->rl && e->mact && e->mlen >= 16) e->md2 = pi - e->mpos;   /* (c67) */
!     if (e->ver >= 6) icmc_fin(e, x, y, pi);   /* (c59) */
!     if (x >= 2 && y >= 1) { if (e->rl) icmt_ranger(e->MT2, ph >> (32 - e->mtb), (icw)pi + 1); else e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1; }   /* (c67) */
!     return;
!   }
!   icq tc0 = e->aide ? ictemps() - e->tsuivi : 0;   /* (v12.5) le temps des couleurs codées, pour l'essai du fil d'aide */
!   for (k = 0; k < NC; k++) {
!     ici Wv = icP(e, x, y, 1, 0, k), WWv = icP(e, x, y, 2, 0, k), WWWv = icP(e, x, y, 3, 0, k), Nv = icP(e, x, y, 0, 1, k), NNv = icP(e, x, y, 0, 2, k), NNNv = icP(e, x, y, 0, 3, k);
!     ici NWv = icP(e, x, y, 1, 1, k), NEv = icP(e, x, y, -1, 1, k), NEEv = icP(e, x, y, -2, 1, k), NWWv = icP(e, x, y, 2, 1, k), NNEv = icP(e, x, y, -1, 2, k), NNWv = icP(e, x, y, 1, 2, k);
!     ici NNEEv = icP(e, x, y, -2, 2, k), NNWWv = icP(e, x, y, 2, 2, k), NEEEv = icP(e, x, y, -3, 1, k), NNNEEv = icP(e, x, y, -2, 3, k);
!     ici ringk = (e->tr & 8) && NC >= 3 && k > e->kG;   /* (v3, essai ring) couleur codée en différence */
!     if (e->ver >= 4 && x == 0) {   /* (c56, essai blocs3) frontières de cette couleur, recalculées en début de ligne */
!       ici i, mx = 0, my = 0; icq sx = 0, sy = 0;
!       for (i = 0; i < 16; i++) { sx += e->bsx[k][i]; sy += e->bsy[k][i]; }
!       for (i = 0; i < 16; i++) { if (sx > 0 && e->bsx[k][i] * 1600 > sx * 110) mx |= 1 << i; if (sy > 0 && e->bsy[k][i] * 1600 > sy * 110) my |= 1 << i; }
!       e->bmx[k] = mx; e->bmy[k] = my;
!     }
!     ici bfx = e->ver >= 4 ? (e->bmx[k] >> (x & 15)) & 1 : 0, bfy = e->ver >= 4 ? (e->bmy[k] >> (y & 15)) & 1 : 0;   /* (c56, blocs) */
!     ici ref = k > e->kG ? k - 1 : -1, npred = 0, nplan, best, qL, act, qa, loss, eavg[ICNPMAX], pred[ICNPMAX], rmq[ICNPMAX], nrmq = 0, nh, spr[ICNPMAX], nfinx = 0;
!     ici hlo[3 * ICNPMAX] __attribute__((aligned(32))), hT[3 * ICNPMAX] __attribute__((aligned(32))), hGlo[3 * ICNPMAX] __attribute__((aligned(32)));
!     ici hGhi[3 * ICNPMAX] __attribute__((aligned(32))), hGm[3 * ICNPMAX] __attribute__((aligned(32))), hS[3 * ICNPMAX] __attribute__((aligned(32)));
!     ici hA[3 * ICNPMAX] __attribute__((aligned(32))), hI[3 * ICNPMAX] __attribute__((aligned(32))), nh8;
!     const ich *hh[3 * ICNPMAX];
!     ich *hsA[ICNPMAX], *hsB[ICNPMAX], *hsC[ICNPMAX];
!     icw hc[ICNCTX], ck = (icw)k * 0x1000193u + 1, cp = 0, wp = 0, npp = 0;
!     icbucket *bk[ICNCTX]; icw hb7[ICNCTX], hk7[ICNCTX];
!     ici dirq = 0, nctx = e->nctx, nmx = e->nmx, nlu[ICNLN], nln = 0, nlbase, cur_prev, ii, mv, mlq, v, c0, cost = 0;
!     /* (v12.6) vatt : la couleur attendue (relecture de vérification) ; vconnu : la couleur, si le fil d'aide peut la
!        connaître d'avance (codage sans perte, relecture de vérification), -1 sinon */
!     ici vatt = e->attendu ? e->attendu[ICOI(e, pi) * NC + e->ord[k]] : -1;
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
!     {   /* (v3, essai p2) prédicteurs de plus ; spr : l'écart de la paire de pixels qui donne la tendance */
!       ici W4 = icP(e, x, y, 4, 0, k), W5 = icP(e, x, y, 5, 0, k), W6 = icP(e, x, y, 6, 0, k), N4 = icP(e, x, y, 0, 4, k), N5 = icP(e, x, y, 0, 5, k), N6 = icP(e, x, y, 0, 6, k);
!       ici N3W3 = icP(e, x, y, 3, 3, k), N2W4 = icP(e, x, y, 4, 2, k), N4E2 = icP(e, x, y, -2, 4, k), N6E2 = icP(e, x, y, -2, 6, k), N2E4 = icP(e, x, y, -4, 2, k), N3E = icP(e, x, y, -1, 3, k);
!       ici N2E3 = icP(e, x, y, -3, 2, k), N3E3 = icP(e, x, y, -3, 3, k), N4W2 = icP(e, x, y, 2, 4, k), NW3 = icP(e, x, y, 3, 1, k), N3W4 = icP(e, x, y, 4, 3, k), N3W2 = icP(e, x, y, 2, 3, k);
!       ici N3W = icP(e, x, y, 1, 3, k), N4W = icP(e, x, y, 1, 4, k), N4E = icP(e, x, y, -1, 4, k), NE4 = icP(e, x, y, -4, 1, k), NE5 = icP(e, x, y, -5, 1, k), NE6 = icP(e, x, y, -6, 1, k);
!       ici NE7 = icP(e, x, y, -7, 1, k), NW4 = icP(e, x, y, 4, 1, k), N4W4 = icP(e, x, y, 4, 4, k), N4E4 = icP(e, x, y, -4, 4, k), N2W3 = icP(e, x, y, 3, 2, k);
!       ici lo4 = Nv, hi4 = Nv, t;
!       if (Wv < lo4) lo4 = Wv; if (Wv > hi4) hi4 = Wv; if (NEv < lo4) lo4 = NEv; if (NEv > hi4) hi4 = NEv; if (NWv < lo4) lo4 = NWv; if (NWv > hi4) hi4 = NWv;
! #define P2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define P2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define P2A(a, b) do { spr[npred] = icabs((a) - (b)); pred[npred++] = ((a) + (b) + 1) >> 1; } while (0)
! #define P2C(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2S(Wv, NNEv, NEv); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       t = 3 * Nv - 3 * NNv + NNNv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       t = 3 * Wv - 3 * WWv + WWWv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       if (e->ver >= 3) P2C(0);   /* (c55, essai pk0) */
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(Wv, NEEv, NEEEv); P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       {   /* GAP (CALIC) */
!         ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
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
! #undef P2S
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     spr[0] = icabs(Wv - WWv); spr[1] = icabs(Nv - NNv); spr[2] = icabs(NWv - NNWWv); spr[3] = icabs(NEv - NNEEv); spr[4] = icabs(Nv - NWv);
!     spr[5] = icabs(Wv - Nv); spr[6] = icabs(Wv - Nv); spr[7] = icabs(NEv - NNEv); spr[8] = icabs(Wv - WWv); spr[9] = icabs(Nv - NNv);
!     spr[10] = icabs(NEv - Nv); spr[11] = icabs(Wv - NEv); spr[12] = icabs(NWv - NNWv); spr[13] = icabs(Wv - NWWv); spr[14] = 0;
!     spr[15] = 0; spr[16] = icabs(NEEv - NEv); spr[17] = icabs(Wv - NEEv); spr[18] = 0; spr[19] = 0; spr[20] = 0; spr[21] = 0;
!     spr[22] = 0; spr[23] = icabs(NEv - NWv); spr[24] = 0; spr[25] = 0; spr[26] = icabs(NNEv - NNv); spr[27] = icabs(NEEEv - Wv);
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
!       { ici b0 = nplan;
!         spr[b0] = icabs((Wv - Wr) - (Nv - Nr)); spr[b0 + 1] = icabs(c - Wr); spr[b0 + 2] = icabs(c - Nr); spr[b0 + 3] = icabs(c - NWr); spr[b0 + 4] = icabs(c - NEr);
!         spr[b0 + 5] = icabs(c - Wr); spr[b0 + 6] = icabs(c - Nr); spr[b0 + 7] = icabs(c - (Wr + Nr - NWr)); spr[b0 + 8] = icabs(c - (Nr + NEr - NNEr));
!         spr[b0 + 9] = icabs(c - icmed(Wr, Nr, NWr)); spr[b0 + 10] = icabs(c - (2 * Wr - WWr)); spr[b0 + 11] = icabs(c - (2 * Nr - NNr));
!         spr[b0 + 12] = icabs(c - (Wr + NEr - Nr)); spr[b0 + 13] = icabs(c - NNr); spr[b0 + 14] = icabs(c - WWr); spr[b0 + 15] = icabs(c - (Nr + NWr - NNWr)); }
!       if (k - 2 >= e->kG) {
!         ici c2 = e->px[pi * NC + k - 2];
!         ici W2 = icP(e, x, y, 1, 0, k - 2), N2 = icP(e, x, y, 0, 1, k - 2), NW2 = icP(e, x, y, 1, 1, k - 2), NE2 = icP(e, x, y, -1, 1, k - 2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!         spr[npred - 4] = icabs(c2 - W2); spr[npred - 3] = icabs(c2 - N2); spr[npred - 2] = icabs(c2 - (W2 + N2 - NW2)); spr[npred - 1] = icabs(c2 - NE2);
!       }
!     }
!     if (ref >= 0) {   /* (v3, essai x2) */
!       ici c = e->px[pi * NC + ref];
!       ici Wr = icP(e, x, y, 1, 0, ref), Nr = icP(e, x, y, 0, 1, ref), NWr = icP(e, x, y, 1, 1, ref), NEr = icP(e, x, y, -1, 1, ref);
!       ici WWr = icP(e, x, y, 2, 0, ref), NNr = icP(e, x, y, 0, 2, ref);
!       ici NNNr = icP(e, x, y, 0, 3, ref), WWWr = icP(e, x, y, 3, 0, ref), NEEr = icP(e, x, y, -2, 1, ref), NNEEr = icP(e, x, y, -2, 2, ref), NWWr = icP(e, x, y, 2, 1, ref);
! #define X2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define X2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define X2P(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org); } while (0)
!       X2P(c, Nr, Nv); X2P(c, Wr, Wv); X2P(c, NEr, NEv); X2P(c, NNr, NNv); X2P(c, NWr, NWv); X2P(c, WWr, WWv);
!       X2S(c, NWr, NWv); X2S(c, NNEEr, NEv);
!       X2T(c, (-3 * WWr + 8 * Wr + (NEEr * 2 - NNEEr)) / 6, (-3 * WWv + 8 * Wv + (NEEv * 2 - NNEEv)) / 6);
!       X2T(c, (WWr + NEEr * 2 - NNEEr + 1) >> 1, (WWv + NEEv * 2 - NNEEv + 1) >> 1);
!       X2T(c, Nr + NNr - NNNr, Nv + NNv - NNNv); X2T(c, Wr + WWr - WWWr, Wv + WWv - WWWv); X2T(c, Wr + NEEr - NEr, Wv + NEEv - NEv);
!       X2T(c, NEr + NWr - NNr, NEv + NWv - NNv); X2T(c, NWr + Wr - NWWr, NWv + Wv - NWWv);
!       if (k - 2 >= e->kG) {
!         ici c2 = e->px[pi * NC + k - 2];
!         ici W2 = icP(e, x, y, 1, 0, k - 2), N2 = icP(e, x, y, 0, 1, k - 2), NW2 = icP(e, x, y, 1, 1, k - 2), NE2 = icP(e, x, y, -1, 1, k - 2);
!         ici WW2 = icP(e, x, y, 2, 0, k - 2), NN2 = icP(e, x, y, 0, 2, k - 2), NNEE2 = icP(e, x, y, -2, 2, k - 2);
!         spr[npred] = 0; pred[npred++] = c2;
!         X2S(c2, N2, Nv); X2S(c2, W2, Wv); X2S(c2, NW2, NWv); X2T(c2, NN2, NNv); X2T(c2, WW2, WWv); X2T(c2, NW2, NWv); X2S(c2, NNEE2, NEv);
!         X2T(c2, 2 * N2 - NN2, 2 * Nv - NNv); X2T(c2, 2 * W2 - WW2, 2 * Wv - WWv);
!         X2P(c2, N2, Nv); X2P(c2, W2, Wv); X2P(c2, NE2, NEv);
!       }
! #undef X2T
! #undef X2S
! #undef X2P
!     }
!     if (NC >= 3 && k >= e->kG) {   /* (v3, essai ctp) sous-pixels */
!       ici pos[3], v2, sv, kk2;
!       for (kk2 = e->kG; kk2 < NC && kk2 < e->kG + 3; kk2++) pos[e->ord[kk2]] = kk2;
!       for (v2 = 0; v2 < 2; v2++) {   /* v2 = 0 : R G B de gauche à droite ; 1 : B G R */
!         ici X = e->ord[k], s0 = v2 ? 2 - X : X, L1 = -1, L2 = -1, R1 = -1, pr = Wv, d2;
!         if (!(e->tr & 8)) {
!           for (d2 = -2; d2 <= 1; d2++) {
!             ici sp = s0 + d2, po = sp < 0 ? -1 - ((-sp - 1) / 3) : sp / 3, sc = sp - 3 * po, id = v2 ? 2 - sc : sc, vv = -1, kq = pos[id];
!             if (d2 == 0) continue;
!             if (po < 0) vv = icP(e, x, y, -po, 0, kq);
!             else if (po == 0 && kq < k) vv = e->px[pi * NC + kq];
!             if (d2 == -1) L1 = vv; else if (d2 == -2) L2 = vv; else R1 = vv;
!           }
!           if (L1 >= 0 && R1 >= 0) pr = (L1 + R1 + 1) >> 1; else if (L1 >= 0 && L2 >= 0) pr = 2 * L1 - L2; else if (L1 >= 0) pr = L1;
!         }
!         sv = L1 >= 0 && R1 >= 0 ? icabs(L1 - R1) : L1 >= 0 && L2 >= 0 ? icabs(L1 - L2) : 0;
!         spr[npred] = sv; pred[npred++] = pr;
!       }
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c53, essai grpab0) groupes A et B de paq8px pour la 1re couleur */
!       ici K1 = NC - 1, K2 = NC - 2;
! #define BP(a, b, kk) icP(e, x, y, (a) + 1, (b), kk)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (NC >= 3 && k > e->kG && e->ext) {   /* (c54, Extrême, essai grpab) groupes A et B de paq8px pour les 2e et 3e couleurs */
!       ici K1 = 1, K2 = 2;
! #define BP(a, b, dd) icoct(e, x, y, (a), (b), k, dd)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c55, essai grpn0) */
!       ici cc;
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
!       for (cc = 1; cc <= 2; cc++) {
!         ici K = NC - cc, Nc = icP(e, x, y, 0, 1, K), NWc = icP(e, x, y, 1, 1, K), NNc = icP(e, x, y, 0, 2, K), NEc = icP(e, x, y, -1, 1, K);
!         ici NNEc = icP(e, x, y, -1, 2, K), NNWc = icP(e, x, y, 1, 2, K);
!         GT(Wv, Nc, NWc); GS(Wv, Nc, NWc); GT(Nv, Nc, NNc); GS(Nv, Nc, NNc); GT(NEv, NEc, NNEc); GT(NWv, NWc, NNWc);
!         GT(Wv + Nv - NWv, Nc, NWc);
!       }
! #undef GT
! #undef GS
!     }
!     if (e->ver >= 3 && npred + 4 <= ICNPMAX - 8) {   /* (c55, essai tm) */
!       ici i2, c2;
!       if (tmn < 0) tmn = ictm_cherche(e, x, y, tmc, tms, simd);   /* (c69) */
!       if (tmn >= 2) {
!         ici a = e->px[tmc[0] * NC + k], b = e->px[tmc[1] * NC + k], sq = tms[0] / (2 * NC);
!         spr[npred] = sq; pred[npred++] = a;
!         spr[npred] = tms[1] / (2 * NC); pred[npred++] = b;
!         spr[npred] = icabs(a - b); pred[npred++] = (a + b + 1) >> 1;
!         if (k > 0) {   /* la place dont les couleurs déjà codées du pixel ressemblent le plus */
!           ici bj = 0, bd = 1 << 30;
!           for (i2 = 0; i2 < tmn; i2++) { ici d2 = 0; for (c2 = 0; c2 < k; c2++) d2 += icabs((ici)e->px[tmc[i2] * NC + c2] - (ici)e->px[pi * NC + c2]); d2 = d2 * 8 + tms[i2]; if (d2 < bd) { bd = d2; bj = i2; } }
!           spr[npred] = bd / (8 * NC); pred[npred++] = e->px[tmc[bj] * NC + k];
!         } else { spr[npred] = sq; pred[npred++] = a; }
!       } else { for (i2 = 0; i2 < 4; i2++) { spr[npred] = 31; pred[npred++] = Wv; } }   /* (bords) toujours 4 prédicteurs */
!     }
!     if (e->ver >= 4 && ringk) {   /* (c56, essai clip) la couleur d'origine X à 0 ou à 255 (v = G + décalage - X) */
!       ici Gq = e->px[pi * NC + e->kG], of = e->off[k - e->kG - 1];
!       spr[npred] = 0; pred[npred++] = Gq + of;
!       spr[npred] = 0; pred[npred++] = Gq + of - 255;
!     }
!     ici v2a = npred, v2b = npred;   /* (c66) la 2e vue : la place de ses prédicteurs */
!     if (e->vue2 && k >= e->kG) {
!       ici pv2[ICNPMAX], sv2[ICNPMAX], nv2, np2, i2, dif = (e->tr & 8) != 0, base2 = 0;
!       nv2 = icvue2t(e, e->pxv, x, y, k, pi, e->tr ^ 8, tmn, tmc, tms, pv2, sv2, &np2);
!       if (k > e->kG) { base2 = dif ? e->px[pi * NC + e->kG] + e->off[k - e->kG - 1] : e->px[pi * NC + k - 1]; np2 = 0; }
!       if (npred + (nv2 - np2) + 24 <= ICNPMAX)
!         for (i2 = np2; i2 < nv2; i2++) { spr[npred] = sv2[i2]; pred[npred++] = k == e->kG ? pv2[i2] : dif ? base2 - (pv2[i2] < 0 ? 0 : pv2[i2] > 255 ? 255 : pv2[i2]) : base2 + pv2[i2]; }
!       v2b = npred;
!     }
!     nfinx = npred;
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
!       {   /* (v3, essai ols2 : les 6 moindres carrés locaux de paq8px, en entiers) */
!         icols_attendre(e, k);   /* (v3, essai olsfil) */
!         ici bs = (Wv + Nv + 1) >> 1, so, p1o = k >= 1 ? e->px[pi * NC + k - 1] : 128, p2o = k >= 2 ? e->px[pi * NC + k - 2] : 128;
!         for (so = 0; so < e->nols; so++) {
!           icols *o = &e->ols[so][k]; ici *xo = o->x, nn = ICOLS_NB[so], ii2; icq s2 = 0;
!           for (ii2 = 0; ii2 < nn; ii2++) { ici dx = ICOLS_OFF[so][ii2][0], dy = ICOLS_OFF[so][ii2][1];
!             xo[ii2] = (dx == 99 ? p1o : dx == 98 ? p2o : dx >= 250 ? (k >= 2 ? icP(e, x, y, dx - 300, dy, k - 2) : 128) : dx >= 150 ? (k >= 1 ? icP(e, x, y, dx - 200, dy, k - 1) : 128) : icP(e, x, y, dx, dy, k)) - bs; }
!           o->base = bs;
!           for (ii2 = 0; ii2 < nn; ii2++) s2 += o->w[ii2] * xo[ii2];
!           pred[npred++] = bs + (ici)(s2 >> 16);
!         }
!       }
!     }
!     if (e->nnl) { spr[npred] = 0; pred[npred++] = icnn_pixel(e, x, y, k); }   /* (c61) */
!     for (q = 0; q < npred; q++) pred[q] = ringk ? (pred[q] & 255) : icclamp255(pred[q]);   /* (v3, essai ring2) */
!     for (q = nfinx; q < ICNPMAX; q++) spr[q] = 0;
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
!       static const ici garde[16] = {0, 1, 3, 4, 5, 6, 7, 8, 9, 12, 13, 15, 17, 18, 21, 22}; ici gi;
!       for (gi = 0; gi < 16; gi++) hc[gi] = hc[garde[gi]];
!       {   /* (v3, essai ctx2) */
!         ici p1 = 0, p2 = 0, Wp1 = 0, Wp2 = 0, Np1 = 0, Np2 = 0, NWp1 = 0, NWp2 = 0, NEp1 = 0, NEp2 = 0;
!         if (NC >= 3 && (e->prof || (e->ver >= 8 && (e->tr & 8)))) {   /* (c60, essai p12d) (v3, essai p12w ; p12wp : profils synthétiques seulement) les deux valeurs codées juste avant, dans l'ordre du flux */
!           ici k1 = k >= 1 ? k - 1 : NC - 1, s1 = k >= 1 ? 0 : 1, k2 = k >= 2 ? k - 2 : (k == 1 ? NC - 1 : NC - 2), s2 = k >= 2 ? 0 : 1;
!           p1 = s1 ? icP(e, x, y, 1, 0, k1) : e->px[pi * NC + k1]; Wp1 = icP(e, x, y, 1 + s1, 0, k1); Np1 = icP(e, x, y, s1, 1, k1); NWp1 = icP(e, x, y, 1 + s1, 1, k1); NEp1 = icP(e, x, y, s1 - 1, 1, k1);
!           p2 = s2 ? icP(e, x, y, 1, 0, k2) : e->px[pi * NC + k2]; Wp2 = icP(e, x, y, 1 + s2, 0, k2); Np2 = icP(e, x, y, s2, 1, k2); NWp2 = icP(e, x, y, 1 + s2, 1, k2); NEp2 = icP(e, x, y, s2 - 1, 1, k2);
!         } else {
!         if (k >= 1) { p1 = e->px[pi * NC + k - 1]; Wp1 = icP(e, x, y, 1, 0, k - 1); Np1 = icP(e, x, y, 0, 1, k - 1); NWp1 = icP(e, x, y, 1, 1, k - 1); NEp1 = icP(e, x, y, -1, 1, k - 1); }
!         if (k >= 2) { p2 = e->px[pi * NC + k - 2]; Wp2 = icP(e, x, y, 1, 0, k - 2); Np2 = icP(e, x, y, 0, 1, k - 2); NWp2 = icP(e, x, y, 1, 1, k - 2); NEp2 = icP(e, x, y, -1, 1, k - 2); }
!         }
! #define IC2D(a, b) ((icw)((a) - (b) + 512) & 1023)
! #define IC2Q(a, b) ((icw)(((a) - (b)) < -15 ? 0 : ((a) - (b)) > 15 ? 31 : ((a) - (b)) + 16))
!         hc[16] = ichash(ck + 101, ichash((icw)Wv, IC2D(p1, Wp1) | IC2D(p2, Wp2) << 10));
!         hc[17] = ichash(ck + 102, ichash((icw)Nv, IC2D(p1, Np1) | IC2D(p2, Np2) << 10));
!         hc[18] = ichash(ck + 103, ichash((icw)NWv, IC2D(p1, NWp1) | IC2D(p2, NWp2) << 10));
!         hc[19] = ichash(ck + 104, ichash((icw)NEv, IC2D(p1, NEp1) | IC2D(p2, NEp2) << 10));
!         hc[20] = ichash(ck + 105, (icw)((Wv + Nv + 4) >> 3) | (icw)(p1 >> 4) << 8 | (icw)(p2 >> 4) << 12);
!         hc[21] = ichash(ck + 106, (icw)p1 | (icw)p2 << 8);
!         hc[22] = ichash(ck + 107, (icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)p1 << 9);
!         hc[23] = ichash(ck + 108, (icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)p1 << 9 | (icw)p2 << 17);
!         hc[24] = ichash(ck + 109, (icw)(((Nv + NEv - NNEv) >> 1) & 511) | (icw)p1 << 9);
!         hc[25] = ichash(ck + 110, (icw)NEv | (icw)NEEv << 8 | (icw)p1 << 16);
!         hc[26] = ichash(ck + 111, (icw)(Wv >> 2) | IC2Q(Wv, p1) << 6 | IC2Q(Wv, p2) << 11);
!         hc[27] = ichash(ck + 112, ichash((icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)(((Wv + p1 - Wp1) >> 3) & 127) << 9 | (icw)(((Wv + p2 - Wp2) >> 3) & 127) << 16,
!                                          (icw)(((Nv + p1 - Np1) >> 3) & 127) | (icw)(((Nv + p2 - Np2) >> 3) & 127) << 7));
! #undef IC2D
! #undef IC2Q
!         {   /* (v3, essai ctx5) */
!           icw hW = icpixh(e, icPI(e, x, y, 1, 0)), hN = icpixh(e, icPI(e, x, y, 0, 1)), hNW = icpixh(e, icPI(e, x, y, 1, 1)), hNE = icpixh(e, icPI(e, x, y, -1, 1));
!           icw hWW = icpixh(e, icPI(e, x, y, 2, 0)), hNN = icpixh(e, icPI(e, x, y, 0, 2)), hNEE = icpixh(e, icPI(e, x, y, -2, 1)), hNWW = icpixh(e, icPI(e, x, y, 2, 1));
!           icw hNNW = icpixh(e, icPI(e, x, y, 1, 2)), hNNE = icpixh(e, icPI(e, x, y, -1, 2));
!           hc[28] = ichash(ck + 161, ichash(ichash(hW, hN), ichash(hNW, hNE)) ^ cp * 0x9E3779B1u);
!           hc[29] = ichash(ck + 162, ichash(ichash(hW, hWW), ichash(hN, hNN)) ^ cp * 0x85EBCA77u);
!           hc[30] = ichash(ck + 163, ichash(ichash(hN, hNE), ichash(hNEE, hNNE)) ^ cp * 0xC2B2AE3Du);
!           hc[31] = ichash(ck + 164, ichash(ichash(hW, hNW), ichash(hNWW, hWW)) ^ cp * 0x27D4EB2Fu);
!           hc[32] = ichash(ck + 165, ichash(ichash(ichash(hW, hWW), ichash(hNW, hN)), ichash(ichash(hNE, hNWW), ichash(hNNW, hNN ^ hNNE))) ^ cp * 0x165667B1u);
!         }
!         {   /* (v3, essai ctx3) */
!           ici NNp1 = k >= 1 ? icP(e, x, y, 0, 2, k - 1) : 0, NEEp1 = k >= 1 ? icP(e, x, y, -2, 1, k - 1) : 0;
!           hc[33] = ichash(ck + 121, (icw)p2);
!           hc[34] = ichash(ck + 122, (icw)Wv | (icw)p2 << 8);
!           hc[35] = ichash(ck + 123, (icw)Wv | (icw)p1 << 8 | (icw)p2 << 16);
!           hc[36] = ichash(ck + 124, (icw)Nv | (icw)Np1 << 8 | (icw)Np2 << 16);
!           hc[37] = ichash(ck + 125, ichash((icw)Wv | (icw)p1 << 8 | (icw)p2 << 16, (icw)Nv | (icw)Np1 << 8));
!           hc[38] = ichash(ck + 126, ichash((icw)Wv | (icw)p1 << 8 | (icw)p2 << 16, (icw)NEv));
!           hc[39] = ichash(ck + 127, (icw)Nv | (icw)NEv << 8 | (icw)p1 << 16);
!           hc[40] = ichash(ck + 128, (icw)NWv | (icw)NEv << 8 | (icw)p1 << 16);
!           hc[41] = ichash(ck + 129, ichash((icw)NEv | (icw)NEp1 << 8 | (icw)NEp2 << 16, (icw)NEEv | (icw)NEEp1 << 8));
!           hc[42] = ichash(ck + 130, (icw)NNv | (icw)NNNv << 8 | (icw)p1 << 16);
!           hc[43] = ichash(ck + 131, (icw)Np1 | (icw)Np2 << 8 | (icw)Wp1 << 16 | (icw)(Wp2 & 255) << 24);
!           hc[44] = ichash(ck + 132, (icw)(((Nv * 2 - NNv) >> 1) & 511) | (icw)p1 << 9);
!           hc[45] = ichash(ck + 133, (icw)(((Wv * 2 - WWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[46] = ichash(ck + 134, (icw)(((NWv + Wv - NWWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[47] = ichash(ck + 135, (icw)(((NWv + Nv - NNWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[48] = ichash(ck + 136, ichash((icw)Wv | (icw)Nv << 8 | (icw)NEv << 16, (icw)p1 | (icw)NNp1 << 8 | (icw)NEEp1 << 16));
!         }
!         {   /* (v3, essai ctx4) */
! #define IC4Q(a, b) ic4q((a) - (b))
!           ici d7 = x / 7, d17 = x / 17, d29 = x / 29;
!           hc[49] = ichash(ck + 141, (icw)Wv | (icw)WWv << 8 | (icw)Nv << 16 | (icw)NNv << 24);
!           hc[50] = ichash(ck + 142, (icw)Wv | (icw)Nv << 8 | (icw)NEv << 16 | (icw)NWv << 24);
!           hc[51] = ichash(ck + 143, (icw)(((NNNv + Nv + 4) >> 3) & 127) | (icw)(((Nv * 3 - NNv * 3 + NNNv) >> 1) & 1023) << 7);
!           hc[52] = ichash(ck + 144, (icw)(((Nv * 2 - NNv) >> 1) & 511) | IC4Q(Nv, NNv * 2 - NNNv) << 9);
!           hc[53] = ichash(ck + 145, (icw)(((Wv * 2 - WWv) >> 1) & 511) | IC4Q(Wv, WWv * 2 - WWWv) << 9);
!           hc[54] = ichash(ck + 146, (icw)((Nv * 2 - NNv) & 1023) | IC4Q(Wv, NWv * 2 - NNWv) << 10);
!           hc[55] = ichash(ck + 147, (icw)((Wv * 2 - WWv) & 1023) | IC4Q(Nv, NWv * 2 - NWWv) << 10);
!           hc[56] = ichash(ck + 148, (icw)((Wv + NEEv + 1) >> 1) | IC4Q(Wv, (WWv + NEv + 1) >> 1) << 9);
!           hc[57] = ichash(ck + 149, (icw)((Wv + NEEv - NEv) & 1023) | IC4Q(Wv, WWv + NEv - Nv) << 10);
!           hc[58] = ichash(ck + 150, (icw)d7);
!           hc[59] = ichash(ck + 151, (icw)d17 | (icw)(y / 17) << 12);
!           hc[60] = ichash(ck + 152, (icw)d29 | (icw)(((Wv + Nv - NWv) >> 1) & 511) << 12);
!           hc[61] = ichash(ck + 153, (icw)d29 | (icw)(Wv >> 2) << 12 | (icw)(NEv >> 2) << 18);
! #undef IC4Q
!         }
!       }
!     }
!     for (q = 0; q < nctx; q++) {   /* (v11.6) adresses des cases du demi-octet haut, préchargées tout de suite */
!       icw h7 = ichash(hc[q], 0x10000u), i7 = (h7 >> (32 - e->bbits)) & ~(icw)(NWAY - 1);
!       hb7[q] = h7; { ici w; for (w = 2; w < NWAY; w++) __builtin_prefetch(&e->BK[i7 + w]); } hk7[q] = ichash(hc[q] ^ 0x6A09E667u, 0x10000u); __builtin_prefetch(&e->BK[i7]); __builtin_prefetch(&e->BK[i7 + 1]);
!     }
!     /* histogrammes des écarts utilisés (plan d'ordre supérieur, canaux de référence, prédicteur pondéré) */
!     if (aid) {   /* (v12.5) au fil d'aide : seulement leur nombre */
!       for (q = 0; q < npred; q++) { ici g = q < nplan ? (q < 7 ? 0 : 1) : q >= npred - 4 ? (q == npred - 1 ? 5 : 4) : (q - nplan < 16 ? 2 : 3); if (g == 1 || g == 2 || g == 3 || g == 5) nrmq++; }
!       nh = 3 * nrmq; nh8 = nh;
!     } else {
!     ici gofq = 0, murc = 0;   /* (c56, essai mur4) le «mur» X = 0 | X = 255 des couleurs en différence */
!     if (e->ver >= 4 && ringk) {
!       ici of = e->off[k - e->kG - 1];
! #define XO(dx, dy) ((icP(e, x, y, dx, dy, e->kG) + of - icP(e, x, y, dx, dy, k)) & 255)
!       ici xw = x > 0 ? XO(1, 0) : 128, xn = y > 0 ? XO(0, 1) : 128, xnw = (x > 0 && y > 0) ? XO(1, 1) : 128, xne = (y > 0 && x + 1 < W) ? XO(-1, 1) : 128;
! #undef XO
!       gofq = e->px[pi * NC + e->kG] + of;
!       murc = xw == 0 || xw == 255 || xn == 0 || xn == 255 || xnw == 0 || xnw == 255 || xne == 0 || xne == 255;
!     }
!     for (q = 0; q < npred; q++) {
!       ici g = q < nplan ? (q < 7 ? 0 : 1) : q >= npred - 4 ? (q == npred - 1 ? 5 : 4) : (q - nplan < 16 ? 2 : 3);
!       ici ea = eavg[q] > 31 ? 31 : eavg[q];
!       hsA[q] = e->rmA + ((icq)((q * 4 + k) * 64 + (e->ver >= 4 ? ea * 2 + bfx : ea))) * 256 + (icq)q * 32;   /* (c56, blocs) */
!       hsB[q] = e->rmB + ((icq)((q * 4 + k) * 32 + (e->ver >= 4 ? qL * 2 + bfy : qL))) * 256 + (icq)q * 32;   /* (c72) */
!       { ici wq = (gofq - pred[q]) & 255; if (wq > 127) wq -= 256;   /* (c56, essai mur4) */
!         hsC[q] = e->rmC + ((icq)((q * 4 + k) * 48 + ((murc && wq >= -8 && wq < 8) ? 40 + wq : (SPRQ)))) * 256 + (icq)q * 32; }
!       if (g >= 0) rmq[nrmq++] = q;
!     }
!     nh = 0;
!     for (q = 0; q < nrmq; q++) {
!       ici r = rmq[q], hc2;
!       for (hc2 = 0; hc2 < ((r >= v2a && r < v2b) ? 1 : 3); hc2++) {   /* (c66) la 2e vue : le 1er seulement */
!         const ich *sp = hc2 == 2 ? hsC[r] : hc2 ? hsB[r] : hsA[r]; ici lo = 447 - pred[r];          /* 191 - pred, positif */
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
!     ici apx_mis = 0, apx_av = e->apx_tout; e->apx_tout = 0;   /* (essai apmx2) */
!     c0 = 1;
!     for (j = 7; j >= 0; j--) {
!       short xin[ICNIN] __attribute__((aligned(32))); ici n = 0, nv, bit, c, part, c1 = (c0 << (j + 1)) & 255, range = 1 << j, mexp = -1, set[ICNMX], d[ICNMX], xf[ICNMX + 3], df, df2 = 0, df3 = 0, s3 = 0, p1f = 0, p2f = 0, p3f = 0, p, ia1, ia2, w1, w2, pa1, pa2, pfin, ia5 = 0, w5 = 0, ia6 = 0, w6 = 0, pa5 = 0, pa6 = 0, m, mo[2 * ICNMX + 4], dcmb = 0;
!       icslot *s[ICNCTX]; ici cci[ICNCTX], ccw[ICNCTX], smi[ICNCTX];   /* (essai etat) smi : la case de la table des états */
!       ici dir[12], nnin = 0;   /* (c61) */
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
!       if (j == 7) { for (c = 0; c < nctx; c++) bk[c] = (!e->prof && ((e->pskip >> c) & 1)) ? icscr(e) : icbuck(e, hb7[c], hk7[c]);   /* (v3, essai skip0) */ if (e->near) for (c = 0; c < nctx; c++) nr.bk7[c] = bk[c]; }
!       else if (j == 3) {
!         icw hb[ICNCTX], hk[ICNCTX];
!         for (c = 0; c < nctx; c++) { icw i3; hb[c] = ichash(hc[c], (icw)c0); hk[c] = ichash(hc[c] ^ 0x6A09E667u, (icw)c0); i3 = (hb[c] >> (32 - e->bbits)) & ~(icw)(NWAY - 1); { ici w; for (w = 0; w < NWAY; w++) __builtin_prefetch(&e->BK[i3 + w]); } }
!         for (c = 0; c < nctx; c++) bk[c] = (!e->prof && ((e->pskip >> c) & 1)) ? icscr(e) : icbuck(e, hb[c], hk[c]);
!         if (e->near) nr.c0at3 = c0;
!       }
!       part = j >= 4 ? c0 : (1 << (3 - j)) | (c0 & ((1 << (3 - j)) - 1));
!       for (c = 0; c < nctx; c++) {                         /* par contexte : stretch(p), puis (plus loin) la série */
!         icslot *t = &bk[c]->s[part - 1]; ici f = t->c, a = e->RUN[f & 127];
!         s[c] = t; if (e->ver >= 8) { smi[c] = ((c * 4 + k) << 8) | f; xin[n + nctx + c] = f ? icstretch(e, (e->smst[smi[c]] & 0x3FFFFF) >> 6) : 0; } else xin[n + nctx + c] = t->n == 0 ? 0 : (f >> 7) ? a : -a;   /* (essai etat) */
!         { ici pc = icapm_p(e, &e->acal, t->p, ((c * 4 + k) * 8 + j) * 31 + (t->n > 30 ? 30 : t->n), &cci[c], &ccw[c]);
!           if (CALMODE == 1) { ici dt = e->prof && (e->ver >= 8 ? f && (ICNEX[f][2] == 0 || ICNEX[f][3] == 0) : t->n && (f & 127) >= t->n); xin[n + c] = icstretch(e, pc); xin[n + 2 * nctx + c] = dt ? xin[n + c] : 0; xin[n + 3 * nctx + c] = dt ? (short)((pc - 32768) >> 4) : 0; }
!           else { xin[n + c] = t->n ? icstretch(e, t->p) : 0; xin[n + 2 * nctx + c] = icstretch(e, pc); } }
!       }
!       n += (CALMODE == 1 ? 4 : 3) * nctx;
!       /* G(lo + range) lu, puis 8 à la fois : n1 = G(lo + 2 range) - G(lo + range), t = n + 1 ; sh = la plus petite
!          avec (t >> sh) <= 1023 (t <= 65001 : sh <= 6) ; a = (2 n1 + 1) >> sh <= 2047 ; d = DT[t >> sh] <= 2^29 ;
!          p12 = (a d) >> 18 = (a (d >> 11) + ((a (d & 2047)) >> 11)) >> 7 (exact, sur 32 bits) */
!       if (aid) { if (vconnu == -2) icaide_noeud(e, c0, xin + n, nh); else icaide_lire(e, xin + n, nh, vatt < 0 || j == 7 ? c0 & 1 : (vatt >> (j + 1)) & 1); n += nh; }    /* (v12.5) calculées par le fil d'aide ;
!                                        (v12.7) relecture V : la place du bit attendu (après un écart, e->err est mis et
!                                        le décodage continue sur le chemin du fil d'aide, comme en v12.6, sans l'attendre
!                                        sur une place qu'il n'écrira pas) */
!       else if (!simd) for (q = 0; q < nh; q++) {            /* le même calcul, un à la fois (sans AVX2) */
!         ici im = hlo[q] + range, Gm = (im >> 8) * hT[q] + hh[q][im & 255], sh = 0; icw n1 = (icw)(hGhi[q] - Gm), t = (icw)(hGhi[q] - hGlo[q]) + e->hpa;
!         hGm[q] = Gm;
!         if (t > 1023) sh = 22 - __builtin_clz(t);
!         xin[n++] = e->STR[(ici)((((icu)(2 * n1 + e->hpa) >> sh) * e->DT[t >> sh]) >> 18)];
!       } else {
!       for (q = 0; q < nh; q++) hS[q] = hh[q][(hlo[q] + range) & 255];
!       for (q = 0; q < nh8; q += 8) {
!         icv8i im = *(icv8i *)(hlo + q) + range, gm = *(icv8i *)(hS + q) + (im >> 8) * *(icv8i *)(hT + q), ghi = *(icv8i *)(hGhi + q);
!         icv8i n1 = ghi - gm, t = ghi - *(icv8i *)(hGlo + q) + e->hpa, sh;
!         sh = -((t > 1023) + (t > 2047) + (t > 4095) + (t > 8191) + (t > 16383) + (t > 32767));
!         *(icv8i *)(hGm + q) = gm;
!         *(icv8u *)(hA + q) = (icv8u)(2 * n1 + e->hpa) >> (icv8u)sh;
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
!       if (e->ver >= 6) { icmc_entrees(e, mv, e->mlen, icmc_v(e, 1, k), e->m1len, icmc_v(e, 2, k), e->m3len, icmc_v(e, 3, k), e->m4q, icmc_v(e, 4, k), e->m6len, k, j, c0, xin + n); n += 6; }   /* (c59) */
!       if (e->nnl) { nnin = icnn_bit(e, k, j, c0); xin[n++] = (short)nnin; }   /* (c61) */
!       xin[n++] = 256;
!       nv = (n + 15) & ~15; while (n < nv) xin[n++] = 0;
!       set[0] = ((k * 8 + (7 - j)) * 8 + qa) * 3 + flst; set[1] = (k * 8 + (7 - j)) * 8 + (qL >> 1); set[2] = k * 256 + c0; set[3] = k * ICNPMAX + best;
!       if (nmx > 4) {   /* (v11.6) position dans le bloc 8 x 8, accord du préfixe avec 4 prédicteurs simples, erreur du meilleur, direction */
!         ici pv1 = pred[5] | 256, pv2 = pred[4] | 256, pv3 = pred[9] | 256, pv4 = pred[8] | 256;
!         set[4] = k * 64 + ((x & 7) << 3 | (y & 7));
!         set[5] = ((k * 8 + (7 - j)) * 2 + ((pv1 >> (j + 1)) == c0)) * 8 + ((pv2 >> (j + 1)) == c0) * 4 + ((pv3 >> (j + 1)) == c0) * 2 + ((pv4 >> (j + 1)) == c0);
!         set[6] = (k * 32 + (eavg[best] > 31 ? 31 : eavg[best])) * 8 + (7 - j);
!         set[7] = (k * 32 + dirq) * 4 + (j >= 7 ? 0 : j >= 6 ? 1 : j >= 3 ? 2 : 3);
!         { ici dv3 = e->W >> 9, dv19 = e->W >> 8; if (dv3 < 3) dv3 = 3; if (dv19 < 19) dv19 = 19;
!           set[8] = k * 512 + ((x / dv3) & 511); set[9] = k * 256 + ((x / dv19) & 255); set[10] = k * 256 + (((x + y) >> 5) & 255); }
!         { ici o1 = k >= 1 ? e->px[pi * NC + k - 1] : 0, o2 = k >= 2 ? e->px[pi * NC + k - 2] : 0;
!           set[11] = ((k * 8 + (o1 >> 5)) * 8 + (o2 >> 5)) * 4 + ((7 - j) >> 1); }
!         { ici bp4 = j == 7 ? 0 : j >= 5 ? 1 : j >= 3 ? 2 : 3, eb = eavg[best] > 31 ? 31 : eavg[best];
!           set[12] = ((k * 16 + qL) * 8 + qa) * 4 + bp4; set[13] = ((k * 32 + eb) * 16 + qL) * 2 + (j == 7); set[14] = (k * ICNPMAX + best) * 4 + bp4; }
!         set[15] = (k * 8 + (7 - j)) * 8 + (y & 7); set[16] = k * 16 + (x & 15);   /* (v3, essai pos2) */
!       }
!       for (m = 0; m < nmx; m++) { d[m] = icmixv_dot(&e->mx[m], xin, set[m], n, simd); xf[m] = d[m]; }
!       xf[nmx] = e->nnl ? nnin : 0; xf[nmx + 1] = 0; xf[nmx + 2] = 256;   /* (c61) */
!       for (m = 0; m < nmx; m++) mo[m] = icmix_dot(e, &e->mm[m], xf, set[m], nmx + 3);
!       mo[nmx] = 256; { ici q9; for (q9 = nmx + 1; q9 <= ICNMX; q9++) mo[q9] = 0; for (q9 = 0; q9 < ICNMX; q9++) mo[ICNMX + 1 + q9] = q9 < nmx ? icclampd(xf[q9] - mo[q9]) : 0; }   /* (essai mcskip) */ dcmb = icmix_dot(e, &e->mc, mo, k * 8 + (7 - j), e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1);   /* (c63) */
!       df = icmix_dot(e, &e->mf, xf, (((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx]), nmx + 3);   /* (essai nnmf) */
!       if (e->ver >= 2) {   /* (v11.6) deux mélangeurs finaux de plus (coût récent ; préfixe), moyenne des trois */
!         df2 = icmix_dot(e, &e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), nmx + 3);
!         s3 = k * 256 + c0; df3 = icmix_dot(e, &e->mf3, xf, s3, nmx + 3);
!         p = icsquash(e, MIDP); p1f = icsquash(e, df); p2f = icsquash(e, df2); p3f = icsquash(e, df3);
!       } else { p = icsquash(e, df); p1f = p; }
!       pa1 = icapm_p(e, &e->a1, p, k * 256 + c0, &ia1, &w1);
!       pa2 = icapm_p(e, &e->a2, p, ((k * 8 + (7 - j)) * 16 + qL) * 32 + (eavg[best] > 31 ? 31 : eavg[best]), &ia2, &w2);
!       pa5 = icapm_p(e, &e->a5, p, (ici)(ichash((icw)(k * 256 + c0) * 0x10001u, (icw)Wv | (icw)WWv << 8) >> 16), &ia5, &w5);
!       pa6 = icapm_p(e, &e->a6, p, (ici)(ichash((icw)(k * 256 + c0) * 0x10003u, (icw)Nv | (icw)NNv << 8) >> 16), &ia6, &w6);
!       if (e->ver >= 8) { ici pa7 = icapm_p(e, &e->a7, p, icmc_apmcas(e, mv, k, j, c0), &e->ia7, &e->w7), pa9 = icapm_p(e, &e->a9, p, (((k * 8 + j) * 8 + apx_mis + apx_av * 4) * 8) + (qL >> 1), &e->ia9, &e->w9);   /* (c60) étages des correspondances et des erreurs récentes */
!         if (e->ver < 14) { pfin = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9) * 8192) >> 16); e->pmx = -1; } else   /* (c63) flux 14 et 15 seulement */
!         { ici pav, da, pa10 = 0;   /* (essai apmmix + nnmix) */
!           if (e->nnl) { ici u10 = (xf[nmx] + 2048) >> 7; if (u10 < 0) u10 = 0; if (u10 > 31) u10 = 31;
!             pa10 = icapm_p(e, &e->a10, p, (k * 8 + j) * 32 + u10, &e->ia10, &e->w10);   /* (essai nnmix) */
!             pav = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9 + pa10) * 7282) >> 16); }
!           else pav = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9) * 8192) >> 16);
!           e->xa[0] = icstretch(e, p); e->xa[1] = icstretch(e, pa1); e->xa[2] = icstretch(e, pa2); e->xa[3] = icstretch(e, pa5);
!           e->xa[4] = icstretch(e, pa6); e->xa[5] = icstretch(e, pa7); e->xa[6] = icstretch(e, pa9); e->xa[7] = e->nnl ? icstretch(e, pa10) : 0; e->xa[8] = 256;
!           da = icmix_dot(e, &e->ma, e->xa, (k * 16 + qL) * 8 + (7 - j), 9); e->sma = (k * 16 + qL) * 8 + (7 - j);   /* (essai apmmixq) */ e->pmx = icsquash(e, da);
!           { icq cn = e->ma.cnt[e->sma], wm = (256 - APMXW) * (cn < APMXN ? cn : APMXN) / APMXN;   /* (essai apmxw) */
!             pfin = (pav < APMXL || pav > 65536 - APMXL) ? pav : (ici)(((icq)pav * (256 - wm) + (icq)e->pmx * wm) >> 8); } } } else { pfin = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6) * SSEM) >> 16); e->pmx = -1; }   /* (c60) flux d'avant la version 8 : comme c59 */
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
!         e->dctx = k * 8 + j; bit = iccode(e, pfin, want); }
!       if (e->pmx >= 0) icmix_upd(&e->ma, e->xa, e->sma, (bit << 16) - e->pmx, 9, APMXD);   /* (essai apmmix) */
!       if (vatt >= 0 && bit != ((vatt >> j) & 1)) e->err = 1;   /* (v12.6) relecture de vérification : pas le pixel attendu */
!       if (aid && vconnu == -1) icaide_bit(e, c0 * 2 + bit);   /* (v12.5) au plus tôt : le fil d'aide prépare la décision suivante */
!       { ici ms = (bit != 0) != (pfin >= 32768); apx_mis = (((apx_mis & 1) | (apx_mis >> 1)) << 1) | ms; e->apx_tout |= ms; }   /* (essai apmx2) */ if (e->ver >= 6) icmc_maj(e, mv, k, j, c0, bit);   /* (c59) */
!       if (e->nnl) icnn_maj(e, bit);   /* (c61) */
!       cost += e->COUT[(bit ? pfin : 65536 - pfin) >> 4];
!       for (m = 0; m < nmx; m++) icmixv_upd(&e->mx[m], xin, set[m], (bit << 16) - icsquash(e, d[m]), n, simd);
!       icmix_upd(&e->mf, xf, (((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx]), (bit << 16) - p1f, nmx + 3, 0);
!       for (m = 0; m < nmx; m++) icmix_upd(&e->mm[m], xf, set[m], (bit << 16) - icsquash(e, mo[m]), nmx + 3, 0);
!       icmix_upd(&e->mc, mo, k * 8 + (7 - j), (bit << 16) - icsquash(e, dcmb), e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1, 0);   /* (c63) */
!       if (e->ver >= 2) {
!         icmix_upd(&e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), (bit << 16) - p2f, nmx + 3, 0);
!         icmix_upd(&e->mf3, xf, s3, (bit << 16) - p3f, nmx + 3, 0);
!       }
!       icapm_upd(&e->a1, ia1, w1, bit); icapm_upd(&e->a2, ia2, w2, bit); icapm_upd(&e->a5, ia5, w5, bit); icapm_upd(&e->a6, ia6, w6, bit); if (e->ver >= 8) { icapm_upd(&e->a7, e->ia7, e->w7, bit); icapm_upd(&e->a9, e->ia9, e->w9, bit); if (e->nnl) icapm_upd(&e->a10, e->ia10, e->w10, bit);   /* (essai nnmix) */ }
!       if (e->ver >= 8) for (c = 0; c < nctx; c++) if (smi[c] & 255) icsm_upd(e, e->smst + smi[c], bit);   /* (essai etat) */
!       for (c = 0; c < nctx; c++) icslotB_upd(e, s[c], bit);
!       for (c = 0; c < nctx; c++) icapm_upd(&e->acal, cci[c], ccw[c], bit);
!       if (!aid) { if (bit) { for (q = 0; q < nh; q++) { hlo[q] += range; hGlo[q] = hGm[q]; } } else { for (q = 0; q < nh; q++) hGhi[q] = hGm[q]; } }
!       c0 = c0 * 2 + bit;
!     }
!     v = c0 - 256;
!     e->px[pi * NC + k] = (icb)v;
!     if (e->ver >= 4) { if (x > 0) e->bsx[k][x & 15] += ringk ? icring(v - Wv) : icabs(v - Wv); if (y > 0) e->bsy[k][y & 15] += ringk ? icring(v - Nv) : icabs(v - Nv); }   /* (c56, blocs) */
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
!     if (e->ofil) icols_poster(e, k, v, pi); else icols_maj(e, k, v);   /* (v3, essais ols et olsfil) mise à jour et nouvelle résolution */
!     for (q = 0; q < npred; q++) {
!       ici er = ringk ? icring(v - pred[q]) : icabs(v - pred[q]);
!       e->perr[(ri * NC + k) * ICNPMAX + q] = (icb)(er > 255 ? 255 : er);
!     }
!     if (e->vue2) e->pxv[pi * NC + k] = (short)icvaleur2(e, pi, k, v);   /* (c66) */
!     if (!aid) for (q = 0; q < nrmq; q++) { ici r = rmq[q]; icrm_upd(hsA[r], v, pred[r], e->hshl); if (r < v2a || r >= v2b) { icrm_upd(hsB[r], v, pred[r], e->hshl); icrm_upd(hsC[r], v, pred[r], e->hshl); } }   /* (c66) */
!     { ici c16 = cost >> 4; e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16); }
!     if (mv >= 0 && mv != v) mok = 0;
!   }
!   if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!   if (e->rl && e->mact && e->mlen >= 16) e->md2 = pi - e->mpos;   /* (c67) */
!   if (e->ver >= 6) icmc_fin(e, x, y, pi);   /* (c59) */
!   if (x >= 2 && y >= 1) { if (e->rl) icmt_ranger(e->MT2, ph >> (32 - e->mtb), (icw)pi + 1); else e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1; }   /* (c67) */
!   if (e->aide) { e->tcl += ictemps() - e->tsuivi - tc0; e->ncl += NC; }
! }
! /* (c49) 8 entiers de 0 à 255 rangés en 8 octets (AVX2 : vpackusdw, vpackuswb sur 128 bits) */
! typedef char icv16c __attribute__((vector_size(16)));
! typedef long long icv2q9 __attribute__((vector_size(16)));
! typedef short icv8s __attribute__((vector_size(16)));
! typedef int icv4i __attribute__((vector_size(16)));
! typedef long long icv4q9 __attribute__((vector_size(32)));
! __attribute__((target("avx2"))) inline void icpack8_a(icb *d, icv8i v) {
!   icv4i lo = (icv4i)__builtin_ia32_extract128i256((icv4q9)v, 0), hi = (icv4i)__builtin_ia32_extract128i256((icv4q9)v, 1);
!   icv8s w = (icv8s)__builtin_ia32_packusdw128(lo, hi);
!   icv16c b = (icv16c)__builtin_ia32_packuswb128(w, w);
!   __builtin_memcpy(d, &b, 8);
! }
! __attribute__((target("avx2"))) inline icv8i icload8u_a(const icb *s) {   /* 8 octets -> 8 entiers */
!   icq v; __builtin_memcpy(&v, s, 8); { icv2q9 t = {v, 0}; return (icv8i)__builtin_ia32_pmovzxbd256((icv16c)t); }   /* (c77) un seul chargement de 8 octets : l'ancienne écriture (16 zéros puis 8 octets sur la pile, relus en 16) faisait attendre le processeur à chaque fois */
! }
! /* (c49) erreurs moyennes (2 (W + N) + NW + NE + WW + NN) >> 3 et le premier prédicteur de plus petite erreur */
! __attribute__((target("avx2"))) ici iceavg_a(ici *eavg, const icb *eW, const icb *eN, const icb *eNW, const icb *eNE, const icb *eWW, const icb *eNN, ici n) {
!   ici q, mn = 0x7FFFFFFF;
!   icv8i m8 = {0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF};
!   for (q = 0; q + 8 <= n; q += 8) {
!     icv8i a = icload8u_a(eW + q), b = icload8u_a(eN + q), c = icload8u_a(eNW + q), d = icload8u_a(eNE + q), f = icload8u_a(eWW + q), g = icload8u_a(eNN + q);
!     icv8i t = (2 * (a + b) + c + d + f + g) >> 3;
!     __builtin_memcpy(eavg + q, &t, 32);
!     m8 = __builtin_ia32_pminsd256(m8, t);
!   }
!   for (; q < n; q++) { eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3; if (eavg[q] < mn) mn = eavg[q]; }
!   for (q = 0; q < 8; q++) if (m8[q] < mn) mn = m8[q];
!   for (q = 0; q < n; q++) if (eavg[q] == mn) return q;
!   return 0;
! }
! /* (c49) en-tête de couleur : prédictions (0 à 255), erreurs moyennes et écarts bornés à 31 */
! /* (c77) les prédictions bornées à 0..255 (ou modulo 256), 8 à la fois */
! __attribute__((target("avx2"))) void icborne_a(ici *p, ici n, ici ring) {
!   ici q; const icv8i z = {0, 0, 0, 0, 0, 0, 0, 0}, c255 = {255, 255, 255, 255, 255, 255, 255, 255};
!   for (q = 0; q + 8 <= n; q += 8) { icv8i v; __builtin_memcpy(&v, p + q, 32); if (ring) v = v & c255; else v = __builtin_ia32_pminsd256(__builtin_ia32_pmaxsd256(v, z), c255); __builtin_memcpy(p + q, &v, 32); }
!   for (; q < n; q++) p[q] = ring ? (p[q] & 255) : icclamp255(p[q]);
! }
! /* (c77) ea = ea * 2 + b (modulo 256), 32 octets à la fois */
! __attribute__((target("avx2"))) void icea2_a(icb *p, ici n, ici b) {
!   typedef char icv32c9 __attribute__((vector_size(32))); ici q; icv32c9 bv; __builtin_memset(&bv, b, 32);
!   for (q = 0; q + 32 <= n; q += 32) { icv32c9 v; __builtin_memcpy(&v, p + q, 32); v = v + v + bv; __builtin_memcpy(p + q, &v, 32); }
!   for (; q < n; q++) p[q] = (icb)(p[q] * 2 + b);
! }
! __attribute__((target("avx2"))) void icentete_a(icb *dp, icb *de, icb *ds, const ici *pred, const ici *eavg, const ici *spr, ici n) {
!   ici q; const icv8i b31 = {31, 31, 31, 31, 31, 31, 31, 31};
!   for (q = 0; q + 8 <= n; q += 8) {
!     icv8i a, b, c; __builtin_memcpy(&a, pred + q, 32); __builtin_memcpy(&b, eavg + q, 32); __builtin_memcpy(&c, spr + q, 32);
!     icpack8_a(dp + q, a); icpack8_a(de + q, __builtin_ia32_pminsd256(b, b31)); icpack8_a(ds + q, __builtin_ia32_pminsd256(c, b31));
!   }
!   for (; q < n; q++) { dp[q] = (icb)pred[q]; de[q] = (icb)(eavg[q] > 31 ? 31 : eavg[q]); ds[q] = (icb)(spr[q] > 31 ? 31 : spr[q]); }
! }
! /* (c49) erreurs des prédicteurs après la couleur : |v - p| borné à 255, ou en cercle (ring) min(a, 256 - a), a = (v - p) & 255 */
! __attribute__((target("avx2"))) void icperr_a(icb *d, const ici *pred, ici v, ici n, ici ring) {
!   ici q; const icv8i vv = {v, v, v, v, v, v, v, v}, b255 = {255, 255, 255, 255, 255, 255, 255, 255}, b256 = {256, 256, 256, 256, 256, 256, 256, 256};
!   for (q = 0; q + 8 <= n; q += 8) {
!     icv8i p, t; __builtin_memcpy(&p, pred + q, 32);
!     if (ring) { icv8i a = (vv - p) & b255; t = __builtin_ia32_pminsd256(a, b256 - a); }
!     else t = __builtin_ia32_pminsd256(__builtin_ia32_pabsd256(vv - p), b255);
!     icpack8_a(d + q, t);
!   }
!   for (; q < n; q++) { ici er = ring ? icring(v - pred[q]) : icabs(v - pred[q]); d[q] = (icb)(er > 255 ? 255 : er); }
! }
! /* (c49) le fil des moindres carrés, juste après sa mise à jour de la couleur k : les entrées et la somme du pixel np
!    (le suivant), sauf les couleurs du même pixel (99, 98 : le fil principal les ajoute) ; npos en dernier */
! void icols_suivant(struct icetat *e, ici k, icq np, ici s0, ici s1) {
!   ici so, nx, ny, bs;
!   if (np >= (icq)e->W * e->H) return;
!   nx = (ici)(np % e->W); ny = (ici)(np / e->W);
!   bs = (icP(e, nx, ny, 1, 0, k) + icP(e, nx, ny, 0, 1, k) + 1) >> 1;
!   for (so = s0; so < s1; so++) {
!     icols *o = &e->ols[so][k]; ici *xo = o->x, nn = ICOLS_NB[so], i; icq s2 = 0;
!     for (i = 0; i < nn; i++) { ici dx = ICOLS_OFF[so][i][0], dy = ICOLS_OFF[so][i][1]; if (dx >= 98) continue; xo[i] = icP(e, nx, ny, dx, dy, k) - bs; s2 += o->w[i] * xo[i]; }
!     o->base = bs; o->sn = s2; o->npos = np + 1;
!   }
! }
! /* ---------- (v3, essai par) fonctions des groupes ---------- */
! /* les jeux de poids des 17 grands mélangeurs pour le bit j (comme icpixel) */
! inline __attribute__((always_inline)) void icpar_sets(ici *set, ici k, ici j, ici c0, ici qa, ici flst, ici qL, ici best, ici eb, ici dirq, ici pv1, ici pv2, ici pv3, ici pv4, ici x, ici y, ici W, ici o1, ici o2) {
!   ici dv3 = W >> 9, dv19 = W >> 8, bp4 = j == 7 ? 0 : j >= 5 ? 1 : j >= 3 ? 2 : 3;
!   if (dv3 < 3) dv3 = 3; if (dv19 < 19) dv19 = 19;
!   set[0] = ((k * 8 + (7 - j)) * 8 + qa) * 3 + flst; set[1] = (k * 8 + (7 - j)) * 8 + (qL >> 1); set[2] = k * 256 + c0; set[3] = k * ICNPMAX + best;
!   set[4] = k * 64 + ((x & 7) << 3 | (y & 7));
!   set[5] = ((k * 8 + (7 - j)) * 2 + ((pv1 >> (j + 1)) == c0)) * 8 + ((pv2 >> (j + 1)) == c0) * 4 + ((pv3 >> (j + 1)) == c0) * 2 + ((pv4 >> (j + 1)) == c0);
!   set[6] = (k * 32 + eb) * 8 + (7 - j);
!   set[7] = (k * 32 + dirq) * 4 + (j >= 7 ? 0 : j >= 6 ? 1 : j >= 3 ? 2 : 3);
!   set[8] = k * 512 + ((x / dv3) & 511); set[9] = k * 256 + ((x / dv19) & 255); set[10] = k * 256 + (((x + y) >> 5) & 255);
!   set[11] = ((k * 8 + (o1 >> 5)) * 8 + (o2 >> 5)) * 4 + ((7 - j) >> 1);
!   set[12] = ((k * 16 + qL) * 8 + qa) * 4 + bp4; set[13] = ((k * 32 + eb) * 16 + qL) * 2 + (j == 7); set[14] = (k * ICNPMAX + best) * 4 + bp4;
!   set[15] = (k * 8 + (7 - j)) * 8 + (y & 7); set[16] = k * 16 + (x & 15);
! }
! inline __attribute__((always_inline)) icbucket *icbuck_c(struct icpool *P, icw h, icw h2, icbucket *sc) {   /* icbuck avec une case de brouillon propre au contexte */
!   icbucket *b; ich c = (ich)(h2 >> 16); ici i;
!   b = &P->BK[(h >> (32 - P->bbits)) & ~(icw)(NWAY - 1)];
!   if (c == 0) c = 1;
!   { ici w, wm = 0; for (w = 0; w < NWAY; w++) if (b[w].chk == c) { if (b[w].pad < ADMC) b[w].pad++; return &b[w]; }
!     for (w = 1; w < NWAY; w++) if (b[w].pad < b[wm].pad || (b[w].pad == b[wm].pad && b[w].s[0].n < b[wm].s[0].n)) wm = w;
!     if (b[wm].pad) { b[wm].pad--; b = sc; c = 0; }
!     else b += wm; }
!   { icw *u = (icw *)b->s; b->chk = c; for (i = 0; i < 15; i++) u[i] = 32768u; }
!   return b;
! }
! inline __attribute__((always_inline)) icbucket *icscr_c(icbucket *b) { icw *u = (icw *)b->s; ici i; b->chk = 0; for (i = 0; i < 15; i++) u[i] = 32768u; return b; }
! /* phase 0 : bits 7 et 3 : les adresses de ses paquets, préchargés au plus tôt */
! #define ICPH(i) do { if (P->xst && g->tq) { icq t_ = ictemps(); g->tph[i] += t_ - g->tq; g->tq = t_; } } while (0)   /* (c70, mesure) */
! inline __attribute__((always_inline)) void icg_pre(struct icpool *P, ici gi, const struct icetape *st) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti]; ici c, j = st->jn; icw cb;
!   if ((st->sorte == 2 && st->jf == 0) || (j != 7 && j != 3)) return;
!   cb = j == 7 ? 0x10000u : (icw)st->c0n;
!   for (c = g->cA; c < g->cB; c++) {
!     icw h = ichash(ct->hc[c], cb); g->hbv[c] = h;
!     if (P->prof || !((P->pskip >> c) & 1)) { icw i3 = (h >> (32 - P->bbits)) & ~(icw)(NWAY - 1); ici w; for (w = 0; w < NWAY; w++) __builtin_prefetch(&P->BK[i3 + w]); }
!   }
! }
! /* (c49) la ligne de poids du mélangeur m, jeu set, pour le groupe g et la couleur k */
! inline __attribute__((always_inline)) short *icpar_ligne(const struct icpool *P, const struct icgrp *g, ici m, ici set, ici k) {
!   if (P->lay) { icq sk = P->sk[m]; return P->ws[m] + (icq)k * sk * P->rn + sk * g->off[k] + (icq)(set - k * (ici)sk) * g->len[k]; }
!   return P->ws[m] + (icq)set * P->rn + g->off[k];
! }
! /* phase 1a (c74) : après le bit st->jf, les poids de sa part des lignes, pour les mélangeurs du masque (entrées et jeux du tampon bi) */
! inline __attribute__((always_inline)) void icg_majp(struct icpool *P, ici gi, const struct icetape *st, const ici simd, ici bi, icw masque) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, q, m, len = g->len[k]; const short *x = g->xb[bi]; const ici *sv = g->setb[bi];
!   if (st->sorte != 2) return;
!   for (m = 0; m < ICNMX; m++) if ((masque >> m) & 1) {
!     short *w; ici e16 = st->e16[m];
!     if (!e16) continue;   /* (c78) erreur nulle (zone morte : une fois sur deux) : aucun poids ne change (pmulhrsw(x, 0) = 0), la ligne n'est ni lue ni réécrite */
!     w = icpar_ligne(P, g, m, sv[m], k);
!     if (st->pari & 1) { __builtin_memcpy(g->jw[m], w, 2 * len); g->jwm |= 1u << m; }   /* (c78) étape partie sur un pari : la ligne d'avant est gardée */
!     if (simd) icmix16_upd_a(w, x, e16, len);
!     else for (q = 0; q < len; q++) { ici v = w[q] + ((x[q] * e16 + 16384) >> 15); w[q] = (short)(v > 32767 ? 32767 : v < -32768 ? -32768 : v); }
!   }
! }
! /* phase 1b (c74) : après le bit st->jf, tout le reste (cases, APM des contextes, bornes ; fin de couleur : les histogrammes apprennent) : cela ne
!    dépend que de la valeur du bit, pas des erreurs des mélangeurs */
! inline __attribute__((always_inline)) void icg_majc(struct icpool *P, ici gi, const struct icetape *st) {
!   struct icetat *e = P->e; struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, c, q, bit = st->bit, range = 1 << st->jf, nhg = g->nh[k];
!   if (st->sorte != 2) return;
!   if (e->ver >= 8) for (c = g->cA; c < g->cB; c++) if (g->smi[c] & 255) icsm_upd(e, e->smst + g->smi[c], bit);   /* (essai etat) */
!   for (c = g->cA; c < g->cB; c++) icslotB_upd(e, g->s[c], bit);
!   for (c = g->cA; c < g->cB; c++) icapm_upd(&P->acal, g->cci[c], g->ccw[c], bit);
!   if (bit) { for (q = 0; q < nhg; q++) { g->hlo[q] += range; g->hGlo[q] = g->hGm[q]; } } else { for (q = 0; q < nhg; q++) g->hGhi[q] = g->hGm[q]; }
!   if (st->jf == 0) {   /* fin de la couleur : ses histogrammes apprennent la valeur */
!     ici v = st->c0n - 256, qa = g->qA[k], qb = g->qB[k];
!     { ici t = 0; for (q = qa; q < qb; q++) { icrm_upd(g->hu[t], v, ct->pred[q], e->hshl);   /* (c66) la 2e vue : un histogramme */
!         if (q >= ct->v2a && q < ct->v2b) t++; else { icrm_upd(g->hu[t + 1], v, ct->pred[q], e->hshl); icrm_upd(g->hu[t + 2], v, ct->pred[q], e->hshl); t += 3; } } }
!   }
! }
! /* phase 2 : début de couleur : ses histogrammes ; bits 7 et 3 : les paquets de ses contextes */
! inline __attribute__((always_inline)) void icg_paquets(struct icpool *P, ici gi, const struct icetape *st, const ici simd) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, c, q, j = st->jn;
!   if (st->sorte == 2 && st->jf == 0) return;
!   if (st->sorte == 1) {
!     ici qa = g->qA[k], qb = g->qB[k], t = 0;
!     for (q = qa; q < qb; q++) {
!       ici lo = 447 - ct->pred[q], h, n3 = (q >= ct->v2a && q < ct->v2b) ? 1 : 3; ich *sp3[3];   /* (c66) */
!       sp3[0] = P->rmA + ((icq)((q * 4 + k) * 64 + ct->ea[q])) * 256 + (icq)q * 32; sp3[1] = P->rmB + ((icq)((q * 4 + k) * 32 + ct->qLh)) * 256 + (icq)q * 32; sp3[2] = P->rmC + ((icq)((q * 4 + k) * 48 + ct->sq[q])) * 256 + (icq)q * 32;   /* (c72) */
!       for (h = 0; h < n3; h++, t++) { ich *sp = sp3[h]; g->hu[t] = sp; g->hT[t] = sp[255]; g->hlo[t] = lo; g->hGlo[t] = (lo >> 8) * g->hT[t] + sp[lo & 255]; g->hGhi[t] = g->hGlo[t] + g->hT[t]; }
!     }
!     for (; t & 7; t++) { g->hT[t] = 0; g->hlo[t] = 0; g->hGlo[t] = 0; g->hGhi[t] = 0; g->hS[t] = 0; }
!   }
!   if (j == 7 || j == 3) {
!     icw cb = j == 7 ? 0x10000u : (icw)st->c0n; icbucket *sc = g->scr[j == 7 ? 0 : 1];
!     for (c = g->cA; c < g->cB; c++) g->bk[c] = (!P->prof && ((P->pskip >> c) & 1)) ? icscr_c(&sc[c]) : icbuck_c(P, g->hbv[c], ichash(ct->hc[c] ^ 0x6A09E667u, cb), &sc[c]);
!   }
! }
! /* (c74) les 6 entrées des correspondances pour le bit j, depuis l'en-tête : mêmes nombres que icmc_entrees (la case de confiance du bit j ne
!    change pas entre le début de la couleur et ce bit) */
! inline __attribute__((always_inline)) void icmcx_entrees(const struct icentete *ct, ici j, ici c0, short *x) {
!   ici st = (ct->m1l + 1) * 32, t; if (st > 2047) st = 2047;
!   x[0] = (short)((ct->mv1 >= 0 && ((ct->mv1 | 256) >> (j + 1)) == c0) ? (((ct->mv1 >> j) & 1) ? st : -st) : 0);
!   for (t = 0; t < 5; t++) {
!     ici mv = t == 0 ? ct->mv : t == 1 ? ct->mv1 : t == 2 ? ct->mv3 : t == 3 ? ct->mv4 : ct->mv6, sc;
!     if (mv < 0 || ((mv | 256) >> (j + 1)) != c0) { x[1 + t] = 0; continue; }
!     sc = ct->mcx[t][j]; x[1 + t] = (short)(((mv >> j) & 1) ? sc : -sc);
!   }
! }
! /* phase 3a (c74) : ses entrées pour le bit st->jn, dans le tampon bi */
! /* (c76) hb : -1, ou la valeur supposée du bit en cours quand on calcule d'avance les entrées du bit d'après (j) */
! inline __attribute__((always_inline)) void icg_ent2(struct icpool *P, ici gi, const struct icetape *st, const ici simd, short *x, ici *setv, const ici j, const ici c0, const ici hb,
!     icslot **sv, ici *cciv, ici *ccwv, ici *smiv, ici *hloP, ici *hGloP, ici *hGhiP, ici *hGmP) {
!   struct icetat *e = P->e; struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, c, q, m, range = 1 << j, n = 0, off = g->off[k], len = g->len[k], nhg = g->nh[k], nh8 = (nhg + 7) & ~7, part;
!   icpar_sets(setv, k, j, c0, ct->qa, ct->flst, ct->qL, ct->best, ct->eb, ct->dirq, ct->pv[0], ct->pv[1], ct->pv[2], ct->pv[3], ct->x, ct->y, P->W, ct->o1, ct->o2);
!   part = j >= 4 ? c0 : (1 << (3 - j)) | (c0 & ((1 << (3 - j)) - 1));
!   for (c = g->cA; c < g->cB; c++) {
!     icslot *t = &g->bk[c]->s[part - 1]; ici f = t->c, a = e->RUN[f & 127], pc, dt;
!     ici smq = 0; if (e->ver >= 8) { smiv[c] = ((c * 4 + k) << 8) | f; smq = e->smst[smiv[c]]; if (hb >= 0 && smiv[c] == g->smi[c] && (g->smi[c] & 255)) icsm_upd(e, &smq, hb); }   /* (c76) même état que la case en cours : sa mise à jour d'abord */   /* (essai etat) */
!     sv[c] = t;
!     pc = icapm_p(e, &P->acal, t->p, ((c * 4 + k) * 8 + j) * 31 + (t->n > 30 ? 30 : t->n), &cciv[c], &ccwv[c]);
!     dt = P->prof && (e->ver >= 8 ? f && (ICNEX[f][2] == 0 || ICNEX[f][3] == 0) : t->n && (f & 127) >= t->n);   /* (essai etat) */
!     x[n] = (short)icstretch(e, pc); x[n + 1] = (short)(e->ver >= 8 ? (f ? icstretch(e, (smq & 0x3FFFFF) >> 6) : 0) : t->n == 0 ? 0 : (f >> 7) ? a : -a); x[n + 2] = dt ? x[n] : 0; x[n + 3] = dt ? (short)((pc - 32768) >> 4) : 0; n += 4;
!   }
!   ICPH(2);
!   if (!simd) for (q = 0; q < nhg; q++) {
!     ici im = hloP[q] + range, Gm = (im >> 8) * g->hT[q] + g->hu[q][im & 255], sh = 0; icw n1 = (icw)(hGhiP[q] - Gm), t = (icw)(hGhiP[q] - hGloP[q]) + e->hpa;
!     hGmP[q] = Gm;
!     if (t > 1023) sh = 22 - __builtin_clz(t);
!     x[n++] = (short)e->STR[(ici)((((icu)(2 * n1 + e->hpa) >> sh) * e->DT[t >> sh]) >> 18)];
!   } else {
!     ici *hlo = hloP, *hT = g->hT, *hGlo = hGloP, *hGhi = hGhiP, *hGm = hGmP, *hS = g->hS, *hA = g->hA, *hI = g->hI;
!     for (q = 0; q < nhg; q++) hS[q] = g->hu[q][(hlo[q] + range) & 255];
!     for (q = 0; q < nh8; q += 8) {
!       icv8i im = *(icv8i *)(hlo + q) + range, gm = *(icv8i *)(hS + q) + (im >> 8) * *(icv8i *)(hT + q), ghi = *(icv8i *)(hGhi + q);
!       icv8i n1 = ghi - gm, t = ghi - *(icv8i *)(hGlo + q) + e->hpa, sh;
!       sh = -((t > 1023) + (t > 2047) + (t > 4095) + (t > 8191) + (t > 16383) + (t > 32767));
!       *(icv8i *)(hGm + q) = gm;
!       *(icv8u *)(hA + q) = (icv8u)(2 * n1 + e->hpa) >> (icv8u)sh;
!       *(icv8u *)(hI + q) = (icv8u)t >> (icv8u)sh;
!     }
!     for (q = 0; q < nhg; q++) hI[q] = e->DT[hI[q]];
!     for (q = 0; q < nh8; q += 8) {
!       icv8i a = *(icv8i *)(hA + q), d = *(icv8i *)(hI + q);
!       *(icv8i *)(hA + q) = (a * (d >> 11) + ((a * (d & 2047)) >> 11)) >> 7;
!     }
!     for (q = 0; q < nhg; q++) x[n++] = (short)e->STR[hA[q]];
!   }
!   if (gi == P->gsp) {   /* le groupe du fil principal (c74 : ou celui qui a ses entrées) : directions, correspondance, constante */
!     for (c = 0; c < 12; c++) { ici pv = icclamp255(ct->dir[c]) | 256; x[n++] = (pv >> (j + 1)) == c0 ? (((pv >> j) & 1) ? 512 : -512) : 0; }
!     { ici mexp = -1, mv = ct->mv, s2; if (mv >= 0 && ((mv | 256) >> (j + 1)) == c0) mexp = (mv >> j) & 1; s2 = (ct->mlen + 1) * 32; if (s2 > 2047) s2 = 2047; x[n++] = (short)(mexp < 0 ? 0 : mexp ? s2 : -s2); }
!     if (e->ver >= 6) { if (P->gsp) icmcx_entrees(ct, j, c0, x + n); else icmc_entrees(e, ct->mv, ct->mlen, ct->mv1, ct->m1l, ct->mv3, ct->m3l, ct->mv4, ct->m4q, ct->mv6, ct->m6l, k, j, c0, x + n); n += 6; }   /* (c59) ; (c74) sur un autre fil : depuis l'en-tête */
!     if (e->nnl) { e->nnin = icnn_bit(e, k, j, c0); x[n++] = (short)e->nnin; }   /* (c61) */
!     x[n++] = 256;
!   }
!   while (n < len) x[n++] = 0;
!   ICPH(3);
! }
! inline __attribute__((always_inline)) void icg_ent(struct icpool *P, ici gi, const struct icetape *st, const ici simd, ici bi) {
!   struct icgrp *g = &P->g[gi];
!   if (st->sorte == 2 && st->jf == 0) return;
!   icg_ent2(P, gi, st, simd, g->xb[bi], g->setb[bi], st->jn, st->c0n, -1, g->s, g->cci, g->ccw, g->smi, g->hlo, g->hGlo, g->hGhi, g->hGm);
! }
! /* phase 3b (c74) : ses 17 sommes partielles (entrées et jeux du tampon bi) */
! inline __attribute__((always_inline)) void icg_som3(struct icpool *P, ici gi, const struct icetape *st, const ici simd, ici bi, const icw fa, const ici *pre) {   /* (c76) fa : les sommes déjà faites (pre) */
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, q, m, len = g->len[k]; const short *x = g->xb[bi];
!   if (st->sorte == 2 && st->jf == 0) return;
!   { ici tt[ICNMX + 3] __attribute__((aligned(16)));   /* (c48) les 17 sommes à part, puis copiées d'un bloc (moins d'allers-retours de lignes) */
!     for (m = 0; m < ICNMX; m++) {
!       const short *w; icw t = 0;
!       if ((fa >> m) & 1) { tt[m] = pre[m]; continue; }
!       w = icpar_ligne(P, g, m, g->setb[bi][m], k);
!       if (simd) t = (icw)icmix16_dot_a(w, x, len); else for (q = 0; q < len; q++) t += (icw)(w[q] * x[q]);
!       tt[m] = (ici)t;
!     }
!     __builtin_memcpy(g->part2, tt + ICPA, 4 * (ICNMX - ICPA));
!     __builtin_memcpy(g->part, tt, 4 * ICPA);
!   }
! }
! inline __attribute__((always_inline)) void icg_som(struct icpool *P, ici gi, const struct icetape *st, const ici simd, ici bi) { icg_som3(P, gi, st, simd, bi, 0, 0); }
! /* (c76) relecture : pendant que le fil principal décode le bit st->jn (ses sommes viennent d'être rendues), les entrées du bit
!    suivant pour ses deux valeurs, et les sommes des mélangeurs dont le jeu change (leurs lignes de poids n'attendent rien) */
! inline __attribute__((always_inline)) void icg_deux(struct icpool *P, ici gi, const struct icetape *st, const ici simd) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, j = st->jn, b, m, q, len = g->len[k], nh8 = (g->nh[k] + 7) & ~7, bi = g->bi; const ici rj = 1 << j;
!   for (q = 0; q < nh8; q++) g->sphl[q] = g->hlo[q] + rj;   /* les bornes basses si le bit vaut 1 */
!   for (b = 0; b < 2; b++) {
!     icw dm = 0;
!     icg_ent2(P, gi, st, simd, g->spx[b], g->sps[b], j - 1, st->c0n * 2 + b, b, g->spS[b], g->spcci[b], g->spccw[b], g->spsmi[b],
!              b ? g->sphl : g->hlo, b ? g->hGm : g->hGlo, b ? g->hGhi : g->hGm, g->sphG[b]);
!     for (m = 0; m < ICNMX; m++) if (g->sps[b][m] != g->setb[bi][m]) {
!       const short *w = icpar_ligne(P, g, m, g->sps[b][m], k); icw t = 0;
!       if (simd) t = (icw)icmix16_dot_a(w, g->spx[b], len); else for (q = 0; q < len; q++) t += (icw)(w[q] * g->spx[b][q]);
!       g->spt[b][m] = (ici)t; dm |= 1u << m;
!     }
!     g->spd[b] = dm;
!   }
!   g->spj = j - 1; g->spc = st->c0n; g->spv = 1;
! }
! /* (c48) après une étape : précharger ce que l'étape suivante lira, pour les DEUX valeurs possibles du bit qui vient
!    (lignes de poids de sa part, cases des histogrammes) ; rien ne change dans les calculs. Seulement pour les petites
!    parts (plusieurs fils) : avec un seul groupe (468 histogrammes), précharger les cases coûte +15 % (mesuré, sacred512) */
! inline __attribute__((always_inline)) void icg_pref(struct icpool *P, ici gi, const struct icetape *st) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti];
!   ici k = ct->k, j = st->jn - 1, c0 = st->c0n, m, b, q, off, len, nhg, lim, r1, r2, s0[ICNMX], s1[ICNMX];
!   if (!ICPREF || (st->sorte == 2 && st->jf == 0) || j < 0) return;
!   off = g->off[k]; len = g->len[k]; nhg = g->nh[k]; r1 = 1 << st->jn; r2 = r1 >> 1;
!   icpar_sets(s0, k, j, c0 * 2, ct->qa, ct->flst, ct->qL, ct->best, ct->eb, ct->dirq, ct->pv[0], ct->pv[1], ct->pv[2], ct->pv[3], ct->x, ct->y, P->W, ct->o1, ct->o2);
!   icpar_sets(s1, k, j, c0 * 2 + 1, ct->qa, ct->flst, ct->qL, ct->best, ct->eb, ct->dirq, ct->pv[0], ct->pv[1], ct->pv[2], ct->pv[3], ct->x, ct->y, P->W, ct->o1, ct->o2);
!   lim = (len > 128 ? 128 : len) * 2;
!   if (len <= ICPREFLMAX) for (m = 0; m < ICNMX; m++) {
!     const char *a0 = (const char *)icpar_ligne(P, g, m, s0[m], k), *a1 = (const char *)icpar_ligne(P, g, m, s1[m], k);
!     for (b = 0; b < lim; b += 64) { __builtin_prefetch(a0 + b, 1, 3); if (s1[m] != s0[m]) __builtin_prefetch(a1 + b, 1, 3); }
!   }
!   if (ICPREFH && nhg <= ICPREFHMAX) for (q = 0; q < nhg; q++) { const ich *h = g->hu[q]; ici lo = g->hlo[q]; __builtin_prefetch(h + ((lo + r2) & 255)); __builtin_prefetch(h + ((lo + r1 + r2) & 255)); }
!   if (j == 3 && g->cB - g->cA <= ICPREFCMAX) {   /* (c51) les paquets du demi-octet bas de ses contextes, pour les deux valeurs du bit 4 (petites parts seulement : 8 lignes par contexte) */
!     ici c, b2, w;
!     for (c = g->cA; c < g->cB; c++) {
!       if (!P->prof && ((P->pskip >> c) & 1)) continue;
!       for (b2 = 0; b2 < 2; b2++) { icw h = ichash(ct->hc[c], (icw)(c0 * 2 + b2)), i3 = (h >> (32 - P->bbits)) & ~(icw)(NWAY - 1); for (w = 0; w < NWAY; w++) __builtin_prefetch(&P->BK[i3 + w]); }
!     }
!   }
! }
! /* (c78) LE PARI (relecture). Une étape « après le bit j » peut partir avant que ce bit soit décodé, avec le bit deviné (st->pari bit 0) :
!    le fil garde alors tout ce que l'étape va changer. Si le bit décodé est autre, l'étape suivante le dit (st->pari bit 1) : le fil remet
!    tout comme avant, puis fait l'étape avec le bon bit. Les nombres sont donc toujours ceux d'une relecture sans pari.
!    Jamais pour l'étape qui suit le bit 4 (elle cherche des paquets dans la table : pas défaisable) ni après le bit 0 (les histogrammes
!    apprennent). Ce qu'une étape change : les poids de ses lignes (icg_majp, gardés là-bas quand l'erreur n'est pas nulle), les cases, les
!    états et les APM de ses contextes, les bornes de ses histogrammes, et les repères du bit en cours (icg_ent écrit ceux du bit suivant). */
! inline __attribute__((always_inline)) void icg_garder(struct icpool *P, ici gi, ici k, struct icjr *J) {
!   struct icetat *e = P->e; struct icgrp *g = &P->g[gi]; const ici n4 = 4 * ((g->nh[k] + 7) & ~7); ici c;
!   for (c = g->cA; c < g->cB; c++) { icslot *t = g->s[c]; const ici ci = g->cci[c], si = g->smi[c];
!     J->s[c] = t; J->sv[c] = *t; J->cci[c] = ci; J->ccw[c] = g->ccw[c]; J->apm[c][0] = P->acal.t[ci]; J->apm[c][1] = P->acal.t[ci + 1]; J->smi[c] = si; J->smv[c] = e->ver >= 8 ? e->smst[si] : 0; }
!   __builtin_memcpy(J->hlo, g->hlo, n4); __builtin_memcpy(J->hGlo, g->hGlo, n4); __builtin_memcpy(J->hGhi, g->hGhi, n4); __builtin_memcpy(J->hGm, g->hGm, n4);
! }
! inline __attribute__((always_inline)) void icg_rendre(struct icpool *P, ici gi, ici k, const struct icjr *J) {
!   struct icetat *e = P->e; struct icgrp *g = &P->g[gi]; const ici n4 = 4 * ((g->nh[k] + 7) & ~7); ici c;
!   for (c = g->cB - 1; c >= g->cA; c--) { const ici ci = J->cci[c];
!     *J->s[c] = J->sv[c]; P->acal.t[ci] = J->apm[c][0]; P->acal.t[ci + 1] = J->apm[c][1]; if (e->ver >= 8) e->smst[J->smi[c]] = J->smv[c];
!     g->s[c] = J->s[c]; g->cci[c] = ci; g->ccw[c] = J->ccw[c]; g->smi[c] = J->smi[c]; }
!   __builtin_memcpy(g->hlo, J->hlo, n4); __builtin_memcpy(g->hGlo, J->hGlo, n4); __builtin_memcpy(g->hGhi, J->hGhi, n4); __builtin_memcpy(g->hGm, J->hGm, n4);
! }
! void icg_defaire(struct icpool *P, ici gi) {   /* le pari de l'étape d'avant est perdu : d'abord l'avance locale faite par-dessus (s'il y en a une), puis l'étape */
!   struct icgrp *g = &P->g[gi]; const ici k = g->jk, len = g->len[k]; ici m;
!   if (g->avf) { icg_rendre(P, gi, k, &g->jr[g->jx ^ 1]); g->avf = 0; }
!   for (m = 0; m < ICNMX; m++) if ((g->jwm >> m) & 1) __builtin_memcpy(icpar_ligne(P, g, m, g->setb[g->jbi][m], k), g->jw[m], 2 * len);
!   icg_rendre(P, gi, k, &g->jr[g->jx]);
!   g->bi = g->jbi; g->dfm = 0; g->laf = 0; g->spv = 0; g->jwm = 0;
! }
! /* (c78) L'AVANCE LOCALE (relecture, st->la bit 2). Voir icg_avant pour sa reprise. Elle ne touche à aucun poids : ses sommes supposent que les
!    lignes de poids du bit suivant ne changeront pas, ce qui est vrai pour chaque mélangeur dont le jeu change ou dont l'erreur est nulle. */
! inline __attribute__((always_inline)) void icg_avance(struct icpool *P, ici gi, const struct icetape *st, const ici simd) {
!   struct icgrp *g = &P->g[gi]; const struct icentete *ct = &P->ct[st->cti]; const ici k = ct->k, j = st->jn, len = g->len[k], nb = g->jpf ? 3 - g->bi - g->jbi : g->bi ? 0 : 1; ici m, q, gb; icq t = 0; struct icetape s2 = *st;   /* son tampon : ni celui du bit en cours, ni celui de l'étape partie sur un pari (pas encore sûre) */
!   for (m = 0; m < ICPA; m++) t += g->part[m]; for (m = 0; m < ICNMX - ICPA; m++) t += g->part2[m];   /* son pari : le signe de ses propres sommes */
!   gb = t > 0;
!   s2.sorte = 2; s2.jf = (icb)j; s2.bit = (icb)gb; s2.jn = (signed char)(j - 1); s2.c0n = (ich)(st->c0n * 2 + gb); s2.pari = 0; s2.la = 0;
!   icg_garder(P, gi, k, &g->jr[g->jx ^ 1]);
!   icg_majc(P, gi, &s2); icg_ent(P, gi, &s2, simd, nb);
!   for (m = 0; m < ICNMX; m++) { const short *w = icpar_ligne(P, g, m, g->setb[nb][m], k), *x = g->xb[nb]; icw u = 0;
!     if (simd) u = (icw)icmix16_dot_a(w, x, len); else for (q = 0; q < len; q++) u += (icw)(w[q] * x[q]);
!     g->avt[m] = (ici)u; }
!   g->avb = gb; g->avj = j; g->avc = st->c0n; g->avn = nb; g->avf = 1;
! }
! /* (c74) comme avant c74, pour les étapes faites par le fil principal seul (tout dans l'ordre, dans le tampon en cours du groupe) */
! inline __attribute__((always_inline)) void icg_maj(struct icpool *P, ici gi, const struct icetape *st, const ici simd) { icg_majp(P, gi, st, simd, P->g[gi].bi, (1u << ICNMX) - 1); icg_majc(P, gi, st); }
! inline __attribute__((always_inline)) void icg_entrees(struct icpool *P, ici gi, const struct icetape *st, const ici simd) { icg_ent(P, gi, st, simd, P->g[gi].bi); icg_som(P, gi, st, simd, P->g[gi].bi); }
! /* (c74) UNE ÉTAPE D'UN GROUPE, en deux temps. Deux tampons d'entrées (et de jeux de poids) : celui du bit qui attend la mise à jour de ses poids
!    (g->bi) et l'autre.
!    icg_avant : jusqu'aux 17 sommes (le fil les rend aussitôt). Les poids des mélangeurs dont la ligne ressert pour le bit suivant sont mis à jour
!    avant les sommes ; ceux des autres le seront après (g->dfm), si l'étape suivante n'est pas faite par le fil principal seul (st->la bit 0).
!    icg_apres : ces poids remis ; puis (compression, st->la bit 1, av) tout ce qui ne dépend que de la valeur du bit suivant, connue d'avance
!    (st->bn) : les mises à jour des cases et des bornes, et les entrées du bit d'après dans l'autre tampon (g->laf = 1). À l'étape suivante il ne
!    reste alors que les poids et les sommes. Mêmes calculs, sur les mêmes nombres : seul l'ordre entre des données indépendantes change. */
! inline __attribute__((always_inline)) void icg_avant(struct icpool *P, ici gi, const struct icetape *st, const ici simd) {
!   struct icgrp *g = &P->g[gi]; ici bi = g->bi, nb = bi ? 0 : 1, m, avok = 0; const icw tous = (1u << ICNMX) - 1; icw meme = 0, spf = 0; const ici *spp = 0;   /* (c76) */
!   g->dfm = 0;
!   if (g->avf && (st->sorte == 1 || st->jf == 0)) { icg_rendre(P, gi, P->ct[st->cti].k, &g->jr[g->jx ^ 1]); g->avf = 0; g->spr++; }   /* (c78) ne doit pas arriver */
!   if (st->sorte == 1 || st->jf == 0) g->jpf = 0;
!   if (st->sorte == 1) {   /* début de couleur : rien à mettre à jour */
!     icg_pre(P, gi, st); ICPH(0); icg_paquets(P, gi, st, simd); ICPH(1); icg_ent(P, gi, st, simd, bi); icg_som(P, gi, st, simd, bi); ICPH(4);
!     g->laf = 0; g->spv = 0;
!     return;
!   }
!   if (st->jf == 0) {   /* fin de couleur : pas d'entrées à préparer */
!     icg_majp(P, gi, st, simd, bi, tous); if (!g->laf) icg_majc(P, gi, st); g->laf = 0; g->spv = 0; ICPH(0);
!     return;
!   }
!   { const ici kk = P->ct[st->cti].k; avok = g->avf; g->avf = 0;   /* (c78) l'avance locale : bonne si elle a été faite pour ce bit, cette valeur et ce préfixe ; sinon défaite */
!     if (avok && (st->jf != g->avj || st->bit != g->avb || (st->c0n >> 1) != g->avc)) { icg_rendre(P, gi, kk, &g->jr[g->jx ^ 1]); avok = 0; g->spr++; }
!     if (st->pari & 1) { if (avok) g->jx ^= 1; else icg_garder(P, gi, kk, &g->jr[g->jx]); g->jbi = g->bi; g->jk = kk; g->jwm = 0; }   /* le pari : l'état d'avant l'étape (celui d'avant l'avance, si elle sert) */
!     if (avok) { g->spn++; nb = g->avn; } g->jpf = st->pari & 1; }
!   { ici sp = g->spv; g->spv = 0;
!     if (sp && (g->laf || st->jn != g->spj || (st->c0n >> 1) != g->spc || (st->c0n & 1) != (st->bit & 1))) { sp = 0; g->spr++; }   /* ne doit pas arriver */
!     if (sp) {   /* (c76) relecture : les entrées de ce bit étaient prêtes pour ses deux valeurs */
!       const ici hb = st->bit & 1, kk = P->ct[st->cti].k, nh8 = (g->nh[kk] + 7) & ~7; ici c, q;
!       icg_majc(P, gi, st); ICPH(0);
!       __builtin_memcpy(g->xb[nb], g->spx[hb], 2 * g->len[kk]);
!       for (m = 0; m < ICNMX; m++) g->setb[nb][m] = g->sps[hb][m];
!       for (c = g->cA; c < g->cB; c++) { g->s[c] = g->spS[hb][c]; g->cci[c] = g->spcci[hb][c]; g->ccw[c] = g->spccw[hb][c]; g->smi[c] = g->spsmi[hb][c]; }
!       for (q = 0; q < nh8; q++) g->hGm[q] = g->sphG[hb][q];
!       spf = g->spd[hb]; spp = g->spt[hb]; g->spn++; ICPH(3);
!     } else if (!g->laf && !avok) { icg_pre(P, gi, st); icg_majc(P, gi, st); ICPH(0); icg_paquets(P, gi, st, simd); ICPH(1); icg_ent(P, gi, st, simd, nb); }
!   }
!   g->laf = 0;
!   if (st->la & 1) { for (m = 0; m < ICNMX; m++) if (g->setb[bi][m] == g->setb[nb][m]) meme |= 1u << m; } else meme = tous;
!   icg_majp(P, gi, st, simd, bi, meme); ICPH(0);
!   if (avok) { icw u = 0; for (m = 0; m < ICNMX; m++) if (!(st->e16[m] && g->setb[bi][m] == g->setb[nb][m])) u |= 1u << m; spf = u; spp = g->avt; }   /* (c78) les sommes de l'avance restent bonnes, sauf celles des lignes qui viennent de changer */
!   icg_som3(P, gi, st, simd, nb, spf, spp); ICPH(4);   /* (c76) les sommes des jeux qui changent sont déjà faites */
!   g->dfm = tous & ~meme; g->dfb = bi; g->bi = nb;
! }
! inline __attribute__((always_inline)) void icg_apres(struct icpool *P, ici gi, const struct icetape *st, const ici simd, const ici av) {
!   struct icgrp *g = &P->g[gi];
!   if (g->dfm) { icg_majp(P, gi, st, simd, g->dfb, g->dfm); g->dfm = 0; ICPH(0); }
!   if (av && (st->la & 2) && !(st->sorte == 2 && st->jf == 0)) {   /* (compression) le bit st->jn vaut st->bn */
!     struct icetape s2 = *st;
!     s2.sorte = 2; s2.jf = (icb)st->jn; s2.bit = st->bn; s2.jn = (signed char)(st->jn - 1); s2.c0n = (ich)(st->c0n * 2 + st->bn);
!     icg_majc(P, gi, &s2); ICPH(0);
!     if (s2.jn >= 0) {
!       const struct icentete *ct = &P->ct[st->cti]; ici k = ct->k, len2 = g->len[k] * 2, nb = g->bi ^ 1, m, b;
!       icg_pre(P, gi, &s2); icg_paquets(P, gi, &s2, simd); ICPH(1); icg_ent(P, gi, &s2, simd, nb);
!       for (m = 0; m < ICNMX; m++) if (g->setb[nb][m] != g->setb[nb ^ 1][m]) { const char *a = (const char *)icpar_ligne(P, g, m, g->setb[nb][m], k); for (b = 0; b < len2; b += 64) __builtin_prefetch(a + b, 1, 3); }
!     }
!     g->laf = 1;
!   }
!   if (av && P->deux && (st->la & 1) && st->jn >= 1 && st->jn != 4 && !(st->sorte == 2 && st->jf == 0)) icg_deux(P, gi, st, simd);   /* (c76) relecture */
! }
! void icg_av1(struct icpool *P, ici gi, const struct icetape *st) { struct icgrp *g = &P->g[gi]; if (P->xst) g->tq = ictemps(); icg_avant(P, gi, st, 0); }
! __attribute__((target("avx2"))) void icg_av2(struct icpool *P, ici gi, const struct icetape *st) { struct icgrp *g = &P->g[gi]; if (P->xst) g->tq = ictemps(); icg_avant(P, gi, st, 1); }
! void icg_ap1(struct icpool *P, ici gi, const struct icetape *st) { struct icgrp *g = &P->g[gi]; if (P->xst && st->la) g->tq = ictemps(); icg_apres(P, gi, st, 0, 1); }   /* (c75) st->la nul : l'étape suivante peut être « seul », le fil principal remet tq à zéro */
! __attribute__((target("avx2"))) void icg_ap2(struct icpool *P, ici gi, const struct icetape *st) { struct icgrp *g = &P->g[gi]; if (P->xst && st->la) g->tq = ictemps(); icg_apres(P, gi, st, 1, 1); }
! void icg_ac1(struct icpool *P, ici gi, const struct icetape *st) { icg_avance(P, gi, st, 0); }
! __attribute__((target("avx2"))) void icg_ac2(struct icpool *P, ici gi, const struct icetape *st) { icg_avance(P, gi, st, 1); }
! #undef ICPH
! /* (c48) la couche du milieu et les finaux avec AVX2 : sommes exactes sur 64 bits (vpmuldq, 4 produits à la fois) ;
!    apprentissage sur 32 bits (|x err| < 2^31 : x borné à 4095, err à 65536 : le produit tient, le décalage est le même) ;
!    exactement les mêmes nombres que icmix_dot et icmix_upd */
! typedef long long icv4q __attribute__((vector_size(32)));
! typedef unsigned long long icv4qu __attribute__((vector_size(32)));
! __attribute__((target("avx2"))) inline ici icdot32_a(const ici *w, const ici *x, ici n) {
!   icv4q a = {0, 0, 0, 0}; ici i; icq s;
!   for (i = 0; i + 8 <= n; i += 8) {
!     icv8i wv, xv; __builtin_memcpy(&wv, w + i, 32); __builtin_memcpy(&xv, x + i, 32);
!     a += (icv4q)__builtin_ia32_pmuldq256(wv, xv);
!     a += (icv4q)__builtin_ia32_pmuldq256((icv8i)((icv4qu)wv >> 32), (icv8i)((icv4qu)xv >> 32));
!   }
!   s = a[0] + a[1] + a[2] + a[3];
!   for (; i < n; i++) s += (icq)w[i] * x[i];
!   return icclampd((ici)(s >> 16));
! }
! __attribute__((target("avx2"))) inline void icupd32_a(ici *w, const ici *x, ici err, ici n, ici sh) {
!   icv8i ev = {err, err, err, err, err, err, err, err}; ici i;
!   for (i = 0; i + 8 <= n; i += 8) { icv8i wv, xv; __builtin_memcpy(&wv, w + i, 32); __builtin_memcpy(&xv, x + i, 32); wv += (xv * ev) >> sh; __builtin_memcpy(w + i, &wv, 32); }
!   for (; i < n; i++) w[i] += (ici)(((icq)x[i] * err) >> sh);
! }
! /* (c78) demander d'avance des lignes de cache POUR Y ÉCRIRE (prefetchw : les autres cœurs lâchent la ligne pendant qu'on fait autre chose ;
!    sans cela chaque écriture attend qu'ils l'aient lâchée). Windows 8.1 et suivants (64 bits) exigent cette instruction du processeur. */
! #if defined(__x86_64__)
! void icappelw(const void *p, ici n) { const char *c = (const char *)p; ici i; for (i = 0; i < n; i += 64) __asm__ volatile ("prefetchw (%0)" : : "r"(c + i)); }
! #else
! void icappelw(const void *p, ici n) { (void)p; (void)n; }
! #endif
! /* (c48) attente des fils de la réserve et du fil principal : tourner (pause) tant que l'attente est courte (spinc cycles
!    du processeur), puis laisser la main au système comme icattente ; une étape dure quelques microsecondes */
! void icpar_tourner(const struct icpool *P, ici *q, icq *t0) {
!   if (++*q < 64) { __builtin_ia32_pause(); return; }
!   if (*q == 64) *t0 = ictemps();   /* (c77) l'horloge seulement quand l'attente dure */
!   if (ictemps() - *t0 < P->spinc) __builtin_ia32_pause(); else { ici z = 256; icattente(&z); }
! }
! /* le fil principal attend que tous les autres aient fini l'étape n */
! void icpar_attendre(struct icpool *P, icq n) {   /* (c48) tous les fils regardés à la fois (lectures indépendantes) ; (c51) les deux lignes de chacun */
!   ici g, q = 0, ng = P->ng; icq t0 = P->chr ? ictemps() : 0, ts = 0, h0 = 0; icw nw = (icw)n;
!   for (;;) {
!     ici ok = 1;
!     for (g = 1; g < ng; g++) { ok &= (ici)(__atomic_load_n(&P->g[g].fait, __ATOMIC_ACQUIRE) - nw) >= 0; ok &= (ici)(__atomic_load_n(&P->g[g].fait2, __ATOMIC_ACQUIRE) - nw) >= 0; }
!     if (ok) break;
!     if (!h0) h0 = ictemps() | 1;   /* (bêta 10.8) */
!     icpar_tourner(P, &q, &ts);
!   }
!   if (h0) { icq h1 = ictemps() - h0; P->e->gwp += h1; P->e->dwp += h1; }   /* (bêta 10.8) mesurée */
!   if (P->chr) { icq dt = ictemps() - t0; P->tAtt += dt; if (P->xst && P->typ >= 0 && P->typ < 9) P->xat[P->typ] += dt; }   /* (c70) par étape */
! }
! /* (c51) les 17 sommes des parts de tous les groupes, 8 à la fois (additions modulo 2^32 : les mêmes nombres) */
! __attribute__((target("avx2"))) void icsommes_a(const struct icpool *P, ici *d, ici *xf, ici nmx) {
!   icv8u a = {0, 0, 0, 0, 0, 0, 0, 0}, b = {0, 0, 0, 0, 0, 0, 0, 0}; icw t[ICNMX], u15 = 0, u16 = 0; ici g, m;
!   for (g = 0; g < P->ng; g++) {
!     icv8u u, v; __builtin_memcpy(&u, P->g[g].part, 32); __builtin_memcpy(&v, P->g[g].part + 7, 32);
!     a += u; b += v; u15 += (icw)P->g[g].part2[0]; u16 += (icw)P->g[g].part2[1];
!   }
!   for (m = 0; m < 8; m++) t[m] = a[m];
!   for (m = 8; m < 15; m++) t[m] = b[m - 7];
!   t[15] = u15; t[16] = u16;
!   for (m = 0; m < nmx; m++) { d[m] = icclampd(((ici)t[m]) >> WPS); xf[m] = d[m]; }
! }
! /* publie l'étape préparée et fait la part du fil principal ; «solo» : attendre les autres, puis tout faire ici, phase par phase */
! inline __attribute__((always_inline)) void icpar_lancer(struct icpool *P, const ici simd, const struct icetape *loc) {
!   struct icetape *st = &P->et[(P->go + 1) & 1]; ici g;
!   if (loc->solo) {
!     icq t0;
!     icpar_attendre(P, P->go);
!     __builtin_memcpy((char *)st + 8, (const char *)loc + 8, 56); P->go++; __atomic_store_n(&st->seq, P->go, __ATOMIC_RELEASE);
!     t0 = P->chr ? ictemps() : 0; P->nSolo++;
!     if (P->xst) for (g = 1; g < P->ng; g++) P->g[g].tq = 0;   /* (c70) */
!     for (g = 0; g < P->ng; g++) icg_pre(P, g, st);
!     for (g = 0; g < P->ng; g++) icg_maj(P, g, st, simd);
!     for (g = 0; g < P->ng; g++) icg_paquets(P, g, st, simd);
!     for (g = 0; g < P->ng; g++) icg_entrees(P, g, st, simd);
!     if (P->chr) P->tG0 += ictemps() - t0;
!   } else {
!     icq t0;
!     __builtin_memcpy((char *)st + 8, (const char *)loc + 8, 56); P->go++; __atomic_store_n(&st->seq, P->go, __ATOMIC_RELEASE);
!     t0 = P->chr ? ictemps() : 0;
!     if (!P->g0v && !(loc->pari & 1)) { struct icgrp *g = &P->g[0]; icg_avant(P, 0, st, simd); icg_apres(P, 0, st, simd, 0); if (!P->nopref) icg_pref(P, 0, st); (void)g; }   /* (c74) rien si son groupe est vide ; (c78) pari : sa part attend le bit (icpar_g0) */
!     if (P->chr) P->tG0 += ictemps() - t0;
!   }
! }
! /* (c78) la part du fil principal pour une étape partie sur un pari, une fois le bit décodé (pari gagné) : comme dans icpar_lancer */
! inline __attribute__((always_inline)) void icpar_g0(struct icpool *P, const ici simd) {
!   struct icetape s0 = P->et[P->go & 1]; icq t0 = P->chr ? ictemps() : 0;
!   s0.pari = 0; icg_avant(P, 0, &s0, simd); icg_apres(P, 0, &s0, simd, 0); if (!P->nopref) icg_pref(P, 0, &s0);
!   if (P->chr) P->tG0 += ictemps() - t0;
! }
! /* (c78) LE RÉGLAGE DU PARI se fait tout seul pendant la relecture, d'après le temps mesuré sur la machine (le fichier relu est le même
!    quel que soit le réglage : seul le temps change). Réglages : 0 sans pari ; 1, 2, 3 : pari quand la moyenne des 17 sorties dépasse 1024,
!    512, 256 (justes à 99,7 %, 97 %, 90 % sur Dofus). L'avance locale (icg_avance) : avec ou sans. Par périodes de 512 tranches de 64 couleurs :
!    pendant les 48 premières, les réglages d'une des deux dimensions tour à tour (le pari : 4 réglages, 12 tranches chacun ; l'avance : 2
!    réglages, 24 tranches ; mêlées : le même contenu pour tous), chronométrés ; le plus rapide (pire tranche ôtée) sert ensuite, s'il gagne au
!    moins 1 % sur le réglage en place. Une période pour le pari, la suivante pour l'avance. b[14] bits 36 à 38 : 0 ce réglage automatique du
!    pari ; 1 jamais de pari ni d'avance ; 2, 3, 4 : toujours le réglage 1, 2, 3 ; 5 : pari à chaque fois (essais : le pire cas) ; bits 39 et 40 :
!    0 réglage automatique de l'avance ; 1 jamais ; 2 toujours. Rend le seuil sur la somme des sorties (0 : pas de pari) et met P->avl. */
! ici icpar_pari(struct icpool *P, ici nmx) {   /* (c79) 3e dimension : les aides de préparation (sans, avec) ; appelée aussi quand seul l'un des deux est possible */
!   static const ici SEUIL[4] = {0, 1024, 512, 256};
!   const ici pf = !P->pok || P->pmode >= 2, af = !P->pok || P->amode >= 1, hf = !P->aok || P->hmode >= 1;   /* réglages demandés ou impossibles : pas d'essai sur cette dimension */
!   if (pf && af && hf) { P->avl = P->pok && P->amode == 2; P->aon = P->aok && P->hmode != 1; return !P->pok ? 0 : P->pmode == 5 ? 1 : SEUIL[P->pmode - 1] * nmx; }
!   if (!(P->ncoul & 63)) {
!     const icq t = ictemps(); const ici ch = (ici)((P->ncoul >> 6) & 511), nd = !pf + !af + !hf, rg = (ici)((P->ncoul >> 15) % nd);
!     const ici dim = (!pf && rg == 0) ? 0 : (!af && rg == !pf) ? 1 : 2, nr = dim ? 2 : 4;   /* dimension essayée dans cette période : 0 le pari (4 réglages), 1 l'avance (2), 2 les aides (2) */
!     if (P->pess >= 0) { const icq dt = t - P->ptc; P->pacc[P->pess] += dt; if (dt > P->pmax[P->pess]) P->pmax[P->pess] = dt; P->xta[P->pdim][P->pess] += dt; P->xtn[P->pdim][P->pess]++; }
!     P->ptc = t;
!     if (ch < 48) { ici r; if (!ch) for (r = 0; r < 4; r++) { P->pacc[r] = 0; P->pmax[r] = 0; }
!       r = (ch + (ch >> 2)) % nr; P->pess = r; P->pdim = dim; P->pses = P->pcur; P->avl = P->acur; P->aon = P->hcur; if (dim == 0) P->pses = r; else if (dim == 1) P->avl = r; else P->aon = r; }
!     else { if (ch == 48) { ici r, c0 = dim == 0 ? P->pcur : dim == 1 ? P->acur : P->hcur, b = c0; for (r = 0; r < nr; r++) if (P->pacc[r] - P->pmax[r] < P->pacc[b] - P->pmax[b]) b = r;
!         if (b != c0 && (P->pacc[b] - P->pmax[b]) * 100 <= (P->pacc[c0] - P->pmax[c0]) * 99) { if (dim == 0) P->pcur = b; else if (dim == 1) P->acur = b; else P->hcur = b; } }
!       P->pess = -1; P->pses = P->pcur; P->avl = P->acur; P->aon = P->hcur; }
!     if (pf) P->pses = !P->pok ? 0 : P->pmode == 5 ? 4 : P->pmode - 1; if (af) P->avl = P->pok && P->amode == 2; if (hf) P->aon = P->aok && P->hmode != 1;
!     P->pnex[P->pses & 3]++; P->pnav += P->avl; P->pnai += P->aon;
!   }
!   return !P->pok ? 0 : P->pses == 4 ? 1 : SEUIL[P->pses] * nmx;
! }
! /* au début de chaque ligne : le profil et le masque, lus dans l'en-tête du flux à la relecture (après la mise en place
!    de la réserve) ; écrits seulement s'ils changent, donc avant la première étape de l'image */
! void icpar_fixer(struct icetat *e) { struct icpool *P = e->pool;
!   if (P->prof != e->prof || P->pskip != e->pskip || P->ncix < 0) {   /* (c54) et la liste des contextes non ignorés */
!     ici c, n = 0; if (P->prof != e->prof) P->prof = e->prof; if (P->pskip != e->pskip) P->pskip = e->pskip;
!     for (c = 0; c < e->nctx; c++) if (e->prof || !((e->pskip >> c) & 1)) P->cix[n++] = c;
!     P->ncix = n;
!   }
! }
! /* (c75) relecture : une fois l'en-tête du fichier lu (réseau ou non), la part du fil principal passe au groupe 1, comme à la
!    compression depuis c74 : mêmes calculs, faits par un autre fil. Les autres fils attendent encore leur première étape. */
! void icpar_parts(struct icetat *e) { struct icpool *P = e->pool; ici g, ng = P->ng;
!   if (!P->veutg || e->nnon || P->gsp) return;
!   P->gsp = 1; P->g0v = 1;
!   P->cum[0] = 0; for (g = 0; g < ng; g++) P->cum[g + 1] = P->cum[g] + (g == 0 ? P->pp * 2 : g == P->gsp ? 16 - (3 * (ng - 1) + 5) / 10 : 16);
!   for (g = 0; g < ng; g++) { P->g[g].cA = (ici)((icq)e->nctx * P->cum[g] / P->cum[ng]); P->g[g].cB = (ici)((icq)e->nctx * P->cum[g + 1] / P->cum[ng]); }
! }
! /* un fil de la réserve (op 9) : les étapes une à une, jusqu'à la fin */
! auto void icprep_fil(struct icpool *P);   /* (c73) plus bas */
! auto void icaj_fil(struct icpool *P, ici role);   /* (c79) plus bas */
! void icpar_fil(struct icpool *P, ici gi) {
!   icq vu = 0, ts = 0, nnvu = 0; ici q = 0;
!   while (__atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) == 0) icattente(&q);
!   if (P->nha) { if (gi <= P->nha) { icaj_fil(P, gi - 1); return; } gi -= P->nha; }   /* (c79) relecture : les fils les plus proches du fil principal sont les aides de préparation */
!   if (gi >= P->ng) { if (gi == P->ng && P->pv.mode) icprep_fil(P); return; }   /* (c73) le fil qui suit les groupes : la préparation d'avance ; un fil de trop : rien */
!   for (;;) {
!     const struct icetape *st = &P->et[(vu + 1) & 1];
!     if (__atomic_load_n(&st->seq, __ATOMIC_ACQUIRE) == vu + 1) {
!       struct icetape sl = *st;   /* (c74) sa copie de l'étape : le fil s'en sert encore après avoir rendu ses sommes, et la place peut resservir entre-temps (fin de couleur puis début de la suivante, publiés sans attente) */
!       st = &sl; vu++;
!       if (st->pari & 2) icg_defaire(P, gi);   /* (c78) le pari de l'étape d'avant est perdu */
!       if (P->chr) { icq t0 = ictemps(), d = 0; if (!st->solo) { if (P->simd) icg_av2(P, gi, st); else icg_av1(P, gi, st); d = ictemps() - t0; P->g[gi].tTrav += d; } P->g[gi].dur = d; P->g[gi].t0w = t0; }
!       else if (!st->solo) { if (P->simd) icg_av2(P, gi, st); else icg_av1(P, gi, st); }   /* (c77) sans mesures : pas d'horloge */   /* (c52) t0w ; (c74) jusqu'aux sommes */
!       __atomic_store_n(&P->g[gi].fait2, (icw)vu, __ATOMIC_RELEASE); __atomic_store_n(&P->g[gi].fait, (icw)vu, __ATOMIC_RELEASE); q = 0;   /* (c51) les deux lignes */
!       if (!st->solo) { icq t1 = P->chr ? ictemps() : 0; if (P->simd) icg_ap2(P, gi, st); else icg_ap1(P, gi, st); if (P->chr) P->g[gi].tTrav += ictemps() - t1;   /* (c74) les poids remis, les entrées d'avance */
!         if (!P->nopref && !(st->la & 2) && !P->g[gi].spv) icg_pref(P, gi, st);
!         if ((st->la & 4) && st->jn >= 1 && st->jn != 4 && !(st->sorte == 2 && st->jf == 0)) { icq t2 = P->chr ? ictemps() : 0; if (P->simd) icg_ac2(P, gi, st); else icg_ac1(P, gi, st); if (P->chr) P->g[gi].tTrav += ictemps() - t2; } }   /* (c78) l'avance locale, après le préchargement des deux cas : si elle devine mal, l'autre cas est quand même appelé */   /* (c76) ni quand les entrées des deux cas sont faites */   /* (c48) ; (c52) sauf b[14] bit 27 ; (c74) inutile quand les entrées du bit suivant sont déjà faites */
!       continue;
!     }
!     { icq jb = __atomic_load_n(&P->nnjob, __ATOMIC_ACQUIRE);   /* (c61) une étape d'apprentissage du réseau : ses parts */
!       if (jb > nnvu) { ici c; nnvu = jb; for (c = 0; c < NNCH; c++) if (c % P->ng == gi) icnn_part(P->e, c); __atomic_store_n(&P->g[gi].nnfait, jb, __ATOMIC_RELEASE); q = 0; continue; } }
!     if (__atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) == 2) return;
!     icpar_tourner(P, &q, &ts);
!   }
! }
! /* la place des entrées de chaque groupe pour la couleur k (le nombre de prédicteurs ne dépend que de k) */
! void icpar_disposer(struct icpool *P, ici k, ici npred, ici v2a, ici v2b) {   /* (c66) v2a..v2b : la 2e vue, un histogramme */
!   ici g, ng = P->ng, off = 0, cle = npred | v2a << 10 | v2b << 20;
!   if (P->npk[k] == cle) return;
!   P->npk[k] = cle;
!   for (g = 0; g < ng; g++) {
!     struct icgrp *G = &P->g[g]; ici n;
!     G->qA[k] = (ici)((icq)npred * P->cum[g] / P->cum[ng]); G->qB[k] = (ici)((icq)npred * P->cum[g + 1] / P->cum[ng]);
!     { ici a2 = G->qA[k] > v2a ? G->qA[k] : v2a, b2 = G->qB[k] < v2b ? G->qB[k] : v2b; G->nh[k] = 3 * (G->qB[k] - G->qA[k]) - (b2 > a2 ? 2 * (b2 - a2) : 0); }   /* (c66) */
!     n = 4 * (G->cB - G->cA) + G->nh[k] + (g == P->gsp ? 14 + (P->e->ver >= 6 ? 6 : 0) + (P->e->nnl ? 1 : 0) : 0);   /* (c59) 6 entrées de plus ; (c74) dans le groupe gsp */
!     G->off[k] = off; G->len[k] = (n + 31) & ~31; off += G->len[k];   /* chaque part sur ses lignes de cache */
!   }
! }
! /* (v2b) avant d'attendre les autres fils : précharger ce que le fil principal lira après (lignes des mélangeurs de la
!    2e couche et des finaux, compteurs, cases des APM) et calculer les 17 multiplicateurs d'apprentissage (une division
!    chacun) ; mêmes calculs qu'avant, faits plus tôt */
! inline __attribute__((always_inline)) void icpar_pref(struct icetat *e, const ici *set, ici k, ici j, ici c0, ici flst, ici qL, ici Wv, ici WWv, ici Nv, ici NNv, ici *mul, icw *cnv) {
!   ici m, nmx = e->nmx;
!   for (m = 0; m < nmx; m++) { const ici *w = e->mm[m].w + set[m] * e->mm[m].n; __builtin_prefetch(w); __builtin_prefetch(w + 16); __builtin_prefetch(&e->mx[m].cnt[set[m]]); }
!   { const ici *w = e->mc.w + (k * 8 + (7 - j)) * e->mc.n; __builtin_prefetch(w); __builtin_prefetch(w + 16); }
!   { const ici *w = e->mf.w + ((((k * 8 + (7 - j)) * 3 + flst) << 2)) * e->mf.n; __builtin_prefetch(w); __builtin_prefetch(w + 16); }
!   { const ici *w = e->mf2.w + ((k * 16 + qL) * 8 + (7 - j)) * e->mf2.n; __builtin_prefetch(w); __builtin_prefetch(w + 16); }
!   { const ici *w = e->mf3.w + (k * 256 + c0) * e->mf3.n; __builtin_prefetch(w); __builtin_prefetch(w + 16); }
!   __builtin_prefetch(e->a1.t + (k * 256 + c0) * 33); __builtin_prefetch(e->a1.t + (k * 256 + c0) * 33 + 16); __builtin_prefetch(e->a1.t + (k * 256 + c0) * 33 + 32);
!   { ici c5 = (ici)(ichash((icw)(k * 256 + c0) * 0x10001u, (icw)Wv | (icw)WWv << 8) >> 16), c6 = (ici)(ichash((icw)(k * 256 + c0) * 0x10003u, (icw)Nv | (icw)NNv << 8) >> 16);
!     __builtin_prefetch(e->a5.t + c5 * 33); __builtin_prefetch(e->a5.t + c5 * 33 + 16); __builtin_prefetch(e->a5.t + c5 * 33 + 32);
!     __builtin_prefetch(e->a6.t + c6 * 33); __builtin_prefetch(e->a6.t + c6 * 33 + 16); __builtin_prefetch(e->a6.t + c6 * 33 + 32); }
!   for (m = 0; m < nmx; m++) { icmixer *mx = &e->mx[m]; icw cn = mx->cnt[set[m]]; cnv[m] = cn; mul[m] = 256 + (mx->boa * BOD) / (BOD + (ici)cn); }
! }
! /* deux contextes (non ignorés) dans le même paquet, ou dans un paquet du tour précédent (encore mis à jour) : 1.
!    (c51) sans table : 1 si une case de cur est déjà dans prev (np cases, complété par ICHVIDE jusqu'à un multiple de 8)
!    ou plus tôt dans cur ; la même réponse que la table de c50 ; 8 comparaisons à la fois avec AVX2 */
! #define ICHVIDE 0xFFFFFFFFu
! ici icheurt_pur(const icw *prev, ici np, const icw *cur, ici n) {
!   ici i, j;
!   for (i = 0; i < n; i++) { for (j = 0; j < np; j++) if (cur[i] == prev[j]) return 1; for (j = 0; j < i; j++) if (cur[i] == cur[j]) return 1; }
!   return 0;
! }
! __attribute__((target("avx2"))) ici icheurt_a(const icw *prev, ici np, const icw *cur, ici n) {
!   ici i, j, np8 = (np + 7) & ~7;
!   for (i = 0; i < n; i++) {
!     icw c = cur[i]; icv8u b = {c, c, c, c, c, c, c, c}, acc = {0, 0, 0, 0, 0, 0, 0, 0};
!     for (j = 0; j < np8; j += 8) { icv8u v; __builtin_memcpy(&v, prev + j, 32); acc |= (icv8u)(v == b); }
!     for (j = 0; j + 8 <= i; j += 8) { icv8u v; __builtin_memcpy(&v, cur + j, 32); acc |= (icv8u)(v == b); }
!     for (; j < i; j++) if (cur[j] == c) return 1;
!     if (!__builtin_ia32_ptestz256((icv4q)acc, (icv4q)acc)) return 1;
!   }
!   return 0;
! }
! /* les cases (non ignorées) des contextes pour les adresses hb */
! inline __attribute__((always_inline)) ici icheurt_cases(const struct icetat *e, const icw *hb, icw *cur) {
!   ici c, n = 0;
!   for (c = 0; c < e->nctx; c++) { if (!e->prof && ((e->pskip >> c) & 1)) continue; cur[n++] = (hb[c] >> (32 - e->bbits)) & ~(icw)(NWAY - 1); }
!   return n;
! }
! /* le tour suivant compare avec ces cases */
! inline __attribute__((always_inline)) void icheurt_garder(struct icpool *P, const icw *cur, ici n) {
!   ici i;
!   for (i = 0; i < n; i++) P->prev[i] = cur[i];
!   for (; i < n + 8; i++) P->prev[i] = ICHVIDE;   /* n <= ICNCTX : au plus ICNCTX + 8 cases */
!   P->nprev = n;
! }
! /* (c54) contrôle des heurts par une table à tampons (P->htamp : 4096 cases de 16 bits) : la même réponse que
!    icheurt_pur. Chaque case de paquet est marquée dans la table (12 bits de son adresse) ; une case de la table déjà
!    marquée pendant ce contrôle (par le tour précédent, ou plus tôt dans ce tour) : comparaison exacte (rare). */
! inline __attribute__((always_inline)) ich icht_debut(struct icpool *P, ici k) {
!   ich g = P->hgen;
!   if (g == 0 || (ici)g + k + 1 > 65535) { ici i; for (i = 0; i < 4096; i++) P->htamp[i] = 0; g = 1; }
!   P->hgen = (ich)(g + k + 1);
!   return g;
! }
! inline __attribute__((always_inline)) void icht_prev(struct icpool *P, ich g) {
!   ici j; for (j = 0; j < P->nprev; j++) P->htamp[(P->prev[j] / NWAY) & 4095] = g;
! }
! inline __attribute__((always_inline)) ici icht_cherche(struct icpool *P, const icw *cur, ici n, ich g, ich gc, ich dmax) {
!   ici i, j;
!   for (i = 0; i < n; i++) {
!     icw c = cur[i]; ici s = (ici)((c / NWAY) & 4095);
!     if ((ich)(P->htamp[s] - g) <= dmax) {
!       for (j = 0; j < P->nprev; j++) if (P->prev[j] == c) return 1;
!       for (j = 0; j < i; j++) if (cur[j] == c) return 1;
!     }
!     P->htamp[s] = gc;
!   }
!   return 0;
! }
! ici icheurt_t(struct icpool *P, const icw *cur, ici n) {
!   ich g = icht_debut(P, 1); icht_prev(P, g);
!   return icht_cherche(P, cur, n, g, (ich)(g + 1), 1);
! }
! /* les deux valeurs du bit 4 : la 2e liste ne se compare pas à la 1re (marques g + 1 : fausses alertes seulement) */
! void icheurt_t2(struct icpool *P, const icw *c0v, const icw *c1v, ici n, ici *h0, ici *h1) {
!   ich g = icht_debut(P, 2); icht_prev(P, g);
!   *h0 = icht_cherche(P, c0v, n, g, (ich)(g + 1), 1);
!   *h1 = icht_cherche(P, c1v, n, g, (ich)(g + 2), 2);
! }
! /* (c54) ichash(hc[c], b) et ichash(hc[c], b + 1) pour les n contextes, 8 à la fois */
! #define ICV8(v) {(v), (v), (v), (v), (v), (v), (v), (v)}
! __attribute__((target("avx2"))) void ichash2_a(const icw *hc, ici n, icw b, icw *t0, icw *t1) {
!   ici c; icv8u K = ICV8(0x9E3779B1u), M2 = ICV8(0xC2B2AE3Du), M3 = ICV8(0x27D4EB2Fu), B0 = ICV8(b * 0x85EBCA77u), B1 = ICV8((b + 1) * 0x85EBCA77u);
!   for (c = 0; c + 8 <= n; c += 8) {
!     icv8u a, h; __builtin_memcpy(&a, hc + c, 32); a *= K;
!     h = a ^ B0; h ^= h >> 15; h *= M2; h ^= h >> 13; h *= M3; h ^= h >> 16; __builtin_memcpy(t0 + c, &h, 32);
!     h = a ^ B1; h ^= h >> 15; h *= M2; h ^= h >> 13; h *= M3; h ^= h >> 16; __builtin_memcpy(t1 + c, &h, 32);
!   }
!   for (; c < n; c++) { t0[c] = ichash(hc[c], b); t1[c] = ichash(hc[c], b + 1); }
! }
! ici icpar_heurt(struct icetat *e, struct icpool *P, const icw *hb, const ici simd) {
!   icw cur[ICNCTX]; ici n = icheurt_cases(e, hb, cur), h = icheurt_t(P, cur, n);   /* (c54) table à tampons */
!   (void)simd;
!   icheurt_garder(P, cur, n);
!   return h;
! }
! /* ---------- (c73) la partie de la préparation d'une couleur qui ne dépend que des pixels (prédicteurs, erreurs moyennes,
!    prédicteur pondéré) et ses mises à jour après la couleur : sorties de icpixel_par, telles quelles, pour servir aussi au fil
!    de préparation ; mes : les mesures du fil principal ; tols : où compter l'attente des moindres carrés ---------- */
! #define ICTM(n) do { if (mes && e->pool->xst) { icq t_ = ictemps(); e->pool->xsec[n] += t_ - e->pool->tsec; e->pool->tsec = t_; } } while (0)
! struct icpc { ici npred, nplan, best, nfinx, v2a, v2b, nln, nlbase, bfx, bfy; };
! /* (c79) aides de préparation (relecture). Les filtres et les moindres carrés de la couleur k : le même texte que dans icpx_couleur
!    (mk79.py le recopie), fait par un autre fil ; il écrit comme lui les entrées des moindres carrés (o->x, o->base), que le fil des
!    moindres carrés ne relira qu'après l'envoi de la couleur. */
! void icaj_s6(struct icetat *e, ici x, ici y, ici k, icq pi, ici *nlu, ici *nlnp, ici *nlbasep, ici *pred, ici *npredp, icq *tols, const ici av, icq *sq) {   /* (c81) av : sans rien lire de la couleur k - 1 du pixel (pas encore décodée) ; sq : les sommes partielles */
!   const ici NC = e->NC, mes = 0, ref = k > e->kG ? k - 1 : -1; ici q, npred = 0, nln = 0, nlbase;
!   ici Wv = icP(e, x, y, 1, 0, k), WWv = icP(e, x, y, 2, 0, k), WWWv = icP(e, x, y, 3, 0, k), Nv = icP(e, x, y, 0, 1, k), NNv = icP(e, x, y, 0, 2, k), NNNv = icP(e, x, y, 0, 3, k);
!   ici NWv = icP(e, x, y, 1, 1, k), NEv = icP(e, x, y, -1, 1, k), NEEv = icP(e, x, y, -2, 1, k), NWWv = icP(e, x, y, 2, 1, k), NNEv = icP(e, x, y, -1, 2, k), NNWv = icP(e, x, y, 1, 2, k);
!   ici NNEEv = icP(e, x, y, -2, 2, k), NNWWv = icP(e, x, y, 2, 2, k), NEEEv = icP(e, x, y, -3, 1, k);
!     {
!       ici vals[15], m;
!       vals[0] = Wv; vals[1] = Nv; vals[2] = NWv; vals[3] = NEv; vals[4] = WWv; vals[5] = NNv; vals[6] = NNEv; vals[7] = NWWv;
!       vals[8] = NEEv; vals[9] = WWWv; vals[10] = NNNv; vals[11] = NNWv; vals[12] = NNEEv; vals[13] = NNWWv; vals[14] = NEEEv;
!       nlbase = (Wv + Nv + 1) >> 1;
!       for (q = 0; q < 15; q++) nlu[nln++] = vals[q] - nlbase;
!       if (ref >= 0) {
!         nlu[nln++] = av ? 0 : e->px[pi * NC + ref] - nlbase; nlu[nln++] = icP(e, x, y, 1, 0, ref) - nlbase; nlu[nln++] = icP(e, x, y, 0, 1, ref) - nlbase;
!         nlu[nln++] = (k - 2 >= e->kG) ? e->px[pi * NC + k - 2] - nlbase : 0;
!       } else { nlu[nln++] = 0; nlu[nln++] = 0; nlu[nln++] = 0; nlu[nln++] = 0; }
!       nlu[nln++] = 16;
!       ICTM(5); for (m = 0; m < ICNLM; m++) { icq s2 = 0; for (q = 0; q < nln; q++) s2 += e->nlw[m][k][q] * nlu[q]; if (av) sq[npred] = s2; pred[npred++] = nlbase + (ici)(s2 >> 16); }
!       {   /* (v3, essai ols2 : les 6 moindres carrés locaux de paq8px, en entiers) */
!         if (e->pool->chr) { icq to0 = ictemps(); icols_attendre(e, k); *tols += ictemps() - to0; } else icols_attendre(e, k);   /* (v3, essai olsfil ; c48 : mesure) */
!         ici bs = (Wv + Nv + 1) >> 1, so, p1o = (k >= 1 && !av) ? e->px[pi * NC + k - 1] : 128, p2o = k >= 2 ? e->px[pi * NC + k - 2] : 128;
!         for (so = 0; so < e->nols; so++) {
!           icols *o = &e->ols[so][k]; ici *xo = o->x, nn = ICOLS_NB[so], ii2; icq s2 = 0;
!           if (o->npos == pi + 1) {   /* (c49) fait d'avance par le fil des moindres carrés : ajouter les couleurs du même pixel */
!             s2 = o->sn;
!             for (ii2 = 0; ii2 < nn; ii2++) { ici dx = ICOLS_OFF[so][ii2][0]; if (dx >= 98) { ici dy = ICOLS_OFF[so][ii2][1]; if (av && k >= 1 && (dx == 99 || (dx == 200 && dy == 0))) continue; xo[ii2] = (dx == 99 ? p1o : dx == 98 ? p2o : dx >= 250 ? (k >= 2 ? icP(e, x, y, dx - 300, dy, k - 2) : 128) : dx >= 150 ? (k >= 1 ? icP(e, x, y, dx - 200, dy, k - 1) : 128) : icP(e, x, y, dx, dy, k)) - bs; s2 += o->w[ii2] * xo[ii2]; } }
!           } else {
!             for (ii2 = 0; ii2 < nn; ii2++) { ici dx = ICOLS_OFF[so][ii2][0], dy = ICOLS_OFF[so][ii2][1];
!               xo[ii2] = (av && k >= 1 && (dx == 99 || (dx == 200 && dy == 0))) ? 0 : (dx == 99 ? p1o : dx == 98 ? p2o : dx >= 250 ? (k >= 2 ? icP(e, x, y, dx - 300, dy, k - 2) : 128) : dx >= 150 ? (k >= 1 ? icP(e, x, y, dx - 200, dy, k - 1) : 128) : icP(e, x, y, dx, dy, k)) - bs; }
!             o->base = bs;
!             for (ii2 = 0; ii2 < nn; ii2++) s2 += o->w[ii2] * xo[ii2];
!           }
!           if (av) sq[npred] = s2; pred[npred++] = bs + (ici)(s2 >> 16);
!         }
!       }
!     }
!   *nlnp = nln; *nlbasep = nlbase; *npredp = npred;
! }
! /* (c81) la recherche des places en deux temps. icaj_tma (une aide, pendant les bits de la dernière couleur du pixel de gauche) : pour chaque
!    place de la fenêtre, dans l'ordre de la recherche (dy, puis dx croissants), son écart sans le seul terme encore inconnu (la dernière
!    couleur du pixel de gauche, premier voisin), et l'octet qu'il faudra lui comparer. Elle ne lit que des octets déjà décodés.
!    icaj_tmb (le fil principal, la couleur décodée) : ajoute ce terme et range les 8 meilleures, comme la boucle de ictm_cherche_p. */
! void icaj_tma(const struct icetat *e, ici x, ici y, struct icpaide *A) {
!   static const ici OX[6] = {1, 0, 1, -1, 2, 0}, OY[6] = {0, 1, 1, 1, 0, 2};
!   const ici W = e->W, NC = e->NC, R2 = e->ext ? 16 : 12; ici tv[24], dx, dy, i2, c2, n = 0;
!   for (i2 = 0; i2 < 6; i2++) for (c2 = 0; c2 < NC; c2++) tv[i2 * NC + c2] = (i2 == 0 && c2 == NC - 1) ? 0 : icP(e, x, y, OX[i2], OY[i2], c2);
!   for (dy = 0; dy <= R2; dy++) for (dx = -R2; dx <= R2; dx++, n++) {
!     const ici cx = x - dx, cy = y - dy; ici sad = 0;
!     if ((dy == 0 && dx < 1) || cx < 2 || cx + 1 >= W || cy < 2) { A->tsad[n] = 0x7FFF; A->twb[n] = 0; continue; }
!     for (i2 = 0; i2 < 6; i2++) { const icb *pp = e->px + ((icq)(cy - OY[i2]) * W + cx - OX[i2]) * NC; for (c2 = 0; c2 < NC - (i2 == 0); c2++) sad += icabs((ici)pp[c2] - tv[i2 * NC + c2]); if (i2 == 0) A->twb[n] = pp[NC - 1]; }
!     A->tsad[n] = (ich)sad;
!   }
!   for (; n & 15; n++) { A->tsad[n] = 0x7FFF; A->twb[n] = 0; }
! }
! ici icaj_tmb(const ich *ts, const icb *wb, ici v, ici x, ici y, ici W, ici R2, icq *tmc, ici *tms) {
!   ici tmn = 0, n = 0, dy, dx;
!   for (dy = 0; dy <= R2; dy++) for (dx = -R2; dx <= R2; dx++, n++) if (ts[n] != 0x7FFF) {
!     const ici sad = ts[n] + icabs((ici)wb[n] - v), lim = tmn < 8 ? 1 << 30 : tms[7];
!     if (sad < lim) ictm_range(tmc, tms, &tmn, sad, (icq)(y - dy) * W + x - dx);
!   }
!   return tmn;
! }
! /* la même, 16 places à la fois : un paquet où aucun écart ne passe sous la limite est sauté (une place hors jeu vaut au moins 0x7FFF,
!    un écart vrai toujours moins) ; dans les autres, les places une par une, comme icaj_tmb */
! __attribute__((target("avx2"))) ici icaj_tmb_a(const ich *ts, const icb *wb, ici v, ici x, ici y, ici W, ici R2, icq *tmc, ici *tms) {
!   const ici L = 2 * R2 + 1, nt = (R2 + 1) * L; ici tmn = 0, q, i; icv16s vv;
!   for (i = 0; i < 16; i++) vv[i] = (short)v;
!   for (q = 0; q < nt; q += 16) {
!     icv16 s, lv; icv16c w; icv16s d, m, c; const ici lim = tmn < 8 ? 0x7FFF : (tms[7] < 0x7FFF ? tms[7] : 0x7FFF);
!     __builtin_memcpy(&s, ts + q, 32); __builtin_memcpy(&w, wb + q, 16);
!     d = (icv16s)__builtin_ia32_pmovzxbw256(w) - vv; m = d >> 15; d = (d ^ m) - m; s += (icv16)d;
!     for (i = 0; i < 16; i++) lv[i] = (ich)lim;
!     c = (icv16s)(s < lv); if (__builtin_ia32_ptestz256((icv4q)c, (icv4q)c)) continue;
!     for (i = 0; i < 16 && q + i < nt; i++) if (ts[q + i] != 0x7FFF) {
!       const ici sad = s[i], l2 = tmn < 8 ? 1 << 30 : tms[7];
!       if (sad < l2) ictm_range(tmc, tms, &tmn, sad, (icq)(y - (q + i) / L) * W + x - ((q + i) % L - R2));
!     }
!   }
!   return tmn;
! }
! /* (c81) une aide attend un travail : avec les aides d'avance, bien plus longtemps avant de rendre la main au système (un travail arrive à
!    chaque couleur ou à chaque pixel : plus tard que les 49152 cycles des autres fils ; un cœur rendu peut être pris par autre chose) */
! void icaj_tourner(const struct icpool *P, ici *q, icq *t0) {
!   if (!P->an) { icpar_tourner(P, q, t0); return; }
!   if (++*q < 64) { __builtin_ia32_pause(); return; }
!   if (*q == 64) *t0 = ictemps();
!   if (ictemps() - *t0 < P->spinc * 64) __builtin_ia32_pause(); else { ici z = 256; icattente(&z); }
! }
! /* le fil d'une aide. Rôle 0 : la recherche des places d'un pixel (sorte & 1), puis la 2e vue d'une couleur (sorte & 2), avec les places
!    qu'il vient de trouver ou celles que le fil principal lui a données. Rôle 1 : les filtres et moindres carrés d'une couleur. */
! void icaj_fil(struct icpool *P, ici role) {
!   struct icpaide *A = &P->pa[role]; struct icetat *e = P->e; icq vu = 0, ts = 0; ici q = 0;
!   for (;;) {
!     const icq jn = __atomic_load_n(&A->jn, __ATOMIC_ACQUIRE);
!     if (jn != vu) {
!       const icq t0 = P->chr ? ictemps() : 0; vu = jn;
!       if (A->jsorte & 64) icaj_tma(e, A->jx, A->jy, A);   /* (c81) */
!       else if (role == 0) {
!         if (A->jsorte & 1) { A->tmn = ictm_cherche_p(e, A->jx, A->jy, A->tmc, A->tms, P->simd, (A->jsorte & 16) ? 1 : 0);
!           if (A->jsorte & 16) { const struct icpaide *B = &P->pa[1]; ici i, q2 = 0; while (__atomic_load_n(&B->rn, __ATOMIC_ACQUIRE) < A->jw) icattente(&q2);   /* la 2e moitié, à la suite, comme si la recherche avait continué */
!             for (i = 0; i < B->tmn; i++) { if (A->tmn >= 8 && B->tms[i] >= A->tms[7]) break; ictm_range(A->tmc, A->tms, &A->tmn, B->tms[i], B->tmc[i]); } }
!           __atomic_store_n(&A->rnT, jn, __ATOMIC_RELEASE); }
!         if (A->jsorte & 2) A->nv2 = icvue2t(e, e->pxv, A->jx, A->jy, A->jk, A->jpi, e->tr ^ 8, A->tmn, A->tmc, A->tms, A->pv2, A->sv2, &A->np2);
!       } else if (A->jsorte & 8) A->tmn = ictm_cherche_p(e, A->jx, A->jy, A->tmc, A->tms, P->simd, 2);
!       else { A->tols = 0; icaj_s6(e, A->jx, A->jy, A->jk, A->jpi, A->nlu, &A->nln, &A->nlbase, A->sp, &A->nsp, &A->tols, (A->jsorte & 32) != 0, A->sq); }   /* (c81) 32 : la part d'avance */
!       if (P->chr) A->tTrav += ictemps() - t0;
!       __atomic_store_n(&A->rn, jn, __ATOMIC_RELEASE); q = 0; continue;
!     }
!     if (__atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) == 2) return;
!     icaj_tourner(P, &q, &ts);
!   }
! }
! /* le fil principal donne un travail (jamais deux à la fois : un travail lancé pour rien finit d'abord) */
! inline __attribute__((always_inline)) void icaj_poster(struct icpool *P, ici role, ici sorte, ici x, ici y, ici k, icq pi) {
!   struct icpaide *A = &P->pa[role]; ici q = 0;
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   A->jsorte = sorte; A->jx = x; A->jy = y; A->jk = k; A->jpi = pi;
!   __atomic_store_n(&A->jn, A->jn + 1, __ATOMIC_RELEASE);
! }
! inline __attribute__((always_inline)) void icaj_posterV(struct icpool *P, ici x, ici y, ici k, icq pi, ici tmn, const icq *tmc, const ici *tms) {   /* la 2e vue seule : avec les places du pixel */
!   struct icpaide *A = &P->pa[0]; ici q = 0, i;
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   A->tmn = tmn; for (i = 0; i < 8; i++) { A->tmc[i] = tmc[i]; A->tms[i] = tms[i]; }
!   A->jsorte = 2; A->jx = x; A->jy = y; A->jk = k; A->jpi = pi;
!   __atomic_store_n(&A->jn, A->jn + 1, __ATOMIC_RELEASE);
! }
! /* le fil principal prend un résultat (il l'attend s'il le faut) */
! inline __attribute__((always_inline)) ici icaj_prendT(struct icpool *P, icq *tmc, ici *tms) {
!   struct icpaide *A = &P->pa[0]; ici q = 0, i; const icq t0 = P->chr ? ictemps() : 0;
!   while (__atomic_load_n(&A->rnT, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   if (P->chr) { const icq d9 = ictemps() - t0; P->tAj += d9; P->tAjk[0] += d9; }
!   for (i = 0; i < 8; i++) { tmc[i] = A->tmc[i]; tms[i] = A->tms[i]; }
!   P->najT++; return A->tmn;
! }
! inline __attribute__((always_inline)) ici icaj_prendV(struct icpool *P, ici *pv2, ici *sv2, ici *np2p) {
!   struct icpaide *A = &P->pa[0]; ici q = 0, n; const icq t0 = P->chr ? ictemps() : 0;
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   if (P->chr) { const icq d9 = ictemps() - t0; P->tAj += d9; P->tAjk[1] += d9; }
!   n = A->nv2; __builtin_memcpy(pv2, A->pv2, (icq)n * sizeof(ici)); __builtin_memcpy(sv2, A->sv2, (icq)n * sizeof(ici)); *np2p = A->np2;
!   P->najV++; return n;
! }
! inline __attribute__((always_inline)) void icaj_prendS(struct icpool *P, ici *nlu, ici *nlnp, ici *nlbasep, ici *pred, ici *npredp, icq *tols) {
!   struct icpaide *A = &P->pa[1]; ici q = 0, i, np = *npredp; const icq t0 = P->chr ? ictemps() : 0;
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   if (P->chr) { const icq d9 = ictemps() - t0; P->tAj += d9; P->tAjk[2] += d9; }
!   for (i = 0; i < A->nln; i++) nlu[i] = A->nlu[i];
!   *nlnp = A->nln; *nlbasep = A->nlbase; for (i = 0; i < A->nsp; i++) pred[np++] = A->sp[i]; *npredp = np; *tols += A->tols;
!   P->najS++;
! }
! /* (c81) les places d'avance : le dernier terme et le rangement */
! inline __attribute__((always_inline)) ici icaj_prendT2(struct icetat *e, ici x, ici y, icq pi, icq *tmc, ici *tms, const ici simd) {
!   struct icpool *P = e->pool; struct icpaide *A = &P->pa[0]; ici q = 0; const icq t0 = P->chr ? ictemps() : 0; const ici v = e->px[(pi - 1) * e->NC + e->NC - 1];
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   if (P->chr) { const icq d9 = ictemps() - t0; P->tAj += d9; P->tAjk[0] += d9; }
!   P->najT++; P->najT2++;
!   return simd ? icaj_tmb_a(A->tsad, A->twb, v, x, y, e->W, e->ext ? 16 : 12, tmc, tms) : icaj_tmb(A->tsad, A->twb, v, x, y, e->W, e->ext ? 16 : 12, tmc, tms);
! }
! /* (c81) les filtres et moindres carrés d'avance : les termes de la couleur k - 1 du pixel (décodée maintenant) ajoutés aux sommes partielles ;
!    les mêmes sommes entières que icaj_s6 (av = 0), dans un autre ordre ; les entrées des moindres carrés complétées (o->x) */
! inline __attribute__((always_inline)) void icaj_prendS2(struct icetat *e, ici k, icq pi, ici *nlu, ici *nlnp, ici *nlbasep, ici *pred, ici *npredp, icq *tols) {
!   struct icpool *P = e->pool; struct icpaide *A = &P->pa[1]; const ici NC = e->NC, ref = k > e->kG ? k - 1 : -1; ici q = 0, i, m, so, j = 0, np = *npredp, bs; const icq t0 = P->chr ? ictemps() : 0;
!   while (__atomic_load_n(&A->rn, __ATOMIC_ACQUIRE) != A->jn) icattente(&q);
!   if (P->chr) { const icq d9 = ictemps() - t0; P->tAj += d9; P->tAjk[2] += d9; }
!   for (i = 0; i < A->nln; i++) nlu[i] = A->nlu[i];
!   bs = A->nlbase; if (ref >= 0) nlu[15] = e->px[pi * NC + ref] - bs;
!   for (m = 0; m < ICNLM; m++) { icq s2 = A->sq[j++]; if (ref >= 0) s2 += e->nlw[m][k][15] * nlu[15]; pred[np++] = bs + (ici)(s2 >> 16); }
!   for (so = 0; so < e->nols; so++) {
!     icols *o = &e->ols[so][k]; ici *xo = o->x, nn = ICOLS_NB[so], ii2; icq s2 = A->sq[j++];
!     if (k >= 1) { const ici p1o = e->px[pi * NC + k - 1]; for (ii2 = 0; ii2 < nn; ii2++) { const ici dx = ICOLS_OFF[so][ii2][0]; if (dx == 99 || (dx == 200 && ICOLS_OFF[so][ii2][1] == 0)) { xo[ii2] = p1o - bs; s2 += o->w[ii2] * xo[ii2]; } } }
!     pred[np++] = bs + (ici)(s2 >> 16);
!   }
!   *nlnp = A->nln; *nlbasep = bs; *npredp = np; *tols += A->tols; P->najS++; P->najS2++;
! }
! /* (c81) les filtres de la couleur k du pixel pi : déjà lancés d'avance (ause 8), ou lancés maintenant comme avant (ause 4). Un travail
!    d'avance qui ne sert pas (pixel égal, réglage changé) finit d'abord : il écrit les entrées des moindres carrés de sa couleur. */
! inline __attribute__((always_inline)) void icaj_choisS(struct icpool *P, ici x, ici y, ici k, icq pi) {
!   if (P->ajsp >= 0) {
!     const ici bon = P->ajsp == pi && P->ajsk == k;
!     P->ajsp = -1;
!     if (bon) { P->ause |= 8; return; }
!     { ici q = 0; while (__atomic_load_n(&P->pa[1].rn, __ATOMIC_ACQUIRE) != P->pa[1].jn) icattente(&q); }
!   }
!   if (P->aon) { icaj_poster(P, 1, 4, x, y, k, pi); P->ause |= 4; }
! }
! /* (c80) la préparation en deux temps. icqa_plan : les prédicteurs du plan d'une couleur (le texte même de icpx_couleur) ; rend leur nombre. */
! ici icqa_plan(struct icetat *e, ici x, ici y, ici k, const ici *nb, ici *pred, ici *spr) {
!   const ici mes = 0; ici npred = 0, nplan;
!   ici Wv = nb[0], WWv = nb[1], WWWv = nb[2], Nv = nb[3], NNv = nb[4], NNNv = nb[5], NWv = nb[6], NEv = nb[7], NEEv = nb[8], NWWv = nb[9], NNEv = nb[10], NNWv = nb[11], NNEEv = nb[12], NNWWv = nb[13], NEEEv = nb[14], NNNEEv = nb[15];
!     /* prédicteurs du plan seul */
!     ICTM(1); pred[npred++] = Wv; pred[npred++] = Nv; pred[npred++] = NWv; pred[npred++] = NEv;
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
!     {   /* (v3, essai p2) prédicteurs de plus ; spr : l'écart de la paire de pixels qui donne la tendance */
!       ici W4 = icP(e, x, y, 4, 0, k), W5 = icP(e, x, y, 5, 0, k), W6 = icP(e, x, y, 6, 0, k), N4 = icP(e, x, y, 0, 4, k), N5 = icP(e, x, y, 0, 5, k), N6 = icP(e, x, y, 0, 6, k);
!       ici N3W3 = icP(e, x, y, 3, 3, k), N2W4 = icP(e, x, y, 4, 2, k), N4E2 = icP(e, x, y, -2, 4, k), N6E2 = icP(e, x, y, -2, 6, k), N2E4 = icP(e, x, y, -4, 2, k), N3E = icP(e, x, y, -1, 3, k);
!       ici N2E3 = icP(e, x, y, -3, 2, k), N3E3 = icP(e, x, y, -3, 3, k), N4W2 = icP(e, x, y, 2, 4, k), NW3 = icP(e, x, y, 3, 1, k), N3W4 = icP(e, x, y, 4, 3, k), N3W2 = icP(e, x, y, 2, 3, k);
!       ici N3W = icP(e, x, y, 1, 3, k), N4W = icP(e, x, y, 1, 4, k), N4E = icP(e, x, y, -1, 4, k), NE4 = icP(e, x, y, -4, 1, k), NE5 = icP(e, x, y, -5, 1, k), NE6 = icP(e, x, y, -6, 1, k);
!       ici NE7 = icP(e, x, y, -7, 1, k), NW4 = icP(e, x, y, 4, 1, k), N4W4 = icP(e, x, y, 4, 4, k), N4E4 = icP(e, x, y, -4, 4, k), N2W3 = icP(e, x, y, 3, 2, k);
!       ici lo4 = Nv, hi4 = Nv, t;
!       if (Wv < lo4) lo4 = Wv; if (Wv > hi4) hi4 = Wv; if (NEv < lo4) lo4 = NEv; if (NEv > hi4) hi4 = NEv; if (NWv < lo4) lo4 = NWv; if (NWv > hi4) hi4 = NWv;
! #define P2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define P2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define P2A(a, b) do { spr[npred] = icabs((a) - (b)); pred[npred++] = ((a) + (b) + 1) >> 1; } while (0)
! #define P2C(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2S(Wv, NNEv, NEv); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       t = 3 * Nv - 3 * NNv + NNNv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       t = 3 * Wv - 3 * WWv + WWWv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       if (e->ver >= 3) P2C(0);   /* (c55, essai pk0) */
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(Wv, NEEv, NEEEv); P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       {   /* GAP (CALIC) */
!         ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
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
! #undef P2S
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     spr[0] = icabs(Wv - WWv); spr[1] = icabs(Nv - NNv); spr[2] = icabs(NWv - NNWWv); spr[3] = icabs(NEv - NNEEv); spr[4] = icabs(Nv - NWv);
!     spr[5] = icabs(Wv - Nv); spr[6] = icabs(Wv - Nv); spr[7] = icabs(NEv - NNEv); spr[8] = icabs(Wv - WWv); spr[9] = icabs(Nv - NNv);
!     spr[10] = icabs(NEv - Nv); spr[11] = icabs(Wv - NEv); spr[12] = icabs(NWv - NNWv); spr[13] = icabs(Wv - NWWv); spr[14] = 0;
!     spr[15] = 0; spr[16] = icabs(NEEv - NEv); spr[17] = icabs(Wv - NEEv); spr[18] = 0; spr[19] = 0; spr[20] = 0; spr[21] = 0;
!     spr[22] = 0; spr[23] = icabs(NEv - NWv); spr[24] = 0; spr[25] = 0; spr[26] = icabs(NNEv - NNv); spr[27] = icabs(NEEEv - Wv);
!     return nplan;
! }
! /* la somme des poids x prédictions (prédictions de 0 à 255 ; un poids = whi ? 2^32 : wlo, wlo < 2^31) : la même somme entière que la boucle
!    d'origine, 8 à la fois ; les tableaux de poids sont complétés par des zéros jusqu'au multiple de 8 */
! __attribute__((target("avx2"))) icq icqa_dot_a(const icw *wlo, const icw *whi, const ici *pred, ici n) {
!   icv4q a = {0, 0, 0, 0}; icv8i h = {0, 0, 0, 0, 0, 0, 0, 0}; ici q;
!   for (q = 0; q < n; q += 8) {
!     icv8i wv, xv, mv; __builtin_memcpy(&wv, wlo + q, 32); __builtin_memcpy(&xv, pred + q, 32); __builtin_memcpy(&mv, whi + q, 32);
!     a += (icv4q)__builtin_ia32_pmuldq256(wv, xv);
!     a += (icv4q)__builtin_ia32_pmuldq256((icv8i)((icv4qu)wv >> 32), (icv8i)((icv4qu)xv >> 32));
!     h += xv & mv;
!   }
!   return a[0] + a[1] + a[2] + a[3] + ((icq)(h[0] + h[1] + h[2] + h[3] + h[4] + h[5] + h[6] + h[7]) << 32);
! }
! /* le fil principal, pendant qu'il attend les autres au début de la couleur k du pixel (x, y) : la part d'avance de la couleur suivante
!    (la couleur k + 1 du même pixel, ou la première du pixel suivant). Rien de ce qu'elle lit ne dépend de la couleur k : les voisins et
!    les erreurs sont ceux de la couleur préparée, aux pixels d'avant ; leurs mises à jour sont faites (icmj_faire passe avant). */
! inline __attribute__((always_inline)) void icqa_faire(struct icetat *e, ici x, ici y, ici k, icq pi, const ici simd) {
!   struct icpool *P = e->pool; struct icqa *Q = &P->qa; const ici W = e->W, NC = e->NC, mes = 0; ici q, n;
!   Q->pi = -1;
!   if (k + 1 < NC) k++; else { k = 0; pi++; if (x + 1 < W) x++; else { x = 0; y++; } if (y >= e->H) return; }
!   Q->nb[0] = icP(e, x, y, 1, 0, k); Q->nb[1] = icP(e, x, y, 2, 0, k); Q->nb[2] = icP(e, x, y, 3, 0, k); Q->nb[3] = icP(e, x, y, 0, 1, k); Q->nb[4] = icP(e, x, y, 0, 2, k); Q->nb[5] = icP(e, x, y, 0, 3, k);
!   Q->nb[6] = icP(e, x, y, 1, 1, k); Q->nb[7] = icP(e, x, y, -1, 1, k); Q->nb[8] = icP(e, x, y, -2, 1, k); Q->nb[9] = icP(e, x, y, 2, 1, k); Q->nb[10] = icP(e, x, y, -1, 2, k); Q->nb[11] = icP(e, x, y, 1, 2, k);
!   Q->nb[12] = icP(e, x, y, -2, 2, k); Q->nb[13] = icP(e, x, y, 2, 2, k); Q->nb[14] = icP(e, x, y, -3, 1, k); Q->nb[15] = icP(e, x, y, -2, 3, k);
!   Q->nplan = icqa_plan(e, x, y, k, Q->nb, Q->pred, Q->spr);
!   Q->np2 = (e->vue2 && k >= e->kG) ? icvue2a(e, e->pxv, x, y, k, Q->pv2, Q->sv2) : -1;
!   n = P->qnp[k]; Q->npg = -1;
!   if (simd && n > 0) {   /* les erreurs moyennes et les poids, pour le nombre de prédicteurs de cette couleur au pixel codé d'avant */
!     icq sw = 0;
!       ICTM(7); icq rW = x > 0 ? icrow(e, x - 1, y) : -1, rN = y > 0 ? icrow(e, x, y - 1) : -1, rNW = (x > 0 && y > 0) ? icrow(e, x - 1, y - 1) : -1;
!       icq rNE = (y > 0 && x + 1 < W) ? icrow(e, x + 1, y - 1) : -1, rWW = x > 1 ? icrow(e, x - 2, y) : -1, rNN = y > 1 ? icrow(e, x, y - 2) : -1;
!       /* voisin absent : 32 (W : 2 x 32) ; sans la ligne du dessus, N, NW et NE ensemble 192 (48 chacun, N compté 2 fois) */
!       const icb *eW = rW >= 0 ? e->perr + (rW * NC + k) * ICNPMAX : e->R32, *eWW = rWW >= 0 ? e->perr + (rWW * NC + k) * ICNPMAX : e->R32;
!       const icb *eNN = rNN >= 0 ? e->perr + (rNN * NC + k) * ICNPMAX : e->R32, *eN = e->R48, *eNW = e->R48, *eNE = e->R48;
!       if (rN >= 0) {
!         eN = e->perr + (rN * NC + k) * ICNPMAX;
!         eNW = rNW >= 0 ? e->perr + (rNW * NC + k) * ICNPMAX : e->R32; eNE = rNE >= 0 ? e->perr + (rNE * NC + k) * ICNPMAX : e->R32;
!       }
!       Q->best = iceavg_a(Q->eavg, eW, eN, eNW, eNE, eWW, eNN, n);
!       for (q = 0; q < n; q++) { const icq w = e->INV2[Q->eavg[q] > 255 ? 255 : Q->eavg[q]]; sw += w; Q->wlo[q] = (icw)w; Q->whi[q] = (w >> 32) ? 0xFFFFFFFFu : 0; }
!       for (; q & 7; q++) { Q->wlo[q] = 0; Q->whi[q] = 0; }
!       Q->sw = sw; Q->npg = n;
!   }
!   Q->k = k; Q->pi = pi; P->nqa++;
! }
! inline __attribute__((always_inline)) void icpx_couleur(struct icetat *e, ici x, ici y, ici k, icq pi, const ici *nb, ici *tmnp, icq *tmc, ici *tms, ici *pred, ici *eavg, ici *spr, ici *nlu, struct icpc *pc, const ici simd, const ici mes, icq *tols) {
!   ici W = e->W, NC = e->NC, q, tmn = *tmnp, qaok = 0, qaw = 0;   /* (c80) qaok : la part d'avance est prise ; qaw : ses moyennes et ses poids aussi */
!   ici Wv = nb[0], WWv = nb[1], WWWv = nb[2], Nv = nb[3], NNv = nb[4], NNNv = nb[5], NWv = nb[6], NEv = nb[7], NEEv = nb[8], NWWv = nb[9], NNEv = nb[10], NNWv = nb[11], NNEEv = nb[12], NNWWv = nb[13], NEEEv = nb[14], NNNEEv = nb[15];
!   ici ringk = (e->tr & 8) && NC >= 3 && k > e->kG;   /* (v3, essai ring) couleur codée en différence */
!     if (e->ver >= 4 && x == 0) {   /* (c56, essai blocs3) frontières de cette couleur, recalculées en début de ligne */
!       ici i, mx = 0, my = 0; icq sx = 0, sy = 0;
!       for (i = 0; i < 16; i++) { sx += e->bsx[k][i]; sy += e->bsy[k][i]; }
!       for (i = 0; i < 16; i++) { if (sx > 0 && e->bsx[k][i] * 1600 > sx * 110) mx |= 1 << i; if (sy > 0 && e->bsy[k][i] * 1600 > sy * 110) my |= 1 << i; }
!       e->bmx[k] = mx; e->bmy[k] = my;
!     }
!     ici bfx = e->ver >= 4 ? (e->bmx[k] >> (x & 15)) & 1 : 0, bfy = e->ver >= 4 ? (e->bmy[k] >> (y & 15)) & 1 : 0;   /* (c56, blocs) */
!     ici ref = k > e->kG ? k - 1 : -1, npred = 0, nplan, best, nfinx = 0, nln = 0, nlbase;
!     ICTM(1); if (mes && e->pool->dph && e->pool->qa.pi == pi && e->pool->qa.k == k) { const struct icqa *Q = &e->pool->qa; nplan = npred = Q->nplan; __builtin_memcpy(pred, Q->pred, (icq)nplan * sizeof(ici)); __builtin_memcpy(spr, Q->spr, (icq)nplan * sizeof(ici)); qaok = 1; e->pool->nqp++; } else {   /* (c80) le plan : fait d'avance */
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
!     {   /* (v3, essai p2) prédicteurs de plus ; spr : l'écart de la paire de pixels qui donne la tendance */
!       ici W4 = icP(e, x, y, 4, 0, k), W5 = icP(e, x, y, 5, 0, k), W6 = icP(e, x, y, 6, 0, k), N4 = icP(e, x, y, 0, 4, k), N5 = icP(e, x, y, 0, 5, k), N6 = icP(e, x, y, 0, 6, k);
!       ici N3W3 = icP(e, x, y, 3, 3, k), N2W4 = icP(e, x, y, 4, 2, k), N4E2 = icP(e, x, y, -2, 4, k), N6E2 = icP(e, x, y, -2, 6, k), N2E4 = icP(e, x, y, -4, 2, k), N3E = icP(e, x, y, -1, 3, k);
!       ici N2E3 = icP(e, x, y, -3, 2, k), N3E3 = icP(e, x, y, -3, 3, k), N4W2 = icP(e, x, y, 2, 4, k), NW3 = icP(e, x, y, 3, 1, k), N3W4 = icP(e, x, y, 4, 3, k), N3W2 = icP(e, x, y, 2, 3, k);
!       ici N3W = icP(e, x, y, 1, 3, k), N4W = icP(e, x, y, 1, 4, k), N4E = icP(e, x, y, -1, 4, k), NE4 = icP(e, x, y, -4, 1, k), NE5 = icP(e, x, y, -5, 1, k), NE6 = icP(e, x, y, -6, 1, k);
!       ici NE7 = icP(e, x, y, -7, 1, k), NW4 = icP(e, x, y, 4, 1, k), N4W4 = icP(e, x, y, 4, 4, k), N4E4 = icP(e, x, y, -4, 4, k), N2W3 = icP(e, x, y, 3, 2, k);
!       ici lo4 = Nv, hi4 = Nv, t;
!       if (Wv < lo4) lo4 = Wv; if (Wv > hi4) hi4 = Wv; if (NEv < lo4) lo4 = NEv; if (NEv > hi4) hi4 = NEv; if (NWv < lo4) lo4 = NWv; if (NWv > hi4) hi4 = NWv;
! #define P2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define P2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define P2A(a, b) do { spr[npred] = icabs((a) - (b)); pred[npred++] = ((a) + (b) + 1) >> 1; } while (0)
! #define P2C(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       P2T(WWv, NNWWv, NNv); P2T(WWWv, N3W3, NNNv); P2T(NNv, N4E2, NNEEv); P2T(Nv, NNNv, NNv); P2T(NNv, N6, N4);
!       P2T(Wv, WWWv, WWv); P2T(WWv, W6, W4); P2T(WWv, NNEEv, N2E4); P2T(NNWWv, N2W4, WWv); P2T(NNv, NNWv, Wv);
!       P2T(N4, N6E2, NNEEv); P2S(Wv, NNEv, NEv); P2T(NNEv, N3E, NEv); P2T(NEEv, N2E3, NEEv); P2T(NEEEv, N3E3, NEEEv);
!       P2T(NNWv, NNWWv, Wv);
!       t = 3 * Nv - 3 * NNv + NNNv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       t = 3 * Wv - 3 * WWv + WWWv; P2C(t < lo4 ? lo4 : t > hi4 ? hi4 : t);
!       { ici l2 = Wv, h2 = Wv; if (NWv < l2) l2 = NWv; if (NWv > h2) h2 = NWv; if (Nv < l2) l2 = Nv; if (Nv > h2) h2 = Nv; if (NNv < l2) l2 = NNv; if (NNv > h2) h2 = NNv;
!         t = 4 * Wv - 6 * NWWv + 4 * N2W3 - N3W4; t = t < l2 ? l2 : t > h2 ? h2 : t;
!         P2C((15 * Nv - 20 * NNv + 15 * NNNv - 6 * N4 + N5 + t) / 6); }
!       P2C((6 * NEv - 4 * NNEEv + N3E3 + (4 * Wv - 6 * NWv + 4 * NNWv - N3W)) / 4);
!       P2C(((Nv + 3 * NWv) / 4) * 3 - ((NNWv + NNWWv + 1) >> 1) * 3 + (N3W2 * 3 + N3W3) / 4);
!       P2C((2 * Wv + NWv) - (WWv + 2 * NWWv) + NW3);
!       P2A(NE4, NE6); P2A(W4, W6); P2A(N4, N6); P2A(N4W2, NNWWv); P2A(N4E2, NNEEv); P2A(WWWv, W6);
!       P2C(NNv);
!       if (e->ver >= 3) P2C(0);   /* (c55, essai pk0) */
!       P2T(WWv, W4, WWv); P2T(NNv, N4, NNv); P2T(NWv, NNWWv, NWv); P2T(NNWWv, N4W4, NNWWv); P2T(NEv, NNEEv, NEv); P2T(N2E3, N4E4, N2E3);
!       P2T(Wv, NEEv, NEEEv); P2T(NWWv, NW4, WWv);
!       P2C((Wv + Nv + NE5 + NE7) / 4);
!       P2T(WWv, Nv, NEEv); P2T(Nv, NNWWv, NWWv);
!       P2A(2 * Wv - WWv, 2 * NWv - NNWWv);
!       {   /* GAP (CALIC) */
!         ici dh = icabs(Wv - WWv) + icabs(Nv - NWv) + icabs(Nv - NEv), dv = icabs(Wv - NWv) + icabs(Nv - NNv) + icabs(NEv - NNEv), g;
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
! #undef P2S
! #undef P2A
! #undef P2C
!     }
!     nplan = npred;
!     spr[0] = icabs(Wv - WWv); spr[1] = icabs(Nv - NNv); spr[2] = icabs(NWv - NNWWv); spr[3] = icabs(NEv - NNEEv); spr[4] = icabs(Nv - NWv);
!     spr[5] = icabs(Wv - Nv); spr[6] = icabs(Wv - Nv); spr[7] = icabs(NEv - NNEv); spr[8] = icabs(Wv - WWv); spr[9] = icabs(Nv - NNv);
!     spr[10] = icabs(NEv - Nv); spr[11] = icabs(Wv - NEv); spr[12] = icabs(NWv - NNWv); spr[13] = icabs(Wv - NWWv); spr[14] = 0;
!     spr[15] = 0; spr[16] = icabs(NEEv - NEv); spr[17] = icabs(Wv - NEEv); spr[18] = 0; spr[19] = 0; spr[20] = 0; spr[21] = 0;
!     spr[22] = 0; spr[23] = icabs(NEv - NWv); spr[24] = 0; spr[25] = 0; spr[26] = icabs(NNEv - NNv); spr[27] = icabs(NEEEv - Wv);
!     }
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
!       { ici b0 = nplan;
!         spr[b0] = icabs((Wv - Wr) - (Nv - Nr)); spr[b0 + 1] = icabs(c - Wr); spr[b0 + 2] = icabs(c - Nr); spr[b0 + 3] = icabs(c - NWr); spr[b0 + 4] = icabs(c - NEr);
!         spr[b0 + 5] = icabs(c - Wr); spr[b0 + 6] = icabs(c - Nr); spr[b0 + 7] = icabs(c - (Wr + Nr - NWr)); spr[b0 + 8] = icabs(c - (Nr + NEr - NNEr));
!         spr[b0 + 9] = icabs(c - icmed(Wr, Nr, NWr)); spr[b0 + 10] = icabs(c - (2 * Wr - WWr)); spr[b0 + 11] = icabs(c - (2 * Nr - NNr));
!         spr[b0 + 12] = icabs(c - (Wr + NEr - Nr)); spr[b0 + 13] = icabs(c - NNr); spr[b0 + 14] = icabs(c - WWr); spr[b0 + 15] = icabs(c - (Nr + NWr - NNWr)); }
!       if (k - 2 >= e->kG) {
!         ici c2 = e->px[pi * NC + k - 2];
!         ici W2 = icP(e, x, y, 1, 0, k - 2), N2 = icP(e, x, y, 0, 1, k - 2), NW2 = icP(e, x, y, 1, 1, k - 2), NE2 = icP(e, x, y, -1, 1, k - 2);
!         pred[npred++] = Wv + c2 - W2; pred[npred++] = Nv + c2 - N2; pred[npred++] = (Wv + Nv - NWv) + c2 - (W2 + N2 - NW2);
!         pred[npred++] = NEv + c2 - NE2;
!         spr[npred - 4] = icabs(c2 - W2); spr[npred - 3] = icabs(c2 - N2); spr[npred - 2] = icabs(c2 - (W2 + N2 - NW2)); spr[npred - 1] = icabs(c2 - NE2);
!       }
!     }
!     ICTM(2); if (ref >= 0) {   /* (v3, essai x2) */
!       ici c = e->px[pi * NC + ref];
!       ici Wr = icP(e, x, y, 1, 0, ref), Nr = icP(e, x, y, 0, 1, ref), NWr = icP(e, x, y, 1, 1, ref), NEr = icP(e, x, y, -1, 1, ref);
!       ici WWr = icP(e, x, y, 2, 0, ref), NNr = icP(e, x, y, 0, 2, ref);
!       ici NNNr = icP(e, x, y, 0, 3, ref), WWWr = icP(e, x, y, 3, 0, ref), NEEr = icP(e, x, y, -2, 1, ref), NNEEr = icP(e, x, y, -2, 2, ref), NWWr = icP(e, x, y, 2, 1, ref);
! #define X2T(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org) + (px) - (far); } while (0)
! #define X2S(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((org) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define X2P(px, far, org) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (org); } while (0)
!       X2P(c, Nr, Nv); X2P(c, Wr, Wv); X2P(c, NEr, NEv); X2P(c, NNr, NNv); X2P(c, NWr, NWv); X2P(c, WWr, WWv);
!       X2S(c, NWr, NWv); X2S(c, NNEEr, NEv);
!       X2T(c, (-3 * WWr + 8 * Wr + (NEEr * 2 - NNEEr)) / 6, (-3 * WWv + 8 * Wv + (NEEv * 2 - NNEEv)) / 6);
!       X2T(c, (WWr + NEEr * 2 - NNEEr + 1) >> 1, (WWv + NEEv * 2 - NNEEv + 1) >> 1);
!       X2T(c, Nr + NNr - NNNr, Nv + NNv - NNNv); X2T(c, Wr + WWr - WWWr, Wv + WWv - WWWv); X2T(c, Wr + NEEr - NEr, Wv + NEEv - NEv);
!       X2T(c, NEr + NWr - NNr, NEv + NWv - NNv); X2T(c, NWr + Wr - NWWr, NWv + Wv - NWWv);
!       if (k - 2 >= e->kG) {
!         ici c2 = e->px[pi * NC + k - 2];
!         ici W2 = icP(e, x, y, 1, 0, k - 2), N2 = icP(e, x, y, 0, 1, k - 2), NW2 = icP(e, x, y, 1, 1, k - 2), NE2 = icP(e, x, y, -1, 1, k - 2);
!         ici WW2 = icP(e, x, y, 2, 0, k - 2), NN2 = icP(e, x, y, 0, 2, k - 2), NNEE2 = icP(e, x, y, -2, 2, k - 2);
!         spr[npred] = 0; pred[npred++] = c2;
!         X2S(c2, N2, Nv); X2S(c2, W2, Wv); X2S(c2, NW2, NWv); X2T(c2, NN2, NNv); X2T(c2, WW2, WWv); X2T(c2, NW2, NWv); X2S(c2, NNEE2, NEv);
!         X2T(c2, 2 * N2 - NN2, 2 * Nv - NNv); X2T(c2, 2 * W2 - WW2, 2 * Wv - WWv);
!         X2P(c2, N2, Nv); X2P(c2, W2, Wv); X2P(c2, NE2, NEv);
!       }
! #undef X2T
! #undef X2S
! #undef X2P
!     }
!     if (NC >= 3 && k >= e->kG) {   /* (v3, essai ctp) sous-pixels */
!       ici pos[3], v2, sv, kk2;
!       for (kk2 = e->kG; kk2 < NC && kk2 < e->kG + 3; kk2++) pos[e->ord[kk2]] = kk2;
!       for (v2 = 0; v2 < 2; v2++) {   /* v2 = 0 : R G B de gauche à droite ; 1 : B G R */
!         ici X = e->ord[k], s0 = v2 ? 2 - X : X, L1 = -1, L2 = -1, R1 = -1, pr = Wv, d2;
!         if (!(e->tr & 8)) {
!           for (d2 = -2; d2 <= 1; d2++) {
!             ici sp = s0 + d2, po = sp < 0 ? -1 - ((-sp - 1) / 3) : sp / 3, sc = sp - 3 * po, id = v2 ? 2 - sc : sc, vv = -1, kq = pos[id];
!             if (d2 == 0) continue;
!             if (po < 0) vv = icP(e, x, y, -po, 0, kq);
!             else if (po == 0 && kq < k) vv = e->px[pi * NC + kq];
!             if (d2 == -1) L1 = vv; else if (d2 == -2) L2 = vv; else R1 = vv;
!           }
!           if (L1 >= 0 && R1 >= 0) pr = (L1 + R1 + 1) >> 1; else if (L1 >= 0 && L2 >= 0) pr = 2 * L1 - L2; else if (L1 >= 0) pr = L1;
!         }
!         sv = L1 >= 0 && R1 >= 0 ? icabs(L1 - R1) : L1 >= 0 && L2 >= 0 ? icabs(L1 - L2) : 0;
!         spr[npred] = sv; pred[npred++] = pr;
!       }
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c53, essai grpab0) groupes A et B de paq8px pour la 1re couleur */
!       ici K1 = NC - 1, K2 = NC - 2;
! #define BP(a, b, kk) icP(e, x, y, (a) + 1, (b), kk)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (NC >= 3 && k > e->kG && e->ext) {   /* (c54, Extrême, essai grpab) groupes A et B de paq8px pour les 2e et 3e couleurs */
!       ici K1 = 1, K2 = 2;
! #define BP(a, b, dd) icoct(e, x, y, (a), (b), k, dd)
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
! #define GP(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o); } while (0)
! #define GC(v) do { spr[npred] = 0; pred[npred++] = (v); } while (0)
!       ici p1 = BP(0, 0, K1), Np1 = BP(0, 1, K1), Wp1 = BP(1, 0, K1), NEp1 = BP(-1, 1, K1), NNp1 = BP(0, 2, K1), NWp1 = BP(1, 1, K1), WWp1 = BP(2, 0, K1);
!       ici NNEEp1 = BP(-2, 2, K1), NEEp1 = BP(-2, 1, K1), NNWp1 = BP(1, 2, K1), NNEp1 = BP(-1, 2, K1), NNNp1 = BP(0, 3, K1), WWWp1 = BP(3, 0, K1), NWWp1 = BP(2, 1, K1);
!       ici p2 = BP(0, 0, K2), Np2 = BP(0, 1, K2), Wp2 = BP(1, 0, K2), NEp2 = BP(-1, 1, K2), NNp2 = BP(0, 2, K2), NWp2 = BP(1, 1, K2), WWp2 = BP(2, 0, K2);
!       ici NNEEp2 = BP(-2, 2, K2), NNWp2 = BP(1, 2, K2), NNEp2 = BP(-1, 2, K2), WWWp2 = BP(3, 0, K2), NNWWp2 = BP(2, 2, K2);
!       GC(p1); GT(Nv, p1, Np1); GS(Nv, p1, Np1); GP(Nv, p1, Np1); GT(Wv, p1, Wp1); GS(Wv, p1, Wp1); GP(Wv, p1, Wp1);
!       GT(NEv, p1, NEp1); GP(NEv, p1, NEp1); GT(NNv, p1, NNp1); GP(NNv, p1, NNp1); GT(NWv, p1, NWp1); GS(NWv, p1, NWp1); GP(NWv, p1, NWp1);
!       GT(WWv, p1, WWp1); GP(WWv, p1, WWp1); GS(NEv, p1, NNEEp1);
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
! #undef GP
! #undef GC
!     }
!
!     if (ref < 0 && NC >= 3 && k == e->kG && e->ver >= 3) {   /* (c55, essai grpn0) */
!       ici cc;
! #define GT(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = (o) + (px) - (far); } while (0)
! #define GS(o, px, far) do { spr[npred] = icabs((px) - (far)); pred[npred++] = ((o) * 2 + (px) - (far) + 1) >> 1; } while (0)
!       for (cc = 1; cc <= 2; cc++) {
!         ici K = NC - cc, Nc = icP(e, x, y, 0, 1, K), NWc = icP(e, x, y, 1, 1, K), NNc = icP(e, x, y, 0, 2, K), NEc = icP(e, x, y, -1, 1, K);
!         ici NNEc = icP(e, x, y, -1, 2, K), NNWc = icP(e, x, y, 1, 2, K);
!         GT(Wv, Nc, NWc); GS(Wv, Nc, NWc); GT(Nv, Nc, NNc); GS(Nv, Nc, NNc); GT(NEv, NEc, NNEc); GT(NWv, NWc, NNWc);
!         GT(Wv + Nv - NWv, Nc, NWc);
!       }
! #undef GT
! #undef GS
!     }
!     ICTM(3); if (e->ver >= 3 && npred + 4 <= ICNPMAX - 8) {   /* (c55, essai tm) */
!       ici i2, c2;
!       if (tmn < 0) { if (mes && (e->pool->ause & 16)) tmn = icaj_prendT2(e, x, y, pi, tmc, tms, simd); else if (mes && (e->pool->ause & 1)) tmn = icaj_prendT(e->pool, tmc, tms); else tmn = ictm_cherche(e, x, y, tmc, tms, simd); }   /* (c69) ; (c79) faite d'avance par une aide */
!       if (tmn >= 2) {
!         ici a = e->px[tmc[0] * NC + k], b = e->px[tmc[1] * NC + k], sq = tms[0] / (2 * NC);
!         spr[npred] = sq; pred[npred++] = a;
!         spr[npred] = tms[1] / (2 * NC); pred[npred++] = b;
!         spr[npred] = icabs(a - b); pred[npred++] = (a + b + 1) >> 1;
!         if (k > 0) {   /* la place dont les couleurs déjà codées du pixel ressemblent le plus */
!           ici bj = 0, bd = 1 << 30;
!           for (i2 = 0; i2 < tmn; i2++) { ici d2 = 0; for (c2 = 0; c2 < k; c2++) d2 += icabs((ici)e->px[tmc[i2] * NC + c2] - (ici)e->px[pi * NC + c2]); d2 = d2 * 8 + tms[i2]; if (d2 < bd) { bd = d2; bj = i2; } }
!           spr[npred] = bd / (8 * NC); pred[npred++] = e->px[tmc[bj] * NC + k];
!         } else { spr[npred] = sq; pred[npred++] = a; }
!       } else { for (i2 = 0; i2 < 4; i2++) { spr[npred] = 31; pred[npred++] = Wv; } }   /* (bords) toujours 4 prédicteurs */
!     }
!     ICTM(4); if (e->ver >= 4 && ringk) {   /* (c56, essai clip) la couleur d'origine X à 0 ou à 255 (v = G + décalage - X) */
!       ici Gq = e->px[pi * NC + e->kG], of = e->off[k - e->kG - 1];
!       spr[npred] = 0; pred[npred++] = Gq + of;
!       spr[npred] = 0; pred[npred++] = Gq + of - 255;
!     }
!     ici v2a = npred, v2b = npred;   /* (c66) la 2e vue : la place de ses prédicteurs */
!     if (e->vue2 && k >= e->kG) {
!       ici pv2[ICNPMAX], sv2[ICNPMAX], nv2, np2, i2, dif = (e->tr & 8) != 0, base2 = 0;
!       if (mes && (e->pool->ause & 2)) nv2 = icaj_prendV(e->pool, pv2, sv2, &np2); else   /* (c79) */
!       if (qaok && e->pool->qa.np2 >= 0) { const struct icqa *Q = &e->pool->qa; __builtin_memcpy(pv2, Q->pv2, (icq)Q->np2 * sizeof(ici)); __builtin_memcpy(sv2, Q->sv2, (icq)Q->np2 * sizeof(ici)); nv2 = icvue2b(e, e->pxv, x, y, k, pi, e->tr ^ 8, tmn, tmc, tms, pv2, sv2, &np2, Q->np2); } else   /* (c80) son plan : fait d'avance */
!       nv2 = icvue2t(e, e->pxv, x, y, k, pi, e->tr ^ 8, tmn, tmc, tms, pv2, sv2, &np2);
!       if (k > e->kG) { base2 = dif ? e->px[pi * NC + e->kG] + e->off[k - e->kG - 1] : e->px[pi * NC + k - 1]; np2 = 0; }
!       if (npred + (nv2 - np2) + 24 <= ICNPMAX)
!         for (i2 = np2; i2 < nv2; i2++) { spr[npred] = sv2[i2]; pred[npred++] = k == e->kG ? pv2[i2] : dif ? base2 - (pv2[i2] < 0 ? 0 : pv2[i2] > 255 ? 255 : pv2[i2]) : base2 + pv2[i2]; }
!       v2b = npred;
!     }
!     nfinx = npred;
!     /* NLMS */
!     if (mes && (e->pool->ause & 8)) { ICTM(5); icaj_prendS2(e, k, pi, nlu, &nln, &nlbase, pred, &npred, tols); } else   /* (c81) faits d'avance, complétés ici */
!     if (mes && (e->pool->ause & 4)) { ICTM(5); icaj_prendS(e->pool, nlu, &nln, &nlbase, pred, &npred, tols); } else   /* (c79) faits par une aide */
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
!       ICTM(5); for (m = 0; m < ICNLM; m++) { icq s2 = 0; for (q = 0; q < nln; q++) s2 += e->nlw[m][k][q] * nlu[q]; pred[npred++] = nlbase + (ici)(s2 >> 16); }
!       {   /* (v3, essai ols2 : les 6 moindres carrés locaux de paq8px, en entiers) */
!         if (e->pool->chr) { icq to0 = ictemps(); icols_attendre(e, k); *tols += ictemps() - to0; } else icols_attendre(e, k);   /* (v3, essai olsfil ; c48 : mesure) */
!         ici bs = (Wv + Nv + 1) >> 1, so, p1o = k >= 1 ? e->px[pi * NC + k - 1] : 128, p2o = k >= 2 ? e->px[pi * NC + k - 2] : 128;
!         for (so = 0; so < e->nols; so++) {
!           icols *o = &e->ols[so][k]; ici *xo = o->x, nn = ICOLS_NB[so], ii2; icq s2 = 0;
!           if (o->npos == pi + 1) {   /* (c49) fait d'avance par le fil des moindres carrés : ajouter les couleurs du même pixel */
!             s2 = o->sn;
!             for (ii2 = 0; ii2 < nn; ii2++) { ici dx = ICOLS_OFF[so][ii2][0]; if (dx >= 98) { ici dy = ICOLS_OFF[so][ii2][1]; xo[ii2] = (dx == 99 ? p1o : dx == 98 ? p2o : dx >= 250 ? (k >= 2 ? icP(e, x, y, dx - 300, dy, k - 2) : 128) : dx >= 150 ? (k >= 1 ? icP(e, x, y, dx - 200, dy, k - 1) : 128) : icP(e, x, y, dx, dy, k)) - bs; s2 += o->w[ii2] * xo[ii2]; } }
!           } else {
!             for (ii2 = 0; ii2 < nn; ii2++) { ici dx = ICOLS_OFF[so][ii2][0], dy = ICOLS_OFF[so][ii2][1];
!               xo[ii2] = (dx == 99 ? p1o : dx == 98 ? p2o : dx >= 250 ? (k >= 2 ? icP(e, x, y, dx - 300, dy, k - 2) : 128) : dx >= 150 ? (k >= 1 ? icP(e, x, y, dx - 200, dy, k - 1) : 128) : icP(e, x, y, dx, dy, k)) - bs; }
!             o->base = bs;
!             for (ii2 = 0; ii2 < nn; ii2++) s2 += o->w[ii2] * xo[ii2];
!           }
!           pred[npred++] = bs + (ici)(s2 >> 16);
!         }
!       }
!     }
!     ICTM(6); if (e->nnl) { spr[npred] = 0; pred[npred++] = icnn_pixel(e, x, y, k); }   /* (c61) */
!     if (simd) icborne_a(pred, npred, ringk); else   /* (c77) */
!     for (q = 0; q < npred; q++) pred[q] = ringk ? (pred[q] & 255) : icclamp255(pred[q]);   /* (v3, essai ring2) */
!     for (q = nfinx; q < ICNPMAX; q++) spr[q] = 0;
!     /* erreurs moyennes de chaque prédicteur autour (W, N, NW, NE, WW, NN) */
!     {
!       ICTM(7); icq rW = x > 0 ? icrow(e, x - 1, y) : -1, rN = y > 0 ? icrow(e, x, y - 1) : -1, rNW = (x > 0 && y > 0) ? icrow(e, x - 1, y - 1) : -1;
!       icq rNE = (y > 0 && x + 1 < W) ? icrow(e, x + 1, y - 1) : -1, rWW = x > 1 ? icrow(e, x - 2, y) : -1, rNN = y > 1 ? icrow(e, x, y - 2) : -1;
!       /* voisin absent : 32 (W : 2 x 32) ; sans la ligne du dessus, N, NW et NE ensemble 192 (48 chacun, N compté 2 fois) */
!       const icb *eW = rW >= 0 ? e->perr + (rW * NC + k) * ICNPMAX : e->R32, *eWW = rWW >= 0 ? e->perr + (rWW * NC + k) * ICNPMAX : e->R32;
!       const icb *eNN = rNN >= 0 ? e->perr + (rNN * NC + k) * ICNPMAX : e->R32, *eN = e->R48, *eNW = e->R48, *eNE = e->R48;
!       if (rN >= 0) {
!         eN = e->perr + (rN * NC + k) * ICNPMAX;
!         eNW = rNW >= 0 ? e->perr + (rNW * NC + k) * ICNPMAX : e->R32; eNE = rNE >= 0 ? e->perr + (rNE * NC + k) * ICNPMAX : e->R32;
!       }
!       { ici pq9; const icq d9 = (icq)NC * ICNPMAX; for (pq9 = 0; pq9 < ICNPMAX; pq9 += 64) { __builtin_prefetch(eNE + d9 + pq9); __builtin_prefetch(eNN + d9 + pq9); } }   /* (c76) le même plan du pixel suivant : rien ne change dans les calculs */
!       if (mes) e->pool->qnp[k] = npred;   /* (c80) */
!       if (simd && qaok && e->pool->qa.npg == npred) { __builtin_memcpy(eavg, e->pool->qa.eavg, (icq)npred * sizeof(ici)); best = e->pool->qa.best; qaw = 1; e->pool->nqe++; } else   /* (c80) faites d'avance, si le nombre de prédicteurs est bien celui supposé */
!       if (simd) best = iceavg_a(eavg, eW, eN, eNW, eNE, eWW, eNN, npred);   /* (c49) */
!       else {
!         for (q = 0; q < npred; q++) eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!         best = 0; for (q = 1; q < npred; q++) if (eavg[q] < eavg[best]) best = q;
!       }
!       if (mes && e->pool->xst) e->pool->xq[4] += ictemps() - e->pool->tsec;   /* (c76, mesure) */
!       {   /* prédicteur pondéré */
!         icq sw = 0, sp = 0;
!         if (qaw) { sw = e->pool->qa.sw; sp = icqa_dot_a(e->pool->qa.wlo, e->pool->qa.whi, pred, npred); } else   /* (c80) les poids sont faits d'avance */
!         for (q = 0; q < npred; q++) { icq w = e->INV2[eavg[q] > 255 ? 255 : eavg[q]]; sw += w; sp += w * pred[q]; }
!         pred[npred] = icclamp255((ici)((sp + sw / 2) / sw));
!         q = npred;
!         eavg[q] = (2 * (eW[q] + eN[q]) + eNW[q] + eNE[q] + eWW[q] + eNN[q]) >> 3;
!         npred++;
!       }
!     }
!   if (mes && e->pool->xst) e->pool->xq[5] += ictemps() - e->pool->tsec;
!   *tmnp = tmn; pc->npred = npred; pc->nplan = nplan; pc->best = best; pc->nfinx = nfinx; pc->v2a = v2a; pc->v2b = v2b; pc->nln = nln; pc->nlbase = nlbase; pc->bfx = bfx; pc->bfy = bfy;
! }
! #undef ICTM
! /* (c73) après la couleur (valeur v) : frontières des blocs, filtres, moindres carrés, erreurs des prédicteurs, 2e vue */
! inline __attribute__((always_inline)) void icpx_maj(struct icetat *e, ici x, ici y, ici k, icq pi, icq ri, ici v, const ici *pred, ici npred, const ici *nlu, ici nln, ici nlbase, ici Wv, ici Nv, const ici simd) {
!   ici NC = e->NC, q; const ici ringk = (e->tr & 8) && NC >= 3 && k > e->kG;
!     if (e->ver >= 4) { if (x > 0) e->bsx[k][x & 15] += ringk ? icring(v - Wv) : icabs(v - Wv); if (y > 0) e->bsy[k][y & 15] += ringk ? icring(v - Nv) : icabs(v - Nv); }   /* (c56, blocs) */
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
!     if (e->ofil) icols_poster(e, k, v, pi); else icols_maj(e, k, v);   /* (v3, essais ols et olsfil) mise à jour et nouvelle résolution */
!     { ici pq9; const icb *w9 = e->perr + ((ri + 1) * NC + k) * ICNPMAX; for (pq9 = 0; pq9 < ICNPMAX; pq9 += 64) __builtin_prefetch(w9 + pq9, 1); }   /* (c76) la ligne qu'écrira le pixel suivant */
!     if (simd) icperr_a(e->perr + (ri * NC + k) * ICNPMAX, pred, v, npred, ringk);   /* (c49) */
!     else for (q = 0; q < npred; q++) {
!       ici er = ringk ? icring(v - pred[q]) : icabs(v - pred[q]);
!       e->perr[(ri * NC + k) * ICNPMAX + q] = (icb)(er > 255 ? 255 : er);
!     }
!     if (e->vue2 && !e->pool->pxvf) e->pxv[pi * NC + k] = (short)icvaleur2(e, pi, k, v);   /* (c66) ; (c79) pas si le fil principal l'a déjà écrite pour les aides */
! }
! /* (c80) les mises à jour d'une couleur remises à l'attente du début de la couleur suivante : tout ce qu'il leur faut est mis de côté
!    (les tableaux entiers : icpx_maj relit exactement ce qu'elle aurait lu). Elles sont faites avant que rien ne les relise : la couleur
!    k du pixel suivant est préparée plus tard, un pixel égal et la fin de la ligne les font d'abord. */
! inline __attribute__((always_inline)) void icmj_garder(struct icpool *P, ici x, ici y, ici k, icq pi, icq ri, ici v, const ici *pred, ici npred, const ici *nlu, ici nln, ici nlbase, ici Wv, ici Nv) {
!   struct icmj *M = &P->mj;
!   M->x = x; M->y = y; M->k = k; M->pi = pi; M->ri = ri; M->v = v; M->npred = npred; M->nln = nln; M->nlbase = nlbase; M->Wv = Wv; M->Nv = Nv;
!   __builtin_memcpy(M->pred, pred, sizeof(M->pred)); __builtin_memcpy(M->nlu, nlu, sizeof(M->nlu)); M->att = 1; P->nmj++;
! }
! inline __attribute__((always_inline)) void icmj_faire(struct icetat *e, const ici simd) {
!   struct icmj *M = &e->pool->mj;
!   if (!M->att) return;
!   M->att = 0; icpx_maj(e, M->x, M->y, M->k, M->pi, M->ri, M->v, M->pred, M->npred, M->nlu, M->nln, M->nlbase, M->Wv, M->Nv, simd);
! }
! /* (c73) une couleur préparée : ses prédictions en entiers (8 à la fois) ; ses trois lignes d'octets copiées dans l'en-tête (32 à la fois ;
!    n <= ICNPMAX, multiple de 32 : on ne sort pas des tableaux) */
! __attribute__((target("avx2"))) void icpre_ints_a(ici *d, const icb *s, ici n) { ici q; for (q = 0; q < n; q += 8) { icv8i t = icload8u_a(s + q); __builtin_memcpy(d + q, &t, 32); } }
! __attribute__((target("avx2"))) void icpre_copie_a(icb *dp, icb *de, icb *ds, const struct icpre *R, ici n) { ici q; for (q = 0; q < n; q += 32) { __builtin_memcpy(dp + q, R->pred + q, 32); __builtin_memcpy(de + q, R->ea + q, 32); __builtin_memcpy(ds + q, R->sq + q, 32); } }
! #define ICT(n) do { if (e->pool->xst) { icq t_ = ictemps(); e->pool->xsec[n] += t_ - e->pool->tsec; e->pool->tsec = t_; } } while (0)   /* (c70, mesure) */
! inline __attribute__((always_inline)) void icpixel_par(struct icetat *e, ici x, ici y, const ici simd) {
!   ici W = e->W, NC = e->NC, k, q, j, aid = e->amode;   /* (v12.5) aid : les histogrammes sont au fil d'aide (ligne en cours) */
!   const ici pav = (ici)e->pool->pv.mode;   /* (c73) 1 : compression avec préparation d'avance */
!   if (e->nnl && x == 0 && y > 0) icnn_apprend(e, y);   /* (c61) */
!   icq pi = (icq)y * W + x, ri = icrow(e, x, y);
!   icw ph;
!   ici mok = 1, fl = 2, flst = 0; ici flcost = 0;
!   icq tmc[8]; ici tms[8], tmn = -1;   /* (c55, essai tm) les 8 meilleures places et leurs écarts */
!   if (e->ver >= 6) icmc_debut(e, x, y, pi);   /* (c59) */
!   /* correspondance 2D */
!   ph = ichash(ichash(icpixh(e, icPI(e, x, y, 1, 0)), icpixh(e, icPI(e, x, y, 2, 0))),
!               ichash(icpixh(e, icPI(e, x, y, 1, 1)) ^ icpixh(e, icPI(e, x, y, 0, 1)) * 7, icpixh(e, icPI(e, x, y, -1, 1)) ^ icpixh(e, icPI(e, x, y, -2, 1)) * 13));
!   if (e->mlen > 0 && e->mpos + 1 < pi) { e->mpos++; e->mact = 1; }
!   else {
!     ici lg = 0; icw m = (x >= 2 && y >= 1) ? (e->rl ? icmt_choisir(e, e->MT2, ph >> (32 - e->mtb), pi, &lg, e->md2, 0) : e->MT2[ph >> (32 - e->mtb)]) : 0;   /* (c67) */
!     if (m) { e->mpos = m - 1; e->mact = 1; } else e->mact = 0;
!     e->mlen = e->rl ? lg : 0;   /* (c67) la longueur déjà commune en arrière */
!   }
!   /* décisions « égal à W », « égal à N » dans un voisinage uni */
!   if (x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN, iWW = x > 1 ? pi - 2 : iW, iNN = y > 1 ? pi - 2 * W : iN;
!     ici eq = iceqp(e, iW, iNW) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2 | iceqp(e, iW, iWW) << 3 | iceqp(e, iN, iNN) << 4 | iceqp(e, iW, iN) << 5;
!     icq iNEE = x + 2 < W ? pi - W + 2 : iNE, iNE3 = x + 3 < W ? pi - W + 3 : iNEE, iNNE = (y > 1 && x + 1 < W) ? pi - 2 * W + 1 : iNE;   /* (v3, essai flx) */
!     ici eq2 = iceqp(e, iNE, iNEE) | iceqp(e, iNEE, iNE3) << 1 | iceqp(e, iNE, iNNE) << 2;
!     if (e->prof && ((eq & 7) == 7 || (eq & 33) == 33)) {
!       ici fW = e->pflag[iW], fN = e->pflag[iN], fNW = e->pflag[iNW], fNE = x + 1 < W ? e->pflag[iNE] : 3, dcs;
!       ici rq = e->runW == 0 ? 0 : e->runW < 2 ? 1 : e->runW < 4 ? 2 : e->runW < 8 ? 3 : e->runW < 16 ? 4 : e->runW < 64 ? 5 : 6;
!       ici mlq0 = e->mlen == 0 ? 0 : e->mlen < 4 ? 1 : e->mlen < 16 ? 2 : 3;
!       flst = 1;
!       for (dcs = 0; dcs < 2; dcs++) {
!         icq iref = dcs == 0 ? iW : iN; icw hf[12], cd = 0x51ED27u + dcs * 977; icslot *sf[12]; ici xf[15], c, bitf, mref, setf, df, pf, ia, wa, pa, pfin;
!         ici fn2 = fN > 2 ? 2 : fN, fw2 = fW > 2 ? 2 : fW, fnw2 = fNW > 2 ? 2 : fNW, fne2 = fNE > 2 ? 2 : fNE;
!         if (dcs == 1 && (eq & 32)) break;            /* N = W : déjà refusé */
!         mref = e->mact ? iceqp(e, e->mpos, iref) : 2;
!         hf[0] = ichash(cd + 1, eq | eq2 << 6);
!         hf[1] = ichash(cd + 2, fW | fN << 2 | fNW << 4 | fNE << 6);
!         hf[2] = ichash(cd + 3, rq | (eq & 0x24) << 4);
!         hf[3] = ichash(cd + 4, mref | mlq0 << 2 | (e->ver >= 6 ? ((e->m1act ? iceqp(e, e->m1pos, iref) : 2) << 4 | (e->m1len == 0 ? 0 : e->m1len < 4 ? 1 : e->m1len < 16 ? 2 : 3) << 6) : 0));   /* (c59) */
!         hf[4] = ichash(cd + 5, icpixh(e, iref));
!         hf[5] = ichash(cd + 6, ichash(icpixh(e, iW), icpixh(e, iN)));
!         hf[6] = ichash(cd + 7, ichash(icpixh(e, iNE), icpixh(e, iNW)) ^ icpixh(e, iref));
!         hf[7] = ichash(cd + 8, eq | (fW | fN << 2) << 7 | eq2 << 11);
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
!         e->dctx = 32; bitf = iccode(e, pfin, bitf);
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
!     if (e->pool->dph) { icmj_faire(e, simd); e->pool->qa.pi = -1; }   /* (c80) */
!     if (e->pool->nha && e->pool->ajpi == pi) { ici r9, q9 = 0; for (r9 = 0; r9 < 2; r9++) while (__atomic_load_n(&e->pool->pa[r9].rn, __ATOMIC_ACQUIRE) != e->pool->pa[r9].jn) icattente(&q9); e->pool->ajpi = -1; }   /* (c79) la recherche lancée pour rien lit encore autour de ce pixel (32 octets d'un coup) */
!     for (k = 0; k < NC; k++) {
!       ici c16 = flcost >> 4;
!       if (!pav) {   /* (c73) sinon : fait par le fil de préparation */
!        e->px[pi * NC + k] = e->px[src * NC + k]; if (e->vue2) e->pxv[pi * NC + k] = e->pxv[src * NC + k];   /* (c66) */
!        for (q = 0; q < ICNPMAX; q++) e->perr[(ri * NC + k) * ICNPMAX + q] = 0;
!       }
!       e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16);
!       if (e->mact && e->px[e->mpos * NC + k] != e->px[pi * NC + k]) mok = 0;
!     }
!     if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!     if (e->rl && e->mact && e->mlen >= 16) e->md2 = pi - e->mpos;   /* (c67) */
!     if (e->ver >= 6) icmc_fin(e, x, y, pi);   /* (c59) */
!     if (x >= 2 && y >= 1) { if (e->rl) icmt_ranger(e->MT2, ph >> (32 - e->mtb), (icw)pi + 1); else e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1; }   /* (c67) */
!     ICT(16);
!     return;
!   }
!   icq tc0 = e->aide ? ictemps() - e->tsuivi : 0;   /* (v12.5) le temps des couleurs codées, pour l'essai du fil d'aide */
!   { struct icpool *P9 = e->pool;   /* (c79) relecture : ce que les aides ont en route pour la première couleur de ce pixel ; ses filtres et moindres carrés */
!     if (P9->nha) { P9->ause = P9->ajpi == pi ? (P9->ajt2 ? 16 : 1) | (P9->ajv0 ? 2 : 0) : 0; P9->ajpi = -1; icaj_choisS(P9, x, y, 0, pi); } }   /* (c81) */
!   for (k = 0; k < NC; k++) {
!     ICT(k ? 14 : 0); icq tcol0 = e->pool->chr ? ictemps() : 0;   /* (c48) mesure ; (c77) si demandée */
!     ici nbq[16]; const ici qah = !pav && e->pool->dph && e->pool->qa.pi == pi && e->pool->qa.k == k;   /* (c80) les voisins : pris tout faits s'ils sont préparés d'avance */
!     if (qah) __builtin_memcpy(nbq, e->pool->qa.nb, sizeof(nbq));
!     else { nbq[0] = icP(e, x, y, 1, 0, k); nbq[1] = icP(e, x, y, 2, 0, k); nbq[2] = icP(e, x, y, 3, 0, k); nbq[3] = icP(e, x, y, 0, 1, k); nbq[4] = icP(e, x, y, 0, 2, k); nbq[5] = icP(e, x, y, 0, 3, k);
!       nbq[6] = icP(e, x, y, 1, 1, k); nbq[7] = icP(e, x, y, -1, 1, k); nbq[8] = icP(e, x, y, -2, 1, k); nbq[9] = icP(e, x, y, 2, 1, k); nbq[10] = icP(e, x, y, -1, 2, k); nbq[11] = icP(e, x, y, 1, 2, k);
!       nbq[12] = icP(e, x, y, -2, 2, k); nbq[13] = icP(e, x, y, 2, 2, k); nbq[14] = icP(e, x, y, -3, 1, k); nbq[15] = icP(e, x, y, -2, 3, k); }
!     ici Wv = nbq[0], WWv = nbq[1], WWWv = nbq[2], Nv = nbq[3], NNv = nbq[4], NNNv = nbq[5], NWv = nbq[6], NEv = nbq[7], NEEv = nbq[8], NWWv = nbq[9], NNEv = nbq[10], NNWv = nbq[11], NNEEv = nbq[12], NNWWv = nbq[13], NEEEv = nbq[14], NNNEEv = nbq[15];
!     ici ringk = (e->tr & 8) && NC >= 3 && k > e->kG;   /* (v3, essai ring) couleur codée en différence */
!     ici ref = k > e->kG ? k - 1 : -1, npred = 0, nplan, best, qL, act, qa, loss, eavg[ICNPMAX], pred[ICNPMAX], rmq[ICNPMAX], nrmq = 0, nh, spr[ICNPMAX], nfinx = 0, v2a = 0, v2b = 0, bfx = 0, bfy = 0; const struct icpre *pvR = 0;   /* (c73) */
!     ici hlo[3 * ICNPMAX] __attribute__((aligned(32))), hT[3 * ICNPMAX] __attribute__((aligned(32))), hGlo[3 * ICNPMAX] __attribute__((aligned(32)));
!     ici hGhi[3 * ICNPMAX] __attribute__((aligned(32))), hGm[3 * ICNPMAX] __attribute__((aligned(32))), hS[3 * ICNPMAX] __attribute__((aligned(32)));
!     ici hA[3 * ICNPMAX] __attribute__((aligned(32))), hI[3 * ICNPMAX] __attribute__((aligned(32))), nh8;
!     const ich *hh[3 * ICNPMAX];
!     ich *hsA[ICNPMAX], *hsB[ICNPMAX], *hsC[ICNPMAX];
!     icw hc[ICNCTX], ck = (icw)k * 0x1000193u + 1, cp = 0, wp = 0, npp = 0;
!     icbucket *bk[ICNCTX]; icw hb7[ICNCTX], hk7[ICNCTX];
!     ici dirq = 0, nctx = e->nctx, nmx = e->nmx, nlu[ICNLN], nln = 0, nlbase, cur_prev, ii, mv, mlq, v, c0, cost = 0;
!     /* (v12.6) vatt : la couleur attendue (relecture de vérification) ; vconnu : la couleur, si le fil d'aide peut la
!        connaître d'avance (codage sans perte, relecture de vérification), -1 sinon */
!     ici vatt = e->attendu ? e->attendu[ICOI(e, pi) * NC + e->ord[k]] : -1;
!     ici vconnu = !aid ? -1 : e->dec ? vatt : e->near ? -2 : e->px[pi * NC + k];
!     ICT(1);
!     if (!pav) {   /* (c73) la partie qui ne dépend que des pixels : ici, ou (compression) prise toute prête plus bas */
!       ici nbv[16]; struct icpc pc;
!       nbv[0] = Wv; nbv[1] = WWv; nbv[2] = WWWv; nbv[3] = Nv; nbv[4] = NNv; nbv[5] = NNNv; nbv[6] = NWv; nbv[7] = NEv; nbv[8] = NEEv; nbv[9] = NWWv; nbv[10] = NNEv; nbv[11] = NNWv; nbv[12] = NNEEv; nbv[13] = NNWWv; nbv[14] = NEEEv; nbv[15] = NNNEEv;
!       icpx_couleur(e, x, y, k, pi, nbv, &tmn, tmc, tms, pred, eavg, spr, nlu, &pc, simd, 1, &e->pool->tOls);
!       npred = pc.npred; nplan = pc.nplan; best = pc.best; nfinx = pc.nfinx; v2a = pc.v2a; v2b = pc.v2b; nln = pc.nln; nlbase = pc.nlbase; bfx = pc.bfx; bfy = pc.bfy;
!     } else {   /* (c73) la couleur préparée d'avance par un autre cœur (le compteur « fait » n'est relu que s'il le faut) */
!       struct icpool *Pv = e->pool; struct icprep *V = &Pv->pv; icq nr = Pv->ncoul;
!       if (nr >= Pv->pvvu) { ici w9 = 0; icq t9 = ictemps(); for (;;) { Pv->pvvu = __atomic_load_n(&V->fait, __ATOMIC_ACQUIRE); if (nr < Pv->pvvu) break; icattente(&w9); } Pv->tpv += ictemps() - t9; }
!       pvR = &V->r[nr & (ICPRN - 1)];
!       npred = pvR->npred; nplan = pvR->nplan; best = pvR->best; v2a = pvR->v2a; v2b = pvR->v2b; bfx = pvR->bfx; bfy = pvR->bfy;
!       if (simd) icpre_ints_a(pred, pvR->pred, npred); else for (q = 0; q < npred; q++) pred[q] = pvR->pred[q];
!       eavg[best] = pvR->ea[best];
!     }
!     {
!       icq rW = x > 0 ? icrow(e, x - 1, y) : -1, rN = y > 0 ? icrow(e, x, y - 1) : -1, rNW = (x > 0 && y > 0) ? icrow(e, x - 1, y - 1) : -1;
!       icq rNE = (y > 0 && x + 1 < W) ? icrow(e, x + 1, y - 1) : -1, rWW = x > 1 ? icrow(e, x - 2, y) : -1, rNN = y > 1 ? icrow(e, x, y - 2) : -1;
!       loss = 0;
!       loss += rW >= 0 ? e->ploss[rW * NC + k] : 64; loss += rN >= 0 ? e->ploss[rN * NC + k] : 64;
!       loss += rWW >= 0 ? e->ploss[rWW * NC + k] : 64; loss += rNN >= 0 ? e->ploss[rNN * NC + k] : 64;
!       loss += rNW >= 0 ? e->ploss[rNW * NC + k] : 64; loss += rNE >= 0 ? e->ploss[rNE * NC + k] : 64;
!     }
!     ICT(8); qL = icqlog(loss >> 3); if (qL > 15) qL = 15;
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
!     ICT(9); act = icabs(Wv - NWv) + icabs(Nv - NWv) + icabs(Nv - NEv); qa = icqlog(act); if (qa > 7) qa = 7;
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
!       static const ici garde[16] = {0, 1, 3, 4, 5, 6, 7, 8, 9, 12, 13, 15, 17, 18, 21, 22}; ici gi;
!       for (gi = 0; gi < 16; gi++) hc[gi] = hc[garde[gi]];
!       {   /* (v3, essai ctx2) */
!         ici p1 = 0, p2 = 0, Wp1 = 0, Wp2 = 0, Np1 = 0, Np2 = 0, NWp1 = 0, NWp2 = 0, NEp1 = 0, NEp2 = 0;
!         if (NC >= 3 && (e->prof || (e->ver >= 8 && (e->tr & 8)))) {   /* (c60, essai p12d) (v3, essai p12w ; p12wp : profils synthétiques seulement) les deux valeurs codées juste avant, dans l'ordre du flux */
!           ici k1 = k >= 1 ? k - 1 : NC - 1, s1 = k >= 1 ? 0 : 1, k2 = k >= 2 ? k - 2 : (k == 1 ? NC - 1 : NC - 2), s2 = k >= 2 ? 0 : 1;
!           p1 = s1 ? icP(e, x, y, 1, 0, k1) : e->px[pi * NC + k1]; Wp1 = icP(e, x, y, 1 + s1, 0, k1); Np1 = icP(e, x, y, s1, 1, k1); NWp1 = icP(e, x, y, 1 + s1, 1, k1); NEp1 = icP(e, x, y, s1 - 1, 1, k1);
!           p2 = s2 ? icP(e, x, y, 1, 0, k2) : e->px[pi * NC + k2]; Wp2 = icP(e, x, y, 1 + s2, 0, k2); Np2 = icP(e, x, y, s2, 1, k2); NWp2 = icP(e, x, y, 1 + s2, 1, k2); NEp2 = icP(e, x, y, s2 - 1, 1, k2);
!         } else {
!         if (k >= 1) { p1 = e->px[pi * NC + k - 1]; Wp1 = icP(e, x, y, 1, 0, k - 1); Np1 = icP(e, x, y, 0, 1, k - 1); NWp1 = icP(e, x, y, 1, 1, k - 1); NEp1 = icP(e, x, y, -1, 1, k - 1); }
!         if (k >= 2) { p2 = e->px[pi * NC + k - 2]; Wp2 = icP(e, x, y, 1, 0, k - 2); Np2 = icP(e, x, y, 0, 1, k - 2); NWp2 = icP(e, x, y, 1, 1, k - 2); NEp2 = icP(e, x, y, -1, 1, k - 2); }
!         }
! #define IC2D(a, b) ((icw)((a) - (b) + 512) & 1023)
! #define IC2Q(a, b) ((icw)(((a) - (b)) < -15 ? 0 : ((a) - (b)) > 15 ? 31 : ((a) - (b)) + 16))
!         hc[16] = ichash(ck + 101, ichash((icw)Wv, IC2D(p1, Wp1) | IC2D(p2, Wp2) << 10));
!         hc[17] = ichash(ck + 102, ichash((icw)Nv, IC2D(p1, Np1) | IC2D(p2, Np2) << 10));
!         hc[18] = ichash(ck + 103, ichash((icw)NWv, IC2D(p1, NWp1) | IC2D(p2, NWp2) << 10));
!         hc[19] = ichash(ck + 104, ichash((icw)NEv, IC2D(p1, NEp1) | IC2D(p2, NEp2) << 10));
!         hc[20] = ichash(ck + 105, (icw)((Wv + Nv + 4) >> 3) | (icw)(p1 >> 4) << 8 | (icw)(p2 >> 4) << 12);
!         hc[21] = ichash(ck + 106, (icw)p1 | (icw)p2 << 8);
!         hc[22] = ichash(ck + 107, (icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)p1 << 9);
!         hc[23] = ichash(ck + 108, (icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)p1 << 9 | (icw)p2 << 17);
!         hc[24] = ichash(ck + 109, (icw)(((Nv + NEv - NNEv) >> 1) & 511) | (icw)p1 << 9);
!         hc[25] = ichash(ck + 110, (icw)NEv | (icw)NEEv << 8 | (icw)p1 << 16);
!         hc[26] = ichash(ck + 111, (icw)(Wv >> 2) | IC2Q(Wv, p1) << 6 | IC2Q(Wv, p2) << 11);
!         hc[27] = ichash(ck + 112, ichash((icw)(((Wv + Nv - NWv) >> 1) & 511) | (icw)(((Wv + p1 - Wp1) >> 3) & 127) << 9 | (icw)(((Wv + p2 - Wp2) >> 3) & 127) << 16,
!                                          (icw)(((Nv + p1 - Np1) >> 3) & 127) | (icw)(((Nv + p2 - Np2) >> 3) & 127) << 7));
! #undef IC2D
! #undef IC2Q
!         {   /* (v3, essai ctx5) */
!           icw hW = icpixh(e, icPI(e, x, y, 1, 0)), hN = icpixh(e, icPI(e, x, y, 0, 1)), hNW = icpixh(e, icPI(e, x, y, 1, 1)), hNE = icpixh(e, icPI(e, x, y, -1, 1));
!           icw hWW = icpixh(e, icPI(e, x, y, 2, 0)), hNN = icpixh(e, icPI(e, x, y, 0, 2)), hNEE = icpixh(e, icPI(e, x, y, -2, 1)), hNWW = icpixh(e, icPI(e, x, y, 2, 1));
!           icw hNNW = icpixh(e, icPI(e, x, y, 1, 2)), hNNE = icpixh(e, icPI(e, x, y, -1, 2));
!           hc[28] = ichash(ck + 161, ichash(ichash(hW, hN), ichash(hNW, hNE)) ^ cp * 0x9E3779B1u);
!           hc[29] = ichash(ck + 162, ichash(ichash(hW, hWW), ichash(hN, hNN)) ^ cp * 0x85EBCA77u);
!           hc[30] = ichash(ck + 163, ichash(ichash(hN, hNE), ichash(hNEE, hNNE)) ^ cp * 0xC2B2AE3Du);
!           hc[31] = ichash(ck + 164, ichash(ichash(hW, hNW), ichash(hNWW, hWW)) ^ cp * 0x27D4EB2Fu);
!           hc[32] = ichash(ck + 165, ichash(ichash(ichash(hW, hWW), ichash(hNW, hN)), ichash(ichash(hNE, hNWW), ichash(hNNW, hNN ^ hNNE))) ^ cp * 0x165667B1u);
!         }
!         {   /* (v3, essai ctx3) */
!           ici NNp1 = k >= 1 ? icP(e, x, y, 0, 2, k - 1) : 0, NEEp1 = k >= 1 ? icP(e, x, y, -2, 1, k - 1) : 0;
!           hc[33] = ichash(ck + 121, (icw)p2);
!           hc[34] = ichash(ck + 122, (icw)Wv | (icw)p2 << 8);
!           hc[35] = ichash(ck + 123, (icw)Wv | (icw)p1 << 8 | (icw)p2 << 16);
!           hc[36] = ichash(ck + 124, (icw)Nv | (icw)Np1 << 8 | (icw)Np2 << 16);
!           hc[37] = ichash(ck + 125, ichash((icw)Wv | (icw)p1 << 8 | (icw)p2 << 16, (icw)Nv | (icw)Np1 << 8));
!           hc[38] = ichash(ck + 126, ichash((icw)Wv | (icw)p1 << 8 | (icw)p2 << 16, (icw)NEv));
!           hc[39] = ichash(ck + 127, (icw)Nv | (icw)NEv << 8 | (icw)p1 << 16);
!           hc[40] = ichash(ck + 128, (icw)NWv | (icw)NEv << 8 | (icw)p1 << 16);
!           hc[41] = ichash(ck + 129, ichash((icw)NEv | (icw)NEp1 << 8 | (icw)NEp2 << 16, (icw)NEEv | (icw)NEEp1 << 8));
!           hc[42] = ichash(ck + 130, (icw)NNv | (icw)NNNv << 8 | (icw)p1 << 16);
!           hc[43] = ichash(ck + 131, (icw)Np1 | (icw)Np2 << 8 | (icw)Wp1 << 16 | (icw)(Wp2 & 255) << 24);
!           hc[44] = ichash(ck + 132, (icw)(((Nv * 2 - NNv) >> 1) & 511) | (icw)p1 << 9);
!           hc[45] = ichash(ck + 133, (icw)(((Wv * 2 - WWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[46] = ichash(ck + 134, (icw)(((NWv + Wv - NWWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[47] = ichash(ck + 135, (icw)(((NWv + Nv - NNWv) >> 1) & 511) | (icw)p1 << 9);
!           hc[48] = ichash(ck + 136, ichash((icw)Wv | (icw)Nv << 8 | (icw)NEv << 16, (icw)p1 | (icw)NNp1 << 8 | (icw)NEEp1 << 16));
!         }
!         {   /* (v3, essai ctx4) */
! #define IC4Q(a, b) ic4q((a) - (b))
!           ici d7 = x / 7, d17 = x / 17, d29 = x / 29;
!           hc[49] = ichash(ck + 141, (icw)Wv | (icw)WWv << 8 | (icw)Nv << 16 | (icw)NNv << 24);
!           hc[50] = ichash(ck + 142, (icw)Wv | (icw)Nv << 8 | (icw)NEv << 16 | (icw)NWv << 24);
!           hc[51] = ichash(ck + 143, (icw)(((NNNv + Nv + 4) >> 3) & 127) | (icw)(((Nv * 3 - NNv * 3 + NNNv) >> 1) & 1023) << 7);
!           hc[52] = ichash(ck + 144, (icw)(((Nv * 2 - NNv) >> 1) & 511) | IC4Q(Nv, NNv * 2 - NNNv) << 9);
!           hc[53] = ichash(ck + 145, (icw)(((Wv * 2 - WWv) >> 1) & 511) | IC4Q(Wv, WWv * 2 - WWWv) << 9);
!           hc[54] = ichash(ck + 146, (icw)((Nv * 2 - NNv) & 1023) | IC4Q(Wv, NWv * 2 - NNWv) << 10);
!           hc[55] = ichash(ck + 147, (icw)((Wv * 2 - WWv) & 1023) | IC4Q(Nv, NWv * 2 - NWWv) << 10);
!           hc[56] = ichash(ck + 148, (icw)((Wv + NEEv + 1) >> 1) | IC4Q(Wv, (WWv + NEv + 1) >> 1) << 9);
!           hc[57] = ichash(ck + 149, (icw)((Wv + NEEv - NEv) & 1023) | IC4Q(Wv, WWv + NEv - Nv) << 10);
!           hc[58] = ichash(ck + 150, (icw)d7);
!           hc[59] = ichash(ck + 151, (icw)d17 | (icw)(y / 17) << 12);
!           hc[60] = ichash(ck + 152, (icw)d29 | (icw)(((Wv + Nv - NWv) >> 1) & 511) << 12);
!           hc[61] = ichash(ck + 153, (icw)d29 | (icw)(Wv >> 2) << 12 | (icw)(NEv >> 2) << 18);
! #undef IC4Q
!         }
!       }
!     }
!     ICT(10); for (q = 0; q < nctx; q++) {   /* (v11.6) adresses des cases du demi-octet haut, préchargées tout de suite */
!       icw h7 = ichash(hc[q], 0x10000u), i7 = (h7 >> (32 - e->bbits)) & ~(icw)(NWAY - 1);
!       hb7[q] = h7; (void)i7;
!     }
!     v = e->dec ? 0 : e->px[pi * NC + k];
!     {   /* (v3, essai par) les 8 décisions de la couleur, le travail de chaque bit partagé entre les fils (mêmes octets) */
!       struct icpool *P = e->pool; struct icentete *ct = &P->ct[P->ncoul & 1]; struct icetape stl __attribute__((aligned(64))) = {0}, *st = &stl; icq tb;
!       ici set[ICNMX], d[ICNMX], xf[ICNMX + 3], mo[2 * ICNMX + 4], m, c, bit, sA, sB = 0, eb = eavg[best] > 31 ? 31 : eavg[best], mul[ICNMX]; icw cnv[ICNMX];
!       icw hcand[2][ICNCTX]; ici hB0 = 0, hB1 = 0, nB = 0;   /* (c51) cases et heurts du demi-octet bas pour les deux valeurs du bit 4 */
!       ici o1 = k >= 1 ? e->px[pi * NC + k - 1] : 0, o2 = k >= 2 ? e->px[pi * NC + k - 2] : 0;
!       ici pv1 = pred[5] | 256, pv2 = pred[4] | 256, pv3 = pred[9] | 256, pv4 = pred[8] | 256;
!       ct->k = k; ct->npred = npred; ct->qL = qL; ct->qa = qa; ct->flst = flst; ct->best = best; ct->eb = eb; ct->dirq = dirq; ct->x = x; ct->y = y; ct->o1 = o1; ct->o2 = o2;
!       ct->pv[0] = pv1; ct->pv[1] = pv2; ct->pv[2] = pv3; ct->pv[3] = pv4; ct->mv = mv; ct->mlen = e->mlen;
!       if (e->ver >= 6) { ct->mv1 = icmc_v(e, 1, k); ct->m1l = e->m1len; ct->mv3 = icmc_v(e, 2, k); ct->m3l = e->m3len; ct->mv4 = icmc_v(e, 3, k); ct->m4q = e->m4q; ct->mv6 = icmc_v(e, 4, k); ct->m6l = e->m6len; }   /* (c59) */
!       if (P->gsp && e->ver >= 6) {   /* (c74) */
!         ici t9, j9;
!         for (t9 = 0; t9 < 5; t9++) { ici mvt = t9 == 0 ? mv : t9 == 1 ? ct->mv1 : t9 == 2 ? ct->mv3 : t9 == 3 ? ct->mv4 : ct->mv6, lt = t9 == 0 ? e->mlen : t9 == 1 ? e->m1len : t9 == 2 ? e->m3len : t9 == 3 ? e->m4q : e->m6len;
!           for (j9 = 0; j9 < 8; j9++) ct->mcx[t9][j9] = (short)(mvt >= 0 ? icstretch(e, e->mcs[t9][t9 == 3 ? lt : ICMCL(lt)][k][j9].p) : 0); }
!       }
!       if (pav) {   /* (c73) les trois lignes d'octets toutes prêtes ; la place est rendue (compteur publié toutes les 8 couleurs) ; la couleur suivante est appelée d'avance */
!         if (simd) icpre_copie_a(ct->pred, ct->ea, ct->sq, pvR, npred); else for (q = 0; q < npred; q++) { ct->pred[q] = pvR->pred[q]; ct->ea[q] = pvR->ea[q]; ct->sq[q] = pvR->sq[q]; }
!         { icq nr1 = P->ncoul + 1; if (!(nr1 & 7)) __atomic_store_n(&P->pv.pris, nr1, __ATOMIC_RELEASE); }
!         { const char *nx = (const char *)&P->pv.r[(P->ncoul + 1) & (ICPRN - 1)]; ici i9; for (i9 = 0; i9 < (ici)sizeof(struct icpre); i9 += 64) __builtin_prefetch(nx + i9); }
!       } else
!       if (simd) icentete_a(ct->pred, ct->ea, ct->sq, pred, eavg, spr, npred);   /* (c49) */
!       else for (q = 0; q < npred; q++) { ct->pred[q] = (icb)pred[q]; ct->ea[q] = (icb)(eavg[q] > 31 ? 31 : eavg[q]); ct->sq[q] = (icb)(SPRQ); }
!       ct->qLh = e->ver >= 4 ? qL * 2 + bfy : qL;   /* (c56, blocs) */
!       if (e->ver >= 4) { if (simd) icea2_a(ct->ea, npred, bfx); else for (q = 0; q < npred; q++) ct->ea[q] = (icb)(ct->ea[q] * 2 + bfx); }   /* (c77) */
!       if (e->ver >= 4 && ringk) {   /* (c56, essai mur4) */
!         ici gofq = 0, murc = 0;
!         ici of = e->off[k - e->kG - 1];
! #define XO(dx, dy) ((icP(e, x, y, dx, dy, e->kG) + of - icP(e, x, y, dx, dy, k)) & 255)
!         ici xw = x > 0 ? XO(1, 0) : 128, xn = y > 0 ? XO(0, 1) : 128, xnw = (x > 0 && y > 0) ? XO(1, 1) : 128, xne = (y > 0 && x + 1 < W) ? XO(-1, 1) : 128;
! #undef XO
!         gofq = e->px[pi * NC + e->kG] + of;
!         murc = xw == 0 || xw == 255 || xn == 0 || xn == 255 || xnw == 0 || xnw == 255 || xne == 0 || xne == 255;
!         if (murc) for (q = 0; q < npred; q++) { ici wq = (gofq - pred[q]) & 255; if (wq > 127) wq -= 256; if (wq >= -8 && wq < 8) ct->sq[q] = (icb)(40 + wq); }
!       }
!       ct->dir[0] = Wv; ct->dir[1] = Nv; ct->dir[2] = pred[4]; ct->dir[3] = pred[6]; ct->dir[4] = pred[best]; ct->dir[5] = pred[nplan]; ct->dir[6] = pred[npred - 4]; ct->dir[7] = pred[npred - 3];
!       ct->dir[8] = pred[npred - 2]; ct->dir[9] = pred[npred - 1]; ct->dir[10] = pred[5]; ct->dir[11] = pred[2];
!       for (c = 0; c < nctx; c++) ct->hc[c] = hc[c];
!       ct->v2a = v2a; ct->v2b = v2b;   /* (c66) */
!       ICT(11); icpar_disposer(P, k, npred, v2a, v2b);
!       ICT(12); sA = P->ng > 1 ? icpar_heurt(e, P, hb7, simd) : 0;   /* (c51) un seul groupe : rien ne tourne en même temps */
!       const ici psm = (P->pok || P->aok) ? icpar_pari(P, nmx) : 0, avl = P->pok ? P->avl : 0;   /* (c78) le pari : seuil de cette couleur ; l'avance locale permise */
!       ICT(13); st->sorte = 1; st->cti = (icb)(P->ncoul & 1); st->jf = 8; st->bit = 0; st->jn = 7; st->c0n = 1; st->solo = (icb)sA;
!       { const ici av0 = !e->dec && !e->duo; st->la = (icb)((sA || P->sansla) ? 0 : av0 ? 3 : avl ? 5 : 1); st->bn = (icb)(av0 ? (v >> 7) & 1 : 0); }   /* (c74) l'étape d'après (bit 7) est « seul » si sA */
!       if (P->chr) P->tPrep += ictemps() - tcol0;
!       if (P->xst) { icq now = ictemps(); if (P->typ == 8) { P->xser[8] += now - P->tpub; P->xcnt[8]++; } P->tpub = now; P->typ = 0; }   /* (c50) mesures ; (c52) si demandées */
!       icpar_lancer(P, simd, st);
!       icpar_sets(set, k, 7, 1, qa, flst, qL, best, eb, dirq, pv1, pv2, pv3, pv4, x, y, W, o1, o2);
!       icpar_pref(e, set, k, 7, 1, flst, qL, Wv, WWv, Nv, NNv, mul, cnv);
!       if (P->dph) { const icq t9 = P->chr ? ictemps() : 0; icmj_faire(e, simd);
!         if (P->an && P->aon) {   /* (c81) les aides d'avance : les filtres de la couleur suivante ; avant le premier bit de la dernière couleur, les écarts des places du pixel suivant (même ligne) */
!           ici nk9 = k + 1, nx9 = x, ny9 = y; icq np9 = pi;
!           if (nk9 >= NC) { nk9 = 0; np9++; if (++nx9 >= W) { nx9 = 0; ny9++; } }
!           if (ny9 < e->H) { icaj_poster(P, 1, 32, nx9, ny9, nk9, np9); P->ajsp = np9; P->ajsk = nk9; if (nk9 == 0 && nx9 > 0 && ny9 >= 2 && e->ver >= 3) {   /* (c82) pas sur les lignes 0 et 1 : aucune place en jeu, et icP y lit le pixel de gauche entier */ icaj_poster(P, 0, 64, nx9, ny9, 0, np9); P->ajtp = np9; } }
!         }
!         icqa_faire(e, x, y, k, pi, simd); if (P->chr) P->tqa += ictemps() - t9; }   /* (c80) pendant que les autres font leur étape de début : les mises à jour de la couleur d'avant, puis la part d'avance de la couleur suivante */
!       ici apx_mis = 0, apx_av = e->apx_tout; e->apx_tout = 0;   /* (essai apmx2) */
!       ici pari = 0, gbit = 0;   /* (c78) étape partie sur le bit gbit */
!       c0 = 1;
!       for (j = 7; j >= 0; j--) {
!         ici df, df2, df3, s3, dcmb, p, p1f, p2f, p3f, ia1, ia2, ia5, ia6, w1, w2, w5, w6, pa1, pa2, pa5, pa6, pfin;
!         ici nnj = e->nnin, c0j;   /* (c74) l'entrée du réseau pour CE bit (l'étape suivante la remplace) */
!         const ici avance = !e->dec && !e->duo;   /* (c70) compression (pas en duo) : l'étape suivante est envoyée avant la 2e couche, les APM et le codage */
!         icpar_attendre(P, P->go);
!         if (j == 7 && P->ng > 1) {   /* (c78) pendant les 8 bits : l'en-tête de la couleur suivante (les autres fils l'ont encore en lecture depuis la couleur d'avant ; ils ont tous fini avec, leur étape de début est rendue) et, pour la couleur suivante, les lignes des moindres carrés que le fil principal lit et écrit (leur dernier calcul date de 2 couleurs) */
!           icappelw(&P->ct[(P->ncoul + 1) & 1], (ici)sizeof(struct icentete));
!           if (e->ofil && !pav && NC >= 3 && !P->aon) { const ici kn = k + 1 < NC ? k + 1 : 0; ici so; for (so = 0; so < e->nols; so++) { const icols *o = &e->ols[so][kn]; const ici nn = ICOLS_NB[so]; ici i9; for (i9 = 0; i9 < nn * 8; i9 += 64) __builtin_prefetch((const char *)o->w + i9); icappelw(o->x, nn * 4); __builtin_prefetch(&o->sn); } }
!         }
!         tb = P->chr ? ictemps() : 0;
!         if (P->xst) {   /* (c50) mesures ; (c52) prise de l'étape par chaque fil, retard de fin */
!           ici t = P->typ, g; icq mx = 0, men = 0, pkc = 0, pkm = -((icq)1 << 62), pks = 0;
!           P->xpar[t] += tb - P->tpub; P->xcnt[t]++;
!           for (g = 1; g < P->ng; g++) { icq du = P->g[g].dur, t0 = P->g[g].t0w, pk = t0 - P->tpub, en = t0 + du; if (du > mx) mx = du; if (g == 1 || en > men) { men = en; pkc = pk; } if (pk > pkm) pkm = pk; pks += pk; P->xpw[g] += pk; }
!           P->xwm[t] += mx; if (P->ng > 1) { P->xpk[t] += pkc; P->xpm[t] += pkm; P->xpa[t] += pks; P->xdl[t] += tb - men; }
!           P->tdone = tb;
!         }
!         if (simd) icsommes_a(P, d, xf, nmx);   /* (c51) */
!         else for (m = 0; m < nmx; m++) { icw t = 0; ici g; for (g = 0; g < P->ng; g++) t += (icw)(m < ICPA ? P->g[g].part[m] : P->g[g].part2[m - ICPA]); d[m] = icclampd(((ici)t) >> WPS); xf[m] = d[m]; }
!         if (avance) {   /* (c70) le bit est connu : l'étape suivante part tout de suite ; c0 revient ensuite au préfixe du bit en cours pour la suite */
!         bit = (v >> j) & 1;
!         if (e->nnl) icnn_maj(e, bit);   /* (c74) avant l'étape suivante, comme à la relecture */
!         st->sorte = 2; st->cti = (icb)(P->ncoul & 1); st->jf = (icb)j; st->bit = (icb)bit;
!         for (m = 0; m < nmx; m++) { icmixer *mx = &e->mx[m]; ici err = (bit << 16) - icsquash(e, d[m]), e16; icw cn = cnv[m];
!           if (cn < 65535) mx->cnt[set[m]] = cn + 1;
!           if (err <= mx->zm && err >= -mx->zm) e16 = 0;   /* (c55, essai zm) zone morte : pas d'apprentissage */
!           else { err = (ici)(((icq)err * mul[m]) >> 8);
!           e16 = ((err >> (18 - WPS)) * mx->lr) >> 8; if (e16 > 32767) e16 = 32767; if (e16 < -32767) e16 = -32767; }
!           st->e16[m] = (short)e16; }
!         c0 = c0 * 2 + bit;
!         st->jn = (signed char)(j - 1); st->c0n = (ich)c0; st->solo = (icb)(j >= 5 ? sA : sB);
!         if (j == 4) {   /* les paquets des 4 derniers bits : contrôle des heurts (c51 : fait d'avance au bit 5, pour les deux valeurs du bit 4) */
!           if (P->ng > 1) { sB = bit ? hB1 : hB0; icheurt_garder(P, hcand[bit], nB); } else sB = 0;
!           st->solo = (icb)(sA || sB);
!         }
!         { ici sn = j >= 6 ? sA : j == 5 ? (sA || (((v >> 4) & 1) ? hB1 : hB0)) : sB;   /* (c74) l'étape d'après sera-t-elle faite par le fil principal seul ? (compression : les heurts du bit 4 sont déjà connus) */
!           st->la = (icb)((j > 0 && !st->solo && !sn && !P->sansla) ? 3 : 0); st->bn = (icb)(j > 0 ? (v >> (j - 1)) & 1 : 0); }
!         if (P->chr) P->tSer += ictemps() - tb;
!         if (P->xst) { icq now = ictemps(); P->xser[P->typ] += now - P->tdone; P->tpub = now; P->typ = j > 0 ? 8 - j : 8; }   /* (c50) mesures ; (c52) si demandées */
!         icpar_lancer(P, simd, st);
!         tb = P->chr ? ictemps() : 0;
!         c0 >>= 1; }
!         pari = 0;
!         if (psm && j != 4 && j != 0 && !(j >= 5 ? sA : sB)) {   /* (c78) LE PARI : les mélangeurs sont d'accord, l'étape suivante part avec le bit deviné */
!           ici s9 = 0; for (m = 0; m < nmx; m++) s9 += d[m];
!           if (s9 >= psm || s9 <= -psm) {
!             gbit = s9 > 0; pari = 1; P->npe++;
!             st->sorte = 2; st->cti = (icb)(P->ncoul & 1); st->jf = (icb)j; st->bit = (icb)gbit; st->pari = 1;
!             for (m = 0; m < nmx; m++) { icmixer *mx = &e->mx[m]; ici err = (gbit << 16) - icsquash(e, d[m]), e16; icw cn = cnv[m];
!               if (cn < 65535) mx->cnt[set[m]] = cn + 1;
!               if (err <= mx->zm && err >= -mx->zm) e16 = 0;
!               else { err = (ici)(((icq)err * mul[m]) >> 8);
!               e16 = ((err >> (18 - WPS)) * mx->lr) >> 8; if (e16 > 32767) e16 = 32767; if (e16 < -32767) e16 = -32767; }
!               st->e16[m] = (short)e16; }
!             st->jn = (signed char)(j - 1); st->c0n = (ich)(c0 * 2 + gbit); st->solo = 0;
!             { ici sn = j >= 6 ? sA : j == 5 ? 1 : sB; st->la = (icb)((!sn && !P->sansla) ? (avl ? 5 : 1) : 0); st->bn = 0; }
!             if (P->chr) P->tSer += ictemps() - tb;
!             if (P->xst) { icq now = ictemps(); P->xser[P->typ] += now - P->tdone; P->tpub = now; P->typ = 8 - j; }
!             icpar_lancer(P, simd, st);
!             tb = P->chr ? ictemps() : 0;
!           }
!         }
!         xf[nmx] = e->nnl ? nnj : 0; xf[nmx + 1] = 0; xf[nmx + 2] = 256;   /* (c61) ; (c74) celle de ce bit */
!         s3 = k * 256 + c0;
!         if (simd) {   /* (c48) */
!           for (m = 0; m < nmx; m++) mo[m] = icdot32_a(e->mm[m].w + set[m] * e->mm[m].n, xf, nmx + 3);
!           mo[nmx] = 256; { ici q9; for (q9 = nmx + 1; q9 <= ICNMX; q9++) mo[q9] = 0; for (q9 = 0; q9 < ICNMX; q9++) mo[ICNMX + 1 + q9] = q9 < nmx ? icclampd(xf[q9] - mo[q9]) : 0; }   /* (essai mcskip) */ dcmb = icdot32_a(e->mc.w + (k * 8 + (7 - j)) * e->mc.n, mo, e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1);   /* (c63) */
!           df = icdot32_a(e->mf.w + ((((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx])) * e->mf.n, xf, nmx + 3);   /* (essai nnmf) */
!           df2 = icdot32_a(e->mf2.w + ((k * 16 + qL) * 8 + (7 - j)) * e->mf2.n, xf, nmx + 3);
!           df3 = icdot32_a(e->mf3.w + s3 * e->mf3.n, xf, nmx + 3);
!         } else {
!           for (m = 0; m < nmx; m++) mo[m] = icmix_dot(e, &e->mm[m], xf, set[m], nmx + 3);
!           mo[nmx] = 256; { ici q9; for (q9 = nmx + 1; q9 <= ICNMX; q9++) mo[q9] = 0; for (q9 = 0; q9 < ICNMX; q9++) mo[ICNMX + 1 + q9] = q9 < nmx ? icclampd(xf[q9] - mo[q9]) : 0; }   /* (essai mcskip) */ dcmb = icmix_dot(e, &e->mc, mo, k * 8 + (7 - j), e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1);   /* (c63) */
!           df = icmix_dot(e, &e->mf, xf, (((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx]), nmx + 3);
!           df2 = icmix_dot(e, &e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), nmx + 3);
!           df3 = icmix_dot(e, &e->mf3, xf, s3, nmx + 3);
!         }
!         if (P->xst) { icq t9 = ictemps(); P->xq[0] += t9 - tb; P->tq9 = t9; }   /* (c76, mesure) */
!         p = icsquash(e, MIDP); p1f = icsquash(e, df); p2f = icsquash(e, df2); p3f = icsquash(e, df3);
!         pa1 = icapm_p(e, &e->a1, p, k * 256 + c0, &ia1, &w1);
!         pa2 = icapm_p(e, &e->a2, p, ((k * 8 + (7 - j)) * 16 + qL) * 32 + eb, &ia2, &w2);
!         pa5 = icapm_p(e, &e->a5, p, (ici)(ichash((icw)(k * 256 + c0) * 0x10001u, (icw)Wv | (icw)WWv << 8) >> 16), &ia5, &w5);
!         pa6 = icapm_p(e, &e->a6, p, (ici)(ichash((icw)(k * 256 + c0) * 0x10003u, (icw)Nv | (icw)NNv << 8) >> 16), &ia6, &w6);
!         if (e->ver >= 8) { ici pa7 = icapm_p(e, &e->a7, p, icmc_apmcas(e, mv, k, j, c0), &e->ia7, &e->w7), pa9 = icapm_p(e, &e->a9, p, (((k * 8 + j) * 8 + apx_mis + apx_av * 4) * 8) + (qL >> 1), &e->ia9, &e->w9);   /* (c60) étages des correspondances et des erreurs récentes */
!         if (e->ver < 14) { pfin = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9) * 8192) >> 16); e->pmx = -1; } else   /* (c63) flux 14 et 15 seulement */
!         { ici pav, da, pa10 = 0;   /* (essai apmmix + nnmix) */
!           if (e->nnl) { ici u10 = (xf[nmx] + 2048) >> 7; if (u10 < 0) u10 = 0; if (u10 > 31) u10 = 31;
!             pa10 = icapm_p(e, &e->a10, p, (k * 8 + j) * 32 + u10, &e->ia10, &e->w10);   /* (essai nnmix) */
!             pav = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9 + pa10) * 7282) >> 16); }
!           else pav = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6 + pa7 + pa9) * 8192) >> 16);
!           e->xa[0] = icstretch(e, p); e->xa[1] = icstretch(e, pa1); e->xa[2] = icstretch(e, pa2); e->xa[3] = icstretch(e, pa5);
!           e->xa[4] = icstretch(e, pa6); e->xa[5] = icstretch(e, pa7); e->xa[6] = icstretch(e, pa9); e->xa[7] = e->nnl ? icstretch(e, pa10) : 0; e->xa[8] = 256;
!           da = icmix_dot(e, &e->ma, e->xa, (k * 16 + qL) * 8 + (7 - j), 9); e->sma = (k * 16 + qL) * 8 + (7 - j);   /* (essai apmmixq) */ e->pmx = icsquash(e, da);
!           { icq cn = e->ma.cnt[e->sma], wm = (256 - APMXW) * (cn < APMXN ? cn : APMXN) / APMXN;   /* (essai apmxw) */
!             pfin = (pav < APMXL || pav > 65536 - APMXL) ? pav : (ici)(((icq)pav * (256 - wm) + (icq)e->pmx * wm) >> 8); } } } else { pfin = (ici)(((icq)(2 * p + pa1 + pa2 + pa5 + pa6) * SSEM) >> 16); e->pmx = -1; }   /* (c60) flux d'avant la version 8 : comme c59 */
!         if (pfin < 1) pfin = 1; if (pfin > 65535) pfin = 65535;
!         if (P->xst) { icq t9 = ictemps(); P->xq[1] += t9 - P->tq9; P->tq9 = t9; }
!         e->dctx = k * 8 + j; bit = iccode(e, pfin, (v >> j) & 1); if (e->nnl && !avance) icnn_maj(e, bit);   /* (c61) ; (c74) déjà fait avant l'envoi d'avance */
!         if (vatt >= 0 && bit != ((vatt >> j) & 1)) e->err = 1;   /* (v12.6) relecture de vérification : pas le pixel attendu */
!         c0j = c0;   /* (c78) le préfixe avant ce bit, pour les mises à jour faites après l'envoi */
!         if (P->xst) { icq t9 = ictemps(); P->xq[2] += t9 - P->tq9; P->tq9 = t9; }
!         if (avance) c0 = c0 * 2 + bit; else if (pari && bit == gbit) {   /* (c78) pari gagné : l'étape est déjà partie ; la part du fil principal, s'il en a une, maintenant */
!           c0 = c0 * 2 + bit;
!           if (!P->g0v) icpar_g0(P, simd);
!           if (P->xst) P->xq[3] += ictemps() - P->tq9;
!         } else {
!         st->sorte = 2; st->cti = (icb)(P->ncoul & 1); st->jf = (icb)j; st->bit = (icb)bit; st->pari = (icb)(pari ? 2 : 0); if (pari) P->npr++;   /* (c78) pari perdu : les autres fils défont l'étape partie, puis font celle-ci */
!         for (m = 0; m < nmx; m++) { icmixer *mx = &e->mx[m]; ici err = (bit << 16) - icsquash(e, d[m]), e16; icw cn = cnv[m];
!           if (!pari && cn < 65535) mx->cnt[set[m]] = cn + 1;   /* (c78) déjà compté avec le pari */
!           if (err <= mx->zm && err >= -mx->zm) e16 = 0;   /* (c55, essai zm) zone morte : pas d'apprentissage */
!           else { err = (ici)(((icq)err * mul[m]) >> 8);
!           e16 = ((err >> (18 - WPS)) * mx->lr) >> 8; if (e16 > 32767) e16 = 32767; if (e16 < -32767) e16 = -32767; }
!           st->e16[m] = (short)e16; }
!         c0 = c0 * 2 + bit;
!         st->jn = (signed char)(j - 1); st->c0n = (ich)c0; st->solo = (icb)(j >= 5 ? sA : sB);
!         if (j == 4) {   /* les paquets des 4 derniers bits : contrôle des heurts (c51 : fait d'avance au bit 5, pour les deux valeurs du bit 4) */
!           if (P->ng > 1) { sB = bit ? hB1 : hB0; icheurt_garder(P, hcand[bit], nB); } else sB = 0;
!           st->solo = (icb)(sA || sB);
!         }
!         { ici sn = j >= 6 ? sA : j == 5 ? 1 : sB;   /* (c74) relecture : après le bit 5 on ne sait pas encore (heurts du bit 4) : pas de report */
!           st->la = (icb)((j > 0 && !st->solo && !sn && !P->sansla) ? (avl ? 5 : 1) : 0); st->bn = 0; }
!         if (P->xst) P->xq[3] += ictemps() - P->tq9;
!         if (P->chr) P->tSer += ictemps() - tb;
!         if (P->xst) { icq now = ictemps(); if (!pari) P->xser[P->typ] += now - P->tdone; P->tpub = now; P->typ = j > 0 ? 8 - j : 8; }   /* (c50) mesures ; (c52) si demandées */
!         icpar_lancer(P, simd, st);
!         tb = P->chr ? ictemps() : 0;
!         }
!         /* (c78) après l'envoi de l'étape (rien dans l'étape n'en dépend ; à la compression c'était déjà le cas) */
!         if (e->pmx >= 0) icmix_upd(&e->ma, e->xa, e->sma, (bit << 16) - e->pmx, 9, APMXD);   /* (essai apmmix) */
!         { ici ms = (bit != 0) != (pfin >= 32768); apx_mis = (((apx_mis & 1) | (apx_mis >> 1)) << 1) | ms; e->apx_tout |= ms; }   /* (essai apmx2) */ if (e->ver >= 6) icmc_maj(e, mv, k, j, c0j, bit);   /* (c59) */
!         cost += e->COUT[(bit ? pfin : 65536 - pfin) >> 4];
!         if (simd) {   /* (c48) */
! #define ICZM(mx, er) ((er) <= (mx).zm && (er) >= -(mx).zm)   /* (c55, essai zm2) zone morte des petits mélangeurs */
!           { ici er = (bit << 16) - p1f; if (!ICZM(e->mf, er)) icupd32_a(e->mf.w + ((((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx])) * e->mf.n, xf, er, nmx + 3, e->mf.sh); }
!           for (m = 0; m < nmx; m++) { ici er = (bit << 16) - icsquash(e, mo[m]); if (!ICZM(e->mm[m], er)) icupd32_a(e->mm[m].w + set[m] * e->mm[m].n, xf, er, nmx + 3, e->mm[m].sh); }
!           { ici er = (bit << 16) - icsquash(e, dcmb); if (!ICZM(e->mc, er)) icupd32_a(e->mc.w + (k * 8 + (7 - j)) * e->mc.n, mo, er, e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1, e->mc.sh);   /* (c63) */ }
!           { ici er = (bit << 16) - p2f; if (!ICZM(e->mf2, er)) icupd32_a(e->mf2.w + ((k * 16 + qL) * 8 + (7 - j)) * e->mf2.n, xf, er, nmx + 3, e->mf2.sh); }
!           { ici er = (bit << 16) - p3f; if (!ICZM(e->mf3, er)) icupd32_a(e->mf3.w + s3 * e->mf3.n, xf, er, nmx + 3, e->mf3.sh); }
!         } else {
!           icmix_upd(&e->mf, xf, (((k * 8 + (7 - j)) * 3 + flst) << 2) + icnnq(e, xf[nmx]), (bit << 16) - p1f, nmx + 3, 0);
!           for (m = 0; m < nmx; m++) icmix_upd(&e->mm[m], xf, set[m], (bit << 16) - icsquash(e, mo[m]), nmx + 3, 0);
!           icmix_upd(&e->mc, mo, k * 8 + (7 - j), (bit << 16) - icsquash(e, dcmb), e->ver >= 14 ? 2 * ICNMX + 1 : nmx + 1, 0);   /* (c63) */
!           icmix_upd(&e->mf2, xf, (k * 16 + qL) * 8 + (7 - j), (bit << 16) - p2f, nmx + 3, 0);
!           icmix_upd(&e->mf3, xf, s3, (bit << 16) - p3f, nmx + 3, 0);
!         }
!         icapm_upd(&e->a1, ia1, w1, bit); icapm_upd(&e->a2, ia2, w2, bit); icapm_upd(&e->a5, ia5, w5, bit); icapm_upd(&e->a6, ia6, w6, bit); if (e->ver >= 8) { icapm_upd(&e->a7, e->ia7, e->w7, bit); icapm_upd(&e->a9, e->ia9, e->w9, bit); if (e->nnl) icapm_upd(&e->a10, e->ia10, e->w10, bit);   /* (essai nnmix) */ }
!         if (j > 0) { icpar_sets(set, k, j - 1, c0, qa, flst, qL, best, eb, dirq, pv1, pv2, pv3, pv4, x, y, W, o1, o2); icpar_pref(e, set, k, j - 1, c0, flst, qL, Wv, WWv, Nv, NNv, mul, cnv); }
!         if (j == (avance ? 6 : 5) && P->ng > 1) {   /* (c51) les heurts du bit 4 pour ses deux valeurs, pendant que les autres travaillent ;
!                                          (c54) hachages 8 à la fois (AVX2), table à tampons ; (c74) à la compression, dès la fin du bit 6 :
!                                          le préfixe après le bit 5 est connu, et l'étape « après le bit 5 » doit savoir si la suivante est « seul » */
!           icw t0[ICNCTX], t1[ICNCTX]; ici q2, sh2 = 32 - e->bbits; const icw c5 = avance ? (icw)((256 | v) >> 5) : (icw)c0;
!           if (simd) ichash2_a(hc, nctx, c5 * 2, t0, t1);
!           else for (c = 0; c < nctx; c++) { t0[c] = ichash(hc[c], c5 * 2); t1[c] = ichash(hc[c], c5 * 2 + 1); }
!           nB = P->ncix;
!           for (q2 = 0; q2 < nB; q2++) { ici cc = P->cix[q2]; hcand[0][q2] = (t0[cc] >> sh2) & ~(icw)(NWAY - 1); hcand[1][q2] = (t1[cc] >> sh2) & ~(icw)(NWAY - 1); }
!           icheurt_t2(P, hcand[0], hcand[1], nB, &hB0, &hB1);
!         }
!         if (P->chr) P->tApres += ictemps() - tb;
!       }
!       if (P->xst) P->tsec = ictemps();   /* (c70) les 8 bits ne comptent pas dans la préparation */
!       P->ncoul++;
!     }
!     v = c0 - 256;
!     if (!pav) {   /* (c73) à la compression avec préparation d'avance : le pixel est déjà là et ces mises à jour sont faites par le fil de préparation */
!       e->px[pi * NC + k] = (icb)v;
!       if (e->pool->nha || e->pool->dph) { struct icpool *P9 = e->pool; P9->ause = 0; P9->pxvf = 0;   /* (c79) relecture : la couleur est connue, les aides partent sur la suivante pendant les mises à jour */
!         if ((P9->aon || P9->dph) && e->vue2) { e->pxv[pi * NC + k] = (short)icvaleur2(e, pi, k, v); P9->pxvf = 1; }   /* (c80) aussi pour la part d'avance du fil principal */
!         if (P9->aon) {
!           ;   /* la 2e vue de la couleur suivante la lit : écrite ici, et pas une 2e fois par icpx_maj */
!           if (k + 1 < NC) {
!             if (!P9->dph && e->vue2 && k + 1 >= e->kG) { icaj_posterV(P9, x, y, k + 1, pi, tmn, tmc, tms); P9->ause |= 2; }
!             icaj_choisS(P9, x, y, k + 1, pi);   /* (c81) */
!           } else if (e->ver >= 3) {   /* dernière couleur du pixel : la recherche des places du pixel suivant, et la 2e vue de sa première couleur si elle ne lit que les pixels d'avant */
!             const ici nx = x + 1 < W ? x + 1 : 0, ny = x + 1 < W ? y : y + 1;
!             if (ny < e->H && P9->ajtp == (icq)ny * W + nx) {   /* (c81) les écarts des places sont déjà faits d'avance : il ne manque que le terme de cette couleur */
!               ici b9; P9->ajpi = P9->ajtp; P9->ajtp = -1; P9->ajt2 = 1; P9->ajv0 = 0;
!               for (b9 = 0; b9 < 1152; b9 += 64) __builtin_prefetch((const char *)P9->pa[0].tsad + b9); for (b9 = 0; b9 < 576; b9 += 64) __builtin_prefetch((const char *)P9->pa[0].twb + b9);
!             } else
!             if (ny < e->H) { P9->ajtp = -1; P9->ajt2 = 0; const ici v0 = !P9->dph && e->vue2 && e->kG <= 0;   /* (c80) en deux temps : la 2e vue reste au fil principal */ { ici q9 = 0; while (__atomic_load_n(&P9->pa[0].rn, __ATOMIC_ACQUIRE) != P9->pa[0].jn) icattente(&q9); }   /* la 1re aide ne lit plus la moitié d'avant */
!               icaj_poster(P9, 1, 8, nx, ny, 0, (icq)ny * W + nx); P9->pa[0].jw = P9->pa[1].jn; icaj_poster(P9, 0, 1 | 16 | (v0 ? 2 : 0), nx, ny, 0, (icq)ny * W + nx); P9->ajpi = (icq)ny * W + nx; P9->ajv0 = v0; }
!           }
!         }
!       }
!       if (e->pool->dph) icmj_garder(e->pool, x, y, k, pi, ri, v, pred, npred, nlu, nln, nlbase, Wv, Nv); else   /* (c80) remises à l'attente du début de la couleur suivante */
!       icpx_maj(e, x, y, k, pi, ri, v, pred, npred, nlu, nln, nlbase, Wv, Nv, simd);
!     }
!     if (aid && vconnu == -2) __atomic_store_n(&e->aide->valv, (e->ncan << 8) | v, __ATOMIC_RELEASE);   /* (v12.6) quasi sans perte */
!     { ici c16 = cost >> 4; e->ploss[ri * NC + k] = (ich)(c16 > 65535 ? 65535 : c16); }
!     if (mv >= 0 && mv != v) mok = 0; ICT(14);
!   }
!   if (e->mact) { if (mok) e->mlen++; else e->mlen = 0; }
!   if (e->rl && e->mact && e->mlen >= 16) e->md2 = pi - e->mpos;   /* (c67) */
!   if (e->ver >= 6) icmc_fin(e, x, y, pi);   /* (c59) */
!   if (x >= 2 && y >= 1) { if (e->rl) icmt_ranger(e->MT2, ph >> (32 - e->mtb), (icw)pi + 1); else e->MT2[ph >> (32 - e->mtb)] = (icw)pi + 1; }   /* (c67) */
!   if (e->aide) { e->tcl += ictemps() - e->tsuivi - tc0; e->ncl += NC; }
!   ICT(15);
! }
! #undef ICT
! /* ---------- (c73) le fil de préparation : les couleurs suivantes, d'avance (compression sans perte) ----------
!    Il refait la décision « égal à W », « égal à N » du fil principal sans rien coder (sans perte : c'est l'égalité des
!    pixels), puis pour chaque couleur d'un pixel codé : la préparation qui ne dépend que des pixels, rangée dans
!    l'anneau, et les mises à jour. Lui seul touche à perr, pxv, nlw, ols, bsx, bsy, bmx, bmy, ojob (le fil principal
!    n'y touche plus) ; il ne lit rien que le fil principal écrit, sauf le compteur « pris ». */
! inline __attribute__((always_inline)) ici icprep_pixel(struct icpool *P, ici x, ici y, const ici simd, icq *np, icq *vu) {
!   struct icetat *e = P->e; struct icprep *V = &P->pv; ici W = e->W, NC = e->NC, k, q, fl = 2;
!   icq pi = (icq)y * W + x, ri = icrow(e, x, y); icq tmc[8]; ici tms[8], tmn = -1;
!   if (e->prof && x > 0 && y > 0) {
!     icq iW = pi - 1, iN = pi - W, iNW = pi - W - 1, iNE = x + 1 < W ? pi - W + 1 : iN;
!     ici eq = iceqp(e, iW, iNW) | iceqp(e, iN, iNW) << 1 | iceqp(e, iN, iNE) << 2 | iceqp(e, iW, iN) << 5;
!     if ((eq & 7) == 7 || (eq & 33) == 33) { if (iceqp(e, pi, iW)) fl = 0; else if (!(eq & 32) && iceqp(e, pi, iN)) fl = 1; }
!   }
!   if (fl < 2) {
!     icq src = fl == 0 ? pi - 1 : pi - W;
!     for (k = 0; k < NC; k++) {
!       if (e->vue2) e->pxv[pi * NC + k] = e->pxv[src * NC + k];
!       for (q = 0; q < ICNPMAX; q++) e->perr[(ri * NC + k) * ICNPMAX + q] = 0;
!     }
!     return 1;
!   }
!   for (k = 0; k < NC; k++) {
!     ici pred[ICNPMAX], eavg[ICNPMAX], spr[ICNPMAX], nlu[ICNLN], nb[16], v, w = 0; struct icpc pc; struct icpre *R; icq t0;
!     if (*np - *vu >= ICPRN) {   /* l'anneau est plein : attendre que le fil principal ait pris des couleurs */
!       t0 = ictemps();
!       for (;;) { *vu = __atomic_load_n(&V->pris, __ATOMIC_ACQUIRE); if (*np - *vu < ICPRN) break; if (__atomic_load_n(&V->etat, __ATOMIC_ACQUIRE) == 2) return 0; icattente(&w); }
!       V->tAtt += ictemps() - t0;
!     }
!     t0 = ictemps();
!     R = &V->r[*np & (ICPRN - 1)];
!     nb[0] = icP(e, x, y, 1, 0, k); nb[1] = icP(e, x, y, 2, 0, k); nb[2] = icP(e, x, y, 3, 0, k); nb[3] = icP(e, x, y, 0, 1, k); nb[4] = icP(e, x, y, 0, 2, k); nb[5] = icP(e, x, y, 0, 3, k);
!     nb[6] = icP(e, x, y, 1, 1, k); nb[7] = icP(e, x, y, -1, 1, k); nb[8] = icP(e, x, y, -2, 1, k); nb[9] = icP(e, x, y, 2, 1, k); nb[10] = icP(e, x, y, -1, 2, k); nb[11] = icP(e, x, y, 1, 2, k);
!     nb[12] = icP(e, x, y, -2, 2, k); nb[13] = icP(e, x, y, 2, 2, k); nb[14] = icP(e, x, y, -3, 1, k); nb[15] = icP(e, x, y, -2, 3, k);
!     icpx_couleur(e, x, y, k, pi, nb, &tmn, tmc, tms, pred, eavg, spr, nlu, &pc, simd, 0, &V->tOls);
!     if (simd) icentete_a(R->pred, R->ea, R->sq, pred, eavg, spr, pc.npred);
!     else for (q = 0; q < pc.npred; q++) { R->pred[q] = (icb)pred[q]; R->ea[q] = (icb)(eavg[q] > 31 ? 31 : eavg[q]); R->sq[q] = (icb)(SPRQ); }
!     R->npred = pc.npred; R->nplan = pc.nplan; R->best = pc.best; R->v2a = pc.v2a; R->v2b = pc.v2b; R->bfx = pc.bfx; R->bfy = pc.bfy;
!     v = e->px[pi * NC + k];
!     icpx_maj(e, x, y, k, pi, ri, v, pred, pc.npred, nlu, pc.nln, pc.nlbase, nb[0], nb[3], simd);
!     V->tTrav += ictemps() - t0;
!     __atomic_store_n(&V->fait, ++*np, __ATOMIC_RELEASE);
!   }
!   return 1;
! }
! inline __attribute__((always_inline)) void icprep_tout(struct icpool *P, const ici simd) {
!   struct icetat *e = P->e; struct icprep *V = &P->pv; ici w = 0, x, y; icq n = 0, vu = 0;
!   for (;;) {   /* attendre que les pixels soient prêts (ou la fin) */
!     icq s = __atomic_load_n(&V->etat, __ATOMIC_ACQUIRE);
!     if (s == 1) break;
!     if (s == 2 || __atomic_load_n(&P->pret, __ATOMIC_ACQUIRE) == 2) { __atomic_store_n(&V->arrete, 1, __ATOMIC_RELEASE); return; }
!     icattente(&w);
!   }
!   for (y = 0; y < e->H; y++) {
!     if (__atomic_load_n(&V->etat, __ATOMIC_ACQUIRE) == 2) break;
!     for (x = 0; x < e->W; x++) if (!icprep_pixel(P, x, y, simd, &n, &vu)) { y = e->H; break; }
!   }
!   __atomic_store_n(&V->arrete, 1, __ATOMIC_RELEASE);   /* le fil principal attend ce signal avant de rendre la main */
! }
! void icprep_fil1(struct icpool *P) { icprep_tout(P, 0); }
! __attribute__((target("avx2"))) void icprep_fil2(struct icpool *P) { icprep_tout(P, 1); }
! void icprep_fil(struct icpool *P) { if (P->simd) icprep_fil2(P); else icprep_fil1(P); }
! void icligne_par(struct icetat *e, ici y) { ici x; for (x = 0; x < e->W; x++) icpixel_par(e, x, y, 0); if (e->pool->dph) icmj_faire(e, 0); }   /* (c80) */
! __attribute__((target("avx2"))) void icligne_par2(struct icetat *e, ici y) { ici x; for (x = 0; x < e->W; x++) icpixel_par(e, x, y, 1); if (e->pool->dph) icmj_faire(e, 1); }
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
!   m->n = n; m->nsets = nsets; m->sh = 0; m->w = 0; m->lr = MIXLR; m->boa = BOA; m->zm = -1;
!   m->ws = (short *)*p; *p += (((icq)n * nsets * 2) + 63) & ~(icq)63;
!   m->cnt = (icw *)*p; *p += (((icq)nsets * 4) + 63) & ~(icq)63;
!   for (i = 0; i < n * nsets; i++) m->ws[i] = (short)((w0 * W0F / 64) << (WPS - 11));
!   for (i = 0; i < nsets; i++) m->cnt[i] = 0;
! }
! void icmixer_part(char **p, icmixer *m, ici n, ici nsets, ici sh, ici w0) {
!   ici i;
!   m->n = n; m->nsets = nsets; m->sh = sh; m->zm = -1;
!   m->w = (ici *)*p; *p += (((icq)n * nsets * 4) + 63) & ~(icq)63;
!   m->cnt = (icw *)*p; *p += (((icq)nsets * 4) + 63) & ~(icq)63;
!   for (i = 0; i < n * nsets; i++) m->w[i] = w0;
!   for (i = 0; i < nsets; i++) m->cnt[i] = 0;
! }
! void icapm_part(struct icetat *e, char **p, icapm *a, ici n) {
!   ici c, j;
!   a->t = (ici *)*p; *p += (((icq)n * 33 * 4) + 63) & ~(icq)63;
!   for (c = 0; c < n; c++) for (j = 0; j < 33; j++) a->t[c * 33 + j] = icsquash(e, (j - 16) * 256) << 6;
! }
! ici iclog2(icq v) { ici b = 0; while (((icq)1 << b) < v && b < 40) b++; return b; }
! /* (c59) bits des tables des correspondances : f places par pixel (2 ; 8 pour les copies tournées), de 2^12 à 2^24 */
! ici icmcbits(ici W, ici H, ici f) { ici b = iclog2((icq)W * H * f); return b < 12 ? 12 : b > 24 ? 24 : b; }
! void ictailles(ici W, ici H, ici NC, ici ver, ici *bb, ici *tb, ici *mb) {
!   icq np = (icq)W * H; ici cap = ver >= 2 ? (icmem ? ICBBITS2 + icmem : icbig ? ICBBITSG : ICBBITS2) : ICBBITS;   /* (v3, essai bigmem) ; (c56) mémoire automatique */
!   *bb = iclog2(np * NC * 8); if (*bb < 14) *bb = 14; if (*bb > cap) *bb = cap;
!   if (ver >= 2 && icmem) *bb = ICBBITS2 + icmem;   /* (c56) version 4 : la taille demandée par le programme, telle quelle */
!   *tb = iclog2(np * 12); if (*tb < 12) *tb = 12; if (*tb > ICTBITS + icmem) *tb = ICTBITS + icmem;
!   *mb = iclog2(np * 2); if (*mb < 10) *mb = 10; if (*mb > ICMTB + icmem) *mb = ICMTB + icmem;
! }
! icq ictaille(ici W, ici H, ici NC) {
!   icq t = sizeof(struct icetat) + 64 + (icq)W * H * (NC + 1) + 128; ici bb, tb, mb;
!   ictailles(W, H, NC, 2, &bb, &tb, &mb);
!   t += ((icq)1 << bb) * 64 + ((icq)1 << tb) * 4 + (icq)ICNPMAX * 4 * 32 * 512 * 2 + (icq)ICNPMAX * 4 * 16 * 512 + ((icq)1 << mb) * 4 + (icq)ICNPMAX * 4 * 16 * 512 + (icq)ICNPMAX * 4 * 48 * 512 + 3 * ICNPMAX * 64;   /* (c72) une ligne de plus par prédicteur dans chacun des 3 jeux ; (c56) 3e jeu : 48 cas ; blocs : 1er et 2e jeux doublés */
!   t += (icq)3 * (W > H ? W : H) * NC * ICNPMAX + (icq)3 * (W > H ? W : H) * NC * 2;   /* (c64) */
!   t += (icq)(ICNIN * 2 + 4) * (NC * 8 * 8 * 3 + NC * 8 * 8 + NC * 256 + NC * ICNPMAX + NC * 64 + NC * 8 * 16 + NC * 32 * 8 + NC * 32 * 4 + NC * 512 + NC * 256 * 3 + NC * 512 + NC * 1024 + NC * ICNPMAX * 4 + NC * 64 + NC * 16) + 64 * 24;   /* grands mélangeurs (poids de 16 bits) */
!   t += (ICNMX + 3) * 4 * (NC * 8 * 3 + NC * 16 * 8 + NC * 256) + 4 * (NC * 8 * 3 + NC * 16 * 8 + NC * 256) + 64 * 6 + 15 * 4 * 512 + 4 * 512;
!   t += 4 * 33 * (65536 * 2) + 128;
!   t += 4 * 33 * (4 * 512) + 64;   /* (essai apmx2) */
!   t += 4 * 33 * (5 * 16 * 2 * 4 * 8 + 32) + 64;   /* (essai apmm) */
!   t += 4 * 33 * (NC * 256 + NC * 8 * 16 * 32 + 2 * 81 * 4 + ICNCTX * 4 * 8 * 31) + 64;
!   t += (icq)ICNCTX * 4 * 256 * 4 + 64;   /* (essai etat) */
!   t += (icq)sizeof(struct icnn) + 64;   /* (c61) le réseau */
!   t += (icq)W * H * 6 + 128;   /* (c63, nnerr) */
!   t += (icq)W * H * NC * 2 + 64;   /* (c66) la 2e vue */
!   t += (icq)ICNMX * 4 * NC * 8 + 64;   /* (essai mcskip) */
!   t += 9 * 4 * (NC * 16 * 8) + 4 * (NC * 16 * 8) + 128;   /* (essai apmmix, nnmix, apmmixq) */
!   t += 4 * 33 * (4 * 8 * 32) + 64;   /* (essai nnmix) */
!   t += (ICNMX + 3) * 4 * (NC * 8 * 3 * 3) + 4 * (NC * 8 * 3 * 3) + 128;   /* (essai nnmf) */
!   t += (icq)(ICNMX + 3 + 1) * 4 * NC * 8192 + (ICNMX + 2) * 4 * NC * 8 + 64 * 64;
!   t += ((icq)1 << icmcbits(W, H, 2)) * 4 * 3 + ((icq)1 << icmcbits(W, H, 8)) * 4 + 64 * 4;   /* (c59) les 4 tables des correspondances */
!   return t + 64 * 40;
! }
! /* une part de la mémoire de travail (multiple de 64 octets) */
! char *icprend(char **p, icq n) { char *r = *p; *p += (n + 63) & ~(icq)63; return r; }
! /* prépare tout ; renvoie 0 si la mémoire ne suffit pas */
! ici icprepare(struct icetat *e, char *mem, icq taille, ici W, ici H, ici NC, icb *px, ici ver) {
!   char *p = mem, *fin = mem + taille; icq i, n;
!   ici k, q, m;
!   e->W = W; e->H = H; e->NC = NC; e->upx = px;
!   e->hshl = 65000;   /* (c57) iclrs le change pour l'esclave du duo */
!   e->nols = 6; e->transp = 0; e->ver = ver; e->nctx = ver >= 2 ? ICNCTX2 : ICNCTX; e->nmx = ver >= 2 ? ICNMX : 4;
!   e->near = 0; e->vue2 = 0; e->rl = 0; e->hpa = 1; e->md2 = e->md1 = e->md3 = 0; e->gt = 0; e->gd = 0; e->aide = 0; e->ofil = 0; e->pool = 0; e->ninp = 0; e->ncan = 0; e->canvu = 0; e->nbit = 0; e->amode = 0; e->aetat = 0; e->alig = 0; e->arev = 0; e->aforce = 0;
!   e->atH = 0; e->anH = 0; e->atM = 0; e->anM = 0; e->tsuivi = 0; e->tcl = 0; e->ncl = 0; e->attendu = 0; e->nnl = 0; e->nnin = 0; e->nnon = 0; e->apx_tout = 0;   /* (essai apmx2) */
!   /* ordre de codage : A d'abord (s'il y en a), puis G (ou le gris), R, B ; en mémoire : (gris | R, G, B), puis A */
!   e->kA = (NC == 4 || NC == 2) ? 0 : -1; e->kG = e->kA >= 0 ? 1 : 0;
!   if (NC == 1) { e->ord[0] = 0; } else if (NC == 2) { e->ord[0] = 1; e->ord[1] = 0; }
!   else if (NC == 3) { e->ord[0] = 1; e->ord[1] = 0; e->ord[2] = 2; } else { e->ord[0] = 3; e->ord[1] = 1; e->ord[2] = 0; e->ord[3] = 2; }
!   ictables(e);
!   ictailles(W, H, NC, ver, &e->bbits, &e->tbits, &e->mtb);
!   e->BK = (icbucket *)icprend(&p, ((icq)1 << e->bbits) * (icq)sizeof(icbucket)); e->T = (icslot *)icprend(&p, ((icq)1 << e->tbits) * (icq)sizeof(icslot));
!   e->rmA = (ich *)icprend(&p, (icq)ICNPMAX * 4 * 64 * 256 * 2 + ICNPMAX * 64); e->rmB = (ich *)icprend(&p, (icq)ICNPMAX * 4 * 32 * 256 * 2 + ICNPMAX * 64);   /* (c56, blocs) */ e->rmC = (ich *)icprend(&p, (icq)ICNPMAX * 4 * 48 * 256 * 2 + ICNPMAX * 64);   /* (c72) + une ligne par prédicteur */   /* (c56) 48 cas */
!   e->MT2 = (icw *)icprend(&p, ((icq)1 << e->mtb) * 4);
!   e->mcb = icmcbits(W, H, 2); e->mrb = icmcbits(W, H, 8);   /* (c59) */
!   e->MT1 = (icw *)icprend(&p, ((icq)1 << e->mcb) * 4); e->MT3 = (icw *)icprend(&p, ((icq)1 << e->mcb) * 4);
!   e->MT4 = (icw *)icprend(&p, ((icq)1 << e->mcb) * 4); e->MTR = (icw *)icprend(&p, ((icq)1 << e->mrb) * 4);
!   e->pxv = (short *)icprend(&p, (icq)W * H * NC * 2);   /* (c66) */
!   e->perr = (icb *)icprend(&p, (icq)3 * W * NC * ICNPMAX); e->ploss = (ich *)icprend(&p, (icq)3 * W * NC * 2);
!   e->pflag = (icb *)icprend(&p, (icq)W * H); e->px = (icb *)icprend(&p, (icq)W * H * NC);
!   if (p > fin) return 0;
!   /* zéro partout (la mémoire vient du programme, mais par sûreté) */
!   n = ((icq)1 << e->bbits) * 16; for (i = 0; i < n; i++) ((icw *)e->BK)[i] = 0;
!   n = (icq)1 << e->tbits; for (i = 0; i < n; i++) ((icw *)e->T)[i] = 0;
!   n = (icq)ICNPMAX * 4 * 64 * 256 + ICNPMAX * 32; for (i = 0; i < n; i++) e->rmA[i] = 0;
!   n = (icq)ICNPMAX * 4 * 32 * 256 + ICNPMAX * 32; for (i = 0; i < n; i++) e->rmB[i] = 0;
!   n = (icq)ICNPMAX * 4 * 48 * 256 + ICNPMAX * 32; for (i = 0; i < n; i++) e->rmC[i] = 0;
!   n = (icq)1 << e->mtb; for (i = 0; i < n; i++) e->MT2[i] = 0;
!   n = (icq)1 << e->mcb; for (i = 0; i < n; i++) { e->MT1[i] = 0; e->MT3[i] = 0; e->MT4[i] = 0; }   /* (c59) */
!   n = (icq)1 << e->mrb; for (i = 0; i < n; i++) e->MTR[i] = 0;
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
!     icmixer16_part(&p, &e->mx[8], ICNIN, NC * 512, 64);
!     icmixer16_part(&p, &e->mx[9], ICNIN, NC * 256, 64);
!     icmixer16_part(&p, &e->mx[10], ICNIN, NC * 256, 64);
!     icmixer16_part(&p, &e->mx[11], ICNIN, NC * 256, 64);
!     icmixer16_part(&p, &e->mx[12], ICNIN, NC * 512, 64);
!     icmixer16_part(&p, &e->mx[13], ICNIN, NC * 1024, 64);
!     icmixer16_part(&p, &e->mx[14], ICNIN, NC * ICNPMAX * 4, 64);
!     icmixer16_part(&p, &e->mx[15], ICNIN, NC * 64, 64); icmixer16_part(&p, &e->mx[16], ICNIN, NC * 16, 64);   /* (v3, essai pos2) */
!     icmixer_part(&p, &e->mf, ICNMX + 3, NC * 8 * 3 * 4, FSH, 1 << 12);
!     icmixer_part(&p, &e->mf2, ICNMX + 3, NC * 16 * 8, FSH, 1 << 12);
!     icmixer_part(&p, &e->mf3, ICNMX + 3, NC * 256, FSH, 1 << 12);
!   } else icmixer_part(&p, &e->mf, 7, NC * 8 * 3 * 4, 15, 1 << 13);
!   icmixer_part(&p, &e->mfl, 15, 2 * 64 * 4, FLSH, 1 << 14);
!   for (m = 0; m < e->nmx; m++) icmixer_part(&p, &e->mm[m], ICNMX + 3, e->mx[m].nsets, MIDSH, MIDW0);
!   icmixer_part(&p, &e->mc, 2 * ICNMX + 1, NC * 8, MIDSH, MIDW1); { ici s9, q9; for (s9 = 0; s9 < NC * 8; s9++) for (q9 = ICNMX + 1; q9 < 2 * ICNMX + 1; q9++) e->mc.w[s9 * e->mc.n + q9] = 0; }   /* (essai mcskip) */
!   icmixer_part(&p, &e->ma, 9, NC * 16 * 8, APMXSH, 65536 / 8);   /* (essai apmmix, nnmix : 9 entrées) */
!   icapm_part(e, &p, &e->a10, 4 * 8 * 32);   /* (essai nnmix) */
!   icapm_part(e, &p, &e->a1, NC * 256); icapm_part(e, &p, &e->a2, NC * 8 * 16 * 32); icapm_part(e, &p, &e->afl, 2 * 81 * 4); icapm_part(e, &p, &e->a5, 65536); icapm_part(e, &p, &e->a6, 65536); icapm_part(e, &p, &e->a9, 4 * 512); icapm_part(e, &p, &e->a7, (5 * 16 * 2 * 4 * 8 + 32)); icapm_part(e, &p, &e->acal, ICNCTX * 4 * 8 * 31);
!   e->smst = (ici *)icprend(&p, (icq)ICNCTX * 4 * 256 * 4);   /* (essai etat) */
!   e->nnmem = icprend(&p, (icq)sizeof(struct icnn));   /* (c61) */
!   e->nnm = (short *)icprend(&p, (icq)W * H * 3 * 2);   /* (c63, nnerr) */
!   if (p > fin) return 0;
!   { ici i, s; for (i = 0; i < 1024; i++) e->SMR[i] = 131072 / (2 * i + 3);
!     for (i = 0; i < ICNCTX * 4; i++) for (s = 0; s < 256; s++) { ici n0 = ICNEX[s][2], n1 = ICNEX[s][3], p16 = (ici)((((icq)(2 * n1 + 1)) << 16) / (2 * (n0 + n1) + 2)); if (p16 > 65535) p16 = 65535; e->smst[i * 256 + s] = p16 << 6; } }
!   if (ver >= 3) {   /* (c55) zones mortes (essais zm, zm2) */
!     for (m = 0; m < e->nmx; m++) e->mx[m].zm = 896;
!     for (m = 0; m < e->nmx; m++) e->mm[m].zm = 96;
!     e->mf.zm = 96; e->mf2.zm = 96; e->mf3.zm = 96; e->mc.zm = 96; e->mfl.zm = 96;
!   }
!   for (m = 0; m < ICNLM; m++) for (k = 0; k < 4; k++) for (q = 0; q < ICNLN; q++) e->nlw[m][k][q] = 0;
!   { char *z = (char *)e->ols; icq zi; for (zi = 0; zi < (icq)sizeof(e->ols); zi++) z[zi] = 0; }
!   { ici i, c; for (c = 0; c < 4; c++) { for (i = 0; i < 16; i++) { e->bsx[c][i] = 0; e->bsy[c][i] = 0; } e->bmx[c] = 0; e->bmy[c] = 0; } }   /* (c56, blocs) */
!   e->mlen = 0; e->mact = 0; e->runW = 0; e->mpos = 0;
!   e->m1h = e->m3h = e->m4h = 0; e->m1pos = e->m3pos = 0; e->m4pos = e->m6pos = -1; e->m1len = e->m1act = e->m3len = e->m3act = 0; e->m4q = 15;   /* (c59) */
!   e->m6o = e->m6len = e->m6act = 0;
!   { ici a, b2, c2, d2; for (a = 0; a < 5; a++) for (b2 = 0; b2 < 16; b2++) for (c2 = 0; c2 < 4; c2++) for (d2 = 0; d2 < 8; d2++) { e->mcs[a][b2][c2][d2].p = 32768; e->mcs[a][b2][c2][d2].n = 0; e->mcs[a][b2][c2][d2].c = 0; } }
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
!   if (maxout < 2) return -1;
!   out[0] = (icb)(e->ver | e->tr << 4); out[1] = (icb)(e->prof | e->msk << 1 | (e->ver >= 4 ? (icmem & 1) : icbig) << 3 | e->lrs << 4 | e->ext << 5 | (e->ver >= 4 ? (icmem >> 1) : 0) << 6);   /* (c56) code mémoire */   /* (c54) bit 5 : Extrême */ e->nout = 2;            /* version du codage, façon de coder les couleurs */
!   if (e->ver >= 12) { if (maxout < 3) return -1; e->nols = 8; out[2] = (icb)((e->nnon & 1) | 2 | (e->transp >= 1) << 2 | (e->transp == 2) << 3 | (e->vue2 & 1) << 4 | (e->rl & 1) << 5 | (e->hpa == 4) << 6);   /* (c66) bit 4 : la 2e vue ; (c67) bit 5 : les longues répétitions ; (c68) bit 6 : l'a priori 4 */ e->nout = 3; }   /* (c64) ; (c65) bit 3 : quart de tour */   /* (c62) flux 12, 13 : l'octet des options (bit 0 : réseau) */
!   { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->px[i * e->NC + k] = e->upx[ICOI(e, i) * e->NC + e->ord[k]]; }
!   if ((e->tr & 8) && e->NC >= 3) { icq i, np = (icq)e->W * e->H; ici g = e->kG, c2, o, d;
!     if (maxout < e->nout + 2) return -1;
!     for (c2 = 0; c2 < 2; c2++) {   /* (v3, essai off) le décalage de chaque différence */
!       icq Hd[256], bc = -1, cc;
!       for (d = 0; d < 256; d++) Hd[d] = 0;
!       for (i = 0; i < np; i++) { icb *q = e->px + i * e->NC + g; Hd[(q[0] - q[1 + c2]) & 255]++; }
!       e->off[c2] = 128;
!       for (o = 0; o < 257; o++) { ici oo = o == 0 ? 128 : o - 1; cc = 0;
!         for (d = 0; d < 256; d++) { icq m = Hd[d] < Hd[(d + 1) & 255] ? Hd[d] : Hd[(d + 1) & 255]; ici bb = (d + oo) & 255;
!           cc += m * (bb == 255 ? OFFW : (icq)1 << __builtin_ctz((unsigned)(bb + 1))); }
!         if (bc < 0 || cc < bc) { bc = cc; e->off[c2] = oo; } }
!     }
!     for (i = 0; i < np; i++) { icb *q = e->px + i * e->NC + g; ici G = q[0];
!       q[1] = (icb)(G - q[1] + e->off[0]); q[2] = (icb)(G - q[2] + e->off[1]); }
!     out[e->nout] = (icb)e->off[0]; out[e->nout + 1] = (icb)e->off[1]; e->nout += 2; }   /* (c62) après l'octet d'options s'il y en a un */
!   if (e->gd && e->near) icviser(e);   /* (v12.7) dégradés préservés */
!   if (e->nnon) { e->nnl = e->nnmem; icnn_init((struct icnn *)e->nnl, e->ver); { icq z9, n9 = (icq)e->W * e->H * 3; for (z9 = 0; z9 < n9; z9++) e->nnm[z9] = 0; }   /* (c63, nnerr) */ }   /* (c61) le réseau ; (c62) quand il est voulu */
!   if (e->pool && e->pool->pv.mode) __atomic_store_n(&e->pool->pv.etat, 1, __ATOMIC_RELEASE);   /* (c73) les pixels sont prêts : le fil de préparation part */
!   for (y = 0; y < e->H; y++) {
!     if (e->nout > maxout) return -1;
!     if (e->stop && *e->stop) return -2;
!     if (e->duo && e->err) return -1;      /* (c57) duo : l'autre codage a échoué (bloc commun : fin) */
!     icaide_avant(e, y);                   /* (v12.5) */
!     if (e->pool) { icpar_fixer(e); if (e->avx2) icligne_par2(e, y); else icligne_par(e, y); }   /* (v3, essai par) */
!     else if (e->avx2) icligne2(e, y); else icligne(e, y);
!     icaide_apres(e, y);
!     if (e->prog) __atomic_store_n(e->prog, (icq)y + 1, __ATOMIC_RELAXED);
!     if (!e->err && e->nout <= maxout) icpublier(e, e->nout);
!   }
!   for (x = 0; x < 4; x++) { if (e->nout < maxout) out[e->nout] = (icb)(e->x1 >> 24); else e->err = 1; e->nout++; e->x1 <<= 8; }
!   if (e->near && !e->err) { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->upx[ICOI(e, i) * e->NC + e->ord[k]] = e->px[i * e->NC + k]; }   /* (v12.4) l'image refaite */
!   return e->err ? -1 : e->nout;
! }
! /* (v11.4) le codage, et sa fin publiée pour le suivi */
! icq iccompresse(struct icetat *e, icb *out, icq maxout) {
!   icq r = iccompresse1(e, out, maxout);
!   icpublier(e, r > 0 ? -1 - r : ICECHEC);
!   return r;
! }
! /* (v3, essai lrsel) la vitesse d'apprentissage des grands mélangeurs, selon e->lrs */
! void iclrs(struct icetat *e) { ici m, ml = e->duo && e->drole; for (m = 0; m < ICNMX; m++) { e->mx[m].lr = e->lrs ? (ml ? MIXLR2B : MIXLR2) : (ml ? MIXLRB : MIXLR); e->mx[m].boa = e->lrs ? BOA2 : BOA; } e->hshl = ml ? HSHB : 65000; }   /* (c57) l'esclave du duo : mlh */
! /* décompresse dans e->px : renvoie 1, ou 0 si les données ne sont pas d'une version connue */
! ici icdecompresse(struct icetat *e, const icb *in, icq nin) {
!   ici x, y;
!   e->dec = 1; e->in = in; e->nin = nin; e->pin = 1; e->nvu = ICTOUT;
!   if (e->pub) { e->pin = (((e->tr & 8) && e->NC >= 3) ? 7 : 5) + (e->ver >= 12); e->nvu = 0; icsuivre(e); e->pin = 1; nin = e->nin; }   /* (v11.4) suivi : au moins 5 octets, ou la fin */
!   if (nin < (e->ver >= 12 ? 7 : 6) || (in[0] & 15) != e->ver) return 0;
!   e->prof = in[1] & 1; e->msk = (in[1] >> 1) & 3; e->pskip = PSKM(e->msk); e->lrs = (in[1] >> 4) & 1; iclrs(e); e->ext = e->ver >= 3 ? (in[1] >> 5) & 1 : 0; e->pin = 2;   /* (c54) */ if (e->ver >= 12) e->pin = 3;   /* (c62) l'octet des options */
!   if (e->duo && e->drole) e->ext = !e->ext;   /* (c57) duo : l'esclave prend le réglage Extrême inverse */
!   e->nnon = e->ver >= 12 ? in[2] & 1 : e->ver >= NNVER && e->ext && e->NC == 3;
!   e->nols = (e->ver >= 12 && (in[2] & 2)) ? 8 : 6; if (e->ver >= 12 && ((in[2] & 0x80) || ((in[2] & 8) && !(in[2] & 4)))) return 0;   /* (c65) options inconnues : refusé ; (c67) le bit 5 est connu ; (c68) le bit 6 aussi */
!   e->vue2 = e->ver >= 12 ? (in[2] >> 4) & 1 : 0; if (e->vue2 && e->NC < 3) return 0;   /* (c66) la 2e vue */
!   e->rl = e->ver >= 12 ? (in[2] >> 5) & 1 : 0;   /* (c67) les longues répétitions */
!   e->hpa = (e->ver >= 12 && ((in[2] >> 6) & 1)) ? 4 : 1;   /* (c68) l'a priori des histogrammes */
!   if ((e->ver >= 12 && ((in[2] >> 2) & 1) ? 1 + ((in[2] >> 3) & 1) : 0) != e->transp) return 0;
!   if (e->pool) { struct icpool *P = e->pool;   /* (c78) le pari : pas en duo, pas avec le réseau (son entrée et son apprentissage suivent le bit), ni sans le report, ni avec les deux cas */
!     P->pok = !e->duo && !e->nnon && !P->sansla && !P->deux && P->ng > 1 && P->pmode != 1;
!     P->aok = P->nha && !e->duo && !e->nnon; P->aon = P->aok && P->hmode != 1; P->dph = P->dok && !e->duo && !e->nnon && e->NC >= 2;   /* (c79) les aides de préparation : pas avec le réseau */
!     if (P->partr || P->pok) icpar_parts(e); }   /* (c75) ; (c77) sur demande seulement ; (c78) avec le pari, la part du fil principal passe au groupe 1 : c'est lui qui freinerait */   /* (c64) ; (c65) quart de tour */   /* (c62) 12, 13 : l'octet d'options ; 10, 11 : réseau si Extrême */
!   if (e->duo && e->drole) e->nnon = 0;   /* (c62) jamais dans l'esclave */
!   if ((e->tr & 8) && e->NC >= 3) { if (nin < e->pin + 6) return 0; e->off[0] = in[e->pin]; e->off[1] = in[e->pin + 1]; e->pin += 2; }
!   if (e->nnon) { e->nnl = e->nnmem; icnn_init((struct icnn *)e->nnl, e->ver); { icq z9, n9 = (icq)e->W * e->H * 3; for (z9 = 0; z9 < n9; z9++) e->nnm[z9] = 0; }   /* (c63, nnerr) */ }   /* (c61) le réseau ; (c62) selon le flux */
!   for (x = 0; x < 4; x++) { if (e->pin >= e->nvu) icsuivre(e); e->x = (e->x << 8) | (e->pin < e->nin ? in[e->pin] : 0); e->pin++; }
!   for (y = 0; y < e->H; y++) {
!     if (e->stop && *e->stop) return -2;
!     if (e->err) return 0;                        /* (v11.4) suivi : le codage a échoué */
!     icaide_avant(e, y);                   /* (v12.5) */
!     if (e->pool) { icpar_fixer(e); if (e->avx2) icligne_par2(e, y); else icligne_par(e, y); }   /* (v3, essai par) */
!     else if (e->avx2) icligne2(e, y); else icligne(e, y);
!     icaide_apres(e, y);
!     if (e->prog) __atomic_store_n(e->prog, (icq)y + 1, __ATOMIC_RELAXED);
!   }
!   if ((e->tr & 8) && e->NC >= 3) { icq i, np = (icq)e->W * e->H; ici g = e->kG; for (i = 0; i < np; i++) { icb *q = e->px + i * e->NC + g; ici G = q[0];
!     q[1] = (icb)(G - q[1] + e->off[0]); q[2] = (icb)(G - q[2] + e->off[1]); } }
!   { icq i, np = (icq)e->W * e->H; ici k; for (i = 0; i < np; i++) for (k = 0; k < e->NC; k++) e->upx[ICOI(e, i) * e->NC + e->ord[k]] = e->px[i * e->NC + k]; }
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
!   return ((in[0] & 15) >= 1 && (in[0] & 15) <= 15) && ((in[0] >> 4) & 7) <= 5 ? in[0] & 15 : 0;   /* (c56) version 4 ; (c57) 5 = duo ; (c59) 6, 7 = duo */
! }
! /* les opérations */
! {
!   icq *b = (icq *)p_b;
!   struct icetat *e; struct icaide *ctl = 0;
!   v_r = -1;
!   switch (v_op) {
!     case 0: icbig = (ici)((b[4] >> 29) & 1); icmem = (ici)((b[4] >> 32) & 7); v_r = ictaille((ici)b[2], (ici)b[3], (ici)(b[4] & 255)); break;   /* taille de la mémoire de travail */
!     case 1: case 2: {
!       char *mem = (char *)(((icq)b[0] + 63) & ~(icq)63);
!       e = (struct icetat *)mem; mem += (sizeof(struct icetat) + 63) & ~(icq)63;
!       if (b[2] < 1 || b[3] < 1 || (b[4] & 255) < 1 || (b[4] & 255) > 4 || b[4] < 0) break;
!       { icq nq = (b[4] >> 8) & 255, fa = (b[4] >> 16) & 15, fv = (b[4] >> 20) & 1;   /* (v12.4) N : 0, 1, 2 ou 4 (codage) ; (v12.6) V : op 2 */
!         if (((b[4] >> 35) & ~(icq)510) != 0 || (((b[4] >> 39) & 1) && nq != 0) || (((b[4] >> 40) & 1) && !((b[4] >> 39) & 1)) || (((b[4] >> 31) & 1) && (v_op != 1 || nq != 0)) || (((b[4] >> 22) & 15) && (v_op != 1 || nq != 0 || (b[4] & 255) < 3)) || ((b[4] >> 22) & 7) > 5 || fa > 4 || (fv && (v_op != 2 || !b[12])) || (nq != 0 && (v_op != 1 || (nq != 1 && nq != 2 && nq != 4 && nq != 8 && nq != 16 && nq != 32)))) break;
!         if (((b[4] >> 21) & 1) && (v_op != 1 || nq == 0)) break;   /* (v12.7) G : au codage quasi sans perte seulement */
!         if (fa) ctl = (struct icaide *)(((icq)b[11] + 63) & ~(icq)63); }                                                   /* (v12.5) fil d'aide */
!       if (((b[4] >> 36) & 1) && (!b[12] || ((b[4] >> 20) & 1))) break;   /* (c57) duo : le bloc commun en b[12] (pas avec la relecture de vérification) */
!       if (v_op == 1) { icbig = (ici)((b[4] >> 29) & 1); icmem = (ici)((b[4] >> 32) & 7); if (!icmem && icbig) icmem = 2; }   /* (c56) la version 4 écrit le code mémoire */
!       else { icb v0 = b[7] >= 1 ? ((const icb *)b[6])[0] & 15 : 0, b1 = b[7] >= 2 ? ((const icb *)b[6])[1] : 0;
!         if (v0 >= 4) { icmem = ((b1 >> 3) & 1) | ((b1 >> 6) & 3) << 1; icbig = 0; } else { icmem = 0; icbig = (b1 >> 3) & 1; } }
!       { ici nnv = ((b[4] >> 38) & 1) && (b[4] & 255) == 3 && !((b[4] >> 37) & 1) && !((b[4] >> 8) & 255), nnh = ((b[4] >> 31) & 1) && (b[4] & 255) == 3;   /* (c62) le réseau voulu (jamais dans l'esclave du duo, ni en quasi sans perte) ; celui que dit la version 10 */
!         ici ver = v_op == 1 ? (((b[4] >> 36) & 1) ? 15 : 14) : icversion((const icb *)b[6], b[7], (volatile icq *)b[10], (volatile icq *)b[9]);   /* (c57) 5 = duo ; (c62) 12, 13 : avec l'octet d'options */
!         if (ver == 0 || (ver == 5 || ver == 7 || ver == 9 || ver == 11 || ver == 13 || ver == 15) != (ici)((b[4] >> 36) & 1)) { v_r = 0; break; }   /* (c57) un flux duo se relit en duo, et seulement lui */
!         ici trp64 = ((b[4] >> 39) & 1) ? 1 + (ici)((b[4] >> 40) & 1) : 0;   /* (c64) le sens demandé ; (c65) 2 = quart de tour */
!         if (v_op != 1 && ver >= 12 && b[7] >= 3 && !b[10]) { icb o2 = ((const icb *)b[6])[2]; trp64 = ((o2 >> 2) & 1) ? 1 + ((o2 >> 3) & 1) : 0; }   /* la relecture : le sens écrit dans le flux */
!         if (!icprepare(e, mem, (icq)b[1] - (mem - (char *)b[0]), trp64 ? (ici)b[3] : (ici)b[2], trp64 ? (ici)b[2] : (ici)b[3], (ici)(b[4] & 255), (icb *)b[5], ver)) break;
!         e->transp = trp64;
!         e->tr = v_op == 1 ? (ici)((b[4] >> 22) & 15) : ((const icb *)b[6])[0] >> 4;
!         e->prof = v_op == 1 ? (ici)((b[4] >> 26) & 1) : 0;
!         e->msk = v_op == 1 ? (ici)((b[4] >> 27) & 3) : 0; e->pskip = PSKM(e->msk); e->lrs = v_op == 1 ? (ici)((b[4] >> 30) & 1) : 0; iclrs(e); e->ext = v_op == 1 ? (ici)((b[4] >> 31) & 1) : 0;   /* (c54) */ e->nnon = v_op == 1 ? nnv : 0;   /* (c62) */
!         if (e->NC >= 3) { static const ici PERM[6][3] = {{1, 0, 2}, {1, 2, 0}, {0, 1, 2}, {0, 2, 1}, {2, 1, 0}, {2, 0, 1}}; ici o = e->tr & 7, g = e->kG;
!           if (o > 5) o = 0; e->ord[g] = PERM[o][0]; e->ord[g + 1] = PERM[o][1]; e->ord[g + 2] = PERM[o][2]; }
!         if (v_op == 1) { e->near = (ici)((b[4] >> 8) & 255); e->vue2 = e->near == 0 && e->NC >= 3 && !((b[4] >> 41) & 1);   /* (c66) */ e->rl = e->ver >= 12 && e->near == 0 && !((b[4] >> 42) & 1);   /* (c67) sans perte seulement (comme la 2e vue) ; bit 42 : sans */ e->hpa = (e->ver >= 12 && e->near == 0 && !((b[4] >> 43) & 1)) ? 4 : 1;   /* (c68) sans perte seulement ; bit 43 : sans */ e->gt = e->near <= 1 ? 0 : e->near == 2 ? 1 : e->near == 4 ? 2 : 3; e->gd = (ici)((b[4] >> 21) & 1); }
!         if ((b[4] >> 20) & 1) e->attendu = (const icb *)b[12]; }   /* (v12.6) */
!       e->prog = (icq *)b[8]; e->stop = (volatile icq *)b[9]; e->pub = (volatile icq *)b[10]; e->nvu = ICTOUT;
!       e->duo = 0;
!       if ((b[4] >> 36) & 1) { ici i; e->duo = (void *)(((icq)b[12] + 63) & ~(icq)63); e->drole = (ici)((b[4] >> 37) & 1); e->dt = 0; e->dctx = 0;   /* (c57) */
!         e->dwa = 0; e->dwv = 0; e->dlg = 0; e->dt0 = ictemps();   /* (bêta 10.6) les attentes du maître */
!         e->gwp = 0; e->gwo = 0; e->gwa = 0; e->dgt = 0; e->dgn = 0; e->dgp = 0; e->dgo = 0; e->dga = 0; e->dwp = 0; e->dwo = 0; e->dlast = 0;   /* (bêta 10.8) */
!         e->dlga = 0; e->dlgv = 0; e->dts = 0; { icq s9 = *(volatile icq *)((char *)e->duo + 8); e->dspin = (s9 > 0 && s9 <= ((icq)1 << 24)) ? s9 : 0; }   /* (bêta 10.7) l'attente active demandée par le programme */
!         for (i = 0; i < 33 * 16; i++) { e->dw[i * 3] = 1 << 23; e->dw[i * 3 + 1] = 1 << 23; e->dw[i * 3 + 2] = 0; }
!         iclrs(e); }   /* (c57) l'esclave : mlh (au relu, icdecompresse le refait après l'en-tête) */
!       e->avx2 = icavx2();
!       if (ctl && ((b[4] >> 16) & 15) == 4) {   /* (v3, essai olsfil) le fil d'aide fait les moindres carrés */
!         ctl->e = e; ctl->mode = 2; ctl->ojob = 0; ctl->ofait = 0; ctl->tols = 0; ctl->pre = 0; ctl->ofait2 = 0; ctl->tols2 = 0; ctl->nfo = 1 + (ici)((b[14] >> 25) & 1); e->ofil = ctl; e->ojob = 0; e->ojobk[0] = e->ojobk[1] = e->ojobk[2] = e->ojobk[3] = 0;
!         __atomic_store_n(&ctl->pret, 1, __ATOMIC_RELEASE);
!       } else if (ctl) {   /* (v12.5) le fil d'aide peut commencer ((v12.6) aussi pour le codage quasi sans perte) */
!         { ctl->e = e; e->aide = ctl; e->aforce = (ici)((b[4] >> 16) & 15) - 1; __atomic_store_n(&ctl->pret, 1, __ATOMIC_RELEASE); }
!       }
!       if (b[13] && b[14] >= 1 && (e->ver < 2 || e->near || e->aide)) { struct icpool *P0 = (struct icpool *)(((icq)b[13] + 63) & ~(icq)63); P0->ng = 0; P0->pv.mode = 0; __atomic_store_n(&P0->pret, 2, __ATOMIC_RELEASE); }   /* (v3, essai par) réserve inutile : ses fils s'arrêtent */
!       else if (b[13] && b[14] >= 1) {   /* (v3, essai par) la réserve de fils */
!         struct icpool *P = (struct icpool *)(((icq)b[13] + 63) & ~(icq)63); ici g, ng = (b[14] & 255) > ICGMAX ? ICGMAX : (ici)(b[14] & 255), pp = (b[14] >> 8) & 255 ? (ici)((b[14] >> 8) & 255) - 1 : ICPARP;
!         if (ng < 1) ng = 1;
!         { ici seuil = e->ofil ? 5 : 3;   /* (c73) compression sans perte, pas en duo, sans le réseau : le dernier fil prépare d'avance, s'il y a assez de fils pour que cela
!                                           vaille mieux qu'un fil de plus pour partager les bits (5 avec un fil des moindres carrés : la préparation à déplacer pèse environ
!                                           1/18 du travail partagé, et 5 x 4 > 18 ; 3 sans, les moindres carrés sont déplacés aussi) ; b[14] bit 30 : sans ; bit 31 : toujours (essais) */
!           ici av = v_op == 1 && !e->near && !e->duo && !e->nnon && !((b[14] >> 30) & 1) && (ng >= seuil || (((b[14] >> 31) & 1) && ng >= 2));
!           P->pv.mode = av; P->pv.etat = 0; P->pv.pris = 0; P->pv.fait = 0; P->pv.arrete = 0; P->pv.tTrav = 0; P->pv.tOls = 0; P->pv.tAtt = 0; P->pvvu = 0; P->tpv = 0; if (av) ng--; }
!         { const ici hm = (ici)((b[14] >> 41) & 3) > 2 ? 1 : (ici)((b[14] >> 41) & 3); ici r9;   /* (c79) relecture : les deux fils les plus proches deviennent des aides de préparation, s'il reste assez de fils pour les bits (chez David 8, 12 et 14 cœurs relisent à la même vitesse) ; 2 : toujours (essais) */
!           P->nha = (v_op == 2 && !e->duo && hm != 1 && (ng >= 12 || (hm == 2 && ng >= 4))) ? 2 : 0; ng -= P->nha;
!           P->an = v_op == 2 && !((b[14] >> 45) & 1); P->ajsp = -1; P->ajtp = -1; P->ajsk = 0; P->ajt2 = 0; P->najS2 = 0; P->najT2 = 0;   /* (c81) les aides d'avance */
!           P->dmode = (ici)((b[14] >> 43) & 3) > 2 ? 1 : (ici)((b[14] >> 43) & 3); P->dok = v_op == 2 && P->dmode != 1; P->dph = 0; P->qa.pi = -1; P->mj.att = 0;   /* (c80) la préparation en deux temps */
!           P->nqa = 0; P->nqp = 0; P->nqe = 0; P->nmj = 0; P->tqa = 0; for (r9 = 0; r9 < 4; r9++) P->qnp[r9] = 0; for (r9 = 0; r9 < 3; r9++) P->tAjk[r9] = 0;
!           P->hmode = hm; P->aok = 0; P->aon = 0; P->hcur = 1; P->pdim = 0; P->ause = 0; P->ajv0 = 0; P->pxvf = 0; P->ajpi = -1; P->najT = 0; P->najV = 0; P->najS = 0; P->tAj = 0; P->pnai = 0;
!           for (r9 = 0; r9 < 12; r9++) { P->xta[r9 / 4][r9 % 4] = 0; P->xtn[r9 / 4][r9 % 4] = 0; }
!           for (r9 = 0; r9 < 2; r9++) { P->pa[r9].jn = 0; P->pa[r9].rn = 0; P->pa[r9].rnT = 0; P->pa[r9].tTrav = 0; P->pa[r9].tols = 0; } }
!         if (ng == 1 || pp > 64) pp = 8;
!         { ici sv = (ici)((b[14] >> 16) & 255); P->spinc = sv ? (icq)(sv - 1) << 10 : 49152; }   /* (c48) b[14] bits 16 à 23 : attente active (x 1024 cycles, + 1) */
!         P->e = e; P->BK = e->BK; P->rmA = e->rmA; P->rmB = e->rmB; P->rmC = e->rmC; P->acal = e->acal; P->pskip = e->pskip; P->bbits = e->bbits; P->prof = e->prof; P->rn = e->mx[0].n; P->W = e->W;
!         for (g = 0; g < ICNMX; g++) P->ws[g] = e->mx[g].ws;
!         P->lay = (ici)((b[14] >> 24) & 1); for (g = 0; g < ICNMX; g++) P->sk[g] = e->mx[g].nsets / e->NC;   /* (c49) poids rangés par groupe */
!         P->xst = (ici)((b[14] >> 26) & 1); P->nopref = (ici)((b[14] >> 27) & 1); P->chr = P->xst || b[15] != 0;   /* (c52) mesures ; sans préchargement */
!         for (g = 0; g < 9; g++) { P->xpar[g] = P->xser[g] = P->xwm[g] = P->xcnt[g] = P->xpk[g] = P->xpm[g] = P->xpa[g] = P->xdl[g] = 0; } for (g = 0; g < ICGMAX; g++) P->xpw[g] = 0; P->typ = 0; P->tpub = P->tdone = 0;
!         P->nnjob = 0; P->ng = ng; P->simd = e->avx2; P->go = 0; P->ncoul = 0; P->gen = 0; P->nprev = 0; P->hgen = 0; P->ncix = -1; P->et[0].seq = 0; P->et[1].seq = 0; P->tAtt = 0; P->tG0 = 0; P->nSolo = 0; P->tPrep = 0; P->tSer = 0; P->tApres = 0; P->tOls = 0; P->pp = pp;
!         P->tpub = 0; P->tdone = 0; P->typ = -1; for (g = 0; g < 9; g++) { P->xpar[g] = 0; P->xser[g] = 0; P->xwm[g] = 0; P->xcnt[g] = 0; }   /* (c50) */
!         for (g = 0; g < 6; g++) P->xq[g] = 0; P->tq9 = 0;
!         for (g = 0; g < 17; g++) P->xsec[g] = 0; for (g = 0; g < 9; g++) P->xat[g] = 0; P->tsec = ictemps();   /* (c70) */
!         for (g = 0; g < 4; g++) P->npk[g] = -1;
!         for (g = 0; g < 1024; g++) { P->tk[g] = 0; P->tg[g] = 0; }
!         P->sansla = (ici)((b[14] >> 32) & 1);   /* (c74) b[14] bit 32 : ni report des poids ni entrées d'avance ; bit 33 : la part du fil principal reste chez lui */
!         P->gsp = 0; P->g0v = 0;
!         P->deux = v_op == 2 && !P->sansla && ((b[14] >> 34) & 1);   /* (c76) relecture : les entrées des deux cas ; (c77) seulement si b[14] bit 34 */
!         P->partr = (ici)((b[14] >> 35) & 1);   /* (c77) relecture : la part du fil principal déplacée seulement si b[14] bit 35 */
!         P->pmode = (ici)((b[14] >> 36) & 7); if (P->pmode > 5) P->pmode = 1; P->amode = (ici)((b[14] >> 39) & 3); if (P->amode > 2 || P->pmode == 1) P->amode = 1; P->pok = 0; P->pcur = 0; P->pses = 0; P->acur = 0; P->avl = 0; P->pess = -1; P->pnav = 0; P->ptc = 0; P->npe = 0; P->npr = 0; for (g = 0; g < 4; g++) { P->pacc[g] = 0; P->pmax[g] = 0; P->pnex[g] = 0; }   /* (c78) le pari (relecture) */
!         P->veutg = !e->duo && pp == 0 && ng >= 3 && !P->sansla && !((b[14] >> 33) & 1);   /* (c75) relecture : décidé après l'en-tête du fichier (icpar_parts) */
!         if (v_op == 1 && P->veutg && !e->nnon) { P->gsp = 1; P->g0v = 1; }   /* (c74) compression : les 20 entrées du fil principal au groupe 1 (le cœur le plus proche de lui ; un peu moins du reste pour ce groupe) */
!         P->cum[0] = 0; for (g = 0; g < ng; g++) P->cum[g + 1] = P->cum[g] + (g == 0 ? pp * 2 : (P->gsp && g == P->gsp) ? 16 - (3 * (ng - 1) + 5) / 10 : 16);
!         for (g = 0; g < ng; g++) { ici i9; P->g[g].jx = 0; P->g[g].avf = 0; P->g[g].jwm = 0; P->g[g].jpf = 0; P->g[g].avn = 0; P->g[g].bi = 0; P->g[g].spv = 0; P->g[g].spn = 0; P->g[g].spr = 0; P->g[g].laf = 0; P->g[g].dfm = 0; P->g[g].dfb = 0; for (i9 = 0; i9 < ICPA; i9++) P->g[g].part[i9] = 0; for (i9 = 0; i9 < ICNMX - ICPA; i9++) P->g[g].part2[i9] = 0;   /* (c74) */
!           P->g[g].nnfait = 0; P->g[g].fait = 0; P->g[g].fait2 = 0; P->g[g].tTrav = 0; P->g[g].tq = 0; P->g[g].tph[0] = P->g[g].tph[1] = P->g[g].tph[2] = P->g[g].tph[3] = P->g[g].tph[4] = 0;   /* (c70) */ P->g[g].cA = (ici)((icq)e->nctx * P->cum[g] / P->cum[ng]); P->g[g].cB = (ici)((icq)e->nctx * P->cum[g + 1] / P->cum[ng]); }
!         e->pool = P; __atomic_store_n(&P->pret, 1, __ATOMIC_RELEASE);
!         if (e->ofil) e->ofil->pre = 1;   /* (c49) le fil des moindres carrés calcule d'avance le pixel suivant */
!       }
!       { icq t0 = ictemps(), *st = (icq *)b[15];   /* (v3, essai par) b[15] : 16 nombres de mesure du temps (ou 0) */
!       if (v_op == 1) v_r = iccompresse(e, (icb *)b[6], b[7]);
!       else v_r = icdecompresse(e, (const icb *)b[6], b[7]);
!       if (e->duo && v_r <= 0) __atomic_store_n(&((struct icduo *)e->duo)->fin, 1, __ATOMIC_RELEASE);   /* (c57) l'autre ne doit pas attendre */
!       if (e->duo && !e->drole) { volatile icq *z9 = (volatile icq *)((char *)e->duo + 152); z9[0] = e->dwa; z9[1] = e->dwv; z9[2] = ictemps() - e->dt0; z9[3] = e->dlg; }   /* (bêta 10.6) les attentes du maître, pour le programme (ClaudeImg2 écrit les siennes en 136, 144 et 184) */
!       if (e->duo && !e->drole) { volatile icq *z8 = (volatile icq *)((char *)e->duo + 72); z8[0] = e->dlga; z8[1] = e->dlgv; }   /* (bêta 10.7) le temps de ses attentes longues (ClaudeImg2 écrit le sien en 88) */
!       if (e->duo && !e->drole) { volatile icq *z7 = (volatile icq *)((char *)e->duo + 16); z7[0] = e->dgt; z7[1] = e->dgn; z7[2] = e->dgp; z7[3] = e->dgo; z7[4] = e->dga; z7[5] = e->dwp; ((volatile icq *)((char *)e->duo + 96))[0] = e->dwo; }   /* (bêta 10.8) ses arrêts */
!       if (e->pool && e->pool->pv.mode) { ici q9 = 0; __atomic_store_n(&e->pool->pv.etat, 2, __ATOMIC_RELEASE); while (!__atomic_load_n(&e->pool->pv.arrete, __ATOMIC_ACQUIRE)) icattente(&q9); }   /* (c73) le fil de préparation a fini avant qu'on rende la main */
!       if (e->pool) icpar_attendre(e->pool, e->pool->go);
!       if (st) {   /* 0 cycles du calcul ; 1 attente du fil principal ; 2 étapes ; 3 étapes solo ; 4 travail des autres fils (somme) ;
!                      5 nombre d'autres fils ; 6 travail du fil principal pour sa part (et les étapes solo) ; 7 couleurs codées ;
!                      (c48) 8 préparation des couleurs ; 9 calcul de chaque bit avant l'envoi ; 10 après l'envoi (2e couche, APM) ;
!                      11 attente des moindres carrés ; 12 travail du fil le plus chargé ; 13 part du fil principal ;
!                      14 travail du fil des moindres carrés */
!         ici g; for (g = 0; g < 16; g++) st[g] = 0;
!         st[0] = ictemps() - t0;
!         if (e->pool) { struct icpool *P = e->pool; st[1] = P->tAtt; st[2] = P->go; st[3] = P->nSolo; for (g = 1; g < P->ng; g++) st[4] += P->g[g].tTrav; st[5] = P->ng - 1; st[6] = P->tG0; st[7] = P->ncoul;
!           st[8] = P->tPrep; st[9] = P->tSer; st[10] = P->tApres; st[11] = P->tOls; st[13] = P->pp; if (e->ofil) { st[14] = e->ofil->tols; st[15] = e->ofil->tols2; }
!           if ((b[14] >> 26) & 1) for (g = 0; g < 9; g++) { st[16 + g] = P->xpar[g]; st[25 + g] = P->xser[g]; st[34 + g] = P->xwm[g]; st[43 + g] = P->xcnt[g]; }   /* (c50) bit par bit */
!           if (((b[14] >> 26) & 1) && ((b[14] >> 28) & 1)) {   /* (c52) b[15] à 128 nombres : l'échange entre cœurs */
!             for (g = 0; g < 9; g++) { st[52 + g] = P->xpk[g]; st[61 + g] = P->xdl[g]; st[70 + g] = P->xpm[g]; st[79 + g] = P->xpa[g]; }
!             for (g = 1; g < P->ng && g <= 16; g++) st[88 + g - 1] = P->xpw[g];
!           } for (g = 1; g < P->ng; g++) if (P->g[g].tTrav > st[12]) st[12] = P->g[g].tTrav;
!           if (((b[14] >> 26) & 1) && ((b[14] >> 29) & 1)) {   /* (c70) b[15] à 192 nombres : 104 à 120 la préparation partie par partie (0 début du pixel, 1 à 13 la couleur, 14 ses mises à jour,
!                                                                15 fin du pixel, 16 pixels égaux à W ou N) ; 121 à 129 l'attente du principal par étape ; 130 à 134 le travail des autres phase par
!                                                                phase (somme) ; 135 à 139 celui du plus chargé */
!             ici gm = 1, i; for (g = 104; g < 192; g++) st[g] = 0;
!             for (i = 0; i < 17; i++) st[104 + i] = P->xsec[i]; for (i = 0; i < 9; i++) st[121 + i] = P->xat[i];
!             for (g = 1; g < P->ng; g++) { for (i = 0; i < 5; i++) st[130 + i] += P->g[g].tph[i]; if (P->g[g].tTrav > P->g[gm].tTrav) gm = g; }
!             if (P->ng > 1) for (i = 0; i < 5; i++) st[135 + i] = P->g[gm].tph[i];
!             st[157] = P->pok; st[158] = P->npe; st[159] = P->npr; st[160] = P->pnex[0]; st[161] = P->pnex[1]; st[162] = P->pnex[2]; st[163] = P->pnex[3]; st[164] = P->pcur; st[165] = P->pnav; st[166] = P->acur;   /* (c78) le pari : possible, étapes parties, perdues, tranches par réglage, réglage gardé à la fin ; l'avance locale : tranches avec, réglage gardé ; st[149], st[150] : étapes de groupe où l'avance a servi, où elle a été défaite */
!             st[140] = P->pv.mode; st[141] = P->pv.tTrav; st[142] = P->pv.tOls; st[143] = P->pv.tAtt; st[144] = P->tpv; st[145] = P->pv.fait; st[146] = P->gsp; st[147] = !P->sansla; st[148] = P->deux; for (g = 0; g < 6; g++) st[151 + g] = P->xq[g]; 
!             st[167] = P->nha; st[168] = P->najT; st[169] = P->najV; st[170] = P->najS; st[171] = P->tAj; st[172] = P->pa[0].tTrav; st[173] = P->pa[1].tTrav; st[174] = P->pnai; st[175] = P->hcur; st[192] = P->dph; st[193] = P->nqa; st[194] = P->nqp; st[195] = P->nqe; st[196] = P->tqa; st[197] = P->tAjk[0]; st[198] = P->tAjk[1]; st[199] = P->tAjk[2]; st[200] = P->an; st[201] = P->najS2; st[202] = P->najT2;   /* (c79) les aides de préparation : fils, résultats pris (places, 2e vue, filtres), attente du fil principal, travail des deux aides, tranches en service, réglage gardé */
!             for (g = 0; g < 4; g++) { st[176 + g] = P->xta[0][g]; st[184 + g] = P->xtn[0][g]; } for (g = 0; g < 2; g++) { st[180 + g] = P->xta[1][g]; st[188 + g] = P->xtn[1][g]; st[182 + g] = P->xta[2][g]; st[190 + g] = P->xtn[2][g]; }   /* (c79) le réglage automatique : cycles (176 à 183) et nombre (184 à 191) des tranches d'essai, par réglage : pari sans, 1024, 512, 256 ; avance sans, avec ; aides sans, avec */
!             st[149] = 0; st[150] = 0; for (g = 1; g < P->ng; g++) { st[149] += P->g[g].spn; st[150] += P->g[g].spr; }   /* (c76) étapes de groupe faites avec les entrées des deux cas ; refusées */   /* (c74) le groupe qui a la part du fil principal ; report et entrées d'avance en marche */   /* (c73) la préparation d'avance : en marche, cycles du fil (travail, dont attente des moindres carrés ; attente d'une place), attente du principal, couleurs préparées */
!           } }
!       }
!       if (e->pool) { ici r9, q9 = 0; for (r9 = 0; r9 < e->pool->nha; r9++) while (__atomic_load_n(&e->pool->pa[r9].rn, __ATOMIC_ACQUIRE) != e->pool->pa[r9].jn) icattente(&q9);   /* (c79) */
!         __atomic_store_n(&e->pool->pret, 2, __ATOMIC_RELEASE); e->pool = 0; } }
!       if (e->ofil) { ici q = 0; while (__atomic_load_n(&ctl->ofait, __ATOMIC_ACQUIRE) < e->ojob || (ctl->nfo == 2 && __atomic_load_n(&ctl->ofait2, __ATOMIC_ACQUIRE) < e->ojob)) icattente(&q); e->ofil = 0; }   /* (v3, essai olsfil ; c50 : les deux fils) */
!       if (ctl) __atomic_store_n(&ctl->pret, 2, __ATOMIC_RELEASE);
!     } break;
!     case 3: {   /* (v12.5) le fil d'aide (*b : le bloc d'échange), sur un autre fil */
!       struct icaide *a = (struct icaide *)(((icq)p_b + 63) & ~(icq)63); ici q = 0, role = __atomic_fetch_add(&a->roles, 1, __ATOMIC_ACQ_REL);   /* (c50) rang */
!       while (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 0) icattente(&q);   /* (v3, essai olsfil) */
!       if (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) == 1 && a->mode == 2 && role < a->nfo) icols_boucle(a, role);
!       else if (role > 0) { while (__atomic_load_n(&a->pret, __ATOMIC_ACQUIRE) != 2) icattente(&q); }   /* (c50) fil d'aide de trop : attendre la fin */
!       else if (icavx2()) icaide_boucle2(a); else icaide_boucle1(a);
!       v_r = 0;
!     } break;
!     case 4: v_r = (icq)sizeof(struct icaide) + 64; break;   /* (v12.5) taille du bloc d'échange */
!     case 9: icpar_fil((struct icpool *)((b[0] + 63) & ~(icq)63), (ici)b[1]); v_r = 0; break;   /* (v3, essai par) un fil de la réserve */
!     case 12: v_r = (icq)sizeof(struct icduo) + 64; break;   /* (c57) taille du bloc commun du duo */
!     case 14: { double w5[5] = {0.5, 0.5, 0, 0, 0}, x[5], z, p, l; icw h = 2166136261u; ici i, j, v1 = b[3] == 1;   /* (bêta 10.9) b[3] = 1 : la façon 1 */   /* (Quatuor) empreinte de la façon de compter de l'étage final */
!       for (i = 0; i < 5000; i++) { icw a = (icw)i * 2654435761u; ici bit = (ici)((a >> 7) & 1);
!         x[0] = icq_st(1 + (ici)((a >> 8) % 65535)); x[1] = icq_st(1 + (ici)((a >> 3) % 65535)); x[2] = icq_st(1 + (ici)((a >> 13) % 65535)); x[3] = icq_st(1 + (ici)((a >> 5) % 65535)); x[4] = 0.3;
!         z = 0; for (j = 0; j < 5; j++) z += w5[j] * x[j]; if (z > 15) z = 15; if (z < -15) z = -15; p = icq_sq(z);
!         l = v1 ? 0.025 / (1 + i / 400.0) : 0.01 / (1 + i / 1000.0); if (l < (v1 ? 0.0015 : 0.001)) l = v1 ? 0.0015 : 0.001; for (j = 0; j < 5; j++) w5[j] += l * (bit - p) * x[j];
!         h = (h ^ (icw)(ici)(p * 65536 + 0.5)) * 16777619u; }
!       v_r = (icq)(v1 ? h ^ 0x5A5A5A5Au : h); } break;
!     case 13: icq_init((struct icduo *)((b[0] + 63) & ~(icq)63), b[1] ? (void *)((b[1] + 63) & ~(icq)63) : 0, b[3] == 1); v_r = 1; break;   /* (bêta 10.9) b[3] : la façon de compter */   /* (Quatuor) b[0] : bloc du Duo ; b[1] : bloc de la voix (ou 0) */
!     case 10: v_r = (icq)sizeof(struct icpool) + 64; break;   /* (v3, essai par) taille du bloc de la réserve */
!     case 11: { struct icpool *P = (struct icpool *)((b[0] + 63) & ~(icq)63); __atomic_store_n(&P->pret, 2, __ATOMIC_RELEASE); v_r = 0; } break;
!     case 6: { struct icaide *a = (struct icaide *)(((icq)p_b + 63) & ~(icq)63); __atomic_store_n(&a->pret, 2, __ATOMIC_RELEASE); v_r = 0; } break;   /* (v3, essai olsfil) arrêter le fil d'aide (après un échec, l'appelant) */
!   }
! }
  ProcedureReturn r
EndProcedure
