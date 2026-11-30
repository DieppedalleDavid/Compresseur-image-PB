; Recherche.pbi — pour PB-SuperImageCompressor (bêta 6.9, 11 novembre 2026).
; La fenêtre « Recherche » (l'idée de David) : combien de suites de pixels reviennent dans l'image ouverte. L'image est
; mise dans chacune des 8 positions (normale, miroirs, demi-tour, quarts de tour, miroirs sur les diagonales), puis lue
; comme un seul ruban : de gauche à droite et de haut en bas, la fin d'une ligne suivie du début de la suivante. Pour des
; suites de 1 à 16 pixels, puis de plus en plus longues, jusqu'à ce que plus rien ne revienne : combien de suites
; étaient déjà passées plus tôt, à l'identique (et la même part sans les aplats). Rien n'est compressé : le rapport est
; montré dans la fenêtre et enregistré dans un fichier texte à côté de l'image.
; Le calcul est en C : RechercheC, fabriquée par outils/fait_recherche_pbi.py depuis essai_c/rech/recherche_c.c (ne
; pas modifier à la main) ; les positions sont calculées en même temps sur plusieurs fils (8 au plus).
; Inclus par PB-SuperImageCompressor.pb (XIncludeFile) juste après Previsualisation.pbi : il se sert de ses procédures
; (LirePixels, Nombre, Duree, Go, ReglerBulles) et de ses variables et constantes (ImageSource, FichierSource,
; FilTravail, NbLogiques, #Fen, #FenRech, #GR_..., #Ev_RechFini).
; Fichier en UTF-8 avec BOM, fins de ligne LF.

Procedure.q RechercheC(op.q, *b)
  Protected r.q
  r = -1
! /* recherche_c.c : (11 nov. 2026, bêta 6.9) la « Recherche » de David : combien de suites de pixels reviennent dans
!    l'image. L'image est mise dans une des 8 positions (normale, miroirs, demi-tour, quarts de tour, miroirs sur les
!    diagonales), puis lue comme un seul ruban : de gauche à droite, de haut en bas, la fin d'une ligne suivie du début de
!    la suivante (une suite peut passer d'une ligne à l'autre : choix de David). Pour chaque longueur n demandée : le
!    nombre de suites de n pixels, combien sont différentes, combien étaient déjà passées plus tôt (à l'identique), et la
!    même chose sans les aplats (suites d'une seule couleur).
!    Chaque suite est résumée par une empreinte de 64 bits (pixels mélangés puis enchaînés) ; les empreintes sont triées
!    et comptées. Deux suites différentes avec la même empreinte : une chance sur des milliards de milliards par paire.
!    Pour le .pbi : aucun fichier d'en-tête ; la mémoire par les fonctions intégrées de GCC ; pas de fonction « static »
!    (le code est mis dans une procédure PureBasic). */
! #define RCH_MALLOC(n) __builtin_malloc(n)
! #define RCH_FREE(p) __builtin_free(p)
! typedef long long rch_i64;
! typedef unsigned long long rch_u64;
! typedef unsigned int rch_u32;
!
! rch_u64 rch_melange(rch_u64 x) {
!   x += 0x9E3779B97F4A7C15ULL;
!   x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ULL;
!   x = (x ^ (x >> 27)) * 0x94D049BB133111EBULL;
!   return x ^ (x >> 31);
! }
!
! /* tri par paquets de 16 bits (4 passes) ; t : même taille que a ; c : 65536 compteurs */
! void rch_trier(rch_u64 *a, rch_u64 *t, rch_i64 n, rch_i64 *c) {
!   int passe, k; rch_i64 i, s, v; rch_u64 *x = a, *y = t, *z;
!   for (passe = 0; passe < 4; passe++) {
!     int d = passe * 16;
!     for (k = 0; k < 65536; k++) c[k] = 0;
!     for (i = 0; i < n; i++) c[(x[i] >> d) & 0xFFFF]++;
!     s = 0; for (k = 0; k < 65536; k++) { v = c[k]; c[k] = s; s += v; }
!     for (i = 0; i < n; i++) y[c[(x[i] >> d) & 0xFFFF]++] = x[i];
!     z = x; x = y; y = z;
!   }
! }
!
! rch_i64 rch_differents(const rch_u64 *a, rch_i64 n) {
!   rch_i64 i, d = n > 0; for (i = 1; i < n; i++) if (a[i] != a[i - 1]) d++; return d;
! }
!
! /* le pixel de la case (x, y) de l'image mise dans la position pos (0 à 7) ; l'image d'origine fait W x H */
! rch_u32 rch_pixel(const rch_u32 *px, rch_i64 W, rch_i64 H, int pos, rch_i64 x, rch_i64 y) {
!   switch (pos) {
!     case 0: return px[y * W + x];                              /* normale (W x H) */
!     case 1: return px[y * W + (W - 1 - x)];                    /* miroir gauche-droite */
!     case 2: return px[(H - 1 - y) * W + x];                    /* miroir haut-bas */
!     case 3: return px[(H - 1 - y) * W + (W - 1 - x)];          /* demi-tour */
!     case 4: return px[x * W + (W - 1 - y)];                    /* quart de tour à gauche (H x W) */
!     case 5: return px[(H - 1 - x) * W + y];                    /* quart de tour à droite */
!     case 6: return px[x * W + y];                              /* miroir sur la diagonale */
!     default: return px[(H - 1 - x) * W + (W - 1 - y)];         /* miroir sur l'autre diagonale */
!   }
! }
!
! /* une position ; res : 5 nombres par longueur (suites, différentes, déjà vues, suites sans les aplats, déjà vues sans
!    les aplats) ; rend le nombre de longueurs faites (arrêt dès qu'aucune suite ne revient), -2 si arrêté, -3 si pas de
!    mémoire */
! rch_i64 rch_position(const rch_u32 *px, rch_i64 W, rch_i64 H, int pos, const rch_i64 *lon, rch_i64 nlon, rch_i64 *res,
!                      volatile rch_i64 *prog, volatile rch_i64 *arret) {
!   rch_i64 N = W * H, Wp = pos < 4 ? W : H, Hp = pos < 4 ? H : W, i, x, y, li, fait = 0;
!   rch_u64 *Q = RCH_MALLOC(8 * (N + 1)), *E = RCH_MALLOC(8 * (N + 1)), *V = RCH_MALLOC(8 * (N + 1)), *T = RCH_MALLOC(8 * (N + 1));
!   rch_u32 *run = RCH_MALLOC(4 * (N + 1)); rch_i64 *c = RCH_MALLOC(8 * 65536);
!   if (!Q || !E || !V || !T || !run || !c) { fait = -3; goto fin; }
!   /* le ruban (les pixels bruts dans V), puis les suites unies (run : combien de pixels égaux à partir d'ici), puis les
!      pixels mélangés (Q) */
!   i = 0; for (y = 0; y < Hp; y++) for (x = 0; x < Wp; x++) V[i++] = rch_pixel(px, W, H, pos, x, y);
!   run[N - 1] = 1;
!   for (i = N - 2; i >= 0; i--) run[i] = V[i] == V[i + 1] ? (run[i + 1] < 0xFFFFFFF0u ? run[i + 1] + 1 : run[i + 1]) : 1;
!   for (i = 0; i < N; i++) Q[i] = rch_melange(V[i]);
!   for (li = 0; li < nlon; li++) {
!     rch_i64 n = lon[li], k, m = 0, j, d, dv; rch_u64 h = 0, B = 0x100000001B3ULL, Bn = 1;
!     if (arret && __atomic_load_n(arret, __ATOMIC_RELAXED)) { fait = -2; goto fin; }
!     if (n < 1 || n > N) break;
!     k = N - n + 1;
!     for (j = 0; j < n - 1; j++) Bn *= B;                 /* B puissance n-1 (le calcul déborde exprès : modulo 2^64) */
!     for (j = 0; j < n; j++) h = h * B + Q[j];
!     for (i = 0; i < k; i++) { E[i] = h; if (i + n < N) h = (h - Q[i] * Bn) * B + Q[i + n]; }
!     for (i = 0; i < k; i++) if (run[i] < (rch_u64)n) V[m++] = E[i];   /* sans les aplats */
!     rch_trier(V, T, m, c);
!     dv = rch_differents(V, m);
!     rch_trier(E, T, k, c);
!     d = rch_differents(E, k);
!     res[li * 5 + 0] = k; res[li * 5 + 1] = d; res[li * 5 + 2] = k - d; res[li * 5 + 3] = m; res[li * 5 + 4] = m - dv;
!     fait = li + 1;
!     if (prog) __atomic_store_n(prog, fait, __ATOMIC_RELAXED);
!     if (k - d == 0) break;                                /* plus rien ne revient : les suites plus longues non plus */
!   }
! fin:
!   if (Q) RCH_FREE(Q);
!   if (E) RCH_FREE(E);
!   if (V) RCH_FREE(V);
!   if (T) RCH_FREE(T);
!   if (run) RCH_FREE(run);
!   if (c) RCH_FREE(c);
!   return fait;
! }
!
! /* appel 0 : la mémoire pour une position (octets) ; appel 1 : une position.
!    b[0] pixels (4 octets par pixel, de haut en bas), b[1] W, b[2] H, b[3] position (0 à 7), b[4] longueurs (nombres de
!    8 octets), b[5] combien de longueurs, b[6] résultats (5 nombres de 8 octets par longueur), b[7] avancement (8 octets),
!    b[8] arrêt (8 octets) */
! rch_i64 rch_appel(rch_i64 op, rch_i64 *b) {
!   if (!b) return -1;
!   if (op == 0) return (b[1] * b[2] + 1) * 36 + 8 * 65536 + 4096;
!   if (op == 1) {
!     if (!b[0] || b[1] < 1 || b[2] < 1 || b[3] < 0 || b[3] > 7 || !b[4] || b[5] < 1 || !b[6]) return -1;
!     return rch_position((const rch_u32 *)b[0], b[1], b[2], (int)b[3], (const rch_i64 *)b[4], b[5], (rch_i64 *)b[6],
!                         (volatile rch_i64 *)b[7], (volatile rch_i64 *)b[8]);
!   }
!   return -1;
! }
! v_r = rch_appel(v_op, (long long *)p_b);
  ProcedureReturn r
EndProcedure

; ---------------------------------------------------------------- la fenêtre « Recherche »

#RechLongMax = 64           ; longueurs au plus : de 1 à 16, puis 24, 32, 48, 64, 96, 128... (jusqu'à ce que plus rien ne revienne)

Structure RechAppel
  b.q[9]
EndStructure

; Une position de l'image
Structure RechPos
  fait.q                ; ce que RechercheC a rendu : le nombre de longueurs faites, ou une erreur (< 0)
  avance.q              ; les longueurs déjà faites (pour l'avancement ; écrit par le calcul)
  termine.i             ; 1 : cette position est finie
  temps.q               ; ms
  res.q[320]            ; 5 nombres par longueur (#RechLongMax x 5) : suites, différentes, déjà vues, suites sans les
                        ; aplats, déjà vues sans les aplats
EndStructure

; Le calcul (un à la fois)
Structure RechCalcul
  W.i
  H.i
  *px                   ; les pixels de l'image (4 octets par pixel, de haut en bas)
  nlon.i
  lon.q[64]             ; les longueurs (#RechLongMax)
  arret.q               ; 1 : arrêter (lu par le calcul)
  suivante.i            ; la prochaine position à prendre (avec le verrou)
  verrou.i
  nfils.i
  debut.q
  duree.q
  gen.i
  pos.RechPos[8]
EndStructure

Global Rech.RechCalcul
Global RechOuverte = 0, RechFil = 0, RechPolice = 0, RechFichier.s = "", RechRapport.s = ""

; Le nom de chaque position
Procedure.s RechNomPosition(k)
  Select k
    Case 0 : ProcedureReturn "normale"
    Case 1 : ProcedureReturn "miroir gauche-droite"
    Case 2 : ProcedureReturn "miroir haut-bas"
    Case 3 : ProcedureReturn "demi-tour"
    Case 4 : ProcedureReturn "quart de tour à gauche"
    Case 5 : ProcedureReturn "quart de tour à droite"
    Case 6 : ProcedureReturn "miroir sur la diagonale"
  EndSelect
  ProcedureReturn "miroir sur l'autre diagonale"
EndProcedure

; Un fil de calcul : il prend les positions l'une après l'autre
Procedure FilRechPosition(*c.RechCalcul)
  Protected k, a.RechAppel, t.q
  Repeat
    LockMutex(*c\verrou)
    k = *c\suivante : *c\suivante + 1
    UnlockMutex(*c\verrou)
    If k > 7 Or *c\arret : Break : EndIf
    a\b[0] = *c\px : a\b[1] = *c\W : a\b[2] = *c\H : a\b[3] = k : a\b[4] = @*c\lon[0] : a\b[5] = *c\nlon
    a\b[6] = @*c\pos[k]\res[0] : a\b[7] = @*c\pos[k]\avance : a\b[8] = @*c\arret
    t = ElapsedMilliseconds()
    *c\pos[k]\fait = RechercheC(1, @a)
    *c\pos[k]\temps = ElapsedMilliseconds() - t
    *c\pos[k]\termine = 1
  ForEver
EndProcedure

; Le fil principal du calcul : il lance les fils des positions (8 au plus) et attend qu'ils aient fini
Procedure FilRecherche(*c.RechCalcul)
  Protected i
  Protected Dim fils.i(7)
  For i = 0 To *c\nfils - 1
    fils(i) = CreateThread(@FilRechPosition(), *c)
  Next
  If fils(0) = 0 : FilRechPosition(*c) : EndIf   ; pas de fil : le calcul se fait ici
  For i = 0 To *c\nfils - 1
    If fils(i) : WaitThread(fils(i)) : EndIf
  Next
  *c\duree = ElapsedMilliseconds() - *c\debut
  PostEvent(#Ev_RechFini, #FenRech, 0, 0, *c\gen)
EndProcedure

; Une part sur 100, avec une décimale (77,0%)
Procedure.s RechPart(a.q, b.q)
  If b <= 0 : ProcedureReturn "-" : EndIf
  ProcedureReturn ReplaceString(StrF(100.0 * a / b, 1), ".", ",") + "%"
EndProcedure

; Un temps en secondes, avec une décimale (2,4 s)
Procedure.s RechSecondes(ms.q)
  If ms >= 60000 : ProcedureReturn Duree(ms) : EndIf
  ProcedureReturn ReplaceString(StrF(ms / 1000.0, 1), ".", ",") + " s"
EndProcedure

; Le rapport (lignes séparées par #LF$)
Procedure.s RechFaireRapport()
  Protected t.s, k, i, nl, couleurs.q = -1, finies
  If Rech\pos[0]\termine And Rech\pos[0]\fait > 0 : couleurs = Rech\pos[0]\res[1] : EndIf
  For k = 0 To 7
    If Rech\pos[k]\termine And Rech\pos[k]\fait > 0 : finies + 1 : EndIf
  Next
  t = "Recherche des suites de pixels qui se répètent - " + #NomLogiciel + " (" + #VersionLogiciel + ")" + #LF$
  t + "Date: " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()) + #LF$
  t + "Image: " + GetFilePart(FichierSource) + ", " + Str(Rech\W) + " × " + Str(Rech\H) + " = " + Nombre(Rech\W * Rech\H) + " pixels"
  If couleurs >= 0 : t + ", " + Nombre(couleurs) + " couleurs" : EndIf
  t + #LF$
  t + "Lecture: l'image est mise dans chacune des 8 positions, puis lue comme un seul ruban, de gauche à droite et de haut en bas; la fin d'une ligne est suivie du début de la suivante (une suite peut passer d'une ligne à l'autre)." + #LF$
  t + "«Suites»: le nombre de suites de cette longueur (une commence à chaque pixel). «Déjà vues»: celles qui étaient déjà passées plus tôt dans la lecture, à l'identique. «Part»: leur part, sur 100 suites." + #LF$
  t + "«Part sans les aplats»: la même part, en ne comptant que les suites d'au moins 2 couleurs différentes." + #LF$
  t + "Le demi-tour lit le même ruban que la position normale, mais à l'envers: mêmes chiffres. De même pour les deux miroirs (positions 2 et 3), les deux quarts de tour (5 et 6) et les deux miroirs sur les diagonales (7 et 8)." + #LF$
  t + "Temps: " + RechSecondes(Rech\duree) + " (" + Str(Rech\nfils) + " positions en même temps)" + #LF$
  For k = 0 To 7
    t + #LF$ + "Position " + Str(k + 1) + ": " + RechNomPosition(k)
    If Rech\pos[k]\termine = 0 Or Rech\pos[k]\fait = -2
      t + ": pas faite (arrêt demandé)" + #LF$
      Continue
    ElseIf Rech\pos[k]\fait = -3
      t + ": pas assez de mémoire" + #LF$
      Continue
    ElseIf Rech\pos[k]\fait <= 0
      t + ": erreur (" + Str(Rech\pos[k]\fait) + ")" + #LF$
      Continue
    EndIf
    t + #LF$
    t + RSet("Longueur", 9) + RSet("Suites", 16) + RSet("Différentes", 16) + RSet("Déjà vues", 16) + RSet("Part", 9) + RSet("Part sans les aplats", 23) + #LF$
    nl = Rech\pos[k]\fait
    For i = 0 To nl - 1
      t + RSet(Str(Rech\lon[i]), 9) + RSet(Nombre(Rech\pos[k]\res[i * 5]), 16) + RSet(Nombre(Rech\pos[k]\res[i * 5 + 1]), 16) + RSet(Nombre(Rech\pos[k]\res[i * 5 + 2]), 16)
      t + RSet(RechPart(Rech\pos[k]\res[i * 5 + 2], Rech\pos[k]\res[i * 5]), 9) + RSet(RechPart(Rech\pos[k]\res[i * 5 + 4], Rech\pos[k]\res[i * 5 + 3]), 23) + #LF$
    Next
    If nl < Rech\nlon And Rech\pos[k]\res[(nl - 1) * 5 + 2] = 0
      t + "Plus aucune suite de " + Str(Rech\lon[nl - 1]) + " pixels ne revient: les plus longues non plus." + #LF$
    EndIf
  Next
  If finies < 8 And Rech\arret
    t + #LF$ + "Arrêté: seules les positions finies sont dans le rapport." + #LF$
  EndIf
  ProcedureReturn t
EndProcedure

; Enregistre le rapport à côté de l'image (son nom + « _recherche.txt »), en UTF-8
Procedure RechEnregistrer(texte.s)
  Protected f, fichier.s
  RechFichier = ""
  If FichierSource = "" : ProcedureReturn #False : EndIf
  fichier = GetPathPart(FichierSource) + GetFilePart(FichierSource, #PB_FileSystem_NoExtension) + "_recherche.txt"
  f = CreateFile(#PB_Any, fichier)
  If f = 0 : ProcedureReturn #False : EndIf
  WriteStringFormat(f, #PB_UTF8)
  WriteString(f, ReplaceString(texte, #LF$, #CRLF$), #PB_UTF8)
  CloseFile(f)
  RechFichier = fichier
  ProcedureReturn #True
EndProcedure

Procedure RechDisposer()
  Protected lf = WindowWidth(#FenRech), hf = WindowHeight(#FenRech)
  ResizeGadget(#GR_Texte, 10, 10, lf - 20, hf - 94)
  ResizeGadget(#GR_Etat, 10, hf - 76, lf - 20, 24)
  ResizeGadget(#GR_Barre, 10, hf - 42, lf - 260, 24)
  ResizeGadget(#GR_Arreter, lf - 240, hf - 44, 110, 28)
  ResizeGadget(#GR_Fermer, lf - 120, hf - 44, 110, 28)
EndProcedure

; L'avancement (appelé par la minuterie de la fenêtre principale)
Procedure RechMajAvancement()
  Protected k, finies, f.d, a.d
  If RechOuverte = 0 Or RechFil = 0 : ProcedureReturn : EndIf
  For k = 0 To 7
    If Rech\pos[k]\termine
      finies + 1 : f + 1
    Else
      a = Rech\pos[k]\avance / 25.0
      If a > 0.95 : a = 0.95 : EndIf
      f + a
    EndIf
  Next
  SetGadgetState(#GR_Barre, Int(f / 8 * 1000))
  SetGadgetText(#GR_Etat, "Calcul: " + Str(finies) + " positions finies sur 8 (" + Str(Rech\nfils) + " en même temps; temps passé: " + RechSecondes(ElapsedMilliseconds() - Rech\debut) + ")")
EndProcedure

; Ouvre la fenêtre et lance le calcul sur l'image ouverte
Procedure OuvrirRecherche()
  Protected W, H, n.q, *rgba, mem.q, libre.q, nf, a.RechAppel, gen, k, i
  If RechOuverte Or ImageSource = 0 Or FilTravail : ProcedureReturn : EndIf
  W = ImageWidth(ImageSource) : H = ImageHeight(ImageSource) : n = W * H
  a\b[1] = W : a\b[2] = H
  mem = RechercheC(0, @a)
  libre = MemoryStatus(#PB_System_FreePhysical)
  If libre <= 0 : libre = 1099511627776 : EndIf
  If mem > 0 : nf = (libre / 10 * 6 - n * 4) / mem : EndIf
  If nf > 8 : nf = 8 : EndIf
  If nf > NbLogiques : nf = NbLogiques : EndIf
  If nf < 1
    MessageRequester(#NomLogiciel, "Pas assez de mémoire libre pour la Recherche sur cette image (il faut environ " + Go(mem + n * 4) + ").", #PB_MessageRequester_Error)
    ProcedureReturn
  EndIf
  *rgba = AllocateMemory(n * 4 + 64)
  If *rgba = 0 Or LirePixels(ImageSource, *rgba) = #False
    MessageRequester(#NomLogiciel, "Impossible de lire les pixels de cette image.", #PB_MessageRequester_Error)
    If *rgba : FreeMemory(*rgba) : EndIf
    ProcedureReturn
  EndIf
  gen = Rech\gen : FillMemory(@Rech, SizeOf(RechCalcul), 0) : Rech\gen = gen + 1
  Rech\W = W : Rech\H = H : Rech\px = *rgba : Rech\nfils = nf
  For i = 1 To 16                             ; les longueurs : de 1 à 16, puis de plus en plus longues
    Rech\lon[Rech\nlon] = i : Rech\nlon + 1
  Next
  k = 24
  While k <= n And Rech\nlon < #RechLongMax
    Rech\lon[Rech\nlon] = k : Rech\nlon + 1
    If k % 3 = 0 : k = k / 3 * 4 : Else : k = k / 2 * 3 : EndIf
  Wend
  Rech\verrou = CreateMutex()
  If OpenWindow(#FenRech, 0, 0, 1040, 720, "Recherche - " + GetFilePart(FichierSource) + ", " + Str(W) + " × " + Str(H), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible, WindowID(#Fen)) = 0
    FreeMemory(*rgba) : Rech\px = 0 : FreeMutex(Rech\verrou) : Rech\verrou = 0
    ProcedureReturn
  EndIf
  WindowBounds(#FenRech, 640, 400, #PB_Ignore, #PB_Ignore)
  EditorGadget(#GR_Texte, 0, 0, 10, 10, #PB_Editor_ReadOnly)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    SendMessage_(GadgetID(#GR_Texte), $435, 0, $7FFFFFF)   ; EM_EXLIMITTEXT : pas de limite de 32 000 caractères au rapport
  CompilerEndIf
  If RechPolice = 0 : RechPolice = LoadFont(#PB_Any, "Consolas", 10) : EndIf
  If RechPolice : SetGadgetFont(#GR_Texte, FontID(RechPolice)) : EndIf
  TextGadget(#GR_Etat, 0, 0, 10, 10, "")
  ProgressBarGadget(#GR_Barre, 0, 0, 10, 10, 0, 1000)
  ButtonGadget(#GR_Arreter, 0, 0, 10, 10, "Arrêter")
  ButtonGadget(#GR_Fermer, 0, 0, 10, 10, "Fermer")
  GadgetToolTip(#GR_Arreter, "Arrête le calcul: le rapport montre les positions déjà finies.")
  GadgetToolTip(#GR_Fermer, "Ferme cette fenêtre (un calcul en cours est arrêté).")
  SetGadgetText(#GR_Texte, "Calcul en cours…")
  RechOuverte = 1
  ReglerBulles()
  BindEvent(#PB_Event_SizeWindow, @RechDisposer(), #FenRech)
  DisableWindow(#Fen, #True)
  RechDisposer()
  HideWindow(#FenRech, #False)
  Rech\debut = ElapsedMilliseconds()
  RechFil = CreateThread(@FilRecherche(), @Rech)
  If RechFil = 0
    SetGadgetText(#GR_Etat, "Impossible de lancer le calcul.")
    DisableGadget(#GR_Arreter, #True)
  EndIf
EndProcedure

; Le calcul est fini (ou arrêté) : le rapport, montré et enregistré
Procedure RechFiniCalcul(gen)
  Protected k, finies
  If RechOuverte = 0 Or gen <> Rech\gen : ProcedureReturn : EndIf
  If RechFil : WaitThread(RechFil) : RechFil = 0 : EndIf
  For k = 0 To 7
    If Rech\pos[k]\termine And Rech\pos[k]\fait > 0 : finies + 1 : EndIf
  Next
  RechRapport = RechFaireRapport()
  SetGadgetText(#GR_Texte, ReplaceString(RechRapport, #LF$, #CRLF$))
  DisableGadget(#GR_Arreter, #True)
  SetGadgetState(#GR_Barre, 1000 * finies / 8)
  If finies = 0
    SetGadgetText(#GR_Etat, "Aucune position finie.")
  ElseIf RechEnregistrer(RechRapport)
    SetGadgetText(#GR_Etat, "Fini en " + RechSecondes(Rech\duree) + ". Rapport enregistré: " + RechFichier)
  Else
    SetGadgetText(#GR_Etat, "Fini en " + RechSecondes(Rech\duree) + ", mais le rapport n'a pas pu être enregistré à côté de l'image.")
  EndIf
  If Rech\px : FreeMemory(Rech\px) : Rech\px = 0 : EndIf
EndProcedure

; Ferme la fenêtre (le calcul en cours est arrêté) ; la fenêtre principale revient
Procedure FermerRecherche()
  If RechOuverte = 0 : ProcedureReturn : EndIf
  If RechFil
    Rech\arret = 1
    WaitThread(RechFil)
    RechFil = 0
  EndIf
  UnbindEvent(#PB_Event_SizeWindow, @RechDisposer(), #FenRech)
  RechOuverte = 0
  CloseWindow(#FenRech)
  If Rech\px : FreeMemory(Rech\px) : Rech\px = 0 : EndIf
  If Rech\verrou : FreeMutex(Rech\verrou) : Rech\verrou = 0 : EndIf
  DisableWindow(#Fen, #False)
  SetActiveWindow(#Fen)
EndProcedure

; Les boutons de la fenêtre
Procedure RechEvenement(g)
  Select g
    Case #GR_Arreter
      If RechFil
        Rech\arret = 1
        SetGadgetText(#GR_Etat, "Arrêt demandé…")
      EndIf
    Case #GR_Fermer
      FermerRecherche()
  EndSelect
EndProcedure
