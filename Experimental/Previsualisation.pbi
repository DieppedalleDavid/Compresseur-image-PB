; Previsualisation.pbi — pour PB-SuperImageCompressor (bêta 6.3, 8 novembre 2026 ; 6.2 : la première).
; La fenêtre « Prévisualisation » : le résultat d'un réglage (±N, dégradés préservés, grille, zones) sur toute l'image,
; les zones choisies à la souris montrées côte à côte (original | résultat) au zoom x1, x2, x4 ou x8 (pixels nets, sans
; lissage), une loupe qui suit la souris, les écarts grossis, plusieurs écarts côte à côte, et la taille exacte du
; fichier avec l'effort Rapide. Les pixels montrés sont ceux que la décompression rendra.
; Inclus par PB-SuperImageCompressor.pb (XIncludeFile) juste avant OuvrirFenetre() : il se sert de ses procédures
; (LirePixels, CreerImage, Compresser, ZonesDelaver, PartLisse, GrilleVersNumeros, GrilleVersCouleurs, LancerCompression,
; MajChoix, Nombre) et de ses constantes (#FenPrevu, #GP_..., #Ev_PrevuFini).
; Fichier en UTF-8 avec BOM, fins de ligne LF.

#PrevuZonesMax = 6          ; zones au plus (une de plus remplace la plus ancienne)
#PrevuLoupe = 192           ; côté de chaque moitié de la loupe, en pixels de l'écran
#PrevuGrandMax = 1600       ; côté le plus grand d'une zone agrandie (au-delà, le zoom de cette zone baisse)

Structure PrevuZone
  x.i
  y.i
  w.i
  h.i
EndStructure

; Le calcul fait par le fil de la prévisualisation (un seul à la fois)
Structure PrevuCalcul
  W.i
  H.i
  NC.i
  *orig                ; les pixels de l'image (RGB ou RGBA, W * H * NC octets)
  qualite.i            ; l'écart demandé : 0 (sans perte), 1, 2, 4, 8, 16, 32
  grille.i             ; la liste « Grille » : 0 non, 1 oui, 2 Auto, 3 zones
  degrades.i           ; 1 : dégradés préservés
  plusieurs.i          ; 1 : aussi l'écart plus petit et l'écart plus grand (vue « Plusieurs écarts »)
  q.i[3]               ; les écarts calculés : 0 le réglage, 1 le plus petit, 2 le plus grand
  res.i[3]             ; leurs pixels (mémoire à libérer), ou 0
  chemin.i[3]          ; 0 sans perte, 1 ±N habituel, 2 grille, 3 zones
  taille.q             ; taille du flux du réglage avec l'effort Rapide, ou < 0 (pas calculée, erreur)
  tailles.q[3]         ; (6.3) la même chose pour chaque calcul (0 : le réglage ; 1, 2 : les autres écarts), ou < 0
  tailleSP.q           ; (dégradés préservés) taille du sans perte avec l'effort Rapide, ou 0
  lignes.q             ; avancement du codeur rapide (lignes faites)
  etape.i              ; le calcul en cours (1 à nbEtapes) ; 0 : rien
  nbEtapes.i
  arret.q              ; 1 : arrêt demandé
  gen.i                ; numéro du calcul (le message de fin d'un calcul arrêté est ignoré)
EndStructure

Global Prevu.PrevuCalcul
Global PrevuOuverte = 0, PrevuFil = 0, PrevuPret = 0
Global Dim PrevuImg(4)       ; 0 : l'original ; 1 à 3 : les résultats (res[0..2]) ; 4 : les écarts grossis du réglage
Global PrevuImgPetite = 0    ; l'original réduit à la taille de la zone de gauche
Global PrevuEchelle.d = 1.0, PrevuX0 = 0, PrevuY0 = 0
Global Dim PrevuZ.PrevuZone(#PrevuZonesMax - 1)
Global PrevuNbZ = 0
Global PrevuGlisse = 0, PrevuGx0, PrevuGy0, PrevuGx1, PrevuGy1
Global PrevuSourisX = -1, PrevuSourisY = -1, PrevuEcranX = 0, PrevuEcranY = 0
Global PrevuZoom = 4, PrevuVue = 0      ; vue : 0 original | résultat, 1 écarts grossis, 2 plusieurs écarts
Global PrevuMessage.s = ""

Procedure PrevuMin(a, b)
  If a < b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure PrevuMax(a, b)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

; L'écart de chaque ligne de la liste « Écart » (0 : sans perte)
Procedure PrevuEcartDuChoix(i)
  Select i
    Case 1 : ProcedureReturn 1
    Case 2 : ProcedureReturn 2
    Case 3 : ProcedureReturn 4
    Case 4 : ProcedureReturn 8
    Case 5 : ProcedureReturn 16
    Case 6 : ProcedureReturn 32
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure PrevuChoixDeLEcart(q)
  Select q
    Case 1 : ProcedureReturn 1
    Case 2 : ProcedureReturn 2
    Case 4 : ProcedureReturn 3
    Case 8 : ProcedureReturn 4
    Case 16 : ProcedureReturn 5
    Case 32 : ProcedureReturn 6
  EndSelect
  ProcedureReturn 0
EndProcedure

; Le nom court d'un réglage, pour les textes (« ±4, Grille: zones »)
Procedure.s PrevuNomReglage(q, grille, degrades, chemin)
  Protected t.s
  If q = 0 : ProcedureReturn "sans perte" : EndIf
  t = "±" + Str(q)
  Select chemin
    Case 2
      If grille = 2 : t + ", Grille: Auto (grille)" : Else : t + ", Grille: oui" : EndIf
    Case 3 : t + ", Grille: zones"
    Default
      If grille = 2 : t + ", Grille: Auto (pas de grille ici)" : EndIf
      If degrades : t + ", dégradés préservés" : EndIf
  EndSelect
  ProcedureReturn t
EndProcedure

; Taille du flux d'une image rangée sans perte avec l'effort Rapide (la copie *p n'est pas gardée), ou < 0
Procedure.q PrevuTailleRapide(*p, W, H, NC, *arret, *lignes)
  Protected n.q = W * H * NC, *copie, *tmp, r.q
  *copie = AllocateMemory(n + 64, #PB_Memory_NoClear)
  *tmp = AllocateMemory(TailleSortie(n))
  If *copie = 0 Or *tmp = 0
    If *copie : FreeMemory(*copie) : EndIf
    If *tmp : FreeMemory(*tmp) : EndIf
    ProcedureReturn #ErrMemoire
  EndIf
  CopyMemory(*p, *copie, n)
  r = Compresser(#CodeurRapide, W, H, NC, NC, *copie, *tmp, TailleSortie(n), *lignes, *arret, 0, 1)
  FreeMemory(*copie) : FreeMemory(*tmp)
  ProcedureReturn r
EndProcedure

; Le résultat d'un réglage sur toute l'image : les couleurs exactes que la décompression rendra, préparées comme le
; font LancerCompression et FilCompression. *src (W * H * NC octets) n'est pas modifié. Rend la mémoire du résultat
; (à libérer), ou 0. *chemin\i : 0 sans perte, 1 ±N habituel, 2 grille, 3 zones. Le ±N habituel donne aussi la taille
; de son flux avec l'effort Rapide (*taille\q, si *taille <> 0 ; -1 pour les autres chemins : PrevuTaille la calcule).
Procedure PreparerResultat(*src, W, H, NC, qualite, grille, degrades, *arret, *lignes, *chemin.Integer, *taille.Quad)
  Protected n.q = W * H * NC, *r, *tmp, pas, rr.q, partLisse.d, parts.ZonesParts
  *chemin\i = 0
  If *taille : *taille\q = -1 : EndIf
  *r = AllocateMemory(n + 64, #PB_Memory_NoClear)
  If *r = 0 : ProcedureReturn 0 : EndIf
  CopyMemory(*src, *r, n)
  If qualite = 0 : ProcedureReturn *r : EndIf
  ; « Grille: zones » : le délavé par zones
  If grille = 3
    If ZonesDelaver(*r, W, H, NC, qualite, @parts)
      *chemin\i = 3
      ProcedureReturn *r
    EndIf
  EndIf
  ; « Grille: oui » ou « Auto » (la grille seulement si l'image a peu de zones lisses) : chaque couleur au niveau le
  ; plus proche de la grille de pas 2N + 1 (la décompression remonte les numéros en couleurs)
  If grille = 1 Or grille = 2
    partLisse = 0
    If grille = 2 : partLisse = PartLisse(*r, W, H, NC) : EndIf
    If grille = 1 Or partLisse < #SeuilLisse
      pas = 2 * qualite + 1
      GrilleVersNumeros(*r, n, NC, pas)
      GrilleVersCouleurs(*r, n, NC, pas)
      *chemin\i = 2
      ProcedureReturn *r
    EndIf
  EndIf
  ; le ±N habituel : le codeur rapide choisit l'image refaite (sur place) ; la taille de son flux est celle du fichier
  ; avec l'effort Rapide
  *chemin\i = 1
  *tmp = AllocateMemory(TailleSortie(n))
  If *tmp = 0 : FreeMemory(*r) : ProcedureReturn 0 : EndIf
  rr = Compresser(#CodeurRapide, W, H, NC, NC | (qualite << 8) | (degrades << 21), *r, *tmp, TailleSortie(n), *lignes, *arret, 0, 1)
  FreeMemory(*tmp)
  If rr < 0 : FreeMemory(*r) : ProcedureReturn 0 : EndIf
  If *taille : *taille\q = rr : EndIf
  ProcedureReturn *r
EndProcedure

; La taille exacte du flux du réglage (*p\res[0], par le chemin *p\chemin[0]) avec l'effort Rapide : ce que le
; programme range (les numéros de la grille, les numéros ÷ 3 des zones sauf en ±2, ou l'image), sans perte
Procedure.q PrevuTaille(*p.PrevuCalcul, k)
  Protected n.q = *p\W * *p\H * *p\NC, *num, t.q = -1
  Select *p\chemin[k]
    Case 0
      t = PrevuTailleRapide(*p\orig, *p\W, *p\H, *p\NC, @*p\arret, @*p\lignes)
    Case 2, 3
      *num = AllocateMemory(n + 64, #PB_Memory_NoClear)
      If *num = 0 : ProcedureReturn #ErrMemoire : EndIf
      If *p\chemin[k] = 2
        CopyMemory(*p\orig, *num, n)
        GrilleVersNumeros(*num, n, *p\NC, 2 * *p\q[k] + 1)
      Else
        CopyMemory(*p\res[k], *num, n)
        If *p\q[k] <> 2 : GrilleVersNumeros(*num, n, *p\NC, 3) : EndIf
      EndIf
      t = PrevuTailleRapide(*num, *p\W, *p\H, *p\NC, @*p\arret, @*p\lignes)
      FreeMemory(*num)
  EndSelect
  ProcedureReturn t
EndProcedure

; Le fil du calcul : d'abord les résultats (le réglage, puis pour la vue « Plusieurs écarts » l'écart plus petit et le
; plus grand) -> message 1 ; puis la taille exacte avec l'effort Rapide (et celle du sans perte avec « Dégradés
; préservés ») -> message 2
Procedure FilPrevu(*p.PrevuCalcul)
  Protected i, ch.Integer, tq.Quad, *t, gen = *p\gen
  For i = 0 To 2
    If i > 0 And *p\plusieurs = 0 : Break : EndIf
    If *p\arret : Break : EndIf
    *p\etape = i + 1 : *p\lignes = 0
    *t = @tq
    *p\res[i] = PreparerResultat(*p\orig, *p\W, *p\H, *p\NC, *p\q[i], *p\grille, *p\degrades, @*p\arret, @*p\lignes, @ch, *t)
    *p\chemin[i] = ch\i
    *p\tailles[i] = tq\q
    If i = 0 : *p\taille = tq\q : EndIf
  Next
  PostEvent(#Ev_PrevuFini, #FenPrevu, 0, 1, gen)
  If *p\arret = 0 And *p\res[0]
    If *p\taille < 0
      *p\etape = 5 : *p\lignes = 0
      *p\taille = PrevuTaille(*p, 0) : *p\tailles[0] = *p\taille
    EndIf
    ; (6.3) « Comparer 3 écarts » : les tailles des deux autres aussi
    For i = 1 To 2
      If *p\plusieurs And *p\res[i] And *p\tailles[i] < 0 And *p\arret = 0
        *p\etape = 5 + i : *p\lignes = 0
        *p\tailles[i] = PrevuTaille(*p, i)
      EndIf
    Next
    ; avec « Dégradés préservés », le programme fait aussi le sans perte et garde le plus petit
    If *p\degrades And *p\chemin[0] = 1 And *p\arret = 0
      *p\etape = 4 : *p\lignes = 0
      *p\tailleSP = PrevuTailleRapide(*p\orig, *p\W, *p\H, *p\NC, @*p\arret, @*p\lignes)
    EndIf
  EndIf
  *p\etape = 0
  PostEvent(#Ev_PrevuFini, #FenPrevu, 0, 2, gen)
EndProcedure

; Arrête le calcul en cours (s'il y en a un) et libère les résultats
Procedure PrevuArreter()
  Protected i
  If PrevuFil
    Prevu\arret = 1
    WaitThread(PrevuFil)
    PrevuFil = 0
  EndIf
  For i = 0 To 2
    If Prevu\res[i] : FreeMemory(Prevu\res[i]) : Prevu\res[i] = 0 : EndIf
  Next
  For i = 1 To 4
    If PrevuImg(i) : FreeImage(PrevuImg(i)) : PrevuImg(i) = 0 : EndIf
  Next
  PrevuPret = 0
EndProcedure

; Les écarts grossis : gris moyen là où rien ne change ; chaque écart de couleur fois 16
Procedure PrevuImageEcarts(*a, *b, W, H, NC)
  Protected n.q = W * H * NC, *e, i.q, d, img
  *e = AllocateMemory(n + 64, #PB_Memory_NoClear)
  If *e = 0 : ProcedureReturn 0 : EndIf
  For i = 0 To n - 1
    If NC = 4 And i % 4 = 3
      PokeA(*e + i, 255)
    Else
      d = 128 + 16 * (PeekA(*b + i) - PeekA(*a + i))
      If d < 0 : d = 0 : EndIf
      If d > 255 : d = 255 : EndIf
      PokeA(*e + i, d)
    EndIf
  Next
  img = CreerImage(W, H, NC, *e)
  FreeMemory(*e)
  ProcedureReturn img
EndProcedure

; Un message du fil : 1 les résultats sont prêts (leurs images, puis tout est redessiné) ; 2 les tailles aussi
Declare PrevuDessinerImage()
Declare PrevuDessinerZones()
Declare PrevuCalculDeColonne(c)
Procedure PrevuFini(gen, quoi)
  Protected i, k, t.s, nom.s
  If PrevuOuverte = 0 Or gen <> Prevu\gen : ProcedureReturn : EndIf   ; un calcul arrêté, ou la fenêtre fermée
  If quoi = 2 And PrevuFil : WaitThread(PrevuFil) : PrevuFil = 0 : EndIf
  If Prevu\arret : ProcedureReturn : EndIf
  If PrevuPret = 0 And quoi = 1
    For i = 0 To 2
      If Prevu\res[i] And PrevuImg(i + 1) = 0 : PrevuImg(i + 1) = CreerImage(Prevu\W, Prevu\H, Prevu\NC, Prevu\res[i]) : EndIf
    Next
    If Prevu\res[0] And PrevuImg(4) = 0 : PrevuImg(4) = PrevuImageEcarts(Prevu\orig, Prevu\res[0], Prevu\W, Prevu\H, Prevu\NC) : EndIf
    PrevuPret = Bool(PrevuImg(1) <> 0)
  EndIf
  nom = PrevuNomReglage(Prevu\q[0], Prevu\grille, Prevu\degrades, Prevu\chemin[0])
  If PrevuPret = 0
    If quoi = 2 : t = "Le calcul du résultat a échoué (pas assez de mémoire?)." : Else : t = "Calcul du résultat…" : EndIf
  ElseIf Prevu\taille >= 0 And (quoi = 2 Or Prevu\degrades = 0 Or Prevu\chemin[0] <> 1)
    t = "Réglage " + nom + ": taille exacte du fichier avec l'effort Rapide: " + Nombre(Prevu\taille + #TailleTete) + " octets. Avec l'effort Maximum, le fichier sera plus petit."
    If quoi = 2 And Prevu\degrades And Prevu\chemin[0] = 1 And Prevu\tailleSP > 0
      t + #LF$ + "Avec «Dégradés préservés», le sans perte est fait aussi et gardé s'il est plus petit: sans perte avec l'effort Rapide: " + Nombre(Prevu\tailleSP + #TailleTete) + " octets."
      If Prevu\tailleSP < Prevu\taille : t + " Ici, c'est le sans perte qui serait gardé (l'image ne changerait pas)." : EndIf
    EndIf
  ElseIf quoi = 1
    t = "Réglage " + nom + ": calcul de la taille exacte avec l'effort Rapide…"
  Else
    t = "Réglage " + nom + "."
  EndIf
  If PrevuPret
    If Prevu\chemin[0] = 1
      t + #LF$ + "Les pixels montrés sont exactement ceux du futur fichier (calculés sur toute l'image par le codeur rapide)."
    ElseIf Prevu\q[0] > 0
      t + #LF$ + "Les pixels montrés sont exactement ceux du futur fichier."
    Else
      t + #LF$ + "Sans perte: l'image ne change pas."
    EndIf
  EndIf
  If PrevuPret And Prevu\plusieurs And quoi = 2
    t + #LF$ + "Tailles avec l'effort Rapide: "
    For i = 0 To 2
      k = PrevuCalculDeColonne(i + 1)
      If i > 0 : t + ", " : EndIf
      t + "±" + Str(Prevu\q[k])
      If k = 0 : t + " (ton réglage)" : EndIf
      If Prevu\tailles[k] >= 0 : t + ": " + Nombre(Prevu\tailles[k] + #TailleTete) + " octets" : EndIf
    Next
    t + "."
  EndIf
  PrevuMessage = t
  SetGadgetText(#GP_Infos, t)
  If quoi = 1
    PrevuDessinerImage()
    PrevuDessinerZones()
  ElseIf Prevu\plusieurs
    PrevuDessinerZones()                 ; les titres des colonnes avec leur taille
  EndIf
EndProcedure

; Lance le calcul du réglage choisi dans la fenêtre (le précédent est arrêté)
Procedure PrevuLancer()
  Protected q
  PrevuArreter()
  q = PrevuEcartDuChoix(GetGadgetState(#GP_Ecart))
  Prevu\qualite = q : Prevu\grille = GetGadgetState(#GP_Grille) : Prevu\degrades = GetGadgetState(#GP_Degrades)
  If Prevu\grille < 0 : Prevu\grille = 0 : EndIf
  If q = 0 Or Prevu\grille = 1 Or Prevu\grille = 3 : Prevu\degrades = 0 : EndIf   ; comme le programme
  Prevu\plusieurs = Bool(PrevuVue = 2 And q > 0)
  Prevu\q[0] = q
  ; l'écart plus petit et le plus grand (vue « Plusieurs écarts ») : ±1 ±2 ±4 pour ±1 et ±2 ; ±8 ±16 ±32 pour ±16 et ±32
  Select q
    Case 1 : Prevu\q[1] = 2 : Prevu\q[2] = 4
    Case 2 : Prevu\q[1] = 1 : Prevu\q[2] = 4
    Case 4 : Prevu\q[1] = 2 : Prevu\q[2] = 8
    Case 8 : Prevu\q[1] = 4 : Prevu\q[2] = 16
    Case 16 : Prevu\q[1] = 8 : Prevu\q[2] = 32
    Case 32 : Prevu\q[1] = 8 : Prevu\q[2] = 16
    Default : Prevu\q[1] = 0 : Prevu\q[2] = 0
  EndSelect
  Prevu\taille = -1 : Prevu\tailleSP = 0 : Prevu\lignes = 0 : Prevu\arret = 0 : Prevu\etape = 1
  Prevu\tailles[0] = -1 : Prevu\tailles[1] = -1 : Prevu\tailles[2] = -1
  Prevu\gen + 1
  Prevu\nbEtapes = 1 + 2 * Prevu\plusieurs + Bool(Prevu\degrades)
  PrevuMessage = "Calcul du résultat sur toute l'image…"
  SetGadgetText(#GP_Infos, PrevuMessage)
  PrevuFil = CreateThread(@FilPrevu(), @Prevu)
  If PrevuFil = 0
    FilPrevu(@Prevu)
  EndIf
  PrevuDessinerImage()
  PrevuDessinerZones()
EndProcedure

; L'avancement du calcul (appelé par la minuterie de la fenêtre principale)
Procedure PrevuMajAvancement()
  Protected e = Prevu\etape, p
  If PrevuOuverte = 0 Or PrevuFil = 0 Or e = 0 : ProcedureReturn : EndIf
  p = 0
  If Prevu\H > 0 : p = 100 * Prevu\lignes / Prevu\H : EndIf
  If p > 100 : p = 100 : EndIf
  If e = 4
    SetGadgetText(#GP_Infos, PrevuMessage + #LF$ + "Calcul de la taille du sans perte (effort Rapide): " + Str(p) + "%")
  ElseIf e = 5
    SetGadgetText(#GP_Infos, "Calcul de la taille exacte avec l'effort Rapide: " + Str(p) + "%")
  ElseIf e = 6 Or e = 7
    SetGadgetText(#GP_Infos, PrevuMessage + #LF$ + "Calcul de la taille de ±" + Str(Prevu\q[e - 5]) + " (effort Rapide): " + Str(p) + "%")
  ElseIf Prevu\plusieurs
    SetGadgetText(#GP_Infos, "Calcul du résultat sur toute l'image, " + Str(e) + " sur 3 (±" + Str(Prevu\q[e - 1]) + "): " + Str(p) + "%")
  Else
    SetGadgetText(#GP_Infos, "Calcul du résultat sur toute l'image: " + Str(p) + "%")
  EndIf
EndProcedure

; Vue « Plusieurs écarts » : le calcul montré dans la colonne c (1 à 3), du plus petit écart au plus grand
Procedure PrevuCalculDeColonne(c)
  Protected i, j, k
  Protected Dim o(2)
  o(0) = 0 : o(1) = 1 : o(2) = 2
  For i = 0 To 1
    For j = 0 To 1 - i
      If Prevu\q[o(j)] > Prevu\q[o(j + 1)] : k = o(j) : o(j) = o(j + 1) : o(j + 1) = k : EndIf
    Next
  Next
  ProcedureReturn o(c - 1)
EndProcedure

; L'image de droite pour la colonne c d'une zone : 0 l'original, puis selon la vue
Procedure PrevuImageDeColonne(c)
  If c = 0 : ProcedureReturn PrevuImg(0) : EndIf
  Select PrevuVue
    Case 1 : ProcedureReturn PrevuImg(4)
    Case 2 : ProcedureReturn PrevuImg(PrevuCalculDeColonne(c) + 1)
  EndSelect
  ProcedureReturn PrevuImg(1)
EndProcedure

Procedure.s PrevuTitreDeColonne(c)
  Protected k, t.s
  If c = 0 : ProcedureReturn "Original" : EndIf
  Select PrevuVue
    Case 1 : ProcedureReturn "Écarts grossis x16 (gris: rien ne change)"
    Case 2
      k = PrevuCalculDeColonne(c)
      t = "±" + Str(Prevu\q[k])
      If k = 0
        t + " — ton réglage"
      ElseIf Prevu\q[k] < Prevu\q[0]
        t + " — plus fidèle"
      Else
        t + " — plus petit"
      EndIf
      ProcedureReturn t
  EndSelect
  ProcedureReturn "Résultat (" + PrevuNomReglage(Prevu\q[0], Prevu\grille, Prevu\degrades, Prevu\chemin[0]) + ")"
EndProcedure

; (6.3) La phrase qui explique la vue choisie (sous la barre du haut)
Procedure PrevuExplication()
  Protected t.s
  Select PrevuVue
    Case 1 : t = "Vue «Écarts grossis»: à droite, où sont les pertes. Gris moyen: le pixel ne change pas; plus la couleur s'éloigne du gris, plus il change (écarts grossis 16 fois)."
    Case 2 : t = "Vue «Comparer 3 écarts»: à droite, l'original, puis trois écarts avec la même grille, du plus fidèle au plus petit fichier (le tien est marqué «ton réglage»)."
    Default : t = "Vue «Original | Résultat»: à droite, chaque zone en double: l'original, puis le résultat du réglage. La loupe montre la même chose sous la souris."
  EndSelect
  SetGadgetText(#GP_Explication, t)
EndProcedure

; (6.3) La 2e ligne du titre d'une colonne (vue « Comparer 3 écarts ») : sa taille avec l'effort Rapide
Procedure.s PrevuTitre2DeColonne(c)
  Protected k
  If PrevuVue <> 2 Or c = 0 : ProcedureReturn "" : EndIf
  k = PrevuCalculDeColonne(c)
  If Prevu\tailles[k] >= 0 : ProcedureReturn Nombre(Prevu\tailles[k] + #TailleTete) + " octets (Rapide)" : EndIf
  ProcedureReturn "taille: calcul…"
EndProcedure

Procedure PrevuNbColonnes()
  If PrevuVue = 2 And Prevu\plusieurs : ProcedureReturn 4 : EndIf
  ProcedureReturn 2
EndProcedure

; Un morceau (x, y, w, h) d'une image, agrandi z fois sans lissage : une nouvelle image (à libérer), ou 0
Procedure PrevuMorceau(img, x, y, w, h, z)
  Protected m
  If img = 0 Or IsImage(img) = 0 Or w < 1 Or h < 1 : ProcedureReturn 0 : EndIf
  m = GrabImage(img, #PB_Any, x, y, w, h)
  If m = 0 : ProcedureReturn 0 : EndIf
  If z > 1 : ResizeImage(m, w * z, h * z, #PB_Image_Raw) : EndIf
  ProcedureReturn m
EndProcedure

; La zone de gauche : l'image réduite, les zones, la zone en cours de tracé, et la loupe
Procedure PrevuDessinerImage()
  Protected i, x, y, w, h, c, cs, lx, ly, cx, cy, mo, mr, imgR, z = PrevuZoom, t.s, lw
  Protected Dim cz(5)
  If PrevuOuverte = 0 : ProcedureReturn : EndIf
  cz(0) = RGB(255, 200, 0) : cz(1) = RGB(0, 200, 255) : cz(2) = RGB(255, 80, 200)
  cz(3) = RGB(120, 255, 80) : cz(4) = RGB(255, 120, 40) : cz(5) = RGB(180, 140, 255)
  ; la loupe : ses deux morceaux d'abord (pas pendant le tracé d'une zone)
  If PrevuSourisX >= 0 And PrevuGlisse = 0
    cs = #PrevuLoupe / z
    w = PrevuMin(cs, Prevu\W) : h = PrevuMin(cs, Prevu\H)
    x = PrevuSourisX - w / 2 : y = PrevuSourisY - h / 2
    If x > Prevu\W - w : x = Prevu\W - w : EndIf
    If y > Prevu\H - h : y = Prevu\H - h : EndIf
    If x < 0 : x = 0 : EndIf
    If y < 0 : y = 0 : EndIf
    mo = PrevuMorceau(PrevuImg(0), x, y, w, h, z)
    imgR = PrevuImg(1)
    If PrevuVue = 1 : imgR = PrevuImg(4) : EndIf
    If PrevuPret : mr = PrevuMorceau(imgR, x, y, w, h, z) : EndIf
  EndIf
  If StartDrawing(CanvasOutput(#GP_Image))
    Box(0, 0, OutputWidth(), OutputHeight(), RGB(236, 236, 236))
    If PrevuImgPetite And IsImage(PrevuImgPetite)
      DrawImage(ImageID(PrevuImgPetite), PrevuX0, PrevuY0)
    EndIf
    DrawingMode(#PB_2DDrawing_Outlined)
    For i = 0 To PrevuNbZ - 1
      c = cz(i % 6)
      x = PrevuX0 + PrevuZ(i)\x * PrevuEchelle : y = PrevuY0 + PrevuZ(i)\y * PrevuEchelle
      w = PrevuMax(2, PrevuZ(i)\w * PrevuEchelle) : h = PrevuMax(2, PrevuZ(i)\h * PrevuEchelle)
      Box(x, y, w, h, c) : Box(x - 1, y - 1, w + 2, h + 2, c)
    Next
    If PrevuGlisse
      x = PrevuX0 + PrevuMin(PrevuGx0, PrevuGx1) * PrevuEchelle : y = PrevuY0 + PrevuMin(PrevuGy0, PrevuGy1) * PrevuEchelle
      w = PrevuMax(2, Abs(PrevuGx1 - PrevuGx0) * PrevuEchelle) : h = PrevuMax(2, Abs(PrevuGy1 - PrevuGy0) * PrevuEchelle)
      Box(x, y, w, h, RGB(255, 255, 255)) : Box(x - 1, y - 1, w + 2, h + 2, RGB(0, 0, 0))
    EndIf
    DrawingMode(#PB_2DDrawing_Default)
    For i = 0 To PrevuNbZ - 1
      x = PrevuX0 + PrevuZ(i)\x * PrevuEchelle : y = PrevuY0 + PrevuZ(i)\y * PrevuEchelle
      Box(x - 1, y - 17, 15, 16, cz(i % 6))
      DrawText(x + 2, y - 17, Str(i + 1), RGB(0, 0, 0), cz(i % 6))
    Next
    ; la loupe, près de la souris (de l'autre côté si elle ne tient pas)
    If mo
      lw = ImageWidth(mo)
      cx = PrevuEcranX : cy = PrevuEcranY
      lx = cx + 24 : ly = cy + 24
      If lx + 2 * lw + 12 > OutputWidth() : lx = cx - 24 - (2 * lw + 12) : EndIf
      If ly + ImageHeight(mo) + 24 > OutputHeight() : ly = cy - 24 - (ImageHeight(mo) + 24) : EndIf
      If lx < 0 : lx = 0 : EndIf
      If ly < 0 : ly = 0 : EndIf
      Box(lx, ly, 2 * lw + 12, ImageHeight(mo) + 26, RGB(30, 30, 30))
      t = "Loupe x" + Str(z) + ": original"
      DrawText(lx + 4, ly + 3, t, RGB(255, 255, 255), RGB(30, 30, 30))
      DrawImage(ImageID(mo), lx + 4, ly + 22)
      If mr
        If PrevuVue = 1
          DrawText(lx + lw + 8, ly + 3, "écarts grossis", RGB(255, 220, 120), RGB(30, 30, 30))
        Else
          DrawText(lx + lw + 8, ly + 3, "résultat", RGB(255, 220, 120), RGB(30, 30, 30))
        EndIf
        DrawImage(ImageID(mr), lx + lw + 8, ly + 22)
      Else
        DrawText(lx + lw + 8, ly + 3, "résultat: calcul…", RGB(255, 220, 120), RGB(30, 30, 30))
      EndIf
      ; la croix sous la souris
      Line(cx - 8, cy, 17, 1, RGB(255, 0, 0)) : Line(cx, cy - 8, 1, 17, RGB(255, 0, 0))
    EndIf
    StopDrawing()
  EndIf
  If mo : FreeImage(mo) : EndIf
  If mr : FreeImage(mr) : EndIf
EndProcedure

; La partie de droite : chaque zone, original | résultat (ou écarts, ou plusieurs écarts), au zoom choisi
Procedure PrevuDessinerZones()
  Protected i, c, nc = PrevuNbColonnes(), z, lz, hz, y, lmax, htot, img, m, x, t.s, ht = 18
  Protected Dim zz(#PrevuZonesMax - 1)
  If PrevuVue = 2 : ht = 34 : EndIf
  If PrevuOuverte = 0 : ProcedureReturn : EndIf
  ; le zoom de chaque zone : plus petit si elle deviendrait trop grande, ou si toutes ses colonnes ne tiennent pas dans
  ; la largeur visible (6.3 : avant, les dernières colonnes étaient cachées à droite) ; puis la place nécessaire
  lmax = GadgetWidth(#GP_Defile) - 30 : htot = 34
  For i = 0 To PrevuNbZ - 1
    z = PrevuZoom
    While z > 1 And (PrevuZ(i)\w * z > #PrevuGrandMax Or PrevuZ(i)\h * z > #PrevuGrandMax Or 10 + nc * (PrevuZ(i)\w * z + 10) > lmax)
      z = z / 2
    Wend
    zz(i) = z
    lz = 10 + nc * (PrevuZ(i)\w * z + 10)
    If lz > lmax : lmax = lz : EndIf
    htot + 22 + ht + PrevuZ(i)\h * z + 16
  Next
  If PrevuNbZ = 0 : htot = 120 : EndIf
  If lmax < 100 : lmax = 100 : EndIf
  SetGadgetAttribute(#GP_Defile, #PB_ScrollArea_InnerWidth, lmax)
  SetGadgetAttribute(#GP_Defile, #PB_ScrollArea_InnerHeight, htot)
  ResizeGadget(#GP_Zones, 0, 0, lmax, htot)
  If StartDrawing(CanvasOutput(#GP_Zones))
    Box(0, 0, OutputWidth(), OutputHeight(), RGB(240, 240, 240))
    DrawingMode(#PB_2DDrawing_Transparent)
    If PrevuNbZ = 0
      DrawText(10, 10, "Aucune zone: trace une zone sur l'image, à gauche, en glissant la souris.", RGB(0, 0, 0))
      DrawText(10, 30, "Clic droit sur une zone pour l'enlever. " + Str(#PrevuZonesMax) + " zones au plus.", RGB(80, 80, 80))
    Else
      DrawText(10, 8, "Tes zones au zoom x" + Str(PrevuZoom) + " (pixels nets, sans lissage)", RGB(0, 0, 0))
    EndIf
    StopDrawing()
  EndIf
  y = 34
  For i = 0 To PrevuNbZ - 1
    z = zz(i) : lz = PrevuZ(i)\w * z : hz = PrevuZ(i)\h * z
    t = "Zone " + Str(i + 1) + ": " + Str(PrevuZ(i)\w) + " × " + Str(PrevuZ(i)\h) + " pixels, à (" + Str(PrevuZ(i)\x) + ", " + Str(PrevuZ(i)\y) + ")"
    If z <> PrevuZoom : t + ", zoom x" + Str(z) + " ici (pour que les " + Str(nc) + " images tiennent)" : EndIf
    If StartDrawing(CanvasOutput(#GP_Zones))
      DrawingMode(#PB_2DDrawing_Transparent)
      DrawText(10, y, t, RGB(0, 0, 0))
      StopDrawing()
    EndIf
    y + 22
    For c = 0 To nc - 1
      x = 10 + c * (lz + 10)
      img = PrevuImageDeColonne(c)
      m = 0
      If img And (c = 0 Or PrevuPret) : m = PrevuMorceau(img, PrevuZ(i)\x, PrevuZ(i)\y, PrevuZ(i)\w, PrevuZ(i)\h, z) : EndIf
      If StartDrawing(CanvasOutput(#GP_Zones))
        DrawingMode(#PB_2DDrawing_Transparent)
        ClipOutput(x, y, PrevuMax(lz, 40), ht)             ; le titre ne déborde pas sur la colonne voisine
        DrawText(x, y, PrevuTitreDeColonne(c), RGB(60, 60, 60))
        If ht > 18 : DrawText(x, y + 16, PrevuTitre2DeColonne(c), RGB(60, 60, 60)) : EndIf
        UnclipOutput()
        DrawingMode(#PB_2DDrawing_Default)
        If m
          DrawImage(ImageID(m), x, y + ht)
        Else
          Box(x, y + ht, lz, hz, RGB(200, 200, 200))
          DrawingMode(#PB_2DDrawing_Transparent)
          DrawText(x + 6, y + ht + 6, "calcul…", RGB(60, 60, 60))
        EndIf
        StopDrawing()
      EndIf
      If m : FreeImage(m) : EndIf
    Next
    y + ht + hz + 16
  Next
EndProcedure

; L'original réduit à la taille de la zone de gauche (proportions gardées ; une petite image est agrandie, pixels nets)
Procedure PrevuMajPetite()
  Protected lc, hc, la, ha
  If PrevuImgPetite : FreeImage(PrevuImgPetite) : PrevuImgPetite = 0 : EndIf
  If PrevuImg(0) = 0 : ProcedureReturn : EndIf
  lc = GadgetWidth(#GP_Image) - 4 : hc = GadgetHeight(#GP_Image) - 4
  If lc < 2 Or hc < 2 : ProcedureReturn : EndIf
  If Prevu\W * hc > Prevu\H * lc
    la = lc : ha = Prevu\H * lc / Prevu\W
  Else
    ha = hc : la = Prevu\W * hc / Prevu\H
  EndIf
  If la < 1 : la = 1 : EndIf
  If ha < 1 : ha = 1 : EndIf
  PrevuImgPetite = CopyImage(PrevuImg(0), #PB_Any)
  If PrevuImgPetite
    If la < Prevu\W
      ResizeImage(PrevuImgPetite, la, ha, #PB_Image_Smooth)
    ElseIf la > Prevu\W
      ResizeImage(PrevuImgPetite, la, ha, #PB_Image_Raw)
    EndIf
  EndIf
  PrevuEchelle = la * 1.0 / Prevu\W           ; (* 1.0 : division en virgule, pas entière)
  PrevuX0 = (GadgetWidth(#GP_Image) - la) / 2 : PrevuY0 = (GadgetHeight(#GP_Image) - ha) / 2
EndProcedure

; La place de chaque élément selon la taille de la fenêtre : l'image à gauche, les zones à droite, le texte et les
; boutons en bas
Procedure PrevuDisposer()
  Protected lf, hf, lg, yb
  If PrevuOuverte = 0 : ProcedureReturn : EndIf
  lf = WindowWidth(#FenPrevu) : hf = WindowHeight(#FenPrevu)
  yb = hf - 66
  lg = (lf - 30) / 2
  ResizeGadget(#GP_TexteEcart, 10, 13, 52, 20)
  ResizeGadget(#GP_Ecart, 64, 9, 100, 26)
  ResizeGadget(#GP_Grille, 172, 9, 120, 26)
  ResizeGadget(#GP_Degrades, 302, 11, 166, 22)
  ResizeGadget(#GP_TexteZoom, 480, 13, 46, 20)
  ResizeGadget(#GP_Zoom1, 528, 11, 44, 22)
  ResizeGadget(#GP_Zoom2, 574, 11, 44, 22)
  ResizeGadget(#GP_Zoom4, 620, 11, 44, 22)
  ResizeGadget(#GP_Zoom8, 666, 11, 44, 22)
  ResizeGadget(#GP_TexteVue, 722, 13, 36, 20)
  ResizeGadget(#GP_VueResultat, 760, 11, 150, 22)
  ResizeGadget(#GP_VueEcarts, 914, 11, 124, 22)
  ResizeGadget(#GP_VuePlusieurs, 1042, 11, 150, 22)
  ResizeGadget(#GP_Explication, 10, 42, lf - 20, 20)
  ResizeGadget(#GP_Image, 10, 66, lg, yb - 74)
  ResizeGadget(#GP_Aide, 10, yb - 4, lg, 18)
  ResizeGadget(#GP_Defile, 20 + lg, 66, lf - 30 - lg, yb - 74)
  ResizeGadget(#GP_Infos, 10, yb + 16, lf - 540, 46)
  ResizeGadget(#GP_Effacer, lf - 520, yb + 22, 150, 30)
  ResizeGadget(#GP_Compresser, lf - 362, yb + 22, 240, 30)
  ResizeGadget(#GP_Fermer, lf - 114, yb + 22, 104, 30)
  PrevuMajPetite()
  PrevuDessinerImage()
  PrevuDessinerZones()
EndProcedure

; Les éléments qui dépendent du réglage : « Grille » et « Dégradés préservés » comme dans la fenêtre principale
Procedure PrevuMajEtats()
  Protected q = PrevuEcartDuChoix(GetGadgetState(#GP_Ecart)), g = GetGadgetState(#GP_Grille)
  DisableGadget(#GP_Grille, Bool(q = 0))
  DisableGadget(#GP_Degrades, Bool(q = 0 Or g = 1 Or g = 3))
EndProcedure

; Ouvre la fenêtre (l'image ouverte dans la fenêtre principale, avec le réglage choisi là-bas)
Procedure OuvrirPrevu()
  Protected W, H, n.q, *rgba, *p, *q, i.q, opaque = #True, larg, haut, qq, gen
  If PrevuOuverte Or ImageSource = 0 Or SourceJpeg Or FilTravail : ProcedureReturn : EndIf
  W = ImageWidth(ImageSource) : H = ImageHeight(ImageSource) : n = W * H
  *rgba = AllocateMemory(n * 4 + 64)
  If *rgba = 0 Or LirePixels(ImageSource, *rgba) = #False
    MessageRequester(#NomLogiciel, "Impossible de lire les pixels de cette image.", #PB_MessageRequester_Error)
    If *rgba : FreeMemory(*rgba) : EndIf
    ProcedureReturn
  EndIf
  For i = 0 To n - 1
    If PeekA(*rgba + i * 4 + 3) <> 255 : opaque = #False : Break : EndIf
  Next
  gen = Prevu\gen : FillMemory(@Prevu, SizeOf(PrevuCalcul), 0) : Prevu\gen = gen + 1000   ; (les numéros de calcul ne reviennent pas)
  If opaque                                    ; pas de transparence : 3 canaux (RGB), comme la compression
    *p = *rgba : *q = *rgba
    For i = 0 To n - 1
      PokeA(*q, PeekA(*p)) : PokeA(*q + 1, PeekA(*p + 1)) : PokeA(*q + 2, PeekA(*p + 2))
      *p + 4 : *q + 3
    Next
    Prevu\NC = 3
  Else
    Prevu\NC = 4
  EndIf
  Prevu\W = W : Prevu\H = H : Prevu\orig = *rgba
  PrevuImg(0) = CreerImage(W, H, Prevu\NC, *rgba)
  If PrevuImg(0) = 0
    FreeMemory(*rgba) : Prevu\orig = 0
    MessageRequester(#NomLogiciel, "Pas assez de mémoire pour la prévisualisation.", #PB_MessageRequester_Error)
    ProcedureReturn
  EndIf
  larg = 1600 : haut = 900
  If ExamineDesktops()
    larg = DesktopWidth(0) * 9 / 10 : haut = DesktopHeight(0) * 85 / 100
  EndIf
  If larg < 1200 : larg = 1200 : EndIf
  If haut < 700 : haut = 700 : EndIf
  If OpenWindow(#FenPrevu, 0, 0, larg, haut, "Prévisualisation - " + GetFilePart(FichierSource) + ", " + Str(W) + " × " + Str(H), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible, WindowID(#Fen)) = 0
    FreeImage(PrevuImg(0)) : PrevuImg(0) = 0 : FreeMemory(*rgba) : Prevu\orig = 0
    ProcedureReturn
  EndIf
  WindowBounds(#FenPrevu, 1200, 700, #PB_Ignore, #PB_Ignore)
  TextGadget(#GP_TexteEcart, 0, 0, 10, 10, "Qualité:")
  ComboBoxGadget(#GP_Ecart, 0, 0, 10, 10)
  AddGadgetItem(#GP_Ecart, -1, "Sans perte") : AddGadgetItem(#GP_Ecart, -1, "±1") : AddGadgetItem(#GP_Ecart, -1, "±2")
  AddGadgetItem(#GP_Ecart, -1, "±4") : AddGadgetItem(#GP_Ecart, -1, "±8") : AddGadgetItem(#GP_Ecart, -1, "±16")
  AddGadgetItem(#GP_Ecart, -1, "±32")
  ComboBoxGadget(#GP_Grille, 0, 0, 10, 10)
  AddGadgetItem(#GP_Grille, -1, "Grille: non") : AddGadgetItem(#GP_Grille, -1, "Grille: oui") : AddGadgetItem(#GP_Grille, -1, "Grille: Auto")
  AddGadgetItem(#GP_Grille, -1, "Grille: zones")
  CheckBoxGadget(#GP_Degrades, 0, 0, 10, 10, "Dégradés préservés")
  TextGadget(#GP_TexteZoom, 0, 0, 10, 10, "Zoom:")
  OptionGadget(#GP_Zoom1, 0, 0, 10, 10, "x1")
  OptionGadget(#GP_Zoom2, 0, 0, 10, 10, "x2")
  OptionGadget(#GP_Zoom4, 0, 0, 10, 10, "x4")
  OptionGadget(#GP_Zoom8, 0, 0, 10, 10, "x8")
  TextGadget(#GP_TexteVue, 0, 0, 10, 10, "Vue:")
  OptionGadget(#GP_VueResultat, 0, 0, 10, 10, "Original | Résultat")
  OptionGadget(#GP_VueEcarts, 0, 0, 10, 10, "Écarts grossis")
  OptionGadget(#GP_VuePlusieurs, 0, 0, 10, 10, "Comparer 3 écarts")
  TextGadget(#GP_Explication, 0, 0, 10, 10, "")
  GadgetToolTip(#GP_Ecart, "Le réglage à essayer (comme «Qualité» dans la fenêtre principale)." + #LF$ + "À l'ouverture: celui de la fenêtre principale.")
  GadgetToolTip(#GP_Grille, "Comment les couleurs sont changées: Non (le ±N habituel), Oui (une grille régulière), Auto (la grille seulement si l'image a peu de zones lisses), Zones (plus fort là où la texture le cache)." + #LF$ + "Comme dans la fenêtre principale.")
  GadgetToolTip(#GP_Degrades, "Avec le ±N habituel: évite les marches dans les dégradés lisses, mais le fichier est plus gros.")
  GadgetToolTip(#GP_Zoom1, "Le zoom des zones (à droite) et de la loupe; les pixels sont agrandis en carrés nets.")
  GadgetToolTip(#GP_Zoom2, "Le zoom des zones (à droite) et de la loupe; les pixels sont agrandis en carrés nets.")
  GadgetToolTip(#GP_Zoom4, "Le zoom des zones (à droite) et de la loupe; les pixels sont agrandis en carrés nets.")
  GadgetToolTip(#GP_Zoom8, "Le zoom des zones (à droite) et de la loupe; les pixels sont agrandis en carrés nets." + #LF$ + "Si une zone ne tient pas à ce zoom, elle est montrée un peu plus petite.")
  GadgetToolTip(#GP_VueResultat, "Chaque zone en double: l'original, puis le résultat du réglage.")
  GadgetToolTip(#GP_VueEcarts, "Où sont les pertes: gris moyen là où l'image ne change pas; plus la couleur s'éloigne du gris, plus le pixel change (écarts grossis 16 fois).")
  GadgetToolTip(#GP_VuePlusieurs, "Ton réglage et deux autres écarts avec la même grille, côte à côte, avec leur taille: un plus fidèle, un plus petit." + #LF$ + "Le calcul est fait trois fois (plus long).")
  CanvasGadget(#GP_Image, 0, 0, 10, 10, #PB_Canvas_Border)
  GadgetToolTip(#GP_Image, "Glisse la souris pour tracer une zone; clic droit sur une zone pour l'enlever. La loupe suit la souris.")
  TextGadget(#GP_Aide, 0, 0, 10, 10, "Glisse la souris sur l'image pour tracer une zone (clic droit sur une zone: l'enlever).")
  ScrollAreaGadget(#GP_Defile, 0, 0, 10, 10, 100, 100, 30)
  CanvasGadget(#GP_Zones, 0, 0, 100, 100)
  CloseGadgetList()
  TextGadget(#GP_Infos, 0, 0, 10, 10, "")
  ButtonGadget(#GP_Effacer, 0, 0, 10, 10, "Effacer les zones")
  ButtonGadget(#GP_Compresser, 0, 0, 10, 10, "Compresser avec ce réglage…")
  ButtonGadget(#GP_Fermer, 0, 0, 10, 10, "Fermer")
  GadgetToolTip(#GP_Effacer, "Enlève toutes les zones.")
  GadgetToolTip(#GP_Compresser, "Ferme cette fenêtre, met ce réglage dans la fenêtre principale, et lance la compression (le programme demande où enregistrer).")
  GadgetToolTip(#GP_Fermer, "Ferme cette fenêtre sans rien changer.")
  ; le réglage de la fenêtre principale
  qq = 0
  If GetGadgetState(#G_PM1) : qq = 1
  ElseIf GetGadgetState(#G_PM2) : qq = 2
  ElseIf GetGadgetState(#G_PM4) : qq = 4
  ElseIf GetGadgetState(#G_PM8) : qq = 8
  ElseIf GetGadgetState(#G_PM16) : qq = 16
  ElseIf GetGadgetState(#G_PM32) : qq = 32
  EndIf
  SetGadgetState(#GP_Ecart, PrevuChoixDeLEcart(qq))
  SetGadgetState(#GP_Grille, GetGadgetState(#G_Grille))
  SetGadgetState(#GP_Degrades, GetGadgetState(#G_Degrades))
  PrevuZoom = 4 : SetGadgetState(#GP_Zoom4, 1)
  PrevuVue = 0 : SetGadgetState(#GP_VueResultat, 1)
  PrevuNbZ = 0 : PrevuGlisse = 0 : PrevuSourisX = -1 : PrevuSourisY = -1
  PrevuOuverte = 1
  PrevuMajEtats()
  PrevuExplication()
  ReglerBulles()                        ; (6.3) info-bulles sur plusieurs lignes, affichées longtemps
  BindEvent(#PB_Event_SizeWindow, @PrevuDisposer(), #FenPrevu)
  DisableWindow(#Fen, #True)
  PrevuDisposer()
  HideWindow(#FenPrevu, #False)
  PrevuLancer()
EndProcedure

; Ferme la fenêtre (le calcul en cours est arrêté) ; la fenêtre principale revient
Procedure FermerPrevu()
  If PrevuOuverte = 0 : ProcedureReturn : EndIf
  PrevuArreter()
  UnbindEvent(#PB_Event_SizeWindow, @PrevuDisposer(), #FenPrevu)
  PrevuOuverte = 0
  CloseWindow(#FenPrevu)
  If PrevuImgPetite : FreeImage(PrevuImgPetite) : PrevuImgPetite = 0 : EndIf
  If PrevuImg(0) : FreeImage(PrevuImg(0)) : PrevuImg(0) = 0 : EndIf
  If Prevu\orig : FreeMemory(Prevu\orig) : Prevu\orig = 0 : EndIf
  DisableWindow(#Fen, #False)
  SetActiveWindow(#Fen)
EndProcedure

; « Compresser avec ce réglage » : le réglage passe dans la fenêtre principale, puis la compression habituelle
Procedure PrevuCompresser()
  Protected q = PrevuEcartDuChoix(GetGadgetState(#GP_Ecart)), g = GetGadgetState(#GP_Grille), d = GetGadgetState(#GP_Degrades)
  FermerPrevu()
  Select q
    Case 0 : SetGadgetState(#G_SansPerte, 1)
    Case 1 : SetGadgetState(#G_PM1, 1)
    Case 2 : SetGadgetState(#G_PM2, 1)
    Case 4 : SetGadgetState(#G_PM4, 1)
    Case 8 : SetGadgetState(#G_PM8, 1)
    Case 16 : SetGadgetState(#G_PM16, 1)
    Case 32 : SetGadgetState(#G_PM32, 1)
  EndSelect
  If g >= 0 : SetGadgetState(#G_Grille, g) : EndIf
  SetGadgetState(#G_Degrades, d)
  MajChoix()
  LancerCompression()
EndProcedure

; La position de la souris sur la zone de gauche -> le pixel de l'image (-1 hors de l'image)
Procedure PrevuSouris()
  Protected mx = GetGadgetAttribute(#GP_Image, #PB_Canvas_MouseX), my = GetGadgetAttribute(#GP_Image, #PB_Canvas_MouseY), x, y
  PrevuEcranX = mx : PrevuEcranY = my
  If PrevuEchelle <= 0 : PrevuSourisX = -1 : PrevuSourisY = -1 : ProcedureReturn : EndIf
  x = Int((mx - PrevuX0) / PrevuEchelle) : y = Int((my - PrevuY0) / PrevuEchelle)
  If mx < PrevuX0 Or my < PrevuY0 Or x < 0 Or y < 0 Or x >= Prevu\W Or y >= Prevu\H
    PrevuSourisX = -1 : PrevuSourisY = -1
  Else
    PrevuSourisX = x : PrevuSourisY = y
  EndIf
EndProcedure

; Une zone tracée : rangée dans la liste (la plus ancienne part s'il y en a déjà #PrevuZonesMax)
Procedure PrevuAjouterZone(x0, y0, x1, y1)
  Protected x = PrevuMin(x0, x1), y = PrevuMin(y0, y1), w = Abs(x1 - x0) + 1, h = Abs(y1 - y0) + 1, i
  If x < 0 : w + x : x = 0 : EndIf
  If y < 0 : h + y : y = 0 : EndIf
  If x + w > Prevu\W : w = Prevu\W - x : EndIf
  If y + h > Prevu\H : h = Prevu\H - y : EndIf
  If w < 4 Or h < 4 : ProcedureReturn : EndIf
  If PrevuNbZ = #PrevuZonesMax
    For i = 1 To #PrevuZonesMax - 1
      PrevuZ(i - 1) = PrevuZ(i)
    Next
    PrevuNbZ - 1
  EndIf
  PrevuZ(PrevuNbZ)\x = x : PrevuZ(PrevuNbZ)\y = y : PrevuZ(PrevuNbZ)\w = w : PrevuZ(PrevuNbZ)\h = h
  PrevuNbZ + 1
EndProcedure

; Clic droit : enlève la dernière zone tracée sous la souris
Procedure PrevuEnleverZone(x, y)
  Protected i, j
  For i = PrevuNbZ - 1 To 0 Step -1
    If x >= PrevuZ(i)\x And y >= PrevuZ(i)\y And x < PrevuZ(i)\x + PrevuZ(i)\w And y < PrevuZ(i)\y + PrevuZ(i)\h
      For j = i To PrevuNbZ - 2
        PrevuZ(j) = PrevuZ(j + 1)
      Next
      PrevuNbZ - 1
      ProcedureReturn
    EndIf
  Next
EndProcedure

; Les événements des éléments de la fenêtre (appelé par la boucle des événements)
Procedure PrevuEvenement(g, et)
  If PrevuOuverte = 0 : ProcedureReturn : EndIf   ; (un événement resté après la fermeture)
  Select g
    Case #GP_Image
      Select et
        Case #PB_EventType_LeftButtonDown
          PrevuSouris()
          If PrevuSourisX >= 0
            PrevuGlisse = 1 : PrevuGx0 = PrevuSourisX : PrevuGy0 = PrevuSourisY : PrevuGx1 = PrevuGx0 : PrevuGy1 = PrevuGy0
          EndIf
          PrevuDessinerImage()
        Case #PB_EventType_MouseMove
          PrevuSouris()
          If PrevuGlisse
            ; pendant le tracé, la souris peut sortir de l'image : le coin suit, borné à l'image
            PrevuGx1 = Int((PrevuEcranX - PrevuX0) / PrevuEchelle) : PrevuGy1 = Int((PrevuEcranY - PrevuY0) / PrevuEchelle)
            If PrevuGx1 < 0 : PrevuGx1 = 0 : EndIf
            If PrevuGy1 < 0 : PrevuGy1 = 0 : EndIf
            If PrevuGx1 > Prevu\W - 1 : PrevuGx1 = Prevu\W - 1 : EndIf
            If PrevuGy1 > Prevu\H - 1 : PrevuGy1 = Prevu\H - 1 : EndIf
          EndIf
          PrevuDessinerImage()
        Case #PB_EventType_LeftButtonUp
          If PrevuGlisse
            PrevuGlisse = 0
            PrevuAjouterZone(PrevuGx0, PrevuGy0, PrevuGx1, PrevuGy1)
            PrevuDessinerImage()
            PrevuDessinerZones()
          EndIf
        Case #PB_EventType_RightButtonDown
          PrevuSouris()
          If PrevuSourisX >= 0
            PrevuEnleverZone(PrevuSourisX, PrevuSourisY)
            PrevuDessinerImage()
            PrevuDessinerZones()
          EndIf
        Case #PB_EventType_MouseLeave
          If PrevuGlisse = 0
            PrevuSourisX = -1 : PrevuSourisY = -1
            PrevuDessinerImage()
          EndIf
      EndSelect
    Case #GP_Ecart, #GP_Grille
      If et = #PB_EventType_Change
        PrevuMajEtats()
        PrevuLancer()
      EndIf
    Case #GP_Degrades
      PrevuLancer()
    Case #GP_Zoom1, #GP_Zoom2, #GP_Zoom4, #GP_Zoom8
      Select g
        Case #GP_Zoom1 : PrevuZoom = 1
        Case #GP_Zoom2 : PrevuZoom = 2
        Case #GP_Zoom4 : PrevuZoom = 4
        Case #GP_Zoom8 : PrevuZoom = 8
      EndSelect
      PrevuDessinerImage()
      PrevuDessinerZones()
    Case #GP_VueResultat, #GP_VueEcarts, #GP_VuePlusieurs
      Select g
        Case #GP_VueResultat : PrevuVue = 0
        Case #GP_VueEcarts : PrevuVue = 1
        Case #GP_VuePlusieurs : PrevuVue = 2
      EndSelect
      PrevuExplication()
      If PrevuVue = 2 And Prevu\plusieurs = 0 And PrevuEcartDuChoix(GetGadgetState(#GP_Ecart)) > 0
        PrevuLancer()                   ; les deux autres écarts ne sont pas encore calculés
      Else
        PrevuDessinerImage()
        PrevuDessinerZones()
      EndIf
    Case #GP_Effacer
      PrevuNbZ = 0
      PrevuDessinerImage()
      PrevuDessinerZones()
    Case #GP_Compresser
      PrevuCompresser()
    Case #GP_Fermer
      FermerPrevu()
  EndSelect
EndProcedure
