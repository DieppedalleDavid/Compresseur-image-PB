; ClaudeImg2.pbi : le codeur sans perte de « l'autre Claude » (son ClaudeImg2.pb FINAL du 11 novembre 2026, 100 %
; PureBasic : ses records Dofus 1 046 044 et Sacred 2 3 064 094, avec ses « réglages fins » dans l'en-tête du flux),
; rangé dans un module pour PB-SuperImageCompressor (bêta 6.4 ; sa version finale : bêta 7.1). Fabriqué par
; outils/fait_ci2_v2.py (ne pas modifier à la main) ; (bêta 6.6) plus Sonde() et Morceau(), ajoutés par
; outils/fait_ci2b_v2.py, pour sa version en C (ClaudeImg2C.pbi).
; Le calcul du codeur est le sien, ligne pour ligne. Changements : dans un module (ses noms ne se mêlent pas à ceux du
; programme) ; sa fenêtre de test enlevée ; l'avancement publié pour le programme et l'arrêt demandé lu ; le flux écrit
; dans la place donnée par le programme ; un manque de mémoire rapporté au lieu d'un plantage ; ses fenêtres d'erreur
; remplacées par des codes d'erreur. Le choix des réglages (2 profils x 2 sens de lecture, essayés sur 3 morceaux de
; 128 x 96 avec de petites tables) est le sien.
; Un seul travail à la fois : tout son état est dans des variables globales du module.
; Mémoire : environ 4,6 Go avec les tables de 2^28 (son meilleur réglage), 2,6 Go (2^27), 1,1 Go (2^25). La relecture
; demande la même mémoire (les tables sont écrites dans l'en-tête du flux).
; Fichier en UTF-8 avec BOM, fins de ligne LF.

DeclareModule ClaudeImg2
  ; Mémoire de travail (octets, environ) pour une image W x H avec des tables de 2^tables cases (25 à 28)
  Declare.q Memoire(W, H, tables)
  ; Compresse W x H pixels R, G, B (3 octets par pixel, ligne par ligne) dans *sortie (tailleMax octets) : d'abord le
  ; choix des réglages (12 petits essais, *essais compte ceux qui sont faits), puis l'image entière avec des tables de
  ; 2^tables cases. *lignes : lignes faites (de 0 à H) ; *octets : octets déjà écrits ; *arret : 1 = arrêt demandé.
  ; Rend la taille du flux, ou -1 (échec), -2 (arrêté), -3 (mémoire).
  Declare.q Compresser(*pixels, W, H, *sortie, tailleMax.q, tables, *lignes, *octets, *essais, *arret)
  ; Relit un flux dans *pixels (W x H x 3 octets) : 1 (bon), 0 (flux abîmé, ou d'une autre image), -2 (arrêté),
  ; -3 (mémoire). *lignes : lignes faites ; *arret : 1 = arrêt demandé.
  Declare.q Decompresser(*flux, taille.q, *pixels, W, H, *lignes, *arret)
  ; La mémoire que demandera la relecture d'un flux (son en-tête), 0 s'il est trop court
  Declare.q MemoireDuFlux(*flux, taille.q)
  ; Les réglages d'un flux en clair (« profil Dofus, lecture par colonnes, tables de 2^28 » ; court : « profil Dofus,
  ; colonnes »)
  Declare.s TexteReglages(*flux, taille.q, court = 0)
  ; (bêta 6.6) Quelques lignes du codeur faites par ce compilateur, sur des valeurs choisies, rangées dans *res (256
  ; octets) : la version en C (ClaudeImg2C.pbi) les compare pour compter les nombres à virgule de la même façon
  Declare Sonde(*res)
  ; (bêta 6.6) Code un morceau de 16 x 16 pixels du centre de l'image (profil p : 0 = Dofus, 1 = Sacred 2 ; lecture par
  ; lignes ; tables de 2^16) dans *sortie (place octets) ; rend sa taille. Pour vérifier la version en C.
  Declare.q Morceau(*src, larg, haut, *sortie, place.q, p)
EndDeclareModule

Module ClaudeImg2
EnableExplicit

#NRM1  = 122                ; devinettes fixes (par espace de couleurs)
#NPMAX = 255                ; devinettes au maximum (2 espaces + 8 OLS + 3 mélangées)
#NLSM  = 40                 ; contextes stationnaires (par bit)
#NCM   = 31                 ; contextes adaptatifs (par octet et par espace)
#NS    = 23                 ; jeux de poids du mélangeur
#OMAX  = 33
#RBITS = 23                 ; table des répétitions
#NNI   = 40                 ; réseau : entrées
#NNH   = 16                 ; réseau : neurones cachés

; ---------------- réglages fixes ----------------
Global gRMP.f = 0.4, gRS4.f = 1.16, gLRM.f = 0.0006, gLRC.f = 0.0002
Global gLDEC.f = 30000, gLDECI = 30000
Global gCML = 60, gLSML = 1023, gRMLIM = 65535, gFR = 3
Global gRMPdef.f = 0.4, gLRMdef.f = 0.0006, gLRCdef.f = 0.0002   ; valeurs par défaut (comme la version C)

; ---------------- réglages choisis par image (écrits dans l'en-tête) ----------------
Global gTF, gO1, gO2, gROT, gNVX, gV0, gCMB, gV1, gV2 = 3, gR4, gXOLS, gSSE, gFC, gNN, gTCB = 25, gTLB = 25
Global gLRI.f = 0.0009, gLRI0.f = 0.0025
; tailles qui en découlent
Global gNRM, gNOLS, gNXP, gNPR, gNCMT

; ---------------- état global ----------------
Global gMode, gWP, gHP, gPSH
Global *gB, *gBV0, *gBV1, *gBV2, gpos, gx, gline, gw, gcolor, gRing
Global *gOut, gOutPos, gOutSize, *gIn, gInPos, gInLen
Global gX1.q, gX2.q, gXX.q
Global gK1.q, gK2.q, gK3.q, gK4.q, gFAST0.q
Global gProgresGadget = -1, gT0.q, gTotal, gEtape$
; (PB-SuperImageCompressor) l'avancement publié pour le programme, sa demande d'arrêt, les erreurs
Global *gLignes, *gOctets, *gArret, gHautProg, gStop, gErreur   ; gErreur : 1 interne, 2 place pleine, 3 mémoire

Global Dim STRT.f(4095)
Global Dim SQT.f(4096)
Global Dim DT.f(1023)
Global Dim RUNS.f(255)
Global Dim LOSST.a(4095)
Global Dim PRED.w(#NPMAX)
Global Dim SPREAD.a(#NPMAX)
Global gCidx
Global Dim LOSSB.a(0)
Global Dim ERRB.a(0)
Global Dim ERRS.b(0)
Global Dim BESTB.u(0)

; tables de contextes : TL (stationnaire) à l'adresse 0, TC (adaptatif) à l'adresse 2^TLB
; une case = compteur rapide (16 bits) << 48 | vérification (16 bits) << 32 | probabilité (22 bits) << 10 | nombre (10 bits)
Global Dim TQ.q(0)
; table des répétitions : vérification (16 bits) << 32 | valeur (32 bits)
Global Dim RQ.q(0)
Global gTLMask, gTCMask, gTCBase

; histogrammes d'erreurs (ResidualMap) : 8 cartes dans un seul grand tableau
Global Dim RMS.u(0)
Global Dim RMPred.w(0)
Global Dim RMBase.i(0)
Global Dim RMn(7)
Global Dim RMh(7)
Global Dim RMoff(7)
Global Dim RMp(7)

; OLS : 8 x 3 instances
Global Dim OX.d(24 * #OMAX)
Global Dim OW.d(24 * #OMAX)
Global Dim OB.d(24 * #OMAX)
Global Dim OC.d(24 * #OMAX * #OMAX)
Global Dim OL.d(24 * #OMAX * #OMAX)
Global Dim OZ.d(#OMAX)
Global Dim ONb(23)
Global Dim OLam.d(23)

; mélangeur
Global Dim XI.f(1023)
Global gNIn, gNP
Global Dim Wi.f(0)
Global Dim Wm.f(0)
Global Dim Wc.f(2 * #NS + 1)
Global Dim Mrange(#NS)
Global Dim Moff(#NS)
Global Dim Msel(#NS)
Global Dim Mout.f(#NS)
Global Dim Mpin.f(#NS)
Global Dim Mmid.f(#NS)
Global Dim Mpmid.f(#NS)
Global Dim MZ.f(2 * #NS + 1)
Global gMpf.f, gMt.q

Global Dim biasS.f(3 * 4096)
Global Dim biasN.f(3 * 4096)

; chaîne APM (comme paq8px) : 4 APM à vitesse décroissante, 2 à vitesse fixe, 2 tables finales
Global Dim SAp.d(0)
Global Dim SAn.l(0)
Global Dim SAo(8)
Global Dim SAidx(8)
Global Dim SBp.d(0)
Global Dim SBo(1)
Global Dim SBidx(1)
Global Dim SPn0.l(0)
Global Dim SPn1.l(0)
Global Dim SPidx(2)
; sse=5 : petit mélangeur final (12 entrées, 96 jeux de poids)
Global Dim STR16.f(65535)
Global Dim FMW.f(96 * 12)
Global Dim FMX.f(11)
Global Dim CND.d(11)
Global gFsl, gFpm.f
Global gMISSES

; petit réseau de neurones
Global Dim NNW1.f(3 * #NNH * (#NNI + 1))
Global Dim NNW2.f(3 * (#NNH + 1))
Global Dim NNX.f(#NNI)
Global Dim NNHV.f(#NNH)
Global gNNOUT.f, gNNLR.f = 0.002, gNNSEED.q

; contextes de l'octet en cours
Global Dim CMH.q(4 * #NCM)
Global Dim RUNI(4 * #NCM)
Global Dim CP(4 * #NCM)
Global Dim LP(#NLSM)

; =====================================================================================
;  Outils
; =====================================================================================
Procedure.i imin(a, b)
  If a < b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure
Procedure.i imax(a, b)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure
Procedure.i iabs(a)
  If a < 0 : ProcedureReturn -a : EndIf
  ProcedureReturn a
EndProcedure
Procedure.i I8(v)                       ; comme (int8_t)v en C
  ProcedureReturn ((v & 255) ! 128) - 128
EndProcedure
Procedure.i rabs(a, b)
  ProcedureReturn iabs(I8(a - b))
EndProcedure
Procedure.i avgi(a, b)
  ProcedureReturn (a + b + 1) >> 1
EndProcedure
Procedure.i iround(x.d)
  If x >= 0 : ProcedureReturn Int(x + 0.5) : EndIf
  ProcedureReturn -Int(-x + 0.5)
EndProcedure
Procedure.i DiffQt(a, b)
  Protected d
  If a > b : d = a - b : Else : d = b - a : EndIf
  If d <= 2
  ElseIf d <= 5 : d = 3
  ElseIf d <= 9 : d = 4
  ElseIf d <= 14 : d = 5
  ElseIf d <= 23 : d = 6
  Else : d = 7
  EndIf
  If a > b : d = d | 8 : EndIf
  ProcedureReturn d
EndProcedure
Procedure.i paeth(W, N, NW)
  Protected p = W + N - NW, pW = iabs(p - W), pN = iabs(p - N), pNW = iabs(p - NW)
  If pW <= pN And pW <= pNW : ProcedureReturn W : EndIf
  If pN <= pNW : ProcedureReturn N : EndIf
  ProcedureReturn NW
EndProcedure
Procedure.i gapf(W, N, NW, NE, WW, NNE, NN)
  Protected dH = iabs(W - WW) + iabs(N - NW) + iabs(NE - N), dV = iabs(W - NW) + iabs(N - NN) + iabs(NE - NNE)
  If dH > dV : ProcedureReturn N : EndIf
  If dV > dH : ProcedureReturn W : EndIf
  ProcedureReturn N + W - NW
EndProcedure
Procedure.i clamp4(x, a, b, c, d)
  Protected lo = imin(imin(a, b), imin(c, d)), hi = imax(imax(a, b), imax(c, d))
  If x < lo : ProcedureReturn lo : EndIf
  If x > hi : ProcedureReturn hi : EndIf
  ProcedureReturn x
EndProcedure

; exp et log maison (que des + - * /)
Procedure.d dexp(x.d)
  Protected LN2.d = 0.693147180559945, k, r.d, t.d = 1, s.d = 1, i
  If x >= 0 : k = Int(x / LN2 + 0.5) : Else : k = Int(x / LN2 - 0.5) : EndIf
  r = x - k * LN2
  For i = 1 To 29 : t = t * r / i : s = s + t : Next
  If k > 0
    For i = 1 To k : s = s * 2 : Next
  Else
    For i = 1 To -k : s = s * 0.5 : Next
  EndIf
  ProcedureReturn s
EndProcedure
Procedure.d dlog(x.d)
  Protected LN2.d = 0.693147180559945, e = 0, z.d, z2.d, t.d, s.d = 0, i
  While x >= 2 : x = x * 0.5 : e = e + 1 : Wend
  While x < 1 : x = x * 2 : e = e - 1 : Wend
  z = (x - 1) / (x + 1) : z2 = z * z : t = z
  i = 1
  While i < 80 : s = s + t / i : t = t * z2 : i = i + 2 : Wend
  ProcedureReturn 2 * s + e * LN2
EndProcedure

Procedure.f stp(p.f)
  Protected i = Int(p * 4096.0)
  If i < 0 : i = 0 : EndIf
  If i > 4095 : i = 4095 : EndIf
  ProcedureReturn STRT(i)
EndProcedure
Procedure.f squashf(x.f)
  Protected f.f, i, r.f
  If x >= 15.99 : x = 15.99 : EndIf
  If x <= -15.99 : x = -15.99 : EndIf
  f = (x + 16.0) * 128.0 : i = Int(f) : r = f - i
  ProcedureReturn SQT(i) + (SQT(i + 1) - SQT(i)) * r
EndProcedure

; hachage 64 bits (décalages logiques émulés)
Procedure.q H64(a.q)
  a = a ! ((a >> 33) & $7FFFFFFF)
  a = a * gK1
  a = a ! ((a >> 33) & $7FFFFFFF)
  a = a * gK2
  a = a ! ((a >> 33) & $7FFFFFFF)
  ProcedureReturn a
EndProcedure
Procedure.q HS(a.q, b.q)
  ProcedureReturn H64(a * gK3 + b + gK4)
EndProcedure
Procedure.q HA2(a.q, b.q)
  ProcedureReturn HS(HS($1234567, a), b)
EndProcedure
Procedure.q HA3(a.q, b.q, c.q)
  ProcedureReturn HS(HA2(a, b), c)
EndProcedure
Procedure.q HA4(a.q, b.q, c.q, d.q)
  ProcedureReturn HS(HA3(a, b, c), d)
EndProcedure
Procedure.q HA5(a.q, b.q, c.q, d.q, e.q)
  ProcedureReturn HS(HA4(a, b, c, d), e)
EndProcedure
Procedure.q HA6(a.q, b.q, c.q, d.q, e.q, f.q)
  ProcedureReturn HS(HA5(a, b, c, d, e), f)
EndProcedure
Procedure.q HA7(a.q, b.q, c.q, d.q, e.q, f.q, g.q)
  ProcedureReturn HS(HA6(a, b, c, d, e, f), g)
EndProcedure

; =====================================================================================
;  Codeur arithmétique
; =====================================================================================
Procedure PutByte(v)
  If gOutPos >= gOutSize                   ; (PB-SuperImageCompressor) la place donnée est pleine : échec propre
    gErreur = 2 : ProcedureReturn
  EndIf
  PokeA(*gOut + gOutPos, v & 255)
  gOutPos = gOutPos + 1
EndProcedure
Procedure.i GetByte()
  Protected v = 0
  If gInPos < gInLen : v = PeekA(*gIn + gInPos) : EndIf
  gInPos = gInPos + 1
  ProcedureReturn v
EndProcedure
Procedure.i ACode(y, p1)
  Protected xmid.q
  If p1 < 1 : p1 = 1 : EndIf
  If p1 > 65535 : p1 = 65535 : EndIf
  xmid = gX1 + (((gX2 - gX1) * p1) >> 16)
  If gMode = 1 : y = Bool(gXX <= xmid) : EndIf
  If y : gX2 = xmid : Else : gX1 = xmid + 1 : EndIf
  While ((gX1 ! gX2) & $FF000000) = 0
    If gMode = 0 : PutByte(gX2 >> 24) : EndIf
    gX1 = (gX1 << 8) & $FFFFFFFF
    gX2 = ((gX2 << 8) & $FFFFFFFF) | 255
    If gMode = 1 : gXX = ((gXX << 8) & $FFFFFFFF) | GetByte() : EndIf
  Wend
  ProcedureReturn y
EndProcedure

; =====================================================================================
;  OLS
; =====================================================================================
Procedure OlsInit(k, n, lambda.d)
  Protected i
  ONb(k) = n : OLam(k) = lambda
  For i = 0 To #OMAX - 1 : OX(k * #OMAX + i) = 0 : OW(k * #OMAX + i) = 0 : OB(k * #OMAX + i) = 0 : Next
  For i = 0 To #OMAX * #OMAX - 1 : OC(k * #OMAX * #OMAX + i) = 0 : OL(k * #OMAX * #OMAX + i) = 0 : Next
EndProcedure
Procedure.d OlsPred(k)
  Protected s.d = 0, i, bx = k * #OMAX
  For i = 0 To ONb(k) - 1 : s = s + OW(bx + i) * OX(bx + i) : Next
  ProcedureReturn s
EndProcedure
Procedure OlsUpdate(k, y.d)
  Protected n = ONb(k), lam.d = OLam(k), a.d = 1 - lam, i, j, kk, s.d, xj.d
  Protected bx = k * #OMAX, bm = k * #OMAX * #OMAX
  For j = 0 To n - 1
    xj = OX(bx + j) * a
    For i = 0 To j : OC(bm + j * #OMAX + i) = lam * OC(bm + j * #OMAX + i) + xj * OX(bx + i) : Next
    OB(bx + j) = lam * OB(bx + j) + xj * y
  Next
  For i = 0 To n - 1
    For j = 0 To i
      s = OC(bm + i * #OMAX + j)
      If i = j : s = s + 0.001 : EndIf
      For kk = 0 To j - 1 : s = s - OL(bm + i * #OMAX + kk) * OL(bm + j * #OMAX + kk) : Next
      If i = j
        If s <= 0.00000001 : ProcedureReturn : EndIf
        OL(bm + i * #OMAX + i) = Sqr(s)
      Else
        OL(bm + i * #OMAX + j) = s / OL(bm + j * #OMAX + j)
      EndIf
    Next
  Next
  For i = 0 To n - 1
    s = OB(bx + i)
    For kk = 0 To i - 1 : s = s - OL(bm + i * #OMAX + kk) * OZ(kk) : Next
    OZ(i) = s / OL(bm + i * #OMAX + i)
  Next
  For i = n - 1 To 0 Step -1
    s = OZ(i)
    For kk = i + 1 To n - 1 : s = s - OL(bm + kk * #OMAX + i) * OW(bx + kk) : Next
    OW(bx + i) = s / OL(bm + i * #OMAX + i)
  Next
EndProcedure

; =====================================================================================
;  Histogrammes d'erreurs (ResidualMap) : sommes cumulées sur 256 cases
; =====================================================================================
Procedure RmSet(m, i, prediction, hid)
  RMPred(RMp(m) + i) = prediction
  RMBase(RMp(m) + i) = RMoff(m) + (i * RMh(m) + hid) * 256
EndProcedure
Procedure.i RmMix(m, c0, bpos, nx)
  Protected c1 = (c0 << (8 - bpos)) & 255, range = 1 << (7 - bpos), i, s, o0, o1, n0, n1, p.f
  For i = 0 To RMn(m) - 1
    s = RMBase(RMp(m) + i)
    o0 = (192 + c1 - RMPred(RMp(m) + i)) & 255 : o1 = (o0 + range) & 255
    If o0 + range <= 256
      If o0 = 0 : n0 = RMS(s + range - 1) : Else : n0 = RMS(s + o0 + range - 1) - RMS(s + o0 - 1) : EndIf
    Else
      n0 = RMS(s + 255) - RMS(s + o0 - 1) + RMS(s + o0 + range - 257)
    EndIf
    If o1 + range <= 256
      If o1 = 0 : n1 = RMS(s + range - 1) : Else : n1 = RMS(s + o1 + range - 1) - RMS(s + o1 - 1) : EndIf
    Else
      n1 = RMS(s + 255) - RMS(s + o1 - 1) + RMS(s + o1 + range - 257)
    EndIf
    p = (n1 + gRMP) / (n0 + n1 + 2 * gRMP)
    XI(nx) = stp(p) * gRS4 : XI(nx + 1) = (p - 0.5) * 2
    nx = nx + 2
  Next
  ProcedureReturn nx
EndProcedure
Procedure RmUpdate(m, c1)
  Protected i, s, k, bk
  For i = 0 To RMn(m) - 1
    s = RMBase(RMp(m) + i)
    bk = (192 + c1 - RMPred(RMp(m) + i)) & 255
    For k = bk To 255 : RMS(s + k) = RMS(s + k) + 1 : Next
    If RMS(s + 255) >= gRMLIM
      For k = 0 To 255 : RMS(s + k) = RMS(s + k) >> 1 : Next
    EndIf
  Next
EndProcedure


; =====================================================================================
;  Tables de contextes (4 places par seau, vérification sur 16 bits)
; =====================================================================================
Procedure.i HFind(base, msk, h.q)
  Protected b = base + (((h >> 20) & $FFFFFFFFFFF) & msk), ck = (h & $FFFF) | 1, k, best = 0, bn = 1 << 30, n
  For k = 0 To 3
    If ((TQ(b + k) >> 32) & $FFFF) = ck : ProcedureReturn b + k : EndIf
  Next
  For k = 0 To 3
    n = TQ(b + k) & 1023
    If n < bn : bn = n : best = k : EndIf
  Next
  TQ(b + best) = gFAST0 | (ck << 32) | (2097152 << 10)
  ProcedureReturn b + best
EndProcedure
Procedure StUpdate(c, y, lim)
  Protected v.q = TQ(c), n = v & 1023, p = (v >> 10) & $3FFFFF, tg = 0
  If y : tg = 4194303 : EndIf
  p = p + Int((tg - p) * DT(n))
  If p < 64 : p = 64 : EndIf
  If p > 4194240 : p = 4194240 : EndIf
  If n < lim : n = n + 1 : EndIf
  TQ(c) = ((v >> 32) << 32) | (p << 10) | n
EndProcedure
Procedure FastUpdate(c, y)
  Protected v.q = TQ(c), f = (v >> 48) & $FFFF, tg = 0
  If y : tg = 65535 : EndIf
  f = f + ((tg - f) >> gFR)
  TQ(c) = (v & $FFFFFFFFFFFF) | (f << 48)
EndProcedure
Procedure.i RFind(h.q)
  Protected msk = ((1 << #RBITS) - 1) & ~3, b = ((h >> 20) & $FFFFFFFFFFF) & msk, ck = (h & $FFFF) | 1, k, best = 0, bn = 1 << 30, n
  For k = 0 To 3
    If ((RQ(b + k) >> 32) & $FFFF) = ck : ProcedureReturn b + k : EndIf
  Next
  For k = 0 To 3
    n = RQ(b + k) & 1023
    If n < bn : bn = n : best = k : EndIf
  Next
  RQ(b + best) = ck << 32
  ProcedureReturn b + best
EndProcedure

; =====================================================================================
;  Mélangeur à 3 couches
; =====================================================================================
Procedure.f MixP()
  Protected s, k, i, b, v.f, v0.f, v1.f, v2.f, v3.f, v4.f, v5.f, v6.f, v7.f
  For s = 0 To #NS - 1
    b = (Moff(s) + Msel(s)) * gNP : v0 = 0 : v1 = 0 : v2 = 0 : v3 = 0 : v4 = 0 : v5 = 0 : v6 = 0 : v7 = 0
    For i = 0 To gNP - 1 Step 8         ; 8 sommes en parallèle, dans le même ordre que la version C (résultat identique au bit près)
      v0 = v0 + XI(i) * Wi(b + i) : v1 = v1 + XI(i + 1) * Wi(b + i + 1)
      v2 = v2 + XI(i + 2) * Wi(b + i + 2) : v3 = v3 + XI(i + 3) * Wi(b + i + 3)
      v4 = v4 + XI(i + 4) * Wi(b + i + 4) : v5 = v5 + XI(i + 5) * Wi(b + i + 5)
      v6 = v6 + XI(i + 6) * Wi(b + i + 6) : v7 = v7 + XI(i + 7) * Wi(b + i + 7)
    Next
    v = ((v0 + v1) + (v2 + v3)) + ((v4 + v5) + (v6 + v7))
    If v > 20 : v = 20 : EndIf
    If v < -20 : v = -20 : EndIf
    Mout(s) = v : Mpin(s) = squashf(v)
  Next
  For s = 0 To #NS - 1
    b = (Moff(s) + Msel(s)) * #NS : v = 0
    For k = 0 To #NS - 1 : v = v + Wm(b + k) * Mout(k) : Next
    If v > 20 : v = 20 : EndIf
    If v < -20 : v = -20 : EndIf
    Mmid(s) = v : Mpmid(s) = squashf(v)
  Next
  For s = 0 To #NS - 1 : MZ(s) = Mmid(s) : MZ(#NS + s) = Mout(s) - Mmid(s) : Next
  MZ(2 * #NS) = 0.3
  v = 0
  For k = 0 To 2 * #NS : v = v + Wc(k) * MZ(k) : Next
  gMpf = squashf(v)
  ProcedureReturn v
EndProcedure
Procedure MixUpdate(y)
  Protected s, k, i, b, den, e.f, dec.f, lri.f, seuil.f = 0.0005
  gMt = gMt + 1
  den = gLDECI + gMt                  ; calcul entier d'abord (comme en C)
  dec = gLDEC / den : lri = gLRI + gLRI0 * dec
  For s = 0 To #NS - 1
    e = y - Mpin(s)
    If e >= seuil Or e <= -seuil
      e = e * lri : b = (Moff(s) + Msel(s)) * gNP
      For i = 0 To gNP - 1 Step 4
        Wi(b + i) = Wi(b + i) + e * XI(i) : Wi(b + i + 1) = Wi(b + i + 1) + e * XI(i + 1)
        Wi(b + i + 2) = Wi(b + i + 2) + e * XI(i + 2) : Wi(b + i + 3) = Wi(b + i + 3) + e * XI(i + 3)
      Next
    EndIf
  Next
  For s = 0 To #NS - 1
    e = (y - Mpmid(s)) * gLRM : b = (Moff(s) + Msel(s)) * #NS
    For k = 0 To #NS - 1 : Wm(b + k) = Wm(b + k) + e * Mout(k) : Next
  Next
  e = (y - gMpf) * gLRC
  For k = 0 To 2 * #NS : Wc(k) = Wc(k) + e * MZ(k) : Next
EndProcedure


; =====================================================================================
;  Accès aux voisins (sémantique paq8px : octets entrelacés) dans un tampon donné
; =====================================================================================
Procedure.i Px(*bf, relX, relY, cs)
  Protected x0, off
  relX = relX * 3 + cs
  x0 = gx - relX
  While x0 < 0 : relX = relX - 3 : x0 = x0 + 3 : Wend
  While x0 >= gw : relX = relX + 3 : x0 = x0 - 3 : Wend
  If gline - relY < 0 : relY = gline : EndIf
  off = relY * gw + relX
  If off <= 0
    If relY < gline : off = off + gw : Else : ProcedureReturn 127 : EndIf
  EndIf
  ProcedureReturn PeekA(*bf + gpos - off)
EndProcedure
Procedure.i Ls(relX, relY)
  Protected off
  If gline - relY < 0 : ProcedureReturn 255 : EndIf
  relX = relX * 3
  If gx - relX < 0 Or gx - relX >= gw : ProcedureReturn 255 : EndIf
  off = relY * gw + relX
  ProcedureReturn LOSSB((gpos - off) % gRing)
EndProcedure
Procedure.i PErr(i, relX, relY)
  Protected off
  If gline - relY < 0 : ProcedureReturn 255 : EndIf
  relX = relX * 3
  If gx - relX < 0 Or gx - relX >= gw : ProcedureReturn 255 : EndIf
  off = relY * gw + relX
  ProcedureReturn ERRB(((gpos - off) % gRing) * gNPR + i)
EndProcedure
Procedure.i PErrAvg(i)
  ProcedureReturn (2 * PErr(i, 1, 0) + 2 * PErr(i, 0, 1) + PErr(i, -1, 1) + PErr(i, 1, 1) + PErr(i, 2, 0) + PErr(i, 0, 2)) >> 3
EndProcedure
; sens de l'erreur d'une devinette chez un voisin : 0 trop haut, 1 juste, 2 trop bas, 3 hors image
Procedure.i ErrSgn(i, relX, relY, th)
  Protected off, e
  If gline - relY < 0 : ProcedureReturn 3 : EndIf
  relX = relX * 3
  If gx - relX < 0 Or gx - relX >= gw : ProcedureReturn 3 : EndIf
  off = relY * gw + relX
  e = ERRS(((gpos - off) % gRing) * gNPR + i)
  If e > th : ProcedureReturn 2 : EndIf
  If e < -th : ProcedureReturn 0 : EndIf
  ProcedureReturn 1
EndProcedure
Procedure.i BestAt(off)
  If gpos - off < 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn BESTB((gpos - off) % gRing)
EndProcedure

; espaces de couleurs : valeur du canal c = brut - f ; vue 0 = brut, 1 = moins le 1er canal, 2 = en chaîne, 3 = moitié
Procedure.i FView(v, c, r0, r1)
  If c = 0 Or v = 0 : ProcedureReturn 0 : EndIf
  If v = 1 : ProcedureReturn r0 : EndIf
  If v = 2
    If c = 1 : ProcedureReturn r0 : EndIf
    ProcedureReturn r1
  EndIf
  If c = 1 : ProcedureReturn r0 >> 1 : EndIf
  ProcedureReturn (r0 + r1) >> 1
EndProcedure
; décalage s tel que (valeur dans l'espace v) = (octet codé) + s
Procedure.i ViewShift(v)
  Protected ps, r0, fa1 = 0, r1 = 0, fa = 0
  If gcolor = 0 : ProcedureReturn 0 : EndIf
  ps = gpos - gcolor : r0 = PeekA(*gB + ps)
  If gTF = 1 : fa1 = r0 : ElseIf gTF = 8 : fa1 = r0 - gO1 : EndIf
  If gcolor = 2 : r1 = (PeekA(*gB + ps + 1) + fa1) & 255 : EndIf
  If gcolor = 1
    fa = fa1
  Else
    If gTF = 1 : fa = r0 : ElseIf gTF = 8 : fa = r0 - gO2 : EndIf
  EndIf
  ProcedureReturn fa - FView(v, gcolor, r0, r1)
EndProcedure

Procedure MP(r1, r2, v)
  SPREAD(gCidx) = imin(rabs(r1, r2), 255) : PRED(gCidx) = v - gPSH : gCidx = gCidx + 1
EndProcedure
Procedure MPC(v)
  SPREAD(gCidx) = 0 : PRED(gCidx) = v - gPSH : gCidx = gCidx + 1
EndProcedure
Procedure MPT(q1, q2, org)
  SPREAD(gCidx) = rabs(q1, q2) : PRED(gCidx) = org + q1 - q2 - gPSH : gCidx = gCidx + 1
EndProcedure
Procedure MPS(q1, q2, org)
  SPREAD(gCidx) = rabs(q1, q2) : PRED(gCidx) = avgi(org, org + q1 - q2) - gPSH : gCidx = gCidx + 1
EndProcedure
Procedure MPA(a, b)
  SPREAD(gCidx) = rabs(a, b) : PRED(gCidx) = avgi(a, b) - gPSH : gCidx = gCidx + 1
EndProcedure

; les 122 devinettes de paq8px, calculées sur le tampon *bf (décalage gPSH déjà fixé)
Procedure ListePred(*bf)
  Protected WWWWWW, WWWWW, WWWW, WWW, WW, W, NWWWW, NWWW, NWW, NW, N, NE, NEE, NEEE, NEEEE
  Protected NNNWWW, NNWWW, NNWW, NNW, NN, NNE, NNEE, NNEEE, NNNWW, NNNW, NNN, NNNE, NNNEE, NNNEEE
  Protected NNNNW, NNNN, NNNNE, NNNNN, NNNNNN, WWp1, Wp1, p1, NWp1, Np1, NEp1, NNp1, NNNp1, WWWp1, NNWp1, NNEp1, NWWp1, NEEp1, NNEEp1
  Protected WWp2, Wp2, p2, NWp2, Np2, NEp2, NNp2, WWWp2, NNWp2, NNEp2, NNWWp2, NNEEp2
  Protected NNNNWW, NNWWWW, NNNNEE, NNEEEE, NNNNNNEE, NNNNWWWW, NNNNEEEE, NEEEEEE, NNNWWWW, NEEEEE, NEEEEEEE
  WWWWWW = Px(*bf, 6, 0, 0) : WWWWW = Px(*bf, 5, 0, 0) : WWWW = Px(*bf, 4, 0, 0) : WWW = Px(*bf, 3, 0, 0) : WW = Px(*bf, 2, 0, 0) : W = Px(*bf, 1, 0, 0)
  NWWWW = Px(*bf, 4, 1, 0) : NWWW = Px(*bf, 3, 1, 0) : NWW = Px(*bf, 2, 1, 0) : NW = Px(*bf, 1, 1, 0) : N = Px(*bf, 0, 1, 0)
  NE = Px(*bf, -1, 1, 0) : NEE = Px(*bf, -2, 1, 0) : NEEE = Px(*bf, -3, 1, 0) : NEEEE = Px(*bf, -4, 1, 0)
  NNNWWW = Px(*bf, 3, 3, 0) : NNWWW = Px(*bf, 3, 2, 0) : NNWW = Px(*bf, 2, 2, 0) : NNW = Px(*bf, 1, 2, 0) : NN = Px(*bf, 0, 2, 0)
  NNE = Px(*bf, -1, 2, 0) : NNEE = Px(*bf, -2, 2, 0) : NNEEE = Px(*bf, -3, 2, 0)
  NNNWW = Px(*bf, 2, 3, 0) : NNNW = Px(*bf, 1, 3, 0) : NNN = Px(*bf, 0, 3, 0) : NNNE = Px(*bf, -1, 3, 0) : NNNEE = Px(*bf, -2, 3, 0) : NNNEEE = Px(*bf, -3, 3, 0)
  NNNNW = Px(*bf, 1, 4, 0) : NNNN = Px(*bf, 0, 4, 0) : NNNNE = Px(*bf, -1, 4, 0) : NNNNN = Px(*bf, 0, 5, 0) : NNNNNN = Px(*bf, 0, 6, 0)
  WWp1 = Px(*bf, 2, 0, 1) : Wp1 = Px(*bf, 1, 0, 1) : p1 = Px(*bf, 0, 0, 1) : NWp1 = Px(*bf, 1, 1, 1) : Np1 = Px(*bf, 0, 1, 1) : NEp1 = Px(*bf, -1, 1, 1) : NNp1 = Px(*bf, 0, 2, 1)
  NNNp1 = Px(*bf, 0, 3, 1) : WWWp1 = Px(*bf, 3, 0, 1) : NNWp1 = Px(*bf, 1, 2, 1) : NNEp1 = Px(*bf, -1, 2, 1) : NWWp1 = Px(*bf, 2, 1, 1) : NEEp1 = Px(*bf, -2, 1, 1) : NNEEp1 = Px(*bf, -2, 2, 1)
  WWp2 = Px(*bf, 2, 0, 2) : Wp2 = Px(*bf, 1, 0, 2) : p2 = Px(*bf, 0, 0, 2) : NWp2 = Px(*bf, 1, 1, 2) : Np2 = Px(*bf, 0, 1, 2) : NEp2 = Px(*bf, -1, 1, 2) : NNp2 = Px(*bf, 0, 2, 2)
  WWWp2 = Px(*bf, 3, 0, 2) : NNWp2 = Px(*bf, 1, 2, 2) : NNEp2 = Px(*bf, -1, 2, 2) : NNWWp2 = Px(*bf, 2, 2, 2) : NNEEp2 = Px(*bf, -2, 2, 2)
  NNNNWW = Px(*bf, 2, 4, 0) : NNWWWW = Px(*bf, 4, 2, 0) : NNNNEE = Px(*bf, -2, 4, 0) : NNEEEE = Px(*bf, -4, 2, 0) : NNNNNNEE = Px(*bf, -2, 6, 0) : NNNNWWWW = Px(*bf, 4, 4, 0) : NNNNEEEE = Px(*bf, -4, 4, 0)
  NEEEEEE = Px(*bf, -6, 1, 0) : NNNWWWW = Px(*bf, 4, 3, 0) : NEEEEE = Px(*bf, -5, 1, 0) : NEEEEEEE = Px(*bf, -7, 1, 0)
  MPC(p1) : MPT(p1, Np1, N) : MPS(p1, Np1, N) : MP(p1, Np1, N)
  MPT(p1, Wp1, W) : MPS(p1, Wp1, W) : MP(p1, Wp1, W)
  MPT(p1, NEp1, NE) : MP(p1, NEp1, NE) : MPT(p1, NNp1, NN) : MP(p1, NNp1, NN)
  MPT(p1, NWp1, NW) : MPS(p1, NWp1, NW) : MP(p1, NWp1, NW)
  MPT(p1, WWp1, WW) : MP(p1, WWp1, WW)
  MPS(p1, NNEEp1, NE)
  MPT(p1, (-3 * WWp1 + 8 * Wp1 + (NEEp1 * 2 - NNEEp1)) / 6, (-3 * WW + 8 * W + (NEE * 2 - NNEE)) / 6)
  MPT(p1, avgi(WWp1, (NEEp1 * 2 - NNEEp1)), avgi(WW, (NEE * 2 - NNEE)))
  MPT(p1, Wp1 + Np1 - NWp1, W + N - NW) : MPT(p1, Np1 + NWp1 - NNWp1, N + NW - NNW) : MPT(p1, Np1 + NEp1 - NNEp1, N + NE - NNE)
  MPT(p1, Np1 + NNp1 - NNNp1, N + NN - NNN) : MPT(p1, Wp1 + WWp1 - WWWp1, W + WW - WWW) : MPT(p1, Wp1 + NEEp1 - NEp1, W + NEE - NE)
  MPT(p1, Np1 * 2 - NNp1, N * 2 - NN) : MPT(p1, Wp1 * 2 - WWp1, W * 2 - WW)
  MPT(p1, Wp1 + NEp1 - Np1, W + NE - N) : MPT(p1, NEp1 + NWp1 - NNp1, NE + NW - NN) : MPT(p1, NWp1 + Wp1 - NWWp1, NW + W - NWW)
  MPC(p2) : MPT(p2, Np2, N) : MPS(p2, Np2, N) : MPT(p2, Wp2, W) : MPS(p2, Wp2, W)
  MPT(p2, NEp2, NE) : MPT(p2, NNp2, NN) : MPS(p2, NWp2, NW) : MPT(p2, WWp2, WW) : MPS(p2, NNEEp2, NE)
  MPT(p2, Wp2 + Np2 - NWp2, W + N - NW) : MPT(p2, Np2 + NWp2 - NNWp2, N + NW - NNW) : MPT(p2, Np2 + NEp2 - NNEp2, N + NE - NNE) : MPT(p2, Wp2 + WWp2 - WWWp2, W + WW - WWW)
  MPT(p2, Np2 * 2 - NNp2, N * 2 - NN) : MPT(p2, Wp2 * 2 - WWp2, W * 2 - WW)
  MPT(p2, NWp2 * 2 - NNWWp2, NW * 2 - NNWW) : MPT(p2, NEp2 * 2 - NNEEp2, NE * 2 - NNEE)
  MPC((N * 3 + W * 3 - NN - WW + 2) >> 2) : MPA(W, NEE)
  MPT(W, NW, N) : MPT(WW, NNWW, NN) : MPT(WWW, NNNWWW, NNN) : MPT(W, N, NE) : MPT(N, NNW, NW) : MPT(N, NNE, NE) : MPT(NN, NNNNEE, NNEE)
  MPT(N, NNN, NN) : MPT(NN, NNNNNN, NNNN) : MPT(W, WWW, WW) : MPT(WW, WWWWWW, WWWW) : MPT(W, NE, NEE) : MPT(WW, NNEE, NNEEEE)
  MPT(NW, NWW, W) : MPT(NNWW, NNWWWW, WW) : MPT(NN, NNW, W) : MPT(NNNN, NNNNNNEE, NNEE) : MPT(NE, NN, NW)
  MPS(W, NNE, NE) : MPT(NNE, NNNE, NE) : MPT(NEE, NNEEE, NEE) : MPT(NEEE, NNNEEE, NEEE) : MPT(NNE, NN, W) : MPT(NNW, NNWW, W)
  MPC(N * 3 - NN * 3 + NNN) : MPC(W * 3 - WW * 3 + WWW) : MPC(clamp4(N * 3 - NN * 3 + NNN, N, W, NE, NW)) : MPC(clamp4(W * 3 - WW * 3 + WWW, N, W, NE, NW))
  MPC((15 * N - 20 * NN + 15 * NNN - 6 * NNNN + NNNNN + clamp4(4 * W - 6 * NWW + 4 * NNWWW - NNNWWWW, W, NW, N, NN)) / 6)
  MPC((6 * NE - 4 * NNEE + NNNEEE + (4 * W - 6 * NW + 4 * NNW - NNNW)) / 4)
  MPC(((N + 3 * NW) / 4) * 3 - avgi(NNW, NNWW) * 3 + (NNNWW * 3 + NNNWWW) / 4)
  MPC((W * 2 + NW) - (WW + 2 * NWW) + NWWW)
  MPA(NEEEE, NEEEEEE) : MPA(WWWW, WWWWWW) : MPA(NNNN, NNNNNN) : MPA(NNNNWW, NNWW) : MPA(NNNNEE, NNEE) : MPA(WWW, WWWWWW)
  MPC(W) : MPC(N) : MPC(NN)
  MPT(W, WW, W) : MPT(WW, WWWW, WW) : MPT(N, NN, N) : MPT(NN, NNNN, NN) : MPT(NW, NNWW, NW) : MPT(NNWW, NNNNWWWW, NNWW) : MPT(NE, NNEE, NE) : MPT(NNEEE, NNNNEEEE, NNEEE)
  MPT(W, NEE, NEEE) : MPT(NWW, NWWWW, WW)
  MPC((W + N + NEEEEE + NEEEEEEE) / 4) : MPT(WW, N, NEE) : MPT(N, NNWW, NWW)
  MPA(2 * N - NN, 2 * W - WW) : MPA(2 * W - WW, 2 * NW - NNWW)
  MPC(paeth(W, N, NW)) : MPC(gapf(W, N, NW, NE, WW, NNE, NN))
  MPC((6 * W - 4 * WW + WWW + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 4)
  MPC((10 * W - 10 * WW + 5 * WWW - WWWW + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 5)
  MPC((15 * W - 4 * WW + 10 * (3 * NE - 3 * NNE + NNNE) - (3 * NEEE - 3 * NNEEE + NNNEEE)) / 20)
  MPC((8 * W - 3 * WW + (3 * NEE - 3 * NNEE + NNNEE)) / 6)
  MPC((2 * W - WW) + (2 * N - NN) - (2 * NW - NNWW))
  MPC((6 * N - 4 * NN + NNN + 4 * NE - 6 * NNE + 4 * NNNE - NNNNE) / 4)
  MPC(((10 * N - 10 * NN + 5 * NNN - NNNN) + (4 * NE - 6 * NNE + 4 * NNNE - NNNNE)) / 5)
  MPC((6 * N - 4 * NN + NNN + 4 * NW - 6 * NNW + 4 * NNNW - NNNNW) / 4)
  MPC(((10 * N - 10 * NN + 5 * NNN - NNNN) + (4 * NW - 6 * NNW + 4 * NNNW - NNNNW)) / 5)
  MPC((6 * NE - 4 * NNEE + NNNEEE) / 3)
  MPC(((6 * W - 4 * WW + WWW) + (6 * N - 4 * NN + NNN) - (6 * NW - 4 * NNWW + NNNWWW)) / 3)
  MPC((15 * W - 20 * WW + 15 * WWW - 6 * WWWW + WWWWW) / 5)
  MPC((2 * NE - NNEE) + (2 * NW - NNWW) - (2 * N - NN))
  MPC(0)
EndProcedure

; les 31 contextes par octet, calculés sur le tampon *bf, rangés à partir de CMH(dst)
Procedure HachesCM(*bf, i0.q, dst)
  Protected W, WW, WWW, N, NN, NNN, NW, NE, NEE, NNW, NWW, p1, p2, Wp1, Wp2, Np1, Np2, NWp1, NWp2, NEp1, NEp2
  Protected k, xp, div7, div17, div29
  W = Px(*bf, 1, 0, 0) : WW = Px(*bf, 2, 0, 0) : WWW = Px(*bf, 3, 0, 0) : N = Px(*bf, 0, 1, 0) : NN = Px(*bf, 0, 2, 0) : NNN = Px(*bf, 0, 3, 0)
  NW = Px(*bf, 1, 1, 0) : NE = Px(*bf, -1, 1, 0) : NEE = Px(*bf, -2, 1, 0) : NNW = Px(*bf, 1, 2, 0) : NWW = Px(*bf, 2, 1, 0)
  p1 = Px(*bf, 0, 0, 1) : p2 = Px(*bf, 0, 0, 2) : Wp1 = Px(*bf, 1, 0, 1) : Wp2 = Px(*bf, 1, 0, 2) : Np1 = Px(*bf, 0, 1, 1) : Np2 = Px(*bf, 0, 1, 2)
  NWp1 = Px(*bf, 1, 1, 1) : NWp2 = Px(*bf, 1, 1, 2) : NEp1 = Px(*bf, -1, 1, 1) : NEp2 = Px(*bf, -1, 1, 2)
  k = dst
  i0 + 1 : CMH(k) = HA3(i0, W, p1) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, W, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, N, p1) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, N, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, p1, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, N, NN, p1) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, N, NN, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, W, WW, p1) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, W, WW, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA5(i0, N, W, p1, p2) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, W, (p1 - Wp1) & $FFFF, (p2 - Wp2) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, N, (p1 - Np1) & $FFFF, (p2 - Np2) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, NW, (p1 - NWp1) & $FFFF, (p2 - NWp2) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, NE, (p1 - NEp1) & $FFFF, (p2 - NEp2) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA5(i0, W, WW, N, NN) : k = k + 1
  i0 + 1 : CMH(k) = HA5(i0, W, N, NE, NW) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, (NNN + N + 4) >> 3, ((N * 3 - NN * 3 + NNN) >> 1) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA6(i0, ((W + N - NW) >> 1) & $FFFF, ((W + p1 - Wp1) >> 3) & $FFFF, ((W + p2 - Wp2) >> 3) & $FFFF, ((N + p1 - Np1) >> 3) & $FFFF, ((N + p2 - Np2) >> 3) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, W >> 2, DiffQt(W, p1), DiffQt(W, p2)) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, N >> 2, DiffQt(N, p1), DiffQt(N, p2)) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, (W + N + 4) >> 3, p1 >> 4, p2 >> 4) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, ((N * 2 - NN) >> 1) & $FFFF, DiffQt(N, NN * 2 - NNN)) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, ((W * 2 - WW) >> 1) & $FFFF, DiffQt(W, WW * 2 - WWW)) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, (N * 2 - NN) & $FFFF, DiffQt(W, NW * 2 - NNW)) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, (W * 2 - WW) & $FFFF, DiffQt(N, NW * 2 - NWW)) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, (W + NEE + 1) >> 1, DiffQt(W, (WW + NE + 1) >> 1)) : k = k + 1
  i0 + 1 : CMH(k) = HA3(i0, (W + NEE - NE) & $FFFF, DiffQt(W, WW + NE - N)) : k = k + 1
  xp = gx / 3 : div7 = imax(xp >> 10, 7) : div17 = imax(xp >> 9, 17) : div29 = imax(xp >> 8, 29)
  i0 + 1 : CMH(k) = HA3(i0, gw, xp / div7) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, gw, xp / div17, gline / 17) : k = k + 1
  i0 + 1 : CMH(k) = HA4(i0, gw, xp / div29, ((W + N - NW) >> 1) & $FFFF) : k = k + 1
  i0 + 1 : CMH(k) = HA5(i0, gw, xp / div29, W >> 2, NE >> 2) : k = k + 1
EndProcedure

; =====================================================================================
;  Chaîne APM (comme paq8px) et petit réseau de neurones
; =====================================================================================
Procedure.d PapmP(a, pr.d, cx)
  Protected f.d, j, w.d, c
  f = (stp(pr) + 8.0) / 16.0 * 23
  If f < 0 : f = 0 : EndIf
  If f > 22.9999 : f = 22.9999 : EndIf
  j = Int(f) : w = f - j : c = SAo(a) + cx * 24 + j
  If w >= 0.5 : SAidx(a) = c + 1 : Else : SAidx(a) = c : EndIf
  ProcedureReturn SAp(c) * (1 - w) + SAp(c + 1) * w
EndProcedure
Procedure PapmUpd(a, y)
  Protected i = SAidx(a)
  SAp(i) = SAp(i) + (y - SAp(i)) / (SAn(i) + 2.0)
  If SAn(i) < 1023 : SAn(i) = SAn(i) + 1 : EndIf
EndProcedure
Procedure.d Papm1P(a, pr.d, cx)
  Protected f.d, j, w.d, i
  f = (stp(pr) + 8.0) * 2.0
  If f < 0 : f = 0 : EndIf
  If f > 31.9999 : f = 31.9999 : EndIf
  j = Int(f) : w = f - j : i = SBo(a) + cx * 33 + j : SBidx(a) = i
  ProcedureReturn SBp(i) * (1 - w) + SBp(i + 1) * w
EndProcedure
Procedure Papm1Upd(a, y)
  Protected i = SBidx(a)
  SBp(i) = SBp(i) + (y - SBp(i)) / 128.0
  SBp(i + 1) = SBp(i + 1) + (y - SBp(i + 1)) / 128.0
EndProcedure
Procedure.d PpostP(a, pr.d, cx)
  Protected q = Int(pr * 4096), i, n0.d, n1.d
  If q < 0 : q = 0 : EndIf
  If q > 4095 : q = 4095 : EndIf
  i = a * 32768 + cx * 4096 + q : SPidx(a) = i
  n0 = SPn0(i) * 2.0 + 1 : n1 = SPn1(i) * 2.0 + 1
  ProcedureReturn n1 / (n0 + n1)
EndProcedure
Procedure PpostUpd(a, y)
  Protected i = SPidx(a)
  If y : SPn1(i) = SPn1(i) + 1 : Else : SPn0(i) = SPn0(i) + 1 : EndIf
EndProcedure

Procedure.f tanhr(x.f)
  Protected x2.f
  If x > 4.97 : ProcedureReturn 1 : EndIf
  If x < -4.97 : ProcedureReturn -1 : EndIf
  x2 = x * x
  ProcedureReturn x * (27 + x2) / (27 + 9 * x2)
EndProcedure
Procedure.f NnRand()
  Protected v
  gNNSEED = (gNNSEED * 1103515245 + 12345) & $FFFFFFFF
  v = (gNNSEED >> 8) & $FFFF
  ProcedureReturn v / 65536.0 - 0.5
EndProcedure
Procedure NnInit()
  Protected c, h, i
  gNNSEED = 12345
  For c = 0 To 2
    For h = 0 To #NNH - 1
      For i = 0 To #NNI : NNW1((c * #NNH + h) * (#NNI + 1) + i) = NnRand() * 0.3 : Next
    Next
    For h = 0 To #NNH : NNW2(c * (#NNH + 1) + h) = 0 : Next
  Next
EndProcedure
Procedure.f NnFwd(c)
  Protected o.f, a.f, h, i, b
  o = NNW2(c * (#NNH + 1) + #NNH)
  For h = 0 To #NNH - 1
    b = (c * #NNH + h) * (#NNI + 1)
    a = NNW1(b + #NNI)
    For i = 0 To #NNI - 1 : a = a + NNW1(b + i) * NNX(i) : Next
    NNHV(h) = tanhr(a)
    o = o + NNW2(c * (#NNH + 1) + h) * NNHV(h)
  Next
  gNNOUT = o
  ProcedureReturn o
EndProcedure
Procedure NnLearn(c, target.f)
  Protected e.f, g.f, gh.f, h, i, b
  e = target - gNNOUT
  If e > 1 : e = 1 : EndIf
  If e < -1 : e = -1 : EndIf
  g = e * gNNLR
  For h = 0 To #NNH - 1
    b = (c * #NNH + h) * (#NNI + 1)
    gh = g * NNW2(c * (#NNH + 1) + h) * (1 - NNHV(h) * NNHV(h))
    NNW2(c * (#NNH + 1) + h) = NNW2(c * (#NNH + 1) + h) + g * NNHV(h)
    For i = 0 To #NNI - 1 : NNW1(b + i) = NNW1(b + i) + gh * NNX(i) : Next
    NNW1(b + #NNI) = NNW1(b + #NNI) + gh
  Next
  NNW2(c * (#NNH + 1) + #NNH) = NNW2(c * (#NNH + 1) + #NNH) + g
EndProcedure


; affiche l'avancement et laisse vivre la fenêtre pendant le calcul
Procedure Progression()
  ; (PB-SuperImageCompressor) l'avancement pour la fenêtre du programme, et la demande d'arrêt
  If *gLignes And gTotal > 0 : PokeQ(*gLignes, gpos * gHautProg / gTotal) : EndIf
  If *gOctets : PokeQ(*gOctets, gOutPos) : EndIf
  If *gArret
    If PeekQ(*gArret) : gStop = 1 : EndIf
  EndIf
EndProcedure

; =====================================================================================
;  Initialisation (selon les réglages de l'image)
; =====================================================================================
Procedure InitModele()
  Protected i, k, a, n, p.d, l.d, st.d, s, tot, off, pp, j, fa.f, fb.f
  ; constantes 64 bits du hachage (assemblées pendant l'exécution, sinon dépassement)
  gK1 = $FF51AFD7 : gK1 = (gK1 << 32) | $ED558CCD
  gK2 = $C4CEB9FE : gK2 = (gK2 << 32) | $1A85EC53
  gK3 = $9E3779B9 : gK3 = (gK3 << 32) | $7F4A7C15
  gK4 = $632BE59B : gK4 = (gK4 << 32) | $D9B4E019
  gFAST0 = 32768 : gFAST0 = gFAST0 << 48
  For i = 0 To 4096 : p = (i - 2048) / 128.0 : SQT(i) = 1.0 / (1.0 + dexp(-p)) : Next
  For i = 0 To 4095
    p = (i + 0.5) / 4096.0 : STRT(i) = dlog(p / (1 - p))
    l = -dlog(p) / dlog(2.0) * 16
    If l > 127 : LOSST(i) = 127 : Else : LOSST(i) = Int(l) : EndIf
  Next
  For i = 0 To 255 : RUNS(i) = 0.6 * dlog(1.0 + i) : Next
  For i = 0 To 1023 : fa = i : fb = 1.6 : fa = fa + fb : DT(i) = 1.0 / fa : Next   ; calcul en simple précision, une opération à la fois (= version C)

  ; tailles selon les réglages
  gNRM = #NRM1 * (1 + gNVX) : gNOLS = 6 + 2 * gXOLS : gNXP = 2 + gNN : gNPR = gNRM + gNOLS + gNXP : gNCMT = #NCM * (1 + gCMB)

  gw = gWP * 3 : gRing = 3 * gw + 8
  Dim LOSSB.a(gRing) : For i = 0 To gRing : LOSSB(i) = 255 : Next
  Dim ERRB.a(gRing * gNPR + gNPR) : For i = 0 To gRing * gNPR + gNPR : ERRB(i) = 255 : Next
  Dim ERRS.b(gRing * gNPR + gNPR)
  Dim BESTB.u(gRing)
  If *gBV0 : FreeMemory(*gBV0) : EndIf
  If *gBV1 : FreeMemory(*gBV1) : EndIf
  If *gBV2 : FreeMemory(*gBV2) : EndIf
  *gBV0 = AllocateMemory(gWP * gHP * 3 + 8) : *gBV1 = AllocateMemory(gWP * gHP * 3 + 8) : *gBV2 = AllocateMemory(gWP * gHP * 3 + 8)
  If *gBV0 = 0 Or *gBV1 = 0 Or *gBV2 = 0 Or ArraySize(ERRB()) < 0 Or ArraySize(ERRS()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)

  ; tables de contextes
  Dim TQ.q((1 << gTLB) + (1 << gTCB))
  gTLMask = ((1 << gTLB) - 1) & ~3 : gTCMask = ((1 << gTCB) - 1) & ~3 : gTCBase = 1 << gTLB
  Dim RQ.q(1 << #RBITS)
  If ArraySize(TQ()) < 0 Or ArraySize(RQ()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)

  ; histogrammes : R1 R2 R3 (devinettes fixes), O1 O2 (OLS), E1 E2 (mélangées), S4 (sens des erreurs)
  RMn(0) = gNRM : RMh(0) = 128 : RMn(1) = gNRM : RMh(1) = 32 : RMn(2) = gNRM : RMh(2) = 128
  RMn(3) = gNOLS : RMh(3) = 128 : RMn(4) = gNOLS : RMh(4) = 32
  RMn(5) = gNXP : RMh(5) = 128 : RMn(6) = gNXP : RMh(6) = 32
  RMn(7) = 0 : RMh(7) = 512
  If gR4 : RMn(7) = gNPR : EndIf
  off = 0 : pp = 0
  For i = 0 To 7 : RMoff(i) = off : RMp(i) = pp : off = off + RMn(i) * RMh(i) * 256 : pp = pp + RMn(i) : Next
  Dim RMS.u(off) : Dim RMPred.w(pp) : Dim RMBase.i(pp)
  If ArraySize(RMS()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)

  ; OLS (6 + 2 inter-canaux)
  Protected Dim lam8.d(7)
  Protected Dim num8(7)
  lam8(0) = 0.98 : lam8(1) = 0.87 : lam8(2) = 0.9 : lam8(3) = 0.8 : lam8(4) = 0.9 : lam8(5) = 0.7 : lam8(6) = 0.99 : lam8(7) = 0.9985
  num8(0) = 32 : num8(1) = 12 : num8(2) = 15 : num8(3) = 10 : num8(4) = 14 : num8(5) = 8 : num8(6) = 18 : num8(7) = 18
  For i = 0 To 3 * gNOLS - 1 : OlsInit(i, num8(i / 3), lam8(i / 3)) : Next

  ; mélangeur
  Protected Dim rg(#NS - 1)
  rg(0) = 9 : rg(1) = 8 : rg(2) = 64 : rg(3) = 64 : rg(4) = 16 : rg(5) = 512 : rg(6) = 256 : rg(7) = 128 : rg(8) = 32 : rg(9) = 1024
  rg(10) = 32 : rg(11) = 256 : rg(12) = gNPR : rg(13) = gNPR : rg(14) = 1024 : rg(15) = 1024 : rg(16) = 8 : rg(17) = 512 : rg(18) = 256
  rg(19) = 256 : rg(20) = 64 : rg(21) = 64 : rg(22) = 256
  tot = 0
  For s = 0 To #NS - 1 : Mrange(s) = rg(s) : Moff(s) = tot : tot = tot + rg(s) * 3 : Next
  gNIn = (gNRM * 3 + gNOLS * 2 + gNXP * 2) * 2 + #NLSM * 3 + gNCMT * (3 + gFC) + 1
  If gR4 : gNIn = gNIn + gNPR * 2 : EndIf
  gNP = (gNIn + 7) & ~7
  Dim XI.f(gNP + 8)
  Dim Wi.f(tot * gNP)
  Dim Wm.f(tot * #NS)
  If ArraySize(Wi()) < 0 Or ArraySize(Wm()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)
  For i = 0 To tot * #NS : Wm(i) = 1.0 / #NS : Next
  Dim Wc.f(2 * #NS + 1) : For i = 0 To #NS - 1 : Wc(i) = 1.0 / #NS : Next
  gMt = 0
  Dim biasS.f(3 * 4096) : Dim biasN.f(3 * 4096)

  ; chaîne APM
  If gSSE
    Dim SAp.d(24 * (128 + 8 * 65536)) : Dim SAn.l(24 * (128 + 8 * 65536))
    If ArraySize(SAp()) < 0 Or ArraySize(SAn()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)
    SAo(0) = 0 : SAo(1) = 128 * 24 : SAo(2) = SAo(1) + 65536 * 24 : SAo(3) = SAo(2) + 65536 * 24
    For a = 4 To 8 : SAo(a) = SAo(a - 1) + 65536 * 24 : Next   ; tables de plus pour sse=2 et sse=5
    For a = 0 To 8
      If a = 0 : n = 128 * 24 : Else : n = 65536 * 24 : EndIf
      For i = 0 To n - 1
        k = i % 24
        st = ((k * 2 + 1) * 4096.0 / 48 - 2048) / 256.0
        SAp(SAo(a) + i) = 1.0 / (1.0 + dexp(-st)) : SAn(SAo(a) + i) = 6
      Next
    Next
    Dim SBp.d(33 * (32768 + 65536))
    If ArraySize(SBp()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)
    SBo(0) = 0 : SBo(1) = 32768 * 33
    For i = 0 To 33 * (32768 + 65536) - 1
      k = i % 33
      st = (k - 16) * 0.5
      SBp(i) = 1.0 / (1.0 + dexp(-st))
    Next
    Dim SPn0.l(3 * 32768) : Dim SPn1.l(3 * 32768)
    If ArraySize(SPn0()) < 0 Or ArraySize(SPn1()) < 0 : gErreur = 3 : ProcedureReturn : EndIf   ; (PB-SuperImageCompressor)
    For i = 0 To 3 * 32768 - 1
      j = i & 4095
      SPn0(i) = (4096 - j) >> 1 : SPn1(i) = j >> 1
    Next
    gMISSES = 0
    For i = 0 To 65535 : p = (i + 0.5) / 65536.0 : STR16(i) = dlog(p / (1 - p)) : Next
    For i = 0 To 96 * 12 - 1
      If i % 12 >= 9 : fa = 1 : fb = 3 : FMW(i) = fa / fb : Else : FMW(i) = 0 : EndIf
    Next
  EndIf
  NnInit()
EndProcedure

; =====================================================================================
;  Cœur : compresse (gMode = 0) ou décompresse (gMode = 1) les octets de *gB
; =====================================================================================
Procedure Coder()
  Protected total = gWP * gHP * 3, i, j, k, s, c0, bpos, vb, bit, loss, nx, pfin, pm.f, sv.f
  Protected WWWWWW, WWWWW, WWWW, WWW, WW, W, NWWWW, NWWW, NWW, NW, N, NE, NEE, NEEE, NEEEE
  Protected NNNWWW, NNWWW, NNWW, NNW, NN, NNE, NNEE, NNEEE, NNNWW, NNNW, NNN, NNNE, NNNEE, NNNEEE
  Protected NNNNW, NNNN, NNNNE, NNNNN, NNNNNN, WWp1, Wp1, p1, NWp1, Np1, NEp1, NNp1, NNNp1, WWWp1, NNWp1, NNEp1, NWWp1, NEEp1, NNEEp1
  Protected WWp2, Wp2, p2, NWp2, Np2, NEp2, NNp2, WWWp2, NNWp2, NNEp2, NNWWp2, NNEEp2
  Protected NNNNWW, NNWWWW, NNNNEE, NNEEEE, NNNNNNEE, NNNNWWWW, NNNNEEEE, NNNEEEE, NEEEEEE, NNNWWWW, NEEEEE, NEEEEEEE
  Protected dirV, dirH, dirD1, dirD2, bdir, bsc, bres, lossQ, lossQ4, pea, kc, pr, ref, sw.d, sp.d, e.d, wgt.d, pbf.f, pbi, ea, eq, tx, bctx, pcf.f
  Protected ctx0, ctx1, bestW, bestN, bestNE, bestNW, errWN, errNENW, t2N, t2W, t2NE, t2NW, tmin, tmax, xp, div3, div19
  Protected bp, pr1, pr2, pr3, pr4, agree, v.q, cell, p.f, st.f, cnt, fpv, rc, rb, rn, rin.f, eb, i0.q, low, le, best, ev.f, pb2
  Protected imgctx, ms, mb, pfd.d, prd.d, pr0.d, prr1.d, prr2.d, prr3.d, prA.d, pr4d.d, pr5d.d, prB.d, pr6.d, pr7.d, pc1.d, pc2.d, pc3.d, sC.d, pAd.d, pBd.d, pCd.d, cq, fdot.f, fprod.f, fe.f, flr.f = 0.0002, sw4, sn4, pa4, rf, o.f, sel
  Protected Dim sels(#NS)
  Protected Dim cv(32)
  Protected Dim nbv(9)
  Protected Dim nnsel(4)
  nnsel(0) = 88 : nnsel(1) = 89 : nnsel(2) = 90 : nnsel(3) = 106 : nnsel(4) = 107   ; W, N, NN, paeth, gap du 2e espace

  gX1 = 0 : gX2 = $FFFFFFFF : gXX = 0
  If gMode = 1 : For i = 1 To 4 : gXX = (gXX << 8) | GetByte() : Next : EndIf
  gx = 0 : gline = 0 : gTotal = total
  For gpos = 0 To total - 1
    gcolor = gx % 3
    ; ---------- voisinage (espace codé) ----------
    WWWWWW = Px(*gB, 6, 0, 0) : WWWWW = Px(*gB, 5, 0, 0) : WWWW = Px(*gB, 4, 0, 0) : WWW = Px(*gB, 3, 0, 0) : WW = Px(*gB, 2, 0, 0) : W = Px(*gB, 1, 0, 0)
    NWWWW = Px(*gB, 4, 1, 0) : NWWW = Px(*gB, 3, 1, 0) : NWW = Px(*gB, 2, 1, 0) : NW = Px(*gB, 1, 1, 0) : N = Px(*gB, 0, 1, 0)
    NE = Px(*gB, -1, 1, 0) : NEE = Px(*gB, -2, 1, 0) : NEEE = Px(*gB, -3, 1, 0) : NEEEE = Px(*gB, -4, 1, 0)
    NNNWWW = Px(*gB, 3, 3, 0) : NNWWW = Px(*gB, 3, 2, 0) : NNWW = Px(*gB, 2, 2, 0) : NNW = Px(*gB, 1, 2, 0) : NN = Px(*gB, 0, 2, 0)
    NNE = Px(*gB, -1, 2, 0) : NNEE = Px(*gB, -2, 2, 0) : NNEEE = Px(*gB, -3, 2, 0)
    NNNWW = Px(*gB, 2, 3, 0) : NNNW = Px(*gB, 1, 3, 0) : NNN = Px(*gB, 0, 3, 0) : NNNE = Px(*gB, -1, 3, 0) : NNNEE = Px(*gB, -2, 3, 0) : NNNEEE = Px(*gB, -3, 3, 0)
    NNNNW = Px(*gB, 1, 4, 0) : NNNN = Px(*gB, 0, 4, 0) : NNNNE = Px(*gB, -1, 4, 0) : NNNNN = Px(*gB, 0, 5, 0) : NNNNNN = Px(*gB, 0, 6, 0)
    WWp1 = Px(*gB, 2, 0, 1) : Wp1 = Px(*gB, 1, 0, 1) : p1 = Px(*gB, 0, 0, 1) : NWp1 = Px(*gB, 1, 1, 1) : Np1 = Px(*gB, 0, 1, 1) : NEp1 = Px(*gB, -1, 1, 1) : NNp1 = Px(*gB, 0, 2, 1)
    NNNp1 = Px(*gB, 0, 3, 1) : WWWp1 = Px(*gB, 3, 0, 1) : NNWp1 = Px(*gB, 1, 2, 1) : NNEp1 = Px(*gB, -1, 2, 1) : NWWp1 = Px(*gB, 2, 1, 1) : NEEp1 = Px(*gB, -2, 1, 1) : NNEEp1 = Px(*gB, -2, 2, 1)
    WWp2 = Px(*gB, 2, 0, 2) : Wp2 = Px(*gB, 1, 0, 2) : p2 = Px(*gB, 0, 0, 2) : NWp2 = Px(*gB, 1, 1, 2) : Np2 = Px(*gB, 0, 1, 2) : NEp2 = Px(*gB, -1, 1, 2) : NNp2 = Px(*gB, 0, 2, 2)
    WWWp2 = Px(*gB, 3, 0, 2) : NNWp2 = Px(*gB, 1, 2, 2) : NNEp2 = Px(*gB, -1, 2, 2) : NNWWp2 = Px(*gB, 2, 2, 2) : NNEEp2 = Px(*gB, -2, 2, 2)
    NNNNWW = Px(*gB, 2, 4, 0) : NNWWWW = Px(*gB, 4, 2, 0) : NNNNEE = Px(*gB, -2, 4, 0) : NNEEEE = Px(*gB, -4, 2, 0) : NNNNNNEE = Px(*gB, -2, 6, 0) : NNNNWWWW = Px(*gB, 4, 4, 0) : NNNNEEEE = Px(*gB, -4, 4, 0) : NNNEEEE = Px(*gB, -4, 3, 0)
    NEEEEEE = Px(*gB, -6, 1, 0) : NNNWWWW = Px(*gB, 4, 3, 0) : NEEEEE = Px(*gB, -5, 1, 0) : NEEEEEEE = Px(*gB, -7, 1, 0)
    ; ---------- direction ----------
    dirV = (2 * rabs(N, NN * 2 - NNN) + rabs(W, NW * 2 - NNW) + rabs(NE, NNE * 2 - NNNE)) / 4
    dirH = (2 * rabs(W, WW * 2 - WWW) + rabs(N, NW * 2 - NWW)) / 3
    dirD1 = (2 * rabs(NW, NNWW * 2 - NNNWWW) + rabs(N, NNW * 2 - NNNWW) + rabs(W, NWW * 2 - NNWWW)) / 4
    dirD2 = (2 * rabs(NE, NNEE * 2 - NNNEEE) + rabs(N, NNE * 2 - NNNEE) + rabs(NEE, NNEEE * 2 - NNNEEEE)) / 4
    bdir = 0 : bsc = dirV
    If dirH < bsc : bsc = dirH : bdir = 1 : EndIf
    If dirD1 < bsc : bsc = dirD1 : bdir = 2 : EndIf
    If dirD2 < bsc : bsc = dirD2 : bdir = 3 : EndIf
    bres = DiffQt(0, bsc) & 7
    lossQ = imin(Ls(1, 0) + Ls(0, 1) + Ls(2, 0) + Ls(0, 2) + Ls(1, 1) + Ls(-1, 1), 639)

    ; ---------- 122 devinettes, puis les mêmes dans le 2e espace de couleurs ----------
    gCidx = 0 : gPSH = 0
    ListePred(*gB)
    If gNVX
      gPSH = ViewShift(gV0)
      ListePred(*gBV0)
      gPSH = 0
      If gCMB : HachesCM(*gBV0, (gcolor + 4) * 1024, #NCM) : EndIf
    EndIf
    If gCidx <> gNRM : gErreur = 1 : Break : EndIf   ; (PB-SuperImageCompressor) « Erreur interne » : un code d'erreur

    If gcolor = 2
      If lossQ < 1 : lossQ4 = lossQ : Else : lossQ4 = imin(1 + (lossQ - 1) / 40, 7) : EndIf
    ElseIf gcolor = 1
      If lossQ < 8 : lossQ4 = lossQ >> 2 : Else : lossQ4 = imin(2 + (lossQ - 8) / 40, 7) : EndIf
    Else
      lossQ4 = imin(lossQ / 40, 7)
    EndIf
    For i = 0 To gNRM - 1
      pea = PErrAvg(i)
      RmSet(0, i, PRED(i), imin(pea, 31) << 2 | gcolor)
      RmSet(1, i, PRED(i), lossQ4 << 2 | gcolor)
      RmSet(2, i, PRED(i), imin(SPREAD(i), 31) << 2 | gcolor)
    Next

    ; ---------- OLS ----------
    If gcolor > 0 : kc = gcolor - 1 : Else : kc = 2 : EndIf
    For j = 0 To gNOLS - 1
      If gpos > 0 : OlsUpdate(j * 3 + kc, p1) : EndIf
      Select j
        Case 0
          cv(0) = WWWWWW : cv(1) = WWWWW : cv(2) = WWWW : cv(3) = WWW : cv(4) = WW : cv(5) = W : cv(6) = NWWWW : cv(7) = NWWW
          cv(8) = NWW : cv(9) = NW : cv(10) = N : cv(11) = NE : cv(12) = NEE : cv(13) = NEEE : cv(14) = NEEEE : cv(15) = NNWWW
          cv(16) = NNWW : cv(17) = NNW : cv(18) = NN : cv(19) = NNE : cv(20) = NNEE : cv(21) = NNEEE : cv(22) = NNNWW : cv(23) = NNNW
          cv(24) = NNN : cv(25) = NNNE : cv(26) = NNNEE : cv(27) = NNNNW : cv(28) = NNNN : cv(29) = NNNNE : cv(30) = NNNNN : cv(31) = NNNNNN
        Case 1
          cv(0) = WWW : cv(1) = WW : cv(2) = W : cv(3) = NWW : cv(4) = NW : cv(5) = N : cv(6) = NE : cv(7) = NEE : cv(8) = NNW : cv(9) = NN : cv(10) = NNE : cv(11) = NNN
        Case 2
          cv(0) = N : cv(1) = NE : cv(2) = NEE : cv(3) = NEEE : cv(4) = NEEEE : cv(5) = NN : cv(6) = NNE : cv(7) = NNEE : cv(8) = NNEEE : cv(9) = NNN
          cv(10) = NNNE : cv(11) = NNNEE : cv(12) = NNNN : cv(13) = NNNNE : cv(14) = NNNNN
        Case 3
          cv(0) = N : cv(1) = NE : cv(2) = NEE : cv(3) = NEEE : cv(4) = NN : cv(5) = NNE : cv(6) = NNEE : cv(7) = NNN : cv(8) = NNNE : cv(9) = NNNN
        Case 4
          cv(0) = WWWW : cv(1) = WWW : cv(2) = WW : cv(3) = W : cv(4) = NWWW : cv(5) = NWW : cv(6) = NW : cv(7) = N : cv(8) = NNWW : cv(9) = NNW
          cv(10) = NN : cv(11) = NNNW : cv(12) = NNN : cv(13) = NNNN
        Case 5
          cv(0) = WWW : cv(1) = WW : cv(2) = W : cv(3) = NNN : cv(4) = NN : cv(5) = N : cv(6) = p1 : cv(7) = p2
        Case 6, 7   ; inter-canaux : voisins du canal courant + voisins des deux canaux déjà codés
          cv(0) = W : cv(1) = N : cv(2) = NW : cv(3) = NE : cv(4) = WW : cv(5) = NN : cv(6) = p1 : cv(7) = Wp1 : cv(8) = Np1
          cv(9) = NWp1 : cv(10) = NEp1 : cv(11) = WWp1 : cv(12) = NNp1 : cv(13) = p2 : cv(14) = Wp2 : cv(15) = Np2 : cv(16) = NWp2 : cv(17) = NEp2
      EndSelect
      k = j * 3 + gcolor
      For i = 0 To ONb(k) - 1 : OX(k * #OMAX + i) = cv(i) : Next
      pr = iround(OlsPred(k))
      If pr < -32000 : pr = -32000 : EndIf
      If pr > 32000 : pr = 32000 : EndIf
      MPC(pr)
      pea = PErrAvg(gNRM + j)
      RmSet(3, j, pr, imin(pea, 31) << 2 | gcolor) : RmSet(4, j, pr, lossQ4 << 2 | gcolor)
    Next

    ; ---------- devinette mélangée + correction de biais (+ réseau) ----------
    ref = PRED(gNRM) : sw = 0 : sp = 0
    For i = 0 To gNRM + gNOLS - 1
      e = PErrAvg(i) + 0.4 : wgt = 1.0 / (e * e) : sw = sw + wgt : sp = sp + wgt * I8(PRED(i) - ref)
    Next
    pbf = ref + sp / sw : pbi = iround(pbf)
    ea = imin(PErrAvg(gNRM + gNOLS), 63)
    If ea < 1 : eq = 0 : ElseIf ea < 2 : eq = 1 : ElseIf ea < 3 : eq = 2 : ElseIf ea < 5 : eq = 3 : ElseIf ea < 8 : eq = 4 : ElseIf ea < 12 : eq = 5 : ElseIf ea < 20 : eq = 6 : Else : eq = 7 : EndIf
    tx = Bool(I8(W - pbi) > 0) | Bool(I8(N - pbi) > 0) << 1 | Bool(I8(NW - pbi) > 0) << 2 | Bool(I8(NE - pbi) > 0) << 3 | Bool(I8(WW - pbi) > 0) << 4 | Bool(I8(NN - pbi) > 0) << 5
    bctx = (tx * 8 + eq) & 4095
    pcf = pbf
    If biasN(gcolor * 4096 + bctx) > 0 : pcf = pbf + biasS(gcolor * 4096 + bctx) / biasN(gcolor * 4096 + bctx) : EndIf
    MPC(pbi) : MPC(iround(pcf))
    If gNN
      k = 0 : rf = pbi
      For j = 0 To gNOLS - 1
        NNX(k) = I8(PRED(gNRM + j) - rf) / 16.0 : NNX(k + 1) = PErrAvg(gNRM + j) / 32.0 : k = k + 2
      Next
      NNX(k) = (pcf - rf) / 8.0 : NNX(k + 1) = PErrAvg(gNRM + gNOLS) / 32.0 : k = k + 2
      nbv(0) = W : nbv(1) = N : nbv(2) = NW : nbv(3) = NE : nbv(4) = WW : nbv(5) = NN : nbv(6) = NNE : nbv(7) = NWW : nbv(8) = p1 : nbv(9) = p2
      For j = 0 To 9 : NNX(k) = I8(nbv(j) - rf) / 32.0 : k = k + 1 : Next
      If gNVX
        For j = 0 To 4 : NNX(k) = I8(PRED(#NRM1 + nnsel(j)) - rf) / 32.0 : k = k + 1 : Next
      EndIf
      While k < #NNI : NNX(k) = 0 : k = k + 1 : Wend
      o = NnFwd(gcolor)
      If o > 3.9 : o = 3.9 : EndIf
      If o < -3.9 : o = -3.9 : EndIf
      MPC(rf + iround(o * 32.0))
    EndIf
    For j = 0 To gNXP - 1
      pea = PErrAvg(gNRM + gNOLS + j)
      RmSet(5, j, PRED(gNRM + gNOLS + j), imin(pea, 31) << 2 | gcolor) : RmSet(6, j, PRED(gNRM + gNOLS + j), lossQ4 << 2 | gcolor)
    Next

    ; ---------- contextes dans un 3e espace ; histogrammes selon le sens des erreurs ----------
    If gCMB >= 3 : HachesCM(*gBV2, (gcolor + 12) * 1024, 3 * #NCM) : EndIf   ; 4e espace (seulement des contextes)
    If gCMB >= 2 : HachesCM(*gBV1, (gcolor + 8) * 1024, 2 * #NCM) : EndIf
    If gR4
      For i = 0 To gNPR - 1
        pa4 = PErrAvg(i) : sw4 = ErrSgn(i, 1, 0, 1) : sn4 = ErrSgn(i, 0, 1, 1)
        RmSet(7, i, PRED(i), ((sw4 * 4 + sn4) * 8 + imin(pa4, 7)) << 2 | gcolor)
      Next
    EndIf

    ; ---------- contextes adaptatifs (par octet) ----------
    HachesCM(*gB, gcolor * 1024, 0)
    For i = 0 To gNCMT - 1 : RUNI(i) = RFind(HS(CMH(i), $ABCDEF)) : Next

    ctx0 = Bool(rabs(W, NW) > 3) << 8 | Bool(rabs(NW, N) > 3) << 7 | Bool(rabs(N, NE) > 3) << 6 | Bool(N > NW) << 5 | Bool(N > NE) << 4 | Bool(W > N) << 2 | Bool(W > NW) << 1 | Bool(W > WW)
    ctx1 = DiffQt(p1, Np1 + NEp1 - NNEp1) << 4 | DiffQt(N + NE - NNE, N + NW - NNW)
    imgctx = ((gcolor << 9) | ctx0) >> 3
    If gcolor = 0 : bestW = BestAt(3) : Else : bestW = BestAt(1) : EndIf
    bestN = BestAt(gw) : bestNE = BestAt(gw - 3) : bestNW = BestAt(gw + 3)
    errWN = imin(31, PErrAvg(bestW)) << 5 | imin(31, PErrAvg(bestN))
    errNENW = imin(31, PErrAvg(bestNE)) << 5 | imin(31, PErrAvg(bestNW))
    t2N = 2 * N - NN : t2W = 2 * W - WW : t2NE = 2 * NE - NNEE : t2NW = 2 * NW - NNWW
    tmin = imin(imin(t2N, t2W), imin(t2NE, t2NW)) : tmax = imax(imax(t2N, t2W), imax(t2NE, t2NW))
    xp = gx / 3 : div3 = imax(xp >> 9, 3) : div19 = imax(xp >> 8, 19)
    agree = 0
    For i = 0 To gNRM + gNOLS - 1 : agree = agree + Bool(iabs(I8(PRED(i) - PRED(gNRM + gNOLS))) <= 1) : Next

    ; ---------- codage des 8 bits ----------
    If gMode = 0 : vb = PeekA(*gB + gpos) : Else : vb = 0 : EndIf
    c0 = 1 : loss = 0
    For bpos = 0 To 7
      nx = 0
      For j = 0 To 6 : nx = RmMix(j, c0, bpos, nx) : Next
      If gR4 : nx = RmMix(7, c0, bpos, nx) : EndIf
      ; contextes stationnaires (par bit)
      i0 = ((c0 << 2) | gcolor) * 256 : k = 0
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA2(i0, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, W, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, W, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, N, Np1, Np2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA6(i0, W, p1, p2, N, Np1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA7(i0, W, p1, p2, N, Np1, Np2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, W, p1, p2, NE)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA6(i0, W, p1, p2, NE, NEp1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA7(i0, W, p1, p2, NE, NEp1, NEp2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, N, NE, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NW, NE, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NW, NE, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NW, NN, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, W, N, NE, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, W, N, NW, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA6(i0, N, Np1, NE, NW, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NE, NEE, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NE, NEE, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, NE, NEp1, NEp2, NEE)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NN, NNN, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, NN, NNN, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, NN, NNp1, NNp2, NNN)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, WW, WWp1, WWp2, WWW)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, Np1, Np2, Wp1, Wp2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA5(i0, NWp1, NWp2, NEp1, NEp2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((W + N - NW) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((W + N - NW) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((N + NE - NNE) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((N + NE - NNE) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((W * 2 - WW) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((N * 2 - NN) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((W * 2 - WW) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((N * 2 - NN) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((NW + W - NWW) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((NW + W - NWW) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, ((NW + N - NNW) >> 1) & $FFFF, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, ((NW + N - NNW) >> 1) & $FFFF, p1, p2)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA3(i0, paeth(W, N, NW) >> 1, p1)) : k = k + 1
      i0 + 1 : LP(k) = HFind(0, gTLMask, HA4(i0, paeth(W, N, NW) >> 1, p1, p2)) : k = k + 1
      For i = 0 To #NLSM - 1
        cell = LP(i) : v = TQ(cell) : cnt = v & 1023 : v = (v >> 10) & $3FFFFF : p = v / 4194304.0 : st = stp(p)
        XI(nx) = st * gRS4 : XI(nx + 1) = (p - 0.5) * 2
        If cnt >= 2 And (p < 0.02 Or p > 0.98) : XI(nx + 2) = st * gRS4 : Else : XI(nx + 2) = 0 : EndIf
        nx = nx + 3
      Next
      ; contextes adaptatifs + compteur rapide + répétitions
      For i = 0 To gNCMT - 1
        CP(i) = HFind(gTCBase, gTCMask, HS(CMH(i), c0))
        cell = CP(i) : v = TQ(cell) : cnt = v & 1023 : fpv = (v >> 48) & $FFFF : v = (v >> 10) & $3FFFFF : p = v / 4194304.0
        If cnt : XI(nx) = stp(p) * gRS4 : XI(nx + 1) = (p - 0.5) * 2 : Else : XI(nx) = 0 : XI(nx + 1) = 0 : EndIf
        nx = nx + 2
        If gFC
          If cnt : p = fpv / 65536.0 : XI(nx) = stp(p) * gRS4 : Else : XI(nx) = 0 : EndIf
          nx = nx + 1
        EndIf
        rc = RQ(RUNI(i)) : rb = rc & 255 : rn = (rc >> 8) & 255 : rin = 0
        If rn > 0 And ((rb + 256) >> (8 - bpos)) = c0
          eb = (rb >> (7 - bpos)) & 1
          If eb : rin = RUNS(rn) : Else : rin = -RUNS(rn) : EndIf
        EndIf
        XI(nx) = rin
        nx = nx + 1
      Next
      XI(nx) = 0.3 : nx = nx + 1
      While nx < gNP : XI(nx) = 0 : nx = nx + 1 : Wend

      ; sélecteurs du mélangeur
      bp = ($33322210 >> (bpos << 2)) & $F
      pr1 = $100 | ((N + W + 1) >> 1) : pr2 = $100 | ((N + W - NW) & 255) : pr3 = $100 | ((2 * N - NN) & 255) : pr4 = $100 | ((2 * W - WW) & 255)
      sels(0) = 1 + bpos : sels(1) = lossQ4 : sels(2) = (gline & 7) << 3 | bpos : sels(3) = (xp & 7) << 3 | (gline & 7) : sels(4) = xp & 15
      sels(5) = (xp / div3) & 511 : sels(6) = (xp / div19) & 255
      sels(7) = Bool(c0 = (pr1 >> (8 - bpos))) << 6 | Bool(c0 = (pr2 >> (8 - bpos))) << 5 | Bool(c0 = (pr3 >> (8 - bpos))) << 4 | Bool(c0 = (pr4 >> (8 - bpos))) << 3 | bpos
      sels(8) = lossQ4 << 2 | bp : sels(9) = ctx1 << 2 | bp : sels(10) = bdir << 3 | bres : sels(11) = ((xp + gline) >> 5) & 255
      sels(12) = bestW : sels(13) = bestN : sels(14) = errWN : sels(15) = errNENW
      sels(16) = ctx0 >> 6 : sels(17) = (ctx0 & $3F) << 3 | lossQ4 : sels(18) = (imin(tmax - tmin, 255) >> 2) << 2 | (bpos >> 1)
      sels(19) = (p1 >> 5) << 5 | (p2 >> 5) << 2 | (bpos >> 1) : sels(20) = imin(agree / 9, 15) << 2 | bp
      sels(21) = DiffQt(PRED(gNRM) & 255, PRED(gNRM + gNOLS) & 255) << 2 | bp : sels(22) = imin(lossQ / 20, 31) << 3 | bpos
      For s = 0 To #NS - 1
        sel = sels(s)
        If sel < 0 : sel = 0 : EndIf
        If sel >= Mrange(s) : sel = Mrange(s) - 1 : EndIf
        Msel(s) = gcolor * Mrange(s) + sel
      Next
      sv = MixP()
      pm = squashf(sv)
      If gSSE   ; chaîne APM (comme paq8px)
        If bpos = 0 : ms = 0 : Else : ms = (gMISSES & 1) | Bool(((gMISSES & ((1 << bpos) - 1)) >> 1) <> 0) << 1 : EndIf
        prd = pm
        pr0 = PapmP(0, prd, gcolor << 5 | bpos << 2 | ms)
        prr1 = PapmP(1, prd, (HA3(c0, W, WW) >> 48) & $FFFF)
        prr2 = PapmP(2, prd, (HA3(c0, N, NN) >> 48) & $FFFF)
        prr3 = PapmP(3, prd, ((c0 << 8) | imgctx) & $FFFF)
        prA = (prd + prr1 + prr2 + prr3) / 4
        pr4d = Papm1P(0, pr0, (((lossQ >> 2) << 5) | gcolor << 3 | bpos) & $7FFF)
        pr5d = Papm1P(1, pr0, (HA3(c0, imin(lossQ, 255), gcolor) >> 48) & $FFFF)
        prB = (pr0 * 2 + pr4d * 3 + pr5d * 3) / 8
        If gSSE >= 2   ; 2 tables de plus : bits déjà codés + valeur devinée
          pr6 = PapmP(4, prd, (HA4(c0, PRED(gNRM + gNOLS) & 255, gcolor, $61) >> 48) & $FFFF)
          pr7 = PapmP(5, prd, (HA5(c0, PRED(gNRM) & 255, (PRED(gNRM + gNOLS) & 255) >> 3, gcolor, $62) >> 48) & $FFFF)
          If gSSE = 2 : prA = (prd + prr1 + prr2 + prr3 + pr6 + pr7) / 6 : EndIf
        EndIf
        If gSSE = 5   ; 3e groupe (devinée du réseau, des 2 OLS inter-canaux) + petit mélangeur final appris
          If gNN : cq = gNRM + gNOLS + 2 : Else : cq = gNRM + 1 : EndIf
          pc1 = PapmP(6, prd, (HA4(c0, PRED(cq) & 255, gcolor, $64) >> 48) & $FFFF)
          pc2 = PapmP(7, prd, (HA4(c0, PRED(gNRM + gNOLS - 2) & 255, gcolor, $71) >> 48) & $FFFF)
          pc3 = PapmP(8, prd, (HA4(c0, PRED(gNRM + gNOLS - 1) & 255, gcolor, $72) >> 48) & $FFFF)
          sC = prd : sC = sC + pr6 : sC = sC + pr7 : sC = sC + pc1 : sC = sC + pc2 : sC = sC + pc3
          pAd = PpostP(0, prA, bpos) : pBd = PpostP(1, prB, bpos) : pCd = PpostP(2, sC / 6, bpos)
          pfd = (pAd + pBd + pCd) / 3
          CND(0) = prd : CND(1) = pr0 : CND(2) = prr1 : CND(3) = prr2 : CND(4) = prr3 : CND(5) = pr4d
          CND(6) = pr5d : CND(7) = pr6 : CND(8) = pr7 : CND(9) = pAd : CND(10) = pBd : CND(11) = pCd
          gFsl = ((gcolor * 8 + bpos) * 4 + ms) * 12 : fdot = 0
          For j = 0 To 11                      ; une opération flottante par instruction (= version C)
            cq = Int(CND(j) * 65536.0)
            If cq < 0 : cq = 0 : EndIf
            If cq > 65535 : cq = 65535 : EndIf
            FMX(j) = STR16(cq)
            fprod = FMW(gFsl + j) * FMX(j) : fdot = fdot + fprod
          Next
          gFpm = squashf(fdot)
          pAd = gFpm : pfd = pfd * 0.15 + pAd * 0.85
        Else
          pfd = (PpostP(0, prA, bpos) + PpostP(1, prB, bpos)) / 2
        EndIf
      Else
        pfd = pm
      EndIf
      pfin = Int(pfd * 65535.0)
      If pfin < 1 : pfin = 1 : EndIf
      If pfin > 65535 : pfin = 65535 : EndIf
      If gMode = 0 : bit = (vb >> (7 - bpos)) & 1 : Else : bit = 0 : EndIf
      bit = ACode(bit, pfin)
      If bit : pb2 = pfin : Else : pb2 = 65536 - pfin : EndIf
      If pb2 > 65535 : pb2 = 65535 : EndIf
      loss = loss + LOSST(pb2 >> 4)
      MixUpdate(bit)
      If gSSE
        For j = 0 To 3 + 2 * Bool(gSSE >= 2) + 3 * Bool(gSSE >= 5) : PapmUpd(j, bit) : Next
        If gSSE = 5
          PpostUpd(2, bit)
          fe = bit - gFpm : fe = fe * flr
          For j = 0 To 11 : fprod = fe * FMX(j) : FMW(gFsl + j) = FMW(gFsl + j) + fprod : Next
        EndIf
        Papm1Upd(0, bit) : Papm1Upd(1, bit) : PpostUpd(0, bit) : PpostUpd(1, bit)
        If bpos = 0 : gMISSES = 0 : EndIf
        mb = Bool(pm >= 0.5)
        gMISSES = (gMISSES << 1) | Bool(mb <> bit)
      EndIf
      For i = 0 To #NLSM - 1 : StUpdate(LP(i), bit, gLSML) : Next
      For i = 0 To gNCMT - 1 : StUpdate(CP(i), bit, gCML) : Next
      If gFC
        For i = 0 To gNCMT - 1 : FastUpdate(CP(i), bit) : Next
      EndIf
      c0 = (c0 << 1) | bit
    Next
    vb = c0 & 255
    PokeA(*gB + gpos, vb)
    If gNVX : PokeA(*gBV0 + gpos, (vb + ViewShift(gV0)) & 255) : EndIf
    If gCMB >= 2 : PokeA(*gBV1 + gpos, (vb + ViewShift(gV1)) & 255) : EndIf
    If gCMB >= 3 : PokeA(*gBV2 + gpos, (vb + ViewShift(gV2)) & 255) : EndIf

    ; ---------- mises à jour par octet ----------
    For j = 0 To 6 : RmUpdate(j, vb) : Next
    If gR4 : RmUpdate(7, vb) : EndIf
    If gNN : NnLearn(gcolor, I8(vb - PRED(gNRM + gNOLS)) / 32.0) : EndIf
    ev = I8(vb - iround(pbf))
    biasS(gcolor * 4096 + bctx) = biasS(gcolor * 4096 + bctx) * 0.97 + ev
    biasN(gcolor * 4096 + bctx) = biasN(gcolor * 4096 + bctx) * 0.97 + 1
    For i = 0 To gNCMT - 1
      rc = RQ(RUNI(i)) : rb = rc & 255 : rn = (rc >> 8) & 255
      If rn > 0 And rb = vb
        If rn < 255 : rn = rn + 1 : EndIf
      Else
        rb = vb : rn = 1
      EndIf
      RQ(RUNI(i)) = (rc & $FFFF00000000) | (rn << 8) | rb | $10000
    Next
    k = gpos % gRing
    LOSSB(k) = imin(loss >> 2, 255)
    low = 1 << 30 : best = 0
    For i = 0 To gNPR - 1
      ERRB(k * gNPR + i) = rabs(vb, PRED(i))
      ERRS(k * gNPR + i) = I8(vb - PRED(i))
      le = iabs(vb - PRED(i))
      If le < low : low = le : best = i : EndIf
    Next
    BESTB(k) = best
    gx = gx + 1
    If gx >= gw : gx = 0 : gline = gline + 1 : EndIf
    If (gpos & 1023) = 1023
      Progression()
      If gStop Or gErreur : Break : EndIf   ; (PB-SuperImageCompressor) arrêt demandé, place pleine
    EndIf
  Next
EndProcedure

; =====================================================================================
;  Transformations des couleurs (réversibles) et rotation
; =====================================================================================
Procedure Transformer(*m, npix)
  Protected i, r, g, b, *p
  For i = 0 To npix - 1
    *p = *m + i * 3 : r = PeekA(*p) : g = PeekA(*p + 1) : b = PeekA(*p + 2)
    Select gTF
      Case 1 : PokeA(*p, g) : PokeA(*p + 1, (b - g) & 255) : PokeA(*p + 2, (r - g) & 255)
      Case 8 : PokeA(*p, g) : PokeA(*p + 1, (b - g + gO1) & 255) : PokeA(*p + 2, (r - g + gO2) & 255)
    EndSelect
  Next
EndProcedure
Procedure DeTransformer(*m, npix)
  Protected i, a0, a1, a2, r, g, b, *p
  For i = 0 To npix - 1
    *p = *m + i * 3 : a0 = PeekA(*p) : a1 = PeekA(*p + 1) : a2 = PeekA(*p + 2)
    r = a0 : g = a1 : b = a2
    Select gTF
      Case 1 : g = a0 : b = (a1 + g) & 255 : r = (a2 + g) & 255
      Case 8 : g = a0 : b = (a1 + g - gO1) & 255 : r = (a2 + g - gO2) & 255
    EndSelect
    PokeA(*p, r) : PokeA(*p + 1, g) : PokeA(*p + 2, b)
  Next
EndProcedure
; quart de tour vers la gauche (lecture par colonnes) : l x h -> h x l
Procedure.i TournerGauche(*src, larg, haut)
  Protected *d = AllocateMemory(larg * haut * 3), r, c
  If *d = 0 : ProcedureReturn 0 : EndIf   ; (PB-SuperImageCompressor)
  For r = 0 To larg - 1
    For c = 0 To haut - 1
      CopyMemory(*src + (c * larg + (larg - 1 - r)) * 3, *d + (r * haut + c) * 3, 3)
    Next
  Next
  ProcedureReturn *d
EndProcedure
; quart de tour vers la droite (inverse) : *src fait larg x haut (déjà tourné)
Procedure.i TournerDroite(*src, larg, haut)
  Protected *d = AllocateMemory(larg * haut * 3), r, c, w0 = haut
  If *d = 0 : ProcedureReturn 0 : EndIf   ; (PB-SuperImageCompressor)
  For r = 0 To haut - 1
    For c = 0 To larg - 1
      CopyMemory(*src + (r * larg + c) * 3, *d + (c * w0 + (w0 - 1 - r)) * 3, 3)
    Next
  Next
  ProcedureReturn *d
EndProcedure

; =====================================================================================
;  Interface du compresseur (réglages pris dans les variables gTF, gNVX, ...)
; =====================================================================================
Procedure PutL(v)
  PutByte(v & 255) : PutByte((v >> 8) & 255) : PutByte((v >> 16) & 255) : PutByte((v >> 24) & 255)
EndProcedure
Procedure PutF(f.f)
  Protected v.l
  PokeF(@v, f) : PutL(v)
EndProcedure

Procedure.q CompresserRGB(*source, largeur, hauteur, *sortie, tailleMax.q)
  ; (PB-SuperImageCompressor) le flux s'écrit dans *sortie (tailleMax octets) ; rend sa taille, ou -1 (échec : erreur
  ; interne, place trop petite), -2 (arrêté), -3 (mémoire)
  Protected li, l0, *t, n
  gMode = 0 : gWP = largeur : gHP = hauteur : gErreur = 0 : gStop = 0
  *gB = AllocateMemory(largeur * hauteur * 3)
  If *gB = 0 : ProcedureReturn -3 : EndIf
  CopyMemory(*source, *gB, largeur * hauteur * 3)
  If gROT
    *t = TournerGauche(*gB, largeur, hauteur) : FreeMemory(*gB) : *gB = *t
    If *gB = 0 : ProcedureReturn -3 : EndIf
    gWP = hauteur : gHP = largeur
  EndIf
  Transformer(*gB, gWP * gHP)
  *gOut = *sortie : gOutSize = tailleMax : gOutPos = 0
  li = Int(gLRI * 100000 + 0.5) : l0 = Int(gLRI0 * 100000 + 0.5)
  gLRI = li / 100000.0 : gLRI0 = l0 / 100000.0
  PutByte(gWP >> 8) : PutByte(gWP) : PutByte(gHP >> 8) : PutByte(gHP)
  PutByte(gTF) : PutByte(gO1) : PutByte(gO2) : PutByte(gROT) : PutByte(gNVX) : PutByte(gV0) : PutByte(gCMB) : PutByte(gV1)
  PutByte(gR4) : PutByte(gXOLS) : PutByte(gSSE) : PutByte(gFC) : PutByte(li >> 8) : PutByte(li) : PutByte(l0 >> 8) : PutByte(l0)
  PutByte(gTCB) : PutByte(gTLB) : PutByte(0) : PutByte(gNN)
  PutByte(0) : PutByte(gV2) : PutByte(0) : PutByte(0)   ; options non utilisées ici
  ; réglages fins : seulement ceux qui diffèrent de la valeur par défaut (numéro + 4 octets), comme la version C
  n = Bool(gRMP <> gRMPdef) + Bool(gCML <> 60) + Bool(gLSML <> 1023) + Bool(gLRM <> gLRMdef) + Bool(gLRC <> gLRCdef) + Bool(gLDECI <> 30000) + Bool(gRMLIM <> 65535) + Bool(gFR <> 3)
  PutByte(n)
  If gRMP <> gRMPdef : PutByte(0) : PutF(gRMP) : EndIf
  If gCML <> 60 : PutByte(1) : PutL(gCML) : EndIf
  If gLSML <> 1023 : PutByte(2) : PutL(gLSML) : EndIf
  If gLRM <> gLRMdef : PutByte(3) : PutF(gLRM) : EndIf
  If gLRC <> gLRCdef : PutByte(4) : PutF(gLRC) : EndIf
  If gLDECI <> 30000 : PutByte(7) : PutL(gLDECI) : EndIf
  If gRMLIM <> 65535 : PutByte(8) : PutL(gRMLIM) : EndIf
  If gFR <> 3 : PutByte(10) : PutL(gFR) : EndIf
  InitModele()
  If gErreur = 0 : Coder() : EndIf
  PutByte(gX1 >> 24) : PutByte(gX1 >> 16) : PutByte(gX1 >> 8) : PutByte(gX1)
  FreeMemory(*gB) : *gB = 0 : *gOut = 0
  If gStop : ProcedureReturn -2 : EndIf
  If gErreur = 3 : ProcedureReturn -3 : EndIf
  If gErreur : ProcedureReturn -1 : EndIf
  ProcedureReturn gOutPos
EndProcedure

; décompresse ; renvoie les pixels R,G,B (largeur et hauteur d'origine dans *l et *h)
Procedure.q DecompresserCIM(*cim, taille.q, *dest, largeur, hauteur)
  ; (PB-SuperImageCompressor) relit le flux dans *dest (largeur x hauteur pixels R, G, B attendus) ; rend 1 (bon),
  ; 0 (flux abîmé, ou d'une autre image), -2 (arrêté), -3 (mémoire)
  Protected li, l0, *t, opt, nt, k, id, v, vl.l
  gMode = 1 : *gIn = *cim : gInLen = taille : gInPos = 0 : gErreur = 0 : gStop = 0
  If taille < 33 : ProcedureReturn 0 : EndIf
  gWP = GetByte() << 8 : gWP = gWP | GetByte()
  gHP = GetByte() << 8 : gHP = gHP | GetByte()
  gTF = GetByte() : gO1 = GetByte() : gO2 = GetByte() : gROT = GetByte() : gNVX = GetByte() : gV0 = GetByte() : gCMB = GetByte() : gV1 = GetByte()
  gR4 = GetByte() : gXOLS = GetByte() : gSSE = GetByte() : gFC = GetByte()
  li = GetByte() << 8 : li = li | GetByte() : l0 = GetByte() << 8 : l0 = l0 | GetByte()
  gLRI = li / 100000.0 : gLRI0 = l0 / 100000.0
  gTCB = GetByte() : gTLB = GetByte() : opt = GetByte() : gNN = GetByte()
  opt = opt | GetByte() : gV2 = GetByte() : opt = opt | GetByte() : opt = opt | GetByte()
  gRMP = gRMPdef : gCML = 60 : gLSML = 1023 : gLRM = gLRMdef : gLRC = gLRCdef : gRMLIM = 65535 : gFR = 3 : gLDECI = 30000 : gLDEC = 30000
  nt = GetByte()
  If nt > 8 Or 29 + 5 * nt + 4 > taille : ProcedureReturn 0 : EndIf   ; (PB-SuperImageCompressor) au plus ses 8 réglages fins
  For k = 1 To nt
    id = GetByte() : v = GetByte() : v = v | (GetByte() << 8) : v = v | (GetByte() << 16) : v = v | (GetByte() << 24)
    PokeL(@vl, v)
    Select id
      Case 0 : gRMP = PeekF(@vl)
      Case 1 : gCML = v
      Case 2 : gLSML = v
      Case 3 : gLRM = PeekF(@vl)
      Case 4 : gLRC = PeekF(@vl)
      Case 7 : gLDECI = v : gLDEC = v
      Case 8 : gRMLIM = v
      Case 10 : gFR = v
      Default : opt = 1
    EndSelect
  Next
  If gSSE = 3 Or gSSE = 4 Or gROT > 1 : opt = 1 : EndIf   ; options de la version C que ce programme ne connaît pas
  If opt : ProcedureReturn 0 : EndIf
  ; (PB-SuperImageCompressor) des réglages fins dans des bornes sûres (un flux abîmé ne doit rien casser : les compteurs
  ; ont 10 bits, les histogrammes 16, et une division par la force de l'a priori)
  If gCML < 1 Or gCML > 1023 Or gLSML < 1 Or gLSML > 1023 Or gRMLIM < 256 Or gRMLIM > 65535 Or gFR < 1 Or gFR > 15 Or gLDECI < 1 Or gLDECI > 100000000
    ProcedureReturn 0
  EndIf
  If Not (gRMP > 0.0001 And gRMP < 1000) Or Not (gLRM > -1 And gLRM < 1) Or Not (gLRC > -1 And gLRC < 1)
    ProcedureReturn 0
  EndIf
  ; (PB-SuperImageCompressor) des réglages connus, et l'image attendue
  If gTLB < 16 Or gTLB > 30 Or gTCB < 16 Or gTCB > 30 Or gROT > 1 Or gNVX > 1 Or gCMB > 3 Or gV0 > 3 Or gV1 > 3 Or gV2 > 3
    ProcedureReturn 0
  EndIf
  If gR4 > 1 Or gXOLS > 1 Or gFC > 1 Or gNN > 1 Or gSSE > 5 Or (gTF <> 0 And gTF <> 1 And gTF <> 8)
    ProcedureReturn 0
  EndIf
  If (gROT = 0 And (gWP <> largeur Or gHP <> hauteur)) Or (gROT = 1 And (gWP <> hauteur Or gHP <> largeur))
    ProcedureReturn 0
  EndIf
  *gB = AllocateMemory(gWP * gHP * 3)
  If *gB = 0 : ProcedureReturn -3 : EndIf
  InitModele()
  If gErreur = 0 : Coder() : EndIf
  If gStop Or gErreur
    FreeMemory(*gB) : *gB = 0
    If gStop : ProcedureReturn -2 : EndIf
    If gErreur = 3 : ProcedureReturn -3 : EndIf
    ProcedureReturn 0
  EndIf
  DeTransformer(*gB, gWP * gHP)
  If gROT
    *t = TournerDroite(*gB, gWP, gHP) : FreeMemory(*gB) : *gB = *t
    If *gB = 0 : ProcedureReturn -3 : EndIf
  EndIf
  CopyMemory(*gB, *dest, largeur * hauteur * 3)
  FreeMemory(*gB) : *gB = 0
  ProcedureReturn 1
EndProcedure

; libère la mémoire des grands tableaux entre deux passes
Procedure LibererModele()
  Dim TQ.q(0) : Dim RQ.q(0) : Dim RMS.u(0) : Dim Wi.f(0) : Dim Wm.f(0)
  Dim SAp.d(0) : Dim SAn.l(0) : Dim SBp.d(0) : Dim SPn0.l(0) : Dim SPn1.l(0)
  Dim XI.f(0) : Dim RMPred.w(0) : Dim RMBase.i(0) : Dim LOSSB.a(0) : Dim ERRB.a(0) : Dim ERRS.b(0) : Dim BESTB.u(0)   ; (PB-SuperImageCompressor)
  If *gBV0 : FreeMemory(*gBV0) : *gBV0 = 0 : EndIf
  If *gBV1 : FreeMemory(*gBV1) : *gBV1 = 0 : EndIf
  If *gBV2 : FreeMemory(*gBV2) : *gBV2 = 0 : EndIf
EndProcedure

; profils de réglages (trouvés en testant sur Dofus et Sacred 2)
Procedure Profil(p, rot)
  gROT = rot
  gRMP = gRMPdef : gCML = 60 : gLSML = 1023 : gLRM = gLRMdef : gLRC = gLRCdef : gRMLIM = 65535 : gFR = 3 : gLDECI = 30000 : gLDEC = 30000
  If p = 0        ; type Dofus : couleurs en différences (R-G décalé), point de vue brut, sens des erreurs
    gTF = 8 : gO1 = 0 : gO2 = 160 : gNVX = 1 : gV0 = 0 : gCMB = 2 : gV1 = 3 : gR4 = 1 : gXOLS = 1 : gSSE = 5 : gFC = 1 : gNN = 1
    gLRI = 0.0004 : gLRI0 = 0.0015
    gRMP = 2 : gCML = 1023 : gFR = 4 : gRMLIM = 16384   ; histogrammes plus « prudents », compteurs plus lents
  Else            ; type Sacred 2 : RGB brut, point de vue « en chaîne », contextes dans l'espace « moitié »
    gTF = 0 : gO1 = 0 : gO2 = 0 : gNVX = 1 : gV0 = 2 : gCMB = 2 : gV1 = 3 : gV2 = 3 : gR4 = 0 : gXOLS = 1 : gSSE = 5 : gFC = 1 : gNN = 1
    gLRI = 0.0004 : gLRI0 = 0.0015
    gRMP = 4 : gCML = 1023 : gLRC = 0.0001 : gFR = 4 : gLDECI = 100000 : gLDEC = 100000 : gRMLIM = 16384
  EndIf
EndProcedure

; =====================================================================================
;  (PB-SuperImageCompressor) l'interface du module
; =====================================================================================
; extrait un morceau sw x sh de *src, à la position (ox, oy) (comme dans son programme ; 0 s'il manque de mémoire)
Procedure.i Extraire(*src, larg, haut, ox, oy, sw, sh)
  Protected *d = AllocateMemory(sw * sh * 3), y
  If *d = 0 : ProcedureReturn 0 : EndIf
  For y = 0 To sh - 1
    CopyMemory(*src + ((oy + y) * larg + ox) * 3, *d + y * sw * 3, sw * 3)
  Next
  ProcedureReturn *d
EndProcedure

; son choix automatique : les 2 profils x 2 sens de lecture sur 3 petits morceaux (centre + 2 coins), avec des tables
; de 2^22 ; garde le plus petit total (à égalité, le premier). Rend 0, ou un code d'erreur (-1, -2, -3).
Procedure.q ChoisirReglages(*src, larg, haut, *essais)
  Protected sw = imin(larg, 128), sh = imin(haut, 96), m, p, r, tot.q, t.q, *e, *o, meilleur.q = -1, bp = 0, br = 0, nfait, place.q
  Protected Dim ox(2)
  Protected Dim oy(2)
  ox(0) = (larg - sw) / 2 : oy(0) = (haut - sh) / 2 : ox(1) = 0 : oy(1) = 0 : ox(2) = larg - sw : oy(2) = haut - sh
  place = sw * sh * 6 + 65536
  *o = AllocateMemory(place)
  If *o = 0 : ProcedureReturn -3 : EndIf
  For p = 0 To 1
    For r = 0 To 1
      tot = 0
      For m = 0 To 2
        Profil(p, r) : gTLB = 22 : gTCB = 22
        *e = Extraire(*src, larg, haut, ox(m), oy(m), sw, sh)
        If *e = 0 : FreeMemory(*o) : ProcedureReturn -3 : EndIf
        t = CompresserRGB(*e, sw, sh, *o, place)
        FreeMemory(*e)
        If t < 0 : FreeMemory(*o) : ProcedureReturn t : EndIf
        tot = tot + t
        nfait = nfait + 1
        If *essais : PokeQ(*essais, nfait) : EndIf
      Next
      If meilleur < 0 Or tot < meilleur : meilleur = tot : bp = p : br = r : EndIf
    Next
  Next
  FreeMemory(*o)
  LibererModele()
  Profil(bp, br)
  ProcedureReturn 0
EndProcedure

Procedure.q Memoire(W, H, tables)
  ProcedureReturn ((1 << tables) * 2 + 1) * 8 + 600 * 1048576 + W * H * 18
EndProcedure

Procedure.q Compresser(*pixels, W, H, *sortie, tailleMax.q, tables, *lignes, *octets, *essais, *arret)
  Protected r.q
  If W < 1 Or H < 1 Or W > 65535 Or H > 65535 Or tables < 16 Or tables > 30 Or tailleMax < 64
    ProcedureReturn -1
  EndIf
  *gArret = *arret : *gLignes = 0 : *gOctets = 0 : gHautProg = H
  If *essais : PokeQ(*essais, 0) : EndIf
  r = ChoisirReglages(*pixels, W, H, *essais)
  If r = 0
    gTLB = tables : gTCB = tables
    *gLignes = *lignes : *gOctets = *octets
    r = CompresserRGB(*pixels, W, H, *sortie, tailleMax)
    If r > 0 And *lignes : PokeQ(*lignes, H) : EndIf
  EndIf
  LibererModele()
  *gArret = 0 : *gLignes = 0 : *gOctets = 0
  ProcedureReturn r
EndProcedure

Procedure.q Decompresser(*flux, taille.q, *pixels, W, H, *lignes, *arret)
  Protected r.q
  *gArret = *arret : *gLignes = *lignes : *gOctets = 0 : gHautProg = H
  r = DecompresserCIM(*flux, taille, *pixels, W, H)
  LibererModele()
  *gArret = 0 : *gLignes = 0
  ProcedureReturn r
EndProcedure

Procedure.q MemoireDuFlux(*flux, taille.q)
  Protected W, H, tlb, tcb
  If taille < 33 : ProcedureReturn 0 : EndIf
  W = PeekA(*flux) << 8 | PeekA(*flux + 1) : H = PeekA(*flux + 2) << 8 | PeekA(*flux + 3)
  tcb = PeekA(*flux + 20) : tlb = PeekA(*flux + 21)
  If tlb < 16 Or tlb > 30 Or tcb < 16 Or tcb > 30 : ProcedureReturn 0 : EndIf
  ProcedureReturn ((1 << tlb) + (1 << tcb) + 1) * 8 + 600 * 1048576 + W * H * 18
EndProcedure

Procedure.s TexteReglages(*flux, taille.q, court = 0)
  Protected t$
  If taille < 33 : ProcedureReturn "" : EndIf
  If PeekA(*flux + 4) = 0 : t$ = "profil Sacred 2" : Else : t$ = "profil Dofus" : EndIf   ; ses deux profils (gTF = 0 ou 8)
  If court
    If PeekA(*flux + 7) : t$ + ", colonnes" : Else : t$ + ", lignes" : EndIf
  Else
    If PeekA(*flux + 7) : t$ + ", lecture par colonnes" : Else : t$ + ", lecture par lignes" : EndIf
    t$ + ", tables de 2^" + Str(PeekA(*flux + 21))
  EndIf
  ProcedureReturn t$
EndProcedure

; =====================================================================================
;  (PB-SuperImageCompressor, bêta 6.6) pour sa version en C (ClaudeImg2C.pbi)
; =====================================================================================
; Quatre lignes du codeur donnent un résultat qui dépend de la façon dont le compilateur compte les nombres à virgule
; écrits dans le code (en simple ou en double précision). Sonde() les refait telles quelles, sur des valeurs choisies
; (là où les deux façons diffèrent) ; la version en C compare et prend la même façon que ce compilateur.
Procedure.d SondeApm(pr.d)            ; la ligne de PapmP
  Protected f.d
  f = (stp(pr) + 8.0) / 16.0 * 23
  ProcedureReturn f
EndProcedure

Procedure.d SondeApm1(pr.d)           ; la ligne de Papm1P
  Protected f.d
  f = (stp(pr) + 8.0) * 2.0
  ProcedureReturn f
EndProcedure

Procedure Sonde(*res)
  Protected i, ev.f, v0.f, p.f, cnt, r
  Protected Dim ba(3)
  Protected Dim bb(3)
  Protected Dim bn(3)
  ba(0) = 1000014 : bb(0) = -1 : ba(1) = 1000021 : bb(1) = -14 : ba(2) = 1000021 : bb(2) = 12 : ba(3) = 1000035 : bb(3) = -1
  bn(0) = 1000003 : bn(1) = 1000012 : bn(2) = 1000036 : bn(3) = 1000045
  ; 1) le biais (les lignes de Coder)
  Dim biasS.f(3 * 4096) : Dim biasN.f(3 * 4096)
  For i = 0 To 3
    biasS(i) = ba(i) / 1048576.0 : ev = bb(i) / 4.0
    biasS(i) = biasS(i) * 0.97 + ev
    biasN(i) = bn(i) / 1048576.0
    biasN(i) = biasN(i) * 0.97 + 1
    PokeF(*res + i * 8, biasS(i)) : PokeF(*res + i * 8 + 4, biasN(i))
  Next
  ; 2) les poids de départ du réseau (NnInit)
  NnInit()
  For i = 0 To 7
    PokeF(*res + 32 + i * 4, NNW1(i * 211))
  Next
  ; 3) la chaîne APM : stp(0,5) lit STRT(2048)
  For i = 0 To 3
    STRT(2048) = (-318749 + i * 1994) / 131072.0
    PokeD(*res + 64 + i * 16, SondeApm(0.5)) : PokeD(*res + 72 + i * 16, SondeApm1(0.5))
  Next
  ; 4) la comparaison des contextes fixes (Coder), avec p = 0,98 en float
  p = 4110418 / 4194304.0 : cnt = 2 : r = 0
  If cnt >= 2 And (p < 0.02 Or p > 0.98) : r = 1 : EndIf
  PokeQ(*res + 128, r)
  ; 5) les sommes du mélangeur (la ligne de MixP)
  Dim XI.f(15) : Dim Wi.f(15)
  For i = 0 To 3
    XI(i) = (1048631 + i * 55) / 1048576.0 : Wi(i) = 0.3 : v0 = 0.75
    v0 = v0 + XI(i) * Wi(i)
    PokeF(*res + 136 + i * 4, v0)
  Next
  Dim XI.f(0) : Dim Wi.f(0) : Dim biasS.f(0) : Dim biasN.f(0)
EndProcedure

Procedure.q Morceau(*src, larg, haut, *sortie, place.q, p)
  Protected sw = imin(larg, 16), sh = imin(haut, 16), *e, t.q
  *e = Extraire(*src, larg, haut, (larg - sw) / 2, (haut - sh) / 2, sw, sh)
  If *e = 0 : ProcedureReturn -3 : EndIf
  Profil(p, 0) : gTLB = 16 : gTCB = 16
  *gArret = 0 : *gLignes = 0 : *gOctets = 0
  t = CompresserRGB(*e, sw, sh, *sortie, place)
  FreeMemory(*e)
  LibererModele()
  ProcedureReturn t
EndProcedure

EndModule
