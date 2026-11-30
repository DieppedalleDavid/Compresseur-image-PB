; ==================================================================================================================
; PB-SuperImageCompressor 5.4 bêta - compresseur d'images SANS PERTE (fichiers .pbsic), avec le codeur Rapide V4.
;
; Auteur: David (projet PB-SuperImageCompressor). Codeur et programme: Claude (Anthropic), pour David: codeur Rapide V4
; (Claude Fable 5.2, 12 novembre 2026) ; aperçu, vignette, interface et miniatures (Claude Opus 5.5, 15 novembre 2026) ;
; liste et plusieurs fichiers à la fois (Claude Opus 5.5, 16 novembre 2026) ; numéro de codeur 40 (Claude Opus 5.5,
; 30 novembre 2026).
;
; VERSIONS
;   4.0 (12 novembre 2026): le codeur Rapide V4 (modes « 3 cœurs » et « taux maxi », choisis par 12 essais).
;   4.1 (15 novembre): l'aperçu instantané: une vignette avec pertes rangée dans le fichier, par notre propre codeur.
;   4.2: le fichier en UTF-8 avec BOM et fins de ligne Windows (les accents étaient cassés dans l'éditeur).
;   4.3: « Ouvrir... », « Compresser » et « Décompresser » séparés, rien d'automatique ; case et qualité de l'aperçu ;
;        miniatures dans l'Explorateur de Windows (PBSIC_Miniatures.dll) ; pixels lus et écrits par DrawingBuffer.
;   4.4: l'aperçu ne grossit plus quand on bouge le curseur de qualité (cadre de taille fixe) ; numéros de version ;
;        commentaires à jour.
;   4.5: la miniature pour l'Explorateur à 256 pixels (« très grandes icônes »), en couleur pleine, avec sa case et sa
;        qualité (75 au départ), à part de celles de l'aperçu ; les deux cases cochées, la miniature sert aussi d'aperçu
;        (un seul bloc), sauf pour une image très large (alors les deux) ; le curseur de la miniature la montre telle
;        que l'Explorateur la montrera ; une vignette n'est recodée que si elle change. Il faut la DLL 1.3.
;   4.6: bouton « Lier les .pbsic à ce programme »: en une fois, un double-clic sur un .pbsic l'ouvre dans ce programme,
;        et l'Explorateur montre les miniatures (« Les délier » défait tout) ; le fichier donné au lancement est chargé.
;   4.7: dans ce programme, la vignette est montrée à sa taille réelle (#ApercuAgrandi), plus agrandie à la taille de
;        l'aperçu: elle était floue ; l'aperçu aussi en couleur pleine (vu tel quel, à taille égale il est bien plus
;        net), qualité 15 au départ ; les deux cases cochées, la miniature sert toujours d'aperçu (un seul bloc).
;   4.8: les .pbsic liés gardent l'icône blanche de Windows (plus celle du programme): un fichier sans miniature (fait
;        par un autre programme, ou sans vignette) reste blanc comme avant ; au lancement, si les .pbsic sont liés à un
;        programme ou à une DLL qui n'existe plus (une version précédente effacée ou renommée), le lien est refait vers
;        ce programme et sa DLL (sinon, plus de double-clic ni de miniatures).
;   4.9: le programme s'appelle PB-SuperImageCompressor (avant: « Compression Rapide ») ; il se compile toujours en
;        PB-SuperImageCompressor.exe (options en bas de ce fichier): le lien des .pbsic ne change plus d'une version à
;        l'autre ; la version et l'état (#Statut: « bêta ») ne sont que dans le nom affiché (titre, journal).
;   5.0: textes plus clairs: « Inclure un aperçu (pour ce programme) », « Créer une miniature pour l'Explorateur » ;
;        bulles d'aide sur les boutons, les cases et les curseurs ; à côté des curseurs, ce que chaque vignette ajoute
;        au fichier ; le journal sépare, dans la taille du fichier écrit, l'image et les vignettes.
;   5.1: une seule option: « Inclure un aperçu (pour ce programme) ». La miniature de l'Explorateur n'est plus dans le
;        fichier: comme Windows pour ses images, la DLL (1.4) décompresse le fichier une fois et Windows garde la
;        miniature dans son cache. Les miniatures rangées par les versions 4.5 à 5.0 sont toujours lues.
;   5.2: un .pbsic sans aperçu montre à son ouverture la miniature que Windows a déjà dans son cache (512 pixels, faite
;        par la DLL), tout de suite, sans rien décompresser ; absente du cache (fichier jamais vu dans l'Explorateur),
;        le cadre reste vide. « Inclure un aperçu » décoché au départ (utile seulement sans la miniature de Windows:
;        fichier jamais vu dans l'Explorateur, cache vidé, ou DLL pas installée).
;        La miniature montrée est la grande (#MiniVue = 512 pixels, cadre de l'aperçu agrandi à 976 x 512).
;        Après chaque compression, le programme garde lui-même la miniature de l'image, faite depuis l'image encore en
;        mémoire, dans son cache (%LOCALAPPDATA%\PB-SuperImageCompressor, environ 130 Ko par image, effacée après
;        #CacheJours jours sans servir): à l'ouverture du .pbsic, ce programme la montre tout de suite, et la DLL la
;        donne à l'Explorateur sans rien décompresser. Pour un fichier qui n'y est pas (copié d'ailleurs): la miniature
;        de Windows, fabriquée au besoin par la DLL (une fois, quelques secondes).
;        Encadré « Niveau de compression »: « Rapide » (le codeur d'avant, niveau 0: les mêmes fichiers) ou « Moyen »
;        (le « Rapide » de la bêta 9.2 de PB-SuperImageCompressor, niveau 1 du même codeur: format 6 ; Dofus 1 090 578
;        octets au lieu de 1 119 786, soit 2,6 % de moins, en environ 2 fois plus de temps). Les deux se relisent.
;   5.3 (16 novembre): une liste de fichiers: des images et des .pbsic, ajoutés à plusieurs (« Ajouter... », ou glisser
;        des fichiers et des dossiers, sous-dossiers compris) ; « Compresser » et « Décompresser » font tout ce qui reste
;        à faire, le clic droit les lignes choisies. Plusieurs fichiers en même temps (« Fichiers à la fois »: Auto ou
;        1 à 16, changeable pendant le travail), chacun fait par une copie invisible de ce programme, en priorité basse.
;        Noms: « Si le fichier existe déjà: Renommer / Remplacer / Passer » ; tous les noms sont réservés avant de
;        lancer (deux fichiers ne visent jamais le même nom), chaque fichier est écrit sous un nom provisoire puis mis à
;        sa place, et un fichier de la liste n'est jamais remplacé. La mémoire: estimée pour chaque fichier, le pire cas
;        pour le nombre choisi, puis celle réellement prise ; un fichier n'est lancé que s'il reste assez de mémoire
;        libre. Un clic sur le titre d'une colonne trie la liste (encore un clic: dans l'autre sens ; noms dans l'ordre
;        « naturel »: image2 avant image10) ; l'ordre de la liste est l'ordre de traitement. Les réglages (fichiers à la
;        fois, si le fichier existe, le tri) sont gardés d'un lancement à l'autre ; bilan du lot dans le journal.
;   5.4 (30 novembre): les fichiers écrits portent le numéro de codeur 40 (avant: 12). C'est le numéro que
;        PB-SuperImageCompressor Expérimental (l'atelier, la « bêta 9.2 de PB-SuperImageCompressor » citée plus haut)
;        donne à ce même codeur (ImageTR: ses niveaux « Très rapide » et « Rapide ») ; chez lui, le 12 est un autre
;        codeur (ImageCM12). Les deux programmes relisent donc les fichiers l'un de l'autre pour ce codeur (un
;        fichier avec aperçu: seulement ce programme). Les fichiers des versions 4.0 à 5.3 (numéro 12) se relisent
;        toujours ; un fichier des autres codeurs de l'Expérimental est refusé avec un message qui le dit. Il faut la
;        DLL 1.5 pour les miniatures des nouveaux fichiers.
;
; UTILISATION: lancer le programme, remplir la liste (« Ajouter... », plusieurs fichiers d'un coup, ou glisser des
;   fichiers et des dossiers dans la fenêtre: un dossier ajoute ses images et ses .pbsic, sous-dossiers compris):
;   - les images (PNG, JPEG, BMP, GIF, TGA, TIFF): « Compresser » range chacune dans un fichier .pbsic à côté d'elle,
;     décompressé EN MÊME TEMPS sur d'autres cœurs, puis comparé: le fichier n'est écrit que si tout est identique. La
;     case « Inclure un aperçu » et son curseur de qualité règlent la petite image ajoutée au fichier pour ce programme
;     (le curseur la montre telle qu'elle sera vue, sur l'image affichée, et ce qu'elle ajoute au fichier) ;
;   - les fichiers .pbsic faits par ce programme: « Décompresser » refait chaque image, contrôle son empreinte, et
;     l'enregistre en PNG à côté.
;   Les deux boutons font toutes les lignes de leur type qui restent à faire (pas « fait ») ; le clic droit sur la
;   liste fait seulement les lignes choisies (une ligne « fait » est alors refaite). Les réglages (niveau, aperçu) sont
;   pris au moment du clic. Un clic sur une ligne montre son image (l'aperçu d'un .pbsic: tout de suite), un double-
;   clic le fichier produit ; Suppr retire les lignes choisies, Ctrl+A les choisit toutes. Rien ne part tout seul.
;   Un clic sur le titre d'une colonne trie la liste par elle (encore un clic: dans l'autre sens ; une flèche le montre) ;
;   les fichiers ajoutés ensuite prennent leur place. L'ordre de la liste est l'ordre de traitement (par exemple, triée
;   par taille: les petits fichiers d'abord).
;   Pendant le travail, on peut ajouter des fichiers et relancer: ils rejoignent le lot. Le journal donne, à la fin de
;   chaque fichier, ses lignes d'un bloc, puis le bilan du lot ; la fenêtre clignote dans la barre des tâches si elle
;   n'est pas devant.
;   LIER LES .pbsic À CE PROGRAMME: bouton « Lier les .pbsic à ce programme », depuis le programme compilé (pas depuis
;   l'éditeur, qui lance une copie temporaire), pour ton compte Windows, sans droits d'administrateur:
;   - un double-clic sur un .pbsic l'ouvre dans ce programme (son aperçu s'affiche ; rien ne part tout seul) ;
;   - l'Explorateur montre les miniatures des .pbsic, si PBSIC_Miniatures.dll (1.5 ou plus) est à côté du programme
;     (PBSIC_Miniatures.pb compilé en DLL, voir ce fichier): comme Windows pour ses images, la DLL décompresse le
;     fichier une fois et le réduit, et Windows garde la miniature dans son cache ; rien n'est ajouté au fichier.
;   « Les délier » défait tout: à faire avant de remplacer la DLL (Windows la garde ouverte tant qu'elle sert). Ne
;   déplace pas le programme ni la DLL une fois liés (sinon, lie de nouveau). L'icône des .pbsic reste l'icône blanche
;   de Windows: un fichier que la DLL ne sait pas lire (fait par un autre programme) reste blanc. Si le programme ou
;   la DLL liés n'existent
;   plus (une version précédente effacée ou renommée), le lien est refait tout seul au lancement de ce programme ; si
;   une autre version existante est liée, le journal le dit. Le programme charge aussi le fichier qu'on lui donne au
;   lancement (un fichier glissé sur son icône, par exemple).
;
; COMPILATION (obligatoire): PureBasic 6.41 ou plus, Windows x64, Compilateur > Options du compilateur:
;   compilateur C (pas l'assembleur), « Optimiser le code généré » coché, « Créer un exécutable threadsafe » coché ;
;   sans le débogueur pour la vraie vitesse (ou Compilateur > Créer un exécutable).
;   Le programme se compile toujours en PB-SuperImageCompressor.exe, quelle que soit sa version (option « Executable »
;   en bas de ce fichier): recompilé au même endroit, il remplace le précédent, et les .pbsic liés l'ouvrent sans rien
;   refaire. Ferme le programme avant de le recompiler (Windows ne laisse pas remplacer un programme qui tourne). Sa
;   version et son état ne sont que dans le nom affiché: #Version et #Statut.
;
; PLUSIEURS FICHIERS À LA FOIS: chaque fichier est fait par une copie invisible de ce programme (le même .exe, lancé
;   avec « /tache » et le fichier: voir ExecuterTache), qui envoie au programme son avancement et ses lignes du journal
;   par sa sortie standard. Le travail est exactement celui d'un fichier seul (même code): les fichiers sont identiques
;   à l'octet près. Une image qui plante n'arrête pas les autres, « Arrêter » arrête les copies tout de suite, et toute
;   leur mémoire est rendue à la fin de chaque fichier. Elles tournent en priorité basse: les autres programmes du PC
;   passent d'abord, le lot prend ce qui reste.
;   « Fichiers à la fois »: Auto (compression: un fichier pour 8 cœurs logiques, car chacun prend 4 à 5 fils pour coder
;   et 3 pour relire en même temps ; décompression: un pour 3) ou 1 à 16 ; il se change pendant le travail (pour les
;   fichiers suivants). Garde-fou: un fichier n'est lancé que si sa mémoire, plus ce que les fichiers en cours n'ont pas
;   encore pris, plus #MargeMemoire, tient dans la mémoire libre ; sinon il attend qu'un autre finisse.
;   NOMS: avant de lancer, le programme choisit le nom de chaque fichier à produire (le nom de la source, en .pbsic ou
;   en .png): déjà pris par la liste (la source d'une ligne, ou le fichier à produire d'une autre), c'est nom_2,
;   nom_3... ; s'il existe sur le disque: « Renommer » (nom_2...), « Remplacer » ou « Passer ». Le fichier est écrit
;   sous « nom.tmp », puis mis à sa place une fois vérifié (« Remplacer »: l'ancien est remplacé d'un coup): un arrêt
;   ou un plantage ne laisse jamais un fichier à moitié écrit, et ne détruit jamais l'ancien.
;   MÉMOIRE: la colonne « Mémoire » donne celle du travail de chaque fichier (calculée depuis sa taille en pixels ; une
;   image qui peut avoir de la transparence est comptée au pire, avec 4 canaux) ; à côté du réglage: le pire cas pour
;   le nombre choisi (les fichiers les plus gourmands qui restent, ensemble) et la mémoire libre, en rouge si elle ne
;   suffit pas ; pendant le travail, la mémoire réellement prise par les copies.
;
; COMMENT ÇA MARCHE (sans maths)
;   Pour chaque couleur de chaque pixel, le codeur fait des dizaines de devinettes (pixels voisins, pentes, écarts entre
;   couleurs...), regarde lesquelles se sont le moins trompées juste autour, et des tables apprises au fil de l'image
;   donnent leur avis sur chaque chiffre binaire de la couleur ; des « mélangeurs » apprennent à qui faire confiance, et
;   un codeur arithmétique écrit chaque réponse avec presque exactement le nombre de bits qu'elle mérite. Tout est en
;   nombres entiers: la relecture refait exactement les mêmes calculs, sur n'importe quel PC, avec n'importe quel
;   nombre de cœurs.
;   Avant les couleurs, un étage « pixel » demande d'abord si le pixel entier est une copie: dans une capture d'écran
;   ou un dessin, la plupart des pixels sont réglés là, en une seule réponse, sans passer par les couleurs.
;
; LES DEUX MODES (le programme choisit pour chaque image)
;   - « 3 cœurs »: sur la ligne en cours, une couleur ne regarde que elle-même et les couleurs codées avant elle (sur
;     les lignes du dessus, tout). Les trois couleurs peuvent alors être relues en même temps, chacune sur son cœur, à
;     un pixel d'écart. C'est le mode des photos et des images de jeu: il n'y coûte presque rien en taille.
;   - « taux maxi »: le codeur connaît le pixel de gauche en entier. L'étage « pixel » propose alors trois copies: le
;     pixel de gauche, celui du dessus, et celui que prévoit la « correspondance » (le pixel qui a suivi le même
;     voisinage la dernière fois: motifs répétés, lettres, tuiles). Une copie n'est proposée que là où elle s'est
;     révélée juste presque à chaque fois dans la même situation ; ce compte est tenu pour tous les pixels. C'est le
;     mode des captures de programmes, des interfaces et des dessins: nettement plus petit pour elles. Sa relecture se
;     fait sur un seul cœur, mais elle va vite sur ces images, puisque la plupart des pixels sont des copies.
;   Le choix: 12 essais en même temps sur un échantillon de l'image (les 6 ordres des couleurs dans les 2 modes).
;   « Taux maxi » est pris s'il gagne plus que #SeuilTauxMaxi (en millièmes) ; #ModeTaux permet d'imposer un mode.
;
; LES CŒURS: pour compresser, un fil par flux (l'étage « pixel » et chaque canal: 4 fils en RVB, 5 en RVBA) ; pour
;   relire, un fil par couleur (3) en mode « 3 cœurs », un seul en « taux maxi » ; pendant une compression les deux
;   travaux tournent ensemble, et avant eux les 12 essais. Un PC qui a moins de cœurs prend moins de fils: le fichier
;   est le même.
;
; FICHIER .pbsic (nombres de 4 octets, octet de poids faible d'abord):
;   0 « PBSIC » ; 5 version du format (1) ; 6 codeur (40 = Rapide V4 ; 12 avant la 5.4) ; 7 qualité (0 = sans perte) ; 8 options (bit 0:
;   l'aperçu suit l'en-tête ; bit 1: une miniature suit (versions 4.5 à 5.0) ; 0 dans les
;   fichiers des versions 4.0 à 4.2, toujours lisibles) ; 9 canaux (3 = RVB, 4 = RVBA) ; 10 largeur ; 14 hauteur ;
;   18 CRC32 des pixels (R, V, B (, A), lignes de haut en bas, comme zlib) ; 22 taille du flux ; 26 les vignettes s'il
;   y en a, puis le flux du codeur.
;   Chaque vignette: sa largeur et sa hauteur, sa qualité (1 octet: 1 à 100, plus 128 pour la couleur pleine), sa
;   taille (nombres « 7 bits par octet », le bit 7 dit « encore un octet »), puis la vignette codée (voir « LA
;   VIGNETTE »). Dans les fichiers des versions 4.1 à 4.4, le bloc du bit 0 peut aussi être une petite miniature.
;   Le flux: 0 sa version (5) ; 1 ordre des canaux (0 à 5), plus 8 en mode « taux maxi » ; puis la taille de chaque
;   flux sauf le dernier (7 bits par octet, le bit 7 dit « encore un octet ») ; puis les flux à la suite: l'étage
;   « pixel », puis chaque canal.
;   La transparence n'est gardée que si au moins un pixel n'est pas opaque ; une image grise est rangée en RVB.
;   Ce programme relit ses propres fichiers, et ceux du même codeur faits par PB-SuperImageCompressor Expérimental
;   (codeur 40, sans perte) : versions 5 et 6 du flux, niveaux « Rapide » et « Moyen » (« Très rapide » et « Rapide »
;   dans l'Expérimental) ; le 2e octet du flux: l'ordre des canaux, plus 8 en « taux maxi », plus 16 au niveau « Moyen ».
;
; LA VIGNETTE (l'aperçu instantané)
;   Décompresser une grande image prend des secondes ; pour la montrer tout de suite, le fichier peut garder une petite
;   image avec pertes, l'aperçu: l'image réduite à la moitié de la taille de l'aperçu (environ 3 Ko à la qualité 15 pour
;   une capture de jeu 1273 x 1018, soit 0,3 % du fichier), montrée à sa taille réelle (agrandie, elle était floue ;
;   #ApercuAgrandi), en 10 à 30 ms. Elle est faite par notre propre codeur (rien d'autre à inclure): couleurs en
;   luminance et chrominance (en pleine taille depuis la version 4.7: vue telle quelle, à qualité égale, elle coûte
;   bien moins d'octets ; les vignettes d'avant, à demi-taille, sont toujours relues), blocs 8 x 8 transformés (DCT)
;   et quantifiés selon le coût en bits de chaque valeur, puis tout est codé par mélange de contextes comme les pixels
;   du codeur Rapide ; les coefficients du bord d'un bloc et sa moyenne sont devinés par la continuité avec les blocs
;   voisins (comme Lepton). La relecture du flux de la vignette ne fait que des calculs entiers: elle est la même sur
;   tous les PC. Mesuré (SSIMULACRA 2), pour l'aperçu agrandi des versions 4.1 à 4.6: à qualité égale, aussi petite
;   qu'en AVIF, 9 à 14 % plus petite qu'en JPEG XL.
;   L'aperçu n'est ajouté que si sa case est cochée, pour une image d'au moins #ApercuSeuil pixels (les plus petites se
;   décompressent vite). Son curseur règle sa qualité (1 à 100) et le montre tel qu'il sera vu.
;   La miniature de l'Explorateur n'est pas dans le fichier: la DLL la fabrique en décompressant le fichier, et Windows
;   la garde dans son cache. (Les versions 4.5 à 5.0 rangeaient une miniature de 256 pixels dans le fichier: elle est
;   toujours lue, par ce programme comme aperçu s'il n'y en a pas d'autre, et par la DLL.)
;
; LES PIXELS DES IMAGES: lus et écrits directement dans la mémoire de l'image (DrawingBuffer: bien plus rapide que
;   Point() et Plot() pixel par pixel), sauf les pixels transparents (Point / Plot: la documentation ne dit pas comment
;   la mémoire range leur couleur) ; un contrôle sur 64 pixels repasse en pixel par pixel au moindre écart.
; ==================================================================================================================

EnableExplicit

CompilerIf Defined(PB_Compiler_Backend, #PB_Constant)
  CompilerIf #PB_Compiler_Backend <> #PB_Backend_C
    CompilerError "Le codeur Rapide est écrit en C: choisis le compilateur C dans les options du compilateur."
  CompilerEndIf
CompilerEndIf
CompilerIf #PB_Compiler_Thread = 0
  CompilerError "Coche «Créer un exécutable threadsafe» dans les options du compilateur (le programme utilise plusieurs cœurs)."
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


; ------------------------------------------------------------------------------------------------------------------
; Les appels au codeur (sur d'autres fils ; pas de textes ici)
; ------------------------------------------------------------------------------------------------------------------

#TailleEntete = 26                   ; l'en-tête du fichier .pbsic
#VersionFlux = 5                     ; la version du flux du codeur (son premier octet): 5 au niveau « Rapide »,
#VersionFlux6 = 6                    ; 6 au niveau « Moyen » ; ce programme ne relit que celles-là
#CodeurRapideV4 = 40                 ; (5.4) le numéro de ce codeur dans l'en-tête des .pbsic: le même que dans
                                     ; PB-SuperImageCompressor Expérimental (son codeur ImageTR)
#CodeurAncien = 12                   ; le numéro écrit par les versions 4.0 à 5.3 (toujours relu). Dans l'Expérimental,
                                     ; le 12 est un autre codeur (ImageCM12), dont le flux commence par 1 ou 2
#TravailTauxMaxi = 650000            ; « Moyen »: le plus gros travail (en pixels « pleins ») codé en « taux maxi » (relu sur un
                                     ; seul cœur): la moitié de Dofus (comme dans la bêta 9.2)
#FilsMax = 5                         ; au plus 5 flux (étage « pixel » + 4 canaux), donc 5 fils pour compresser
#FilsRelecture = 3                   ; mode 3 cœurs: la relecture avance sur 3 cœurs au plus (un par couleur)
#ModeTaux = 2                        ; 2 (conseillé): automatique, le programme choisit le mode pour chaque image, par ses essais
                                     ; 0: toujours « 3 cœurs » ; 1: toujours « taux maxi » (relecture sur un seul cœur)
#SeuilTauxMaxi = 1                   ; mode automatique: « taux maxi » est pris s'il gagne plus que ça (en millièmes) sur l'échantillon
#TailleSuivi = 256                   ; le bloc du suivi (la relecture lit les flux pendant que la compression les écrit)
#QualiteApercu = 15                  ; qualité de départ de l'aperçu (1 à 100 ; son curseur la change). Capture 1273 x 1018,
                                     ; aperçu 204 x 163 en couleur pleine: 10: 2,2 Ko ; 12: 2,7 Ko ; 15: 3,3 Ko ; 18: 3,9 Ko ;
                                     ; 25: 5,2 Ko (vu tel quel, 15 en couleur pleine est bien plus net que l'ancien 18 en
                                     ; couleur à demi-résolution, 3,1 Ko)
#ApercuAgrandi = 100                 ; dans ce programme, la vignette est agrandie au plus de ça (en %): 100 = taille réelle
#CouleurPleine = 128                 ; ajouté à la qualité d'une vignette: sa couleur en pleine résolution
#Version = "5.4"
#Statut = "bêta"                     ; l'état de cette version, affiché après son numéro ("" pour une version finale)
#ApercuL = 976                       ; la place de l'aperçu dans la fenêtre (le cadre, bordure comprise: 980 x 516):
#ApercuH = 512                       ; elle ne dépend jamais de l'état de la fenêtre
#VignetteL = 976                     ; l'aperçu inclus dans le fichier: la moitié de l'image réduite pour tenir dans
#VignetteH = 326                     ; 976 x 326 (sa taille d'avant: environ 3 Ko à la qualité 15)
#MiniVue = 512                       ; la miniature montrée par ce programme: 512 pixels de côté au plus
#QualiteCache = 90                   ; la miniature gardée par ce programme (couleur pleine): Dofus 512 x 409 = 133 Ko,
                                     ; SSIMULACRA 2 90 (à l'œil, comme l'image réduite)
#CacheJours = 180                    ; une miniature qui n'a pas servi depuis autant de jours est effacée du cache
#ALaFoisMax = 16                     ; « Fichiers à la fois »: au plus 16
#MargeMemoire = 536870912            ; garde-fou de la mémoire: 512 Mo toujours laissés libres pour le reste du PC
#ProcessusAcces = $101410            ; OpenProcess: SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION | PROCESS_QUERY_INFORMATION
                                     ; | PROCESS_VM_READ (attendre la fin d'une copie, lire sa mémoire)
#ApercuSeuil = 150000                ; pas d'aperçu pour une image de moins de pixels que ça (elle se décompresse vite)
#CLSID_Miniatures = "{C272D3EF-EB1A-4BE3-B486-F6B3271271A7}"   ; la DLL des miniatures (même valeur dans PBSIC_Miniatures.pb)
#CleClasse = "Software\Classes\CLSID\" + #CLSID_Miniatures
#CleExtension = "Software\Classes\.pbsic"
#CleShellEx = #CleExtension + "\ShellEx\{E357FCCD-A995-4576-B01F-234630154E96}"   ; « fournisseur de miniatures »
#ProgID = "PBSIC.Fichier"           ; le type des fichiers .pbsic (le double-clic les ouvre avec ce programme)
#CleProgID = "Software\Classes\" + #ProgID
#CleChoix = "Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.pbsic\UserChoice"   ; un choix « Ouvrir avec »

Structure Calcul
  b.q[16]           ; les 16 nombres du codeur
  resultat.q
EndStructure

Structure Bloc      ; une vignette codée, prête à ranger dans le fichier
  *flux             ; ses octets
  taille.q          ; leur nombre (0: pas de vignette)
  largeur.i
  hauteur.i
  q.i               ; sa qualité, plus #CouleurPleine pour la couleur pleine: l'octet rangé dans le fichier
  *src              ; l'image codée (pour ne pas recoder la même chose à la même qualité)
EndStructure

Structure VignetteLue                ; la description d'une vignette rangée dans un fichier .pbsic
  l.q
  h.q
  q.i
  n.q               ; sa taille
  pos.q             ; où elle commence
EndStructure

Global Arret.q, AvanceC.q, AvanceV.q
Global Codage.Calcul, Relecture.Calcul
Global Dim Essais.Calcul(11)         ; les essais sur un échantillon: 6 ordres des canaux, dans 1 ou 2 modes
Global Dim MemEssai.i(11)            ; leurs mémoires de travail
Global Dim FilsE.i(11)               ; leurs fils
Global Dim FilsC.i(#FilsMax)         ; les fils de la compression
Global Dim FilsV.i(#FilsMax)         ; les fils de la relecture
Global *Pix, *Flux, *Relu, *MemC, *MemV, *SuiviBloc, *Fichier
Global TailleMem.q, TailleEssai.q, TailleFlux.q, TailleBrute.q, CRC.q
Global Parallele, NbFils, NbFilsV, NbFilsD, OrdreChoisi, EssaisFaits
Global PleinChoisi, NbEssais, EssaiT0.q, EssaiT1.q   ; le mode choisi (1: taux maxi), et les tailles des essais des deux modes
Global NiveauChoisi                  ; le niveau de la compression: 0 « Rapide », 1 « Moyen »
Global DepartV.q                     ; les fils de relecture: 0 ils attendent, 1 au travail, -1 rien à faire
Global BlocA.Bloc                   ; l'aperçu codé, prêt à ajouter au fichier
Global Dim VgB.q(15)                 ; les 16 nombres du codeur de la vignette
Global Dim TableCRC.q(255)
Global NomProgramme.s = Trim("PB-SuperImageCompressor " + #Version + " " + #Statut)   ; le nom affiché: « PB-SuperImageCompressor 5.2 bêta »

Procedure PreparerCRC()
  Protected i, k, c.q
  For i = 0 To 255
    c = i
    For k = 1 To 8
      If (c & 1) = 1
        c = (c >> 1) ! $EDB88320
      Else
        c = c >> 1
      EndIf
    Next
    TableCRC(i) = c
  Next
EndProcedure

; --- CRC32 (comme zlib) de n octets ---
Procedure.q CalculCRC32(*p, n.q)
  Protected c.q = $FFFFFFFF, i.q
  For i = 0 To n - 1
    c = TableCRC((c ! PeekA(*p + i)) & 255) ! (c >> 8)
  Next
  ProcedureReturn c ! $FFFFFFFF
EndProcedure

; --- nombres de 4 octets, octet de poids faible d'abord ---
Procedure.q Lire32(*p)
  Protected v.q, i
  For i = 3 To 0 Step -1
    v = (v << 8) | PeekA(*p + i)
  Next
  ProcedureReturn v
EndProcedure

Procedure Ecrire32(*p, v.q)
  Protected i
  For i = 0 To 3
    PokeA(*p + i, (v >> (8 * i)) & 255)
  Next
EndProcedure

; --- un fil de la compression: il prend les flux libres l'un après l'autre (*b: les 16 nombres) ---
Procedure FilTravail(*b)
  ImageCM(3, *b)
EndProcedure

; --- un fil de la relecture: créé avant que la relecture soit préparée, il attend le départ ---
Procedure FilRelecture(*b)
  While DepartV = 0
    Delay(1)
  Wend
  If DepartV = 1: ImageCM(3, *b): EndIf
EndProcedure

; --- un essai d'ordre des canaux, sur un échantillon de l'image ---
Procedure FilEssai(*t.Calcul)
  *t\resultat = ImageCM(5, *t + OffsetOf(Calcul\b))
EndProcedure

; --- libère les grandes mémoires ---
Procedure Liberer()
  Protected i
  If *Pix: FreeMemory(*Pix): *Pix = 0: EndIf
  If *Flux: FreeMemory(*Flux): *Flux = 0: EndIf
  If *Relu: FreeMemory(*Relu): *Relu = 0: EndIf
  If *MemC: FreeMemory(*MemC): *MemC = 0: EndIf
  If *MemV: FreeMemory(*MemV): *MemV = 0: EndIf
  If *SuiviBloc: FreeMemory(*SuiviBloc): *SuiviBloc = 0: EndIf
  For i = 0 To 11
    If MemEssai(i): FreeMemory(MemEssai(i)): MemEssai(i) = 0: EndIf
  Next
EndProcedure


; ------------------------------------------------------------------------------------------------------------------
; La fenêtre
; ------------------------------------------------------------------------------------------------------------------

UsePNGImageDecoder()
UseJPEGImageDecoder()
UseTGAImageDecoder()
UseTIFFImageDecoder()
UseGIFImageDecoder()
UsePNGImageEncoder()

Enumeration Fenetres
  #Fenetre
EndEnumeration

Enumeration Gadgets
  #G_Aide
  #G_Ajouter
  #G_Retirer
  #G_Vider
  #G_Compresser
  #G_Decompresser
  #G_Arreter
  #G_Avance
  #G_Niveau
  #G_Rapide
  #G_Moyen
  #G_Plusieurs
  #G_TexteALaFois
  #G_ALaFois
  #G_TexteExiste
  #G_Existe
  #G_Memoire
  #G_AvecApercu
  #G_TexteQualite
  #G_Qualite
  #G_InfoApercu
  #G_Lier
  #G_Delier
  #G_Etat
  #G_Journal
  #G_Apercu
  #G_Liste
EndEnumeration

Enumeration Menus
  #Menu_Liste                        ; le menu du clic droit sur la liste
EndEnumeration

Enumeration Choix
  #M_Retirer                         ; touche Suppr
  #M_ToutChoisir                     ; Ctrl+A
  #M_CompresserChoisies              ; le menu de la liste
  #M_DecompresserChoisies
  #M_Voir
  #M_Dossier
  #M_RetirerLigne
EndEnumeration

Enumeration Images
  #Img_Source
  #Img_Sortie
  #Img_Apercu                        ; l'aperçu (réduit pour tenir dans #ApercuL x #ApercuH)
  #Img_Cadre1                        ; l'image montrée dans le cadre: toujours #ApercuL x #ApercuH, l'aperçu centré
  #Img_Cadre2                        ; (deux, à tour de rôle: on ne retouche jamais l'image affichée)
EndEnumeration

#Tache_Aucune = 0
#Tache_Compresser = 1
#Tache_Decompresser = 2

; l'état d'une ligne de la liste
#E_Pret = 0                          ; à faire
#E_EnFile = 1                        ; dans le lot, attend son tour
#E_EnCours = 2                       ; une copie de ce programme y travaille
#E_Fait = 3
#E_Erreur = 4
#E_Passe = 5                         ; « Passer »: le fichier à produire existe déjà
#E_Arrete = 6                        ; « Arrêter » pendant son travail

Structure Ligne                      ; un fichier de la liste
  chemin.s
  type.i                             ; 1 une image (à compresser), 2 un .pbsic (à décompresser)
  taille.q                           ; la taille du fichier
  w.i
  h.i
  nc.i                               ; 3 ou 4 canaux (une image: 4 si elle peut avoir de la transparence)
  memoire.q                          ; la mémoire de son travail (estimée, au plus)
  etat.i
  sortie.s                           ; le fichier à produire (réservé au départ), puis le fichier produit
  remplacer.i                        ; 1: il remplacera un fichier qui existe (« Remplacer »)
  niveau.i                           ; les réglages pris au clic sur « Compresser »
  apercu.i
  qualite.i
  tailleSortie.q
  prog.i                             ; la copie de ce programme qui y travaille (RunProgram), 0 sinon
  hproc.i                            ; son processus (sa mémoire, sa fin)
  avance.i                           ; son avancement, en millièmes
  memVue.q                           ; la mémoire qu'elle a prise (dernière mesure)
  journal.s                          ; ses lignes du journal, montrées d'un bloc à sa fin
  fini.i                             ; sa fin reçue: 1 fichier écrit, -1 échec ; 0 rien reçu
EndStructure

Structure CompteursMemoire           ; PROCESS_MEMORY_COUNTERS (Windows, x64)
  cb.l
  defauts.l
  picTravail.i
  travail.i
  picPagine.i
  pagine.i
  picNonPagine.i
  nonPagine.i
  reservee.i                         ; PagefileUsage: toute la mémoire que le processus a allouée
  picReservee.i
EndStructure

Structure InfoClignote Align #PB_Structure_AlignC   ; FLASHWINFO (Windows)
  cbSize.l
  hwnd.i
  dwFlags.l
  uCount.l
  dwTimeout.l
EndStructure

Prototype.l ProtoMemoireProcessus(hproc, *compteurs, taille.l)
Prototype.l ProtoClignote(*info)

Global Dim Lignes.Ligne(0)
Global NbLignes                      ; le nombre de lignes de la liste (Lignes(0) à Lignes(NbLignes - 1))
Global LigneMontree = -1             ; la ligne dont l'image est affichée (-1: aucune, ou son fichier produit)
Global LotEnCours, LotT0.q, LotTotal, LotFinis, LotFaitsC, LotFaitsD, LotErreurs, LotPasses, LotArretes
Global LotAvant.q, LotApres.q, AttenteMemoire
Global TriColonne = -1, TriSens = 1  ; le tri de la liste: la colonne (-1: aucun), le sens (1 croissant, -1 décroissant)
#Evt_Tri = #PB_Event_FirstCustomValue   ; un clic sur le titre d'une colonne (sa colonne: EventData())
Global MemoireProcessus.ProtoMemoireProcessus
; une copie lancée avec « /tache »: sa sortie standard (vers le programme), son fichier à produire, son résultat
Global ModeTache, SortieStd, SortieImposee.s, RemplacerImpose, TacheOK, SortieFinale.s, TailleFinale.q

Global Tache, Fil, TacheResultat.q, TacheVerif, TacheT1.q, TacheT2.q, TacheTE.q
Global FichierEnCours.s, TailleSource.q
Global ImgW, ImgH, ImgNC
Global CadreActif                    ; laquelle des deux images du cadre est affichée
Global TypeCharge                    ; le fichier chargé: 0 aucun, 1 une image (à compresser), 2 un .pbsic (à décompresser)
Global *Lu, LuTransp                 ; l'image chargée: R, V, B, A pour chaque pixel ; 1 si un pixel n'est pas opaque
Global *ApercuRVB, ApercuL, ApercuH  ; son aperçu prêt à coder (R, V, B): la moitié de la taille de l'aperçu
Global FluxPos.q, FluxTaille.q       ; le .pbsic chargé (dans *Fichier): où commence le flux du codeur, sa taille

; --- un texte de nombre avec des espaces entre les milliers: 1 234 567 ---
Procedure.s Nombre(n.q)
  Protected s.s = Str(n), r.s, i, k
  If n < 0: ProcedureReturn "-" + Nombre(-n): EndIf
  For i = Len(s) To 1 Step -1
    r = Mid(s, i, 1) + r
    k = k + 1
    If k % 3 = 0 And i > 1: r = " " + r: EndIf
  Next
  ProcedureReturn r
EndProcedure

Procedure.s Pourcent(a.q, b.q)
  If b <= 0: ProcedureReturn "?": EndIf
  ProcedureReturn ReplaceString(StrD(100.0 * a / b, 1), ".", ",") + "%"
EndProcedure

Procedure.s Secondes(ms.q)
  ProcedureReturn ReplaceString(StrD(ms / 1000.0, 2), ".", ",") + " s"
EndProcedure

; --- une copie de ce programme (« /tache ») parle au programme qui l'a lancée par sa sortie standard: une ligne de texte
; (UTF-8) par message: « J » une ligne du journal, « P » l'avancement (en millièmes), « F » la fin ---
Procedure VersParent(t.s)
  Protected *m, n, ecrit.l
  If SortieStd = 0 Or SortieStd = -1: ProcedureReturn: EndIf
  t = ReplaceString(ReplaceString(t, #CR$, " "), #LF$, " ") + #LF$
  n = StringByteLength(t, #PB_UTF8)
  *m = AllocateMemory(n + 8)
  If *m
    PokeS(*m, t, -1, #PB_UTF8)
    WriteFile_(SortieStd, *m, n, @ecrit, 0)
    FreeMemory(*m)
  EndIf
EndProcedure

Procedure Journal(t.s)
  If ModeTache: VersParent("J " + t): ProcedureReturn: EndIf
  AddGadgetItem(#G_Journal, -1, t)
  SetGadgetState(#G_Journal, CountGadgetItems(#G_Journal) - 1)   ; la dernière ligne, visible
EndProcedure

; --- un nom de fichier libre: base + ext, sinon base_2 + ext, base_3 + ext... ---
Procedure.s NomLibre(base.s, ext.s)
  Protected i, f.s = base + ext
  While FileSize(f) >= 0
    i = i + 1
    f = base + "_" + Str(i + 1) + ext
  Wend
  ProcedureReturn f
EndProcedure

; --- (copie « /tache ») met le fichier écrit tmp à sa place f. « Remplacer »: l'ancien est remplacé d'un coup
; (MoveFileEx) ; sinon, si le nom a été pris entre-temps (par un autre programme), le premier nom libre. Quelques essais
; si le fichier est ouvert un instant ailleurs (l'Explorateur qui lit sa miniature). Renvoie le nom final, ou "" (le
; fichier provisoire est alors effacé) ---
Procedure.s Placer(tmp.s, f.s, remplacer)
  Protected essai, ext.s
  For essai = 1 To 20
    If remplacer
      If MoveFileEx_(tmp, f, 1 | 8): ProcedureReturn f: EndIf      ; MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH
    Else
      If MoveFileEx_(tmp, f, 8): ProcedureReturn f: EndIf
      If FileSize(f) >= 0
        ext = "." + GetExtensionPart(f)
        f = NomLibre(Left(f, Len(f) - Len(ext)), ext)
        Continue
      EndIf
    EndIf
    Delay(250)
  Next
  DeleteFile(tmp)
  ProcedureReturn ""
EndProcedure

; --- les pixels de l'image img (w x h) dans *dst: R, V, B, A pour chaque pixel ; renvoie 1 si un pixel n'est pas opaque,
; 0 sinon, -1 en cas d'échec. Les pixels opaques sont lus directement dans la mémoire de l'image (DrawingBuffer: bien plus
; rapide que Point() pixel par pixel) ; les autres par Point() (la documentation ne dit pas comment la mémoire range leur
; couleur). Contrôle sur 64 pixels par Point() ; au moindre écart, ou pour un format inattendu, tout est lu par Point(). ---
Procedure LirePixels(img, *dst, w, h)
  Protected *buf, pitch, fmt, n = 0, bgr, x, y, y2, i.q, *p, k, c, a, ok = 0, transp = 0, profondeur = ImageDepth(img)
  If StartDrawing(ImageOutput(img)) = 0: ProcedureReturn -1: EndIf
  DrawingMode(#PB_2DDrawing_AllChannels)
  *buf = DrawingBuffer(): pitch = DrawingBufferPitch(): fmt = DrawingBufferPixelFormat()
  If *buf
    Select fmt & ~(#PB_PixelFormat_ReversedY | #PB_PixelFormat_NoAlpha)
      Case #PB_PixelFormat_24Bits_RGB: n = 3: bgr = 0
      Case #PB_PixelFormat_24Bits_BGR: n = 3: bgr = 1
      Case #PB_PixelFormat_32Bits_RGB: n = 4: bgr = 0
      Case #PB_PixelFormat_32Bits_BGR: n = 4: bgr = 1
    EndSelect
  EndIf
  If n
    For y = 0 To h - 1
      If fmt & #PB_PixelFormat_ReversedY: y2 = h - 1 - y: Else: y2 = y: EndIf
      *p = *buf + y2 * pitch
      For x = 0 To w - 1
        i = (y * w + x) * 4
        If bgr
          PokeA(*dst + i, PeekA(*p + 2)): PokeA(*dst + i + 1, PeekA(*p + 1)): PokeA(*dst + i + 2, PeekA(*p))
        Else
          PokeA(*dst + i, PeekA(*p)): PokeA(*dst + i + 1, PeekA(*p + 1)): PokeA(*dst + i + 2, PeekA(*p + 2))
        EndIf
        a = 255
        If n = 4 And profondeur = 32 And (fmt & #PB_PixelFormat_NoAlpha) = 0: a = PeekA(*p + 3): EndIf
        PokeA(*dst + i + 3, a)
        *p = *p + n
      Next
    Next
    For y = 0 To h - 1                  ; les pixels non opaques: par Point()
      For x = 0 To w - 1
        i = (y * w + x) * 4
        If PeekA(*dst + i + 3) <> 255
          c = Point(x, y)
          PokeA(*dst + i, Red(c)): PokeA(*dst + i + 1, Green(c)): PokeA(*dst + i + 2, Blue(c)): PokeA(*dst + i + 3, Alpha(c))
        EndIf
      Next
    Next
    ok = 1
    For k = 0 To 63                     ; contrôle
      x = (k * 7919 + 13) % w: y = (k * 104729 + 7) % h
      c = Point(x, y): i = (y * w + x) * 4
      If profondeur = 32: a = Alpha(c): Else: a = 255: EndIf
      If Red(c) <> PeekA(*dst + i) Or Green(c) <> PeekA(*dst + i + 1) Or Blue(c) <> PeekA(*dst + i + 2) Or a <> PeekA(*dst + i + 3)
        ok = 0
        Break
      EndIf
    Next
  EndIf
  If ok = 0                             ; format inattendu, ou écart: pixel par pixel
    For y = 0 To h - 1
      For x = 0 To w - 1
        c = Point(x, y): i = (y * w + x) * 4
        If profondeur = 32: a = Alpha(c): Else: a = 255: EndIf
        PokeA(*dst + i, Red(c)): PokeA(*dst + i + 1, Green(c)): PokeA(*dst + i + 2, Blue(c)): PokeA(*dst + i + 3, a)
      Next
    Next
  EndIf
  StopDrawing()
  For i = 0 To w * h - 1
    If PeekA(*dst + i * 4 + 3) <> 255
      transp = 1
      Break
    EndIf
  Next
  ProcedureReturn transp
EndProcedure

; --- écrit les pixels *src (nc = 3: R, V, B ; nc = 4: R, V, B, A) dans l'image img (w x h, déjà créée: 24 bits, ou 32 si
; nc = 4) ; même méthode: mémoire de l'image pour les pixels opaques, Plot() pour les autres, contrôle sur 64 pixels ---
Procedure EcrirePixels(img, *src, w, h, nc)
  Protected *buf, pitch, fmt, n = 0, bgr, x, y, y2, i.q, *p, k, c, a, ok = 0
  If StartDrawing(ImageOutput(img)) = 0: ProcedureReturn 0: EndIf
  DrawingMode(#PB_2DDrawing_AllChannels)
  *buf = DrawingBuffer(): pitch = DrawingBufferPitch(): fmt = DrawingBufferPixelFormat()
  If *buf
    Select fmt & ~(#PB_PixelFormat_ReversedY | #PB_PixelFormat_NoAlpha)
      Case #PB_PixelFormat_24Bits_RGB: n = 3: bgr = 0
      Case #PB_PixelFormat_24Bits_BGR: n = 3: bgr = 1
      Case #PB_PixelFormat_32Bits_RGB: n = 4: bgr = 0
      Case #PB_PixelFormat_32Bits_BGR: n = 4: bgr = 1
    EndSelect
  EndIf
  If n = 3 And nc = 4: n = 0: EndIf     ; une image avec transparence doit être en 32 bits
  If n
    For y = 0 To h - 1                  ; les pixels opaques, dans la mémoire de l'image
      If fmt & #PB_PixelFormat_ReversedY: y2 = h - 1 - y: Else: y2 = y: EndIf
      *p = *buf + y2 * pitch
      For x = 0 To w - 1
        i = (y * w + x) * nc
        a = 255
        If nc = 4: a = PeekA(*src + i + 3): EndIf
        If a = 255
          If bgr
            PokeA(*p, PeekA(*src + i + 2)): PokeA(*p + 1, PeekA(*src + i + 1)): PokeA(*p + 2, PeekA(*src + i))
          Else
            PokeA(*p, PeekA(*src + i)): PokeA(*p + 1, PeekA(*src + i + 1)): PokeA(*p + 2, PeekA(*src + i + 2))
          EndIf
          If n = 4: PokeA(*p + 3, 255): EndIf
        EndIf
        *p = *p + n
      Next
    Next
    If nc = 4                           ; les autres, par Plot()
      For y = 0 To h - 1
        For x = 0 To w - 1
          i = (y * w + x) * 4
          If PeekA(*src + i + 3) <> 255
            Plot(x, y, RGBA(PeekA(*src + i), PeekA(*src + i + 1), PeekA(*src + i + 2), PeekA(*src + i + 3)))
          EndIf
        Next
      Next
    EndIf
    ok = 1
    For k = 0 To 63                     ; contrôle (pixels opaques)
      x = (k * 7919 + 13) % w: y = (k * 104729 + 7) % h
      i = (y * w + x) * nc
      a = 255
      If nc = 4: a = PeekA(*src + i + 3): EndIf
      If a = 255
        c = Point(x, y)
        If Red(c) <> PeekA(*src + i) Or Green(c) <> PeekA(*src + i + 1) Or Blue(c) <> PeekA(*src + i + 2)
          ok = 0
          Break
        EndIf
      EndIf
    Next
  EndIf
  If ok = 0                             ; format inattendu, ou écart: pixel par pixel
    For y = 0 To h - 1
      For x = 0 To w - 1
        i = (y * w + x) * nc
        a = 255
        If nc = 4: a = PeekA(*src + i + 3): EndIf
        Plot(x, y, RGBA(PeekA(*src + i), PeekA(*src + i + 1), PeekA(*src + i + 2), a))
      Next
    Next
  EndIf
  StopDrawing()
  ProcedureReturn 1
EndProcedure

; --- oublie le fichier chargé (et libère tout) ---
Procedure OublierFichier()
  Liberer()
  If *Lu: FreeMemory(*Lu): *Lu = 0: EndIf
  If *ApercuRVB: FreeMemory(*ApercuRVB): *ApercuRVB = 0: EndIf
  If *Fichier: FreeMemory(*Fichier): *Fichier = 0: EndIf
  If BlocA\flux: FreeMemory(BlocA\flux): EndIf
  FillMemory(@BlocA, SizeOf(Bloc), 0)
  TypeCharge = 0: ApercuL = 0: ApercuH = 0
  SetGadgetText(#G_InfoApercu, "")
EndProcedure

; --- met #Img_Apercu (ou rien si vide = 1) dans le cadre de l'aperçu: une image de la taille du cadre, l'aperçu centré,
; pour que le cadre ne change jamais de taille (l'ImageGadget prend la taille de l'image qu'on lui donne) ---
Procedure MontrerApercu(vide = 0)
  Protected img = #Img_Cadre1 + 1 - CadreActif, w, h
  If IsImage(img) = 0
    If CreateImage(img, #ApercuL, #ApercuH, 24) = 0: ProcedureReturn: EndIf
  EndIf
  If StartDrawing(ImageOutput(img))
    Box(0, 0, #ApercuL, #ApercuH, GetSysColor_(#COLOR_BTNFACE))
    If vide = 0 And IsImage(#Img_Apercu)
      w = ImageWidth(#Img_Apercu): h = ImageHeight(#Img_Apercu)
      If ImageDepth(#Img_Apercu) = 32
        DrawAlphaImage(ImageID(#Img_Apercu), (#ApercuL - w) / 2, (#ApercuH - h) / 2)
      Else
        DrawImage(ImageID(#Img_Apercu), (#ApercuL - w) / 2, (#ApercuH - h) / 2)
      EndIf
    EndIf
    StopDrawing()
    SetGadgetState(#G_Apercu, ImageID(img))
    CadreActif = 1 - CadreActif
  EndIf
EndProcedure

; --- montre une image dans l'aperçu (réduite pour tenir) ---
Procedure Apercu(img)
  Protected w, h, f.d
  If IsImage(img) = 0: ProcedureReturn: EndIf
  If IsImage(#Img_Apercu): FreeImage(#Img_Apercu): EndIf
  CopyImage(img, #Img_Apercu)
  w = ImageWidth(#Img_Apercu): h = ImageHeight(#Img_Apercu)
  If w > #ApercuL Or h > #ApercuH
    f = #ApercuL * 1.0 / w
    If #ApercuH * 1.0 / h < f: f = #ApercuH * 1.0 / h: EndIf
    ResizeImage(#Img_Apercu, Int(w * f + 0.5), Int(h * f + 0.5), #PB_Image_Smooth)
  EndIf
  MontrerApercu()
EndProcedure

; --- la taille de l'aperçu d'une image w x h (réduite pour tenir dans #ApercuL x #ApercuH, comme Apercu()) ---
Procedure TailleApercu(w, h, *aw.Integer, *ah.Integer)
  Protected f.d = 1.0
  If w > #ApercuL Or h > #ApercuH
    f = #ApercuL * 1.0 / w
    If #ApercuH * 1.0 / h < f: f = #ApercuH * 1.0 / h: EndIf
  EndIf
  *aw\i = Int(w * f + 0.5)
  *ah\i = Int(h * f + 0.5)
  If *aw\i < 1: *aw\i = 1: EndIf
  If *ah\i < 1: *ah\i = 1: EndIf
EndProcedure

; --- réduit l'image chargée (*Lu: ImgW x ImgH) en une image R, V, B de l x h ; renvoie sa mémoire, ou 0 ---
Procedure ReduireLu(l, h)
  Protected *mem, *out, t.q
  FillMemory(@VgB(0), 16 * 8, 0)
  VgB(2) = ImgW: VgB(3) = ImgH: VgB(6) = l: VgB(7) = h
  t = Vignette(0, @VgB(0))
  *mem = AllocateMemory(t)
  *out = AllocateMemory(l * h * 3 + 64)
  If t > 0 And *mem And *out
    VgB(0) = *mem: VgB(1) = t: VgB(4) = 4: VgB(5) = *Lu: VgB(8) = *out
    If Vignette(1, @VgB(0)) <> 1: FreeMemory(*out): *out = 0: EndIf
  ElseIf *out
    FreeMemory(*out): *out = 0
  EndIf
  If *mem: FreeMemory(*mem): EndIf
  ProcedureReturn *out
EndProcedure

; --- prépare l'aperçu de l'image chargée (réduit, pas encore codé): la moitié de la taille de l'aperçu ; rien pour une
; petite image, qui se décompresse vite ---
Procedure PreparerVignette()
  Protected aw, ah, vl, vh
  ApercuL = 0: ApercuH = 0
  If *ApercuRVB: FreeMemory(*ApercuRVB): *ApercuRVB = 0: EndIf
  If *Lu = 0: ProcedureReturn: EndIf
  If ImgW * ImgH >= #ApercuSeuil
    aw = ImgW: ah = ImgH                ; l'image réduite pour tenir dans #VignetteL x #VignetteH, puis la moitié
    If aw > #VignetteL Or ah > #VignetteH
      If ImgW * #VignetteH > ImgH * #VignetteL
        aw = #VignetteL: ah = (ImgH * #VignetteL + ImgW / 2) / ImgW
      Else
        ah = #VignetteH: aw = (ImgW * #VignetteH + ImgH / 2) / ImgH
      EndIf
    EndIf
    vl = (aw + 1) / 2
    vh = (ah + 1) / 2
    If vl >= 8 And vh >= 8 And vl < ImgW And vh < ImgH
      *ApercuRVB = ReduireLu(vl, vh)
      If *ApercuRVB: ApercuL = vl: ApercuH = vh: EndIf
    EndIf
  EndIf
EndProcedure

; --- code la vignette *src (l x h, R, V, B) à la qualité q dans *b ; renvoie sa taille (0: pas de vignette ; *src = 0:
; elle est seulement libérée). Déjà codée (même image, même qualité): rien n'est refait ---
Procedure.q CoderBloc(*b.Bloc, q, *src, l, h)
  Protected *mem, t.q, n.q, cap.q
  If *src And *b\taille > 0 And *b\src = *src And *b\q = q And *b\largeur = l And *b\hauteur = h
    ProcedureReturn *b\taille
  EndIf
  If *b\flux: FreeMemory(*b\flux): EndIf
  FillMemory(*b, SizeOf(Bloc), 0)
  If *src = 0 Or l < 1 Or h < 1: ProcedureReturn 0: EndIf
  FillMemory(@VgB(0), 16 * 8, 0)
  VgB(6) = l: VgB(7) = h
  t = Vignette(0, @VgB(0))
  cap = l * h * 6 + 4096                    ; (couleur pleine à la qualité 100, sur du bruit: autant que l'image brute)
  *mem = AllocateMemory(t)
  *b\flux = AllocateMemory(cap)
  If t > 0 And *mem And *b\flux
    VgB(0) = *mem: VgB(1) = t: VgB(8) = *src: VgB(9) = q: VgB(10) = *b\flux: VgB(11) = cap
    n = Vignette(2, @VgB(0))
    If n > 0: *b\taille = n: *b\largeur = l: *b\hauteur = h: *b\q = q: *b\src = *src: EndIf
  EndIf
  If *mem: FreeMemory(*mem): EndIf
  If *b\taille = 0 And *b\flux: FreeMemory(*b\flux): *b\flux = 0: EndIf
  ProcedureReturn *b\taille
EndProcedure

; --- l'aperçu à ajouter au fichier, selon sa case, codé dans BlocA (couleur pleine) ; renvoie les options du fichier:
; 1 l'aperçu, 0 rien ---
Procedure ChoisirBlocs()
  If GetGadgetState(#G_AvecApercu) And ApercuL > 0
    CoderBloc(@BlocA, GetGadgetState(#G_Qualite) + #CouleurPleine, *ApercuRVB, ApercuL, ApercuH)
  Else
    CoderBloc(@BlocA, 0, 0, 0, 0)
  EndIf
  ProcedureReturn Bool(BlocA\taille > 0)
EndProcedure

; --- montre une vignette (*d: ses n octets, vl x vh, qualité q) dans le cadre, telle que ce programme la montre à
; l'ouverture du fichier: à sa taille réelle, agrandie de #ApercuAgrandi % au plus, et jamais plus que l'aperçu de
; l'image ImgW x ImgH ; renvoie le temps en ms, ou -1 si elle est abîmée ---
Interface ImageShell Extends IUnknown       ; IShellItemImageFactory (Windows): l'image d'un fichier, prise par Windows
  GetImage(taille.q, drapeaux.l, *hbmp)
EndInterface
Prototype.l ProtoCreerElement(chemin.p-unicode, *bc, *riid, *ppv)

DataSection
  IID_ImageShell:                            ; {BCC18B79-BA16-442F-80C4-8A59C30C463B}
  Data.a $79, $8B, $C1, $BC, $16, $BA, $2F, $44, $80, $C4, $8A, $59, $C3, $0C, $46, $3B
EndDataSection

; --- prend la miniature que Windows donne pour le fichier f (cote pixels au plus), avec ses drapeaux ; renvoie le HBITMAP
; et met sa largeur et sa hauteur dans *bm, ou 0 ---
Procedure DemanderMiniature(f.s, drapeaux, *bm.BITMAP, cote = #MiniVue)
  Protected lib, creer.ProtoCreerElement, *el.ImageShell, hbmp
  lib = OpenLibrary(#PB_Any, "shell32.dll")
  If lib = 0: ProcedureReturn 0: EndIf
  creer = GetFunction(lib, "SHCreateItemFromParsingName")
  If creer
    If creer(f, 0, ?IID_ImageShell, @*el) = 0 And *el
      If *el\GetImage(cote | (cote << 32), drapeaux, @hbmp) <> 0: hbmp = 0: EndIf
      *el\Release()
    EndIf
  EndIf
  CloseLibrary(lib)
  If hbmp
    If GetObject_(hbmp, SizeOf(BITMAP), *bm) = 0 Or *bm\bmWidth < 1 Or *bm\bmHeight = 0
      DeleteObject_(hbmp): hbmp = 0
    EndIf
  EndIf
  ProcedureReturn hbmp
EndProcedure

; --- le dossier du cache des miniatures de ce programme: %LOCALAPPDATA%\PB-SuperImageCompressor (pas le dossier Temp:
; Windows fait tourner les miniatures dans un processus à part, isolé, dont le dossier Temp peut être un autre) ---
Procedure.s DossierMiniatures()
  Protected d.s = GetEnvironmentVariable("LOCALAPPDATA")
  If d = "": ProcedureReturn GetTemporaryDirectory(): EndIf
  If Right(d, 1) <> "\": d = d + "\": EndIf
  ProcedureReturn d + "PB-SuperImageCompressor\"
EndProcedure

; --- le cache des miniatures de ce programme: pour chaque image compressée, sa miniature (#MiniVue pixels de côté au
; plus, codée en couleur pleine à la qualité #QualiteCache), dans DossierMiniatures(). Le nom vient de l'en-tête du .pbsic
; (empreinte CRC32 de l'image, taille du flux, dimensions): ce programme et la DLL le retrouvent sans rien décompresser ---
Procedure.s NomMiniatureCache(crc.q, nflux.q, w, h)
  ProcedureReturn DossierMiniatures() + "PBSIC_" + RSet(Hex(crc & $FFFFFFFF), 8, "0") + "_" + Str(nflux) + "_" + Str(w) + "x" + Str(h) + ".mini"
EndProcedure

; --- range dans le cache la miniature de l'image chargée (qui vient d'être compressée): « PBSV », largeur, hauteur,
; qualité, taille (4 octets chacun), puis la vignette codée ; renvoie 1, ou 0 ---
Procedure EcrireMiniatureCache(crc.q, nflux.q)
  Protected l, h, *rvb, b.Bloc, fic, ok
  If *Lu = 0 Or ImgW < 1 Or ImgH < 1: ProcedureReturn 0: EndIf
  If ImgW >= ImgH
    l = ImgW: If l > #MiniVue: l = #MiniVue: EndIf
    h = (ImgH * l + ImgW / 2) / ImgW
  Else
    h = ImgH: If h > #MiniVue: h = #MiniVue: EndIf
    l = (ImgW * h + ImgH / 2) / ImgH
  EndIf
  If l < 1: l = 1: EndIf
  If h < 1: h = 1: EndIf
  *rvb = ReduireLu(l, h)
  If *rvb = 0: ProcedureReturn 0: EndIf
  If CoderBloc(@b, #QualiteCache + #CouleurPleine, *rvb, l, h) > 0
    If FileSize(DossierMiniatures()) <> -2: CreateDirectory(DossierMiniatures()): EndIf
    fic = CreateFile(#PB_Any, NomMiniatureCache(crc, nflux, ImgW, ImgH))
    If fic
      WriteLong(fic, $56534250)       ; « PBSV »
      WriteLong(fic, b\largeur)
      WriteLong(fic, b\hauteur)
      WriteLong(fic, b\q)
      WriteLong(fic, b\taille)
      WriteData(fic, b\flux, b\taille)
      CloseFile(fic)
      ok = 1
    EndIf
    FreeMemory(b\flux)
  EndIf
  FreeMemory(*rvb)
  ProcedureReturn ok
EndProcedure

; --- au lancement: efface du cache les miniatures qui n'ont pas servi depuis #CacheJours jours ---
Procedure NettoyerMiniatures()
  Protected d = ExamineDirectory(#PB_Any, DossierMiniatures(), "PBSIC_*.mini")
  If d
    While NextDirectoryEntry(d)
      If DirectoryEntryType(d) = #PB_DirectoryEntry_File And Date() - DirectoryEntryDate(d, #PB_Date_Accessed) > #CacheJours * 86400
        DeleteFile(DossierMiniatures() + DirectoryEntryName(d))
      EndIf
    Wend
    FinishDirectory(d)
  EndIf
EndProcedure


; --- montre dans le cadre la grande miniature de Windows pour le fichier f (#MiniVue pixels de côté, ou la taille de l'image
; si elle est plus petite): prise dans son cache si elle y est en grand ; sinon Windows la fait fabriquer par la DLL des
; miniatures (une fois, quelques secondes) et la garde. Renvoie le temps en ms, ou -1 ---
Procedure.q MontrerMiniatureWindows(f.s)
  Protected t0.q = ElapsedMilliseconds(), hbmp, bm.BITMAP, hdc, mdc, ancien, ok, voulu
  voulu = ImgW
  If ImgH > voulu: voulu = ImgH: EndIf
  If voulu > #MiniVue: voulu = #MiniVue: EndIf
  ; SIIGBF_THUMBNAILONLY | SIIGBF_INCACHEONLY: d'abord le cache seul ; trop petite (le cache garde aussi les petites, celles
  ; des icônes), on la redemande sans SIIGBF_INCACHEONLY: Windows rend la grande, ou la fait fabriquer
  hbmp = DemanderMiniature(f, $18, @bm)
  If hbmp And bm\bmWidth < voulu And Abs(bm\bmHeight) < voulu
    DeleteObject_(hbmp)
    SetGadgetText(#G_Etat, "Windows fabrique la grande miniature de ce fichier (une seule fois)...")
    hbmp = DemanderMiniature(f, $08, @bm)
    SetGadgetText(#G_Etat, "Prêt.")
  ElseIf hbmp = 0
    SetGadgetText(#G_Etat, "Windows fabrique la grande miniature de ce fichier (une seule fois)...")
    hbmp = DemanderMiniature(f, $08, @bm)
    SetGadgetText(#G_Etat, "Prêt.")
  EndIf
  If hbmp = 0: ProcedureReturn -1: EndIf
  If IsImage(#Img_Apercu): FreeImage(#Img_Apercu): EndIf
  If CreateImage(#Img_Apercu, bm\bmWidth, Abs(bm\bmHeight), 24)
    hdc = StartDrawing(ImageOutput(#Img_Apercu))
    If hdc
      mdc = CreateCompatibleDC_(hdc)
      If mdc
        ancien = SelectObject_(mdc, hbmp)
        ok = BitBlt_(hdc, 0, 0, bm\bmWidth, Abs(bm\bmHeight), mdc, 0, 0, #SRCCOPY)
        SelectObject_(mdc, ancien)
        DeleteDC_(mdc)
      EndIf
      StopDrawing()
    EndIf
  EndIf
  DeleteObject_(hbmp)
  If ok
    MontrerApercu()
    ProcedureReturn ElapsedMilliseconds() - t0
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure.q MontrerVignette(*d, n.q, vl, vh, q)
  Protected t0.q = ElapsedMilliseconds(), aw, ah, *mem, *vig, *ap, t.q, relu = 0, ok = 0
  TailleApercu(ImgW, ImgH, @aw, @ah)          ; l'image entière, réduite pour tenir dans le cadre
  If aw * 100 > vl * #ApercuAgrandi Or ah * 100 > vh * #ApercuAgrandi
    aw = (vl * #ApercuAgrandi + 50) / 100     ; la vignette n'est pas agrandie plus que ça (elle serait floue)
    ah = (vh * #ApercuAgrandi + 50) / 100
  EndIf
  FillMemory(@VgB(0), 16 * 8, 0)
  VgB(6) = vl: VgB(7) = vh: VgB(12) = aw: VgB(13) = ah
  t = Vignette(0, @VgB(0))
  *mem = AllocateMemory(t)
  *vig = AllocateMemory(vl * vh * 3 + 64)
  *ap = AllocateMemory(aw * ah * 3 + 64)
  If t > 0 And *mem And *vig And *ap
    VgB(0) = *mem: VgB(1) = t: VgB(8) = *vig: VgB(9) = q: VgB(10) = *d: VgB(11) = n: VgB(14) = *ap
    If Vignette(3, @VgB(0)) = 1
      If aw = vl And ah = vh                  ; déjà à la bonne taille
        CopyMemory(*vig, *ap, vl * vh * 3)
        relu = 1
      ElseIf Vignette(4, @VgB(0)) = 1
        relu = 1
      EndIf
    EndIf
    If relu
      If IsImage(#Img_Apercu): FreeImage(#Img_Apercu): EndIf
      If CreateImage(#Img_Apercu, aw, ah, 24)
        If EcrirePixels(#Img_Apercu, *ap, aw, ah, 3)
          MontrerApercu()
          ok = 1
        EndIf
      EndIf
    EndIf
  EndIf
  If *mem: FreeMemory(*mem): EndIf
  If *vig: FreeMemory(*vig): EndIf
  If *ap: FreeMemory(*ap): EndIf
  If ok: ProcedureReturn ElapsedMilliseconds() - t0: EndIf
  ProcedureReturn -1
EndProcedure

; --- montre dans le cadre la miniature que ce programme a gardée pour le .pbsic dont l'en-tête est en *d (rien n'est
; décompressé) ; renvoie le temps en ms, ou -1 (pas dans le cache) ---
Procedure.q MontrerMiniatureCache(*d)
  Protected nom.s = NomMiniatureCache(PeekL(*d + 18) & $FFFFFFFF, PeekL(*d + 22) & $FFFFFFFF, PeekL(*d + 10), PeekL(*d + 14))
  Protected fic, l, h, q, n.q, *buf, ms.q = -1
  fic = ReadFile(#PB_Any, nom)
  If fic = 0: ProcedureReturn -1: EndIf
  If ReadLong(fic) = $56534250
    l = ReadLong(fic): h = ReadLong(fic): q = ReadLong(fic): n = ReadLong(fic)
    If l >= 1 And h >= 1 And l <= 4096 And h <= 4096 And n > 0 And Lof(fic) = 20 + n
      *buf = AllocateMemory(n + 64)
      If *buf
        If ReadData(fic, *buf, n) = n: ms = MontrerVignette(*buf, n, l, h, q): EndIf
        FreeMemory(*buf)
      EndIf
    EndIf
  EndIf
  CloseFile(fic)
  ProcedureReturn ms
EndProcedure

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

Procedure.q EcrireNombre7(fic, v.q)
  Protected n.q
  While v >= 128
    WriteAsciiCharacter(fic, (v & 127) | 128)
    v = v >> 7
    n = n + 1
  Wend
  WriteAsciiCharacter(fic, v)
  ProcedureReturn n + 1
EndProcedure

; --- lit la description d'une vignette rangée (largeur, hauteur, qualité, taille) à partir de *pos, et passe après elle ;
; renvoie 1, ou 0 si elle est abîmée ou coupée ---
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

; --- écrit une vignette codée dans le fichier (sa description, puis ses octets) ; renvoie le nombre d'octets écrits ---
Procedure.q EcrireBloc(fic, *b.Bloc)
  Protected n.q
  If *b\taille <= 0: ProcedureReturn 0: EndIf
  n = EcrireNombre7(fic, *b\largeur) + EcrireNombre7(fic, *b\hauteur)
  WriteAsciiCharacter(fic, *b\q)
  n = n + 1 + EcrireNombre7(fic, *b\taille)
  WriteData(fic, *b\flux, *b\taille)
  ProcedureReturn n + *b\taille
EndProcedure

; --- le texte d'une vignette: « 256 x 205, qualité 75, couleur pleine, 22 308 octets » ---
Procedure.s TexteVignette(l, h, q, n.q)
  Protected s.s = Str(l) + " x " + Str(h) + ", qualité " + Str(q & 127)
  If q & #CouleurPleine: s = s + ", couleur pleine": EndIf
  ProcedureReturn s + ", " + Nombre(n) + " octets"
EndProcedure

; --- la qualité choisie: son texte ; image chargée: l'aperçu à ajouter (codé si besoin), ce qu'il ajoute au fichier, et
; (montrer = 1) dans le cadre, tel que ce programme le montrera à l'ouverture du fichier ---
Procedure MontrerQualite(montrer)
  SetGadgetText(#G_TexteQualite, "qualité " + Str(GetGadgetState(#G_Qualite)))
  If TypeCharge <> 1: ProcedureReturn: EndIf
  ChoisirBlocs()
  If BlocA\taille > 0
    SetGadgetText(#G_InfoApercu, Str(BlocA\largeur) + " x " + Str(BlocA\hauteur) + ": " + Nombre(BlocA\taille) + " octets ajoutés au fichier")
  ElseIf GetGadgetState(#G_AvecApercu) And ApercuL = 0
    SetGadgetText(#G_InfoApercu, "petite image: pas d'aperçu (elle se décompresse vite)")
  Else
    SetGadgetText(#G_InfoApercu, "aucun: rien d'ajouté au fichier")
  EndIf
  If montrer
    If BlocA\taille > 0
      MontrerVignette(BlocA\flux, BlocA\taille, BlocA\largeur, BlocA\hauteur, BlocA\q)
    Else
      Apercu(#Img_Source)
    EndIf
  EndIf
EndProcedure

; --- les .pbsic liés à ce programme dans Windows: écrit une valeur dans le registre, pour ce compte (HKEY_CURRENT_USER,
; sans droits d'administrateur) ; renvoie 1, ou 0 en cas d'échec ---
Procedure EcrireRegistre(cle.s, nom.s, valeur.s)
  Protected hk.i, r
  If RegCreateKeyEx_(#HKEY_CURRENT_USER, cle, 0, #Null, 0, #KEY_WRITE, #Null, @hk, #Null) <> #ERROR_SUCCESS: ProcedureReturn 0: EndIf
  If nom = ""
    r = RegSetValueEx_(hk, #Null, 0, #REG_SZ, @valeur, StringByteLength(valeur) + SizeOf(Character))
  Else
    r = RegSetValueEx_(hk, nom, 0, #REG_SZ, @valeur, StringByteLength(valeur) + SizeOf(Character))
  EndIf
  RegCloseKey_(hk)
  ProcedureReturn Bool(r = #ERROR_SUCCESS)
EndProcedure

; --- lit une valeur texte du registre, pour ce compte ; "" si elle n'existe pas ---
Procedure.s LireRegistre(cle.s, nom.s)
  Protected hk.i, taille.l = 4096 * SizeOf(Character), genre.l, r.s = Space(4096), ok
  If RegOpenKeyEx_(#HKEY_CURRENT_USER, cle, 0, #KEY_READ, @hk) <> #ERROR_SUCCESS: ProcedureReturn "": EndIf
  If nom = ""
    ok = Bool(RegQueryValueEx_(hk, #Null, 0, @genre, @r, @taille) = #ERROR_SUCCESS)
  Else
    ok = Bool(RegQueryValueEx_(hk, nom, 0, @genre, @r, @taille) = #ERROR_SUCCESS)
  EndIf
  RegCloseKey_(hk)
  If ok = 0 Or genre <> #REG_SZ: ProcedureReturn "": EndIf
  ProcedureReturn PeekS(@r)
EndProcedure

; --- l'icône des .pbsic liés: l'icône blanche de Windows (celle des fichiers inconnus), pour qu'un fichier sans miniature
; (fait par un autre programme, ou sans vignette) reste blanc comme avant ---
Procedure.s IconeBlanche()
  ProcedureReturn GetEnvironmentVariable("SystemRoot") + "\System32\shell32.dll,0"
EndProcedure

; --- 1 si ce programme est la copie temporaire lancée par l'éditeur (F5): les .pbsic ne doivent pas lui être liés ---
Procedure CopieTemporaire()
  Protected exe.s = ProgramFilename()
  ProcedureReturn Bool(FindString(LCase(GetFilePart(exe)), "purebasic_compilation") > 0 Or LCase(GetPathPart(exe)) = LCase(GetTemporaryDirectory()))
EndProcedure

Prototype ProtoChangeNotify(evenement.l, drapeaux.l, *a, *b)

Procedure PrevenirExplorateur()          ; « les associations ont changé »: l'Explorateur redemande les miniatures
  Protected lib = OpenLibrary(#PB_Any, "shell32.dll"), f.ProtoChangeNotify
  If lib
    f = GetFunction(lib, "SHChangeNotify")
    If f: f($08000000, 0, 0, 0): EndIf
    CloseLibrary(lib)
  EndIf
EndProcedure

; --- lie les .pbsic à ce programme, pour ce compte: un double-clic sur un .pbsic l'ouvre ici (type « PBSIC.Fichier »), et
; l'Explorateur montre les miniatures (PBSIC_Miniatures.dll, à côté du programme) ---
Procedure LierFichiers()
  Protected exe.s = ProgramFilename(), dll.s = GetPathPart(ProgramFilename()) + "PBSIC_Miniatures.dll", hk.i
  Journal("")
  If CopieTemporaire()
    Journal("Lier les .pbsic: lancé depuis l'éditeur, ce programme est une copie temporaire. Crée d'abord l'exécutable (Compilateur >")
    Journal("  Créer un exécutable), lance-le, puis clique de nouveau sur « Lier les .pbsic à ce programme ».")
    ProcedureReturn
  EndIf
  ; 1. le double-clic: le type « PBSIC.Fichier » (son nom, son icône: la blanche de Windows, sa commande « ouvrir »),
  ; donné aux .pbsic
  If EcrireRegistre(#CleProgID, "", "Image compressée sans perte (.pbsic)") And EcrireRegistre(#CleProgID, "TypeOverlay", "") And EcrireRegistre(#CleProgID + "\DefaultIcon", "", IconeBlanche()) And EcrireRegistre(#CleProgID + "\shell\open\command", "", Chr(34) + exe + Chr(34) + " " + Chr(34) + "%1" + Chr(34)) And EcrireRegistre(#CleExtension, "", #ProgID)
    Journal("Les .pbsic s'ouvrent maintenant avec ce programme (double-clic), pour ce compte: «" + exe + "».")
    ; un ancien choix « Ouvrir avec... > Toujours » passerait avant: il est effacé
    If RegOpenKeyEx_(#HKEY_CURRENT_USER, #CleChoix, 0, #KEY_READ, @hk) = #ERROR_SUCCESS
      RegCloseKey_(hk)
      If RegDeleteKey_(#HKEY_CURRENT_USER, #CleChoix) <> #ERROR_SUCCESS
        Journal("  Windows garde un ancien choix d'application pour les .pbsic: clic droit sur un .pbsic > Ouvrir avec > Choisir une autre")
        Journal("  application > ce programme, avec « Toujours utiliser cette application ».")
      EndIf
    EndIf
  Else
    Journal("Lier les .pbsic: impossible d'écrire dans le registre.")
  EndIf
  ; 2. les miniatures: la DLL, à côté du programme (sinon on la demande)
  If FileSize(dll) <= 0
    dll = OpenFileRequester("Où est PBSIC_Miniatures.dll (PBSIC_Miniatures.pb compilé en DLL) ? Annuler: pas de miniatures", GetPathPart(exe), "PBSIC_Miniatures.dll|PBSIC_Miniatures.dll|DLL|*.dll", 0)
  EndIf
  If dll = ""
    Journal("  Miniatures: pas de PBSIC_Miniatures.dll (PBSIC_Miniatures.pb à compiler en DLL, à mettre à côté du programme). Le double-clic marche sans elle.")
  ElseIf EcrireRegistre(#CleClasse, "", "PB-SuperImageCompressor: miniatures des fichiers .pbsic") And EcrireRegistre(#CleClasse + "\InprocServer32", "", dll) And EcrireRegistre(#CleClasse + "\InprocServer32", "ThreadingModel", "Apartment") And EcrireRegistre(#CleShellEx, "", #CLSID_Miniatures)
    Journal("  Miniatures activées dans l'Explorateur, avec «" + dll + "».")
  Else
    Journal("  Miniatures: impossible d'écrire dans le registre.")
  EndIf
  Journal("  Ne déplace pas le programme ni la DLL (sinon, lie de nouveau). « Les délier » défait tout.")
  PrevenirExplorateur()
EndProcedure

; --- défait le lien: plus de double-clic ni de miniatures pour les .pbsic (la DLL peut alors être remplacée ou effacée) ---
Procedure DelierFichiers()
  Protected hk.i
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleShellEx)
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleExtension + "\ShellEx")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleClasse + "\InprocServer32")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleClasse)
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleProgID + "\shell\open\command")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleProgID + "\shell\open")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleProgID + "\shell")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleProgID + "\DefaultIcon")
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleProgID)
  RegDeleteKey_(#HKEY_CURRENT_USER, #CleExtension)
  If RegOpenKeyEx_(#HKEY_CURRENT_USER, #CleExtension, 0, #KEY_READ, @hk) = #ERROR_SUCCESS   ; encore là (d'autres sous-clés):
    RegCloseKey_(hk)
    EcrireRegistre(#CleExtension, "", "")                                                    ; seulement délié
  EndIf
  PrevenirExplorateur()
  Journal("")
  Journal("Les .pbsic ne sont plus liés à ce programme: plus de double-clic ni de miniatures (la DLL peut être remplacée ou effacée).")
EndProcedure

; --- au lancement: si les .pbsic sont liés à un programme qui n'existe plus (une version précédente effacée ou
; renommée), le lien est refait vers ce programme ; de même pour la DLL des miniatures, si elle est à côté de lui ; et
; l'icône des .pbsic redevient la blanche de Windows (les versions 4.6 et 4.7 mettaient celle du programme). Lié à une
; autre version qui existe: le journal le dit seulement. Pas lié, ou lancé depuis l'éditeur: rien ---
Procedure VerifierLien()
  Protected cmd.s = LireRegistre(#CleProgID + "\shell\open\command", ""), moi.s = ProgramFilename(), exe.s, dll.s, mienne.s, refait
  If cmd = "" Or CopieTemporaire(): ProcedureReturn: EndIf
  exe = StringField(cmd, 2, Chr(34))           ; la commande: "programme" "%1"
  If exe <> "" And LCase(exe) <> LCase(moi)
    If FileSize(exe) < 0
      If EcrireRegistre(#CleProgID + "\shell\open\command", "", Chr(34) + moi + Chr(34) + " " + Chr(34) + "%1" + Chr(34))
        Journal("Les .pbsic étaient liés à «" + GetFilePart(exe) + "», qui n'existe plus: ils sont maintenant liés à ce programme.")
        refait = 1
      EndIf
    Else
      Journal("Les .pbsic s'ouvrent avec «" + exe + "». Pour les ouvrir avec cette version: « Lier les .pbsic à ce programme ».")
    EndIf
  EndIf
  If LCase(LireRegistre(#CleProgID + "\DefaultIcon", "")) <> LCase(IconeBlanche())
    If EcrireRegistre(#CleProgID + "\DefaultIcon", "", IconeBlanche()): refait = 1: EndIf
  EndIf
  dll = LireRegistre(#CleClasse + "\InprocServer32", "")
  mienne = GetPathPart(moi) + "PBSIC_Miniatures.dll"
  If dll <> "" And FileSize(dll) < 0 And FileSize(mienne) > 0
    If EcrireRegistre(#CleClasse + "\InprocServer32", "", mienne)
      Journal("La DLL des miniatures «" + dll + "» n'existe plus: c'est maintenant «" + mienne + "».")
      refait = 1
    EndIf
  EndIf
  If refait: PrevenirExplorateur(): EndIf
EndProcedure

; --- lance les fils d'une compression déjà préparée ; ce fil-ci travaille aussi, puis attend les autres ---
; *b: les 16 nombres du travail ; fils(): où ranger les fils créés ; n: nombre de fils voulus (celui-ci compris)
Procedure LancerEtAttendre(*b, Array fils.i(1), n)
  Protected i
  For i = 1 To n - 1
    fils(i) = CreateThread(@FilTravail(), *b)
  Next
  ImageCM(3, *b)                    ; ce fil prend aussi des flux (et les fait tous si aucun autre fil n'a pu être créé)
  For i = 1 To n - 1
    If fils(i): WaitThread(fils(i)): fils(i) = 0: EndIf
  Next
EndProcedure

; --- prépare la relecture « Relecture » et lance ses fils ---
; La relecture avance par groupes de canaux, un fil par groupe, chaque groupe attendant le précédent: il faut donc que
; TOUS ses fils existent. Les fils sont créés d'abord (ils attendent le départ), puis la relecture est préparée pour le
; nombre de fils réellement obtenus. n: fils voulus ; avecCeFil: 1 si ce fil-ci est l'un d'eux (il doit alors appeler
; ImageCM(3, ...) juste après). Renvoie le résultat de la préparation (1: bon), ou -9 s'il n'y a aucun fil.
; Dans tous les cas, appeler ensuite AttendreRelecture().
Procedure.q LancerRelecture(n, avecCeFil)
  Protected i, crees = 0, r.q
  DepartV = 0
  For i = 0 To #FilsMax
    FilsV(i) = 0
  Next
  For i = 1 To n - avecCeFil
    FilsV(i) = CreateThread(@FilRelecture(), @Relecture + OffsetOf(Calcul\b))
    If FilsV(i): crees + 1: EndIf
  Next
  If crees + avecCeFil < 1
    DepartV = -1
    ProcedureReturn -9
  EndIf
  Relecture\b[13] = crees + avecCeFil
  r = ImageCM(2, @Relecture + OffsetOf(Calcul\b))
  If r = 1: DepartV = 1: Else: DepartV = -1: EndIf
  ProcedureReturn r
EndProcedure

; --- attend la fin des fils de la relecture ---
Procedure AttendreRelecture()
  Protected i
  For i = 0 To #FilsMax
    If FilsV(i): WaitThread(FilsV(i)): FilsV(i) = 0: EndIf
  Next
EndProcedure

; --- le travail long, sur un autre fil (pas de textes ici) ---
; --- niveau « Moyen »: le mode « taux maxi » est-il permis pour cette image ? Il est plus petit, mais il se relit sur un seul
; cœur: environ 2,5 fois le temps du mode « 3 cœurs ». Permis si le travail estimé reste sous #TravailTauxMaxi: travail =
; pixels x poids ; poids = bits par pixel de l'échantillon / 3, tenu entre 0,15 et 1. octetsEchantillon: le meilleur essai
; « 3 cœurs » ; octetsTauxMaxi: le meilleur essai « taux maxi », qui doit gagner au moins 4 octets. L'échantillon d'un essai:
; 9 morceaux de (W / 3, 80 au plus) x (H / 3, 80 au plus) pixels, comme dans le codeur (copié de la bêta 9.2) ---
Procedure TauxMaxiPermis(W, H, octetsEchantillon.q, octetsTauxMaxi.q)
  Protected sw.q, sh.q, np.q, bpp.q, poids.q, charge.q
  sw = W / 3: If sw > 80: sw = 80: EndIf
  sh = H / 3: If sh > 80: sh = 80: EndIf
  np = 9 * sw * sh
  If np <= 0 Or octetsEchantillon <= 0: ProcedureReturn 0: EndIf
  If octetsEchantillon - octetsTauxMaxi < 4: ProcedureReturn 0: EndIf
  bpp = octetsEchantillon * 8000 / np        ; en millièmes de bit par pixel
  poids = bpp / 3                            ; en millièmes
  If poids < 150: poids = 150: EndIf
  If poids > 1000: poids = 1000: EndIf
  charge = W * H
  charge = charge * poids / 1000
  If charge <= #TravailTauxMaxi: ProcedureReturn 1: EndIf
  ProcedureReturn 0
EndProcedure

Procedure Travail(*rien)
  Protected t.q = ElapsedMilliseconds(), i, m, nm, ordre, ordre0, ordre1, *bc, *bv, defaut.q, meilleur.q, r.q
  *bc = @Codage + OffsetOf(Calcul\b)
  *bv = @Relecture + OffsetOf(Calcul\b)
  If Tache = #Tache_Compresser
    CRC = CalculCRC32(*Pix, TailleBrute)
    ; 1) l'ordre des canaux: les 6 ordres essayés en même temps sur un échantillon de l'image ; un autre ordre que
    ;    l'ordre habituel (vert, rouge, bleu) n'est pris que s'il gagne au moins 0,2 % sur l'échantillon
    OrdreChoisi = 0: EssaisFaits = 0: TacheTE = 0: EssaiT0 = 0: EssaiT1 = 0
    PleinChoisi = 0
    If #ModeTaux = 1: PleinChoisi = 1: EndIf
    If TailleEssai > 0
      For i = 0 To NbEssais - 1
        FilsE(i) = CreateThread(@FilEssai(), @Essais(i))
        If FilsE(i) = 0: FilEssai(@Essais(i)): EndIf
      Next
      For i = 0 To NbEssais - 1
        If FilsE(i): WaitThread(FilsE(i)): FilsE(i) = 0: EndIf
      Next
      ; le meilleur ordre de chaque mode essayé (essais 0 à 5: le premier mode ; 6 à 11: « taux maxi », en automatique)
      nm = 1
      If NbEssais = 12: nm = 2: EndIf
      ordre0 = 0: ordre1 = 0
      For m = 0 To nm - 1
        defaut = Essais(m * 6)\resultat
        ordre = 0
        meilleur = 0
        If defaut > 0
          meilleur = defaut
          For i = 1 To 5
            r = Essais(m * 6 + i)\resultat
            If r > 0 And r < meilleur
              meilleur = r
              ordre = i
            EndIf
          Next
          If meilleur * 1000 > defaut * 998
            ordre = 0
            meilleur = defaut
          EndIf
        EndIf
        If m = 0
          EssaiT0 = meilleur
          ordre0 = ordre
        Else
          EssaiT1 = meilleur
          ordre1 = ordre
        EndIf
      Next
      If EssaiT0 > 0
        EssaisFaits = 1
        OrdreChoisi = ordre0
        ; automatique: « taux maxi » seulement s'il gagne assez pour valoir une décompression sur un seul cœur ; au
        ; niveau « Moyen », seulement sur une image assez petite ou assez facile (TauxMaxiPermis)
        If nm = 2 And EssaiT1 > 0 And EssaiT1 * 1000 < EssaiT0 * (1000 - #SeuilTauxMaxi) And (NiveauChoisi = 0 Or TauxMaxiPermis(ImgW, ImgH, EssaiT0, EssaiT1))
          PleinChoisi = 1
          OrdreChoisi = ordre1
        EndIf
      EndIf
      TacheTE = ElapsedMilliseconds() - t
      For i = 0 To NbEssais - 1                      ; les mémoires des essais ne servent plus: rendues tout de suite
        If MemEssai(i): FreeMemory(MemEssai(i)): MemEssai(i) = 0: EndIf
      Next
    EndIf
    If PleinChoisi                                  ; « taux maxi »: la relecture n'a qu'un fil
      NbFilsD = 1
      If NbFilsV > 1: NbFilsV = 1: EndIf
    EndIf
    ; 2) la compression (un fil par flux si le PC a assez de cœurs), et la relecture qui la suit en même temps: une
    ;    vraie décompression, sur ses propres fils, qui lit les flux à mesure qu'ils s'écrivent
    Codage\b[14] = OrdreChoisi + 8 * PleinChoisi + 16 * NiveauChoisi
    TacheResultat = -1
    TacheVerif = 0
    Relecture\resultat = 0
    If ImageCM(1, *bc) = 1
      If Parallele = 1
        r = LancerRelecture(NbFilsV, 0)
        If r = -9
          Parallele = 0                            ; aucun fil pour relire en même temps: la relecture se fera après
        ElseIf r <> 1
          Parallele = -1                           ; (ne devrait pas arriver) relecture impossible: rien ne sera écrit
        EndIf
      EndIf
      LancerEtAttendre(*bc, FilsC(), NbFils)
      TacheResultat = ImageCM(4, *bc)             ; le flux assemblé (ou l'échec, que la relecture apprend aussi)
      AttendreRelecture()
      If Parallele = 1
        Relecture\resultat = ImageCM(4, *bv)
        TacheT1 = ElapsedMilliseconds() - t
      ElseIf Parallele = 0
        ; pas de quoi relire en même temps: relecture après, avec la mémoire de travail de la compression
        TacheT1 = ElapsedMilliseconds() - t
        If TacheResultat > 0
          t = ElapsedMilliseconds()
          FillMemory(*MemC, TailleMem + 64, 0)
          Relecture\b[0] = *MemC
          Relecture\b[1] = TailleMem + 64
          Relecture\b[6] = *Flux + #TailleEntete
          Relecture\b[7] = TacheResultat
          Relecture\b[10] = 0
          If LancerRelecture(NbFilsD, 1) = 1
            ImageCM(3, *bv)
            AttendreRelecture()
            Relecture\resultat = ImageCM(4, *bv)
          Else
            AttendreRelecture()
          EndIf
          TacheT2 = ElapsedMilliseconds() - t
        EndIf
      Else
        TacheT1 = ElapsedMilliseconds() - t
      EndIf
    Else
      TacheT1 = ElapsedMilliseconds() - t
    EndIf
    If TacheResultat > 0
      If Relecture\resultat = 1 And CompareMemory(*Relu, *Pix, TailleBrute) <> 0
        TacheVerif = 1
        ; l'en-tête du fichier .pbsic, juste avant le flux
        PokeA(*Flux, 'P'): PokeA(*Flux + 1, 'B'): PokeA(*Flux + 2, 'S'): PokeA(*Flux + 3, 'I'): PokeA(*Flux + 4, 'C')
        PokeA(*Flux + 5, 1)            ; version du format
        PokeA(*Flux + 6, #CodeurRapideV4)   ; codeur Rapide V4 (le flux dit lui-même sa version) ; 12 avant la 5.4
        PokeA(*Flux + 7, 0)            ; sans perte
        PokeA(*Flux + 8, 0)            ; options (les vignettes): écrites par FinirCompression
        PokeA(*Flux + 9, ImgNC)
        Ecrire32(*Flux + 10, ImgW)
        Ecrire32(*Flux + 14, ImgH)
        Ecrire32(*Flux + 18, CRC)
        Ecrire32(*Flux + 22, TacheResultat)
      Else
        TacheVerif = -1
      EndIf
    EndIf
  ElseIf Tache = #Tache_Decompresser
    r = LancerRelecture(NbFilsD, 1)                 ; un fil par groupe de canaux, celui-ci compris
    If r = 1
      ImageCM(3, *bv)
      AttendreRelecture()
      r = ImageCM(4, *bv)
    Else
      AttendreRelecture()
    EndIf
    TacheResultat = r
    If TacheResultat = 1
      If CalculCRC32(*Relu, TailleBrute) <> CRC: TacheResultat = -3: EndIf
    EndIf
    TacheT1 = ElapsedMilliseconds() - t
  EndIf
EndProcedure

; --- les boutons: actifs seulement s'ils ont de quoi travailler ---
Procedure Boutons()
  Protected i, actifs, libres, choisies, resteC, resteD
  If ModeTache: ProcedureReturn: EndIf
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours Or Lignes(i)\etat = #E_EnFile
      actifs + 1
    Else
      libres + 1
      If GetGadgetItemState(#G_Liste, i) & #PB_ListIcon_Selected: choisies + 1: EndIf
      If Lignes(i)\etat <> #E_Fait
        If Lignes(i)\type = 1: resteC + 1: Else: resteD + 1: EndIf
      EndIf
    EndIf
  Next
  DisableGadget(#G_Compresser, Bool(resteC = 0))
  DisableGadget(#G_Decompresser, Bool(resteD = 0))
  DisableGadget(#G_Retirer, Bool(choisies = 0))
  DisableGadget(#G_Vider, Bool(libres = 0))
  DisableGadget(#G_Arreter, Bool(actifs = 0))
  DisableGadget(#G_Qualite, Bool(GetGadgetState(#G_AvecApercu) = 0))
  DisableGadget(#G_Lier, Bool(actifs > 0))
  DisableGadget(#G_Delier, Bool(actifs > 0))
EndProcedure

; --- charge une image à compresser: elle s'affiche, ses pixels sont lus, sa vignette est préparée ---
Procedure ChargerImage(f.s)
  OublierFichier()
  If LoadImage(#Img_Source, f) = 0
    Journal("«" + GetFilePart(f) + "»: ce n'est pas une image lisible.")
    ProcedureReturn 0
  EndIf
  ImgW = ImageWidth(#Img_Source): ImgH = ImageHeight(#Img_Source)
  If ModeTache = 0: Apercu(#Img_Source): EndIf
  *Lu = AllocateMemory(ImgW * ImgH * 4 + 64)
  If *Lu = 0
    Journal("Pas assez de mémoire pour cette image.")
    ProcedureReturn 0
  EndIf
  LuTransp = LirePixels(#Img_Source, *Lu, ImgW, ImgH)
  If LuTransp < 0
    OublierFichier()
    Journal("Impossible de lire les pixels de «" + GetFilePart(f) + "».")
    ProcedureReturn 0
  EndIf
  FichierEnCours = f
  TailleSource = FileSize(f)
  TypeCharge = 1
  PreparerVignette()
  If ModeTache = 0
    Journal("Image «" + GetFilePart(f) + "»: " + Str(ImgW) + " x " + Str(ImgH) + ", " + StringField("RVB,RVBA", 1 + LuTransp, ",") + ", " + Nombre(TailleSource) + " octets.")
  EndIf
  MontrerQualite(0)
  ProcedureReturn 1
EndProcedure

; --- lance la compression de l'image chargée ---
Procedure LancerCompression()
  Protected i.q, k, mo.q, ncoeurs, ok
  If TypeCharge <> 1 Or *Lu = 0 Or Tache <> #Tache_Aucune: ProcedureReturn 0: EndIf
  ; 4 canaux s'il y a de la transparence, 3 sinon (une image grise aussi: c'est le format .pbsic)
  If LuTransp: ImgNC = 4: Else: ImgNC = 3: EndIf
  TailleBrute = ImgW * ImgH * ImgNC
  Liberer()
  *Pix = AllocateMemory(TailleBrute + 64)
  If *Pix = 0
    Journal("Pas assez de mémoire pour cette image.")
    ProcedureReturn 0
  EndIf
  For i = 0 To ImgW * ImgH - 1
    For k = 0 To ImgNC - 1
      PokeA(*Pix + i * ImgNC + k, PeekA(*Lu + i * 4 + k))
    Next
  Next
  ; les vignettes rangées dans le fichier, selon les cases (en général déjà codées: rien n'est refait)
  ChoisirBlocs()
  ; les mémoires du codeur (toutes à zéro)
  FillMemory(@Codage, SizeOf(Calcul), 0)
  FillMemory(@Relecture, SizeOf(Calcul), 0)
  Codage\b[2] = ImgW: Codage\b[3] = ImgH: Codage\b[4] = ImgNC
  TailleMem = ImageCM(0, @Codage + OffsetOf(Calcul\b))
  TailleEssai = ImageCM(6, @Codage + OffsetOf(Calcul\b))
  TailleFlux = TailleBrute + TailleBrute / 16 + 65536   ; une image de bruit peut grossir un peu
  *Flux = AllocateMemory(#TailleEntete + TailleFlux)
  *Relu = AllocateMemory(TailleBrute + 64)
  *MemC = AllocateMemory(TailleMem + 64)
  *SuiviBloc = AllocateMemory(#TailleSuivi)
  If TailleMem <= 0 Or *Flux = 0 Or *Relu = 0 Or *MemC = 0 Or *SuiviBloc = 0
    Liberer()
    Journal("Pas assez de mémoire pour compresser cette image.")
    ProcedureReturn 0
  EndIf
  ; une 2e mémoire de travail pour relire en même temps ; sinon la relecture se fera après
  *MemV = AllocateMemory(TailleMem + 64)
  Parallele = Bool(*MemV <> 0)
  ; les mémoires des essais (petites): 6 ordres, dans les 2 modes en automatique ; s'il en manque une, pas d'essais
  NbEssais = 6
  If #ModeTaux = 2: NbEssais = 12: EndIf
  If TailleEssai > 0
    ok = 1
    For k = 0 To NbEssais - 1
      MemEssai(k) = AllocateMemory(TailleEssai + 64)
      If MemEssai(k) = 0: ok = 0: EndIf
    Next
    If ok = 0: TailleEssai = 0: EndIf
  EndIf
  NiveauChoisi = Bool(GetGadgetState(#G_Moyen))
  Arret = 0: AvanceC = 0: AvanceV = 0
  For k = 0 To NbEssais - 1
    FillMemory(@Essais(k), SizeOf(Calcul), 0)
    Essais(k)\b[0] = MemEssai(k): Essais(k)\b[1] = TailleEssai + 64
    Essais(k)\b[2] = ImgW: Essais(k)\b[3] = ImgH: Essais(k)\b[4] = ImgNC
    Essais(k)\b[5] = *Pix
    Essais(k)\b[9] = @Arret
    If k >= 6
      Essais(k)\b[14] = k - 6 + 8                   ; en automatique, les essais 6 à 11: les 6 ordres en « taux maxi »
    Else
      Essais(k)\b[14] = k
      If #ModeTaux = 1: Essais(k)\b[14] = k + 8: EndIf
    EndIf
    Essais(k)\b[14] = Essais(k)\b[14] + 16 * NiveauChoisi   ; les essais au niveau choisi
  Next
  ; les fils: pour la relecture, un par couleur (3 au plus ; un seul en mode « taux maxi ») ; pour la compression, un par
  ; flux (l'étage « pixel » + chaque canal) ; moins si le PC n'a pas assez de cœurs pour les deux travaux à la fois
  ncoeurs = CountCPUs(#PB_System_ProcessCPUs)
  If ncoeurs < 1: ncoeurs = 1: EndIf
  NbFilsD = #FilsRelecture
  If NbFilsD > ncoeurs: NbFilsD = ncoeurs: EndIf
  NbFilsV = 0
  NbFils = ncoeurs
  If Parallele
    NbFilsV = ncoeurs / 2
    If NbFilsV > NbFilsD: NbFilsV = NbFilsD: EndIf
    If NbFilsV < 1: NbFilsV = 1: EndIf
    NbFils = ncoeurs - NbFilsV
  EndIf
  If NbFils > ImgNC + 1: NbFils = ImgNC + 1: EndIf
  If NbFils < 1: NbFils = 1: EndIf
  Codage\b[0] = *MemC: Codage\b[1] = TailleMem + 64
  Codage\b[5] = *Pix
  Codage\b[6] = *Flux + #TailleEntete: Codage\b[7] = TailleFlux
  Codage\b[8] = @AvanceC: Codage\b[9] = @Arret
  Relecture\b[2] = ImgW: Relecture\b[3] = ImgH: Relecture\b[4] = ImgNC
  Relecture\b[5] = *Relu
  Relecture\b[8] = @AvanceV: Relecture\b[9] = @Arret
  If Parallele
    Codage\b[10] = *SuiviBloc
    Relecture\b[0] = *MemV: Relecture\b[1] = TailleMem + 64
    Relecture\b[10] = *SuiviBloc
  EndIf
  mo = TailleMem / 1048576
  If Parallele: mo = mo * 2: EndIf
  If Parallele
    Journal("Compression de «" + GetFilePart(FichierEnCours) + "»: " + Str(ImgW) + " x " + Str(ImgH) + ", " + StringField("RVB,RVBA", ImgNC - 2, ",") + ", niveau " + StringField("Rapide,Moyen", NiveauChoisi + 1, ",") + ", mémoire de travail environ " + Nombre(mo) + " Mo, " + Str(NbFils) + " fil(s) pour compresser, relecture en même temps")
  Else
    Journal("Compression de «" + GetFilePart(FichierEnCours) + "»: " + Str(ImgW) + " x " + Str(ImgH) + ", " + StringField("RVB,RVBA", ImgNC - 2, ",") + ", niveau " + StringField("Rapide,Moyen", NiveauChoisi + 1, ",") + ", mémoire de travail environ " + Nombre(mo) + " Mo, " + Str(NbFils) + " fil(s) pour compresser (relecture après)")
  EndIf
  SetGadgetAttribute(#G_Avance, #PB_ProgressBar_Maximum, ImgH * 2)
  SetGadgetState(#G_Avance, 0)
  SetGadgetText(#G_Etat, "Compression...")
  Tache = #Tache_Compresser: TacheT2 = 0
  Boutons()
  Fil = CreateThread(@Travail(), 0)
  If Fil = 0: Travail(0): EndIf      ; pas de fil possible: le travail se fait ici (la fenêtre attend)
  ProcedureReturn 1
EndProcedure

; --- charge un fichier .pbsic: son en-tête est contrôlé, et son aperçu montré tout de suite ---
Procedure ChargerPbsic(f.s)
  Protected n.q, fic, version, codeur, qualite, options, nflux.q, vflux, pos.q, ms.q = -1, va.VignetteLue, vm.VignetteLue, mw, mc
  OublierFichier()
  n = FileSize(f)
  If n < #TailleEntete + 5
    Journal("«" + GetFilePart(f) + "»: fichier trop court.")
    ProcedureReturn 0
  EndIf
  *Fichier = AllocateMemory(n + 64)
  If *Fichier = 0
    Journal("Pas assez de mémoire pour lire «" + GetFilePart(f) + "».")
    ProcedureReturn 0
  EndIf
  fic = ReadFile(#PB_Any, f)
  If fic = 0
    OublierFichier()
    Journal("Impossible d'ouvrir «" + GetFilePart(f) + "».")
    ProcedureReturn 0
  EndIf
  ReadData(fic, *Fichier, n)
  CloseFile(fic)
  If PeekS(*Fichier, 5, #PB_Ascii) <> "PBSIC"
    OublierFichier()
    Journal("«" + GetFilePart(f) + "» n'est pas un fichier .pbsic.")
    ProcedureReturn 0
  EndIf
  version = PeekA(*Fichier + 5): codeur = PeekA(*Fichier + 6): qualite = PeekA(*Fichier + 7): options = PeekA(*Fichier + 8)
  ImgNC = PeekA(*Fichier + 9)
  ImgW = Lire32(*Fichier + 10): ImgH = Lire32(*Fichier + 14)
  nflux = Lire32(*Fichier + 22)
  If (codeur <> #CodeurRapideV4 And codeur <> #CodeurAncien) Or version <> 1 Or qualite <> 0 Or (options & ~3) <> 0
    OublierFichier()
    Journal("«" + GetFilePart(f) + "» a été fait avec un autre codeur (n° " + Str(codeur) + ", format " + Str(version) + "), sans doute par PB-SuperImageCompressor Expérimental: ouvre-le avec lui.")
    ProcedureReturn 0
  EndIf
  If (ImgNC <> 3 And ImgNC <> 4) Or ImgW < 1 Or ImgH < 1 Or ImgW > $7FFFFFFF Or ImgH > $7FFFFFFF Or ImgW * ImgH > $400000000 Or #TailleEntete + nflux > n
    OublierFichier()
    Journal("«" + GetFilePart(f) + "»: en-tête abîmé ou fichier coupé.")
    ProcedureReturn 0
  EndIf
  ; (5.4) un numéro 12 dont le flux (à la fin du fichier) commence par 1 ou 2: le codeur rapide ImageCM12 de
  ; PB-SuperImageCompressor Expérimental, pas celui-ci (dont le flux commence par 5 ou 6)
  If codeur = #CodeurAncien And nflux >= 1
    If PeekA(*Fichier + n - nflux) = 1 Or PeekA(*Fichier + n - nflux) = 2
      OublierFichier()
      Journal("«" + GetFilePart(f) + "» a été fait par le codeur rapide (ImageCM12) de PB-SuperImageCompressor Expérimental: ouvre-le avec lui.")
      ProcedureReturn 0
    EndIf
  EndIf
  ; les vignettes (s'il y en a): l'aperçu, puis la miniature ; le flux du codeur commence juste après
  pos = #TailleEntete
  If options & 1
    If LireVignette(*Fichier, n, @pos, @va) = 0
      OublierFichier()
      Journal("«" + GetFilePart(f) + "»: aperçu abîmé ou fichier coupé.")
      ProcedureReturn 0
    EndIf
  EndIf
  If options & 2
    If LireVignette(*Fichier, n, @pos, @vm) = 0
      OublierFichier()
      Journal("«" + GetFilePart(f) + "»: miniature abîmée ou fichier coupé.")
      ProcedureReturn 0
    EndIf
  EndIf
  ; l'aperçu, montré tout de suite: la vignette de l'aperçu, sinon la miniature (rien dans une copie « /tache »)
  If ModeTache = 0
    If options & 1
      ms = MontrerVignette(*Fichier + va\pos, va\n, va\l, va\h, va\q)
    ElseIf options & 2
      ms = MontrerVignette(*Fichier + vm\pos, vm\n, vm\l, vm\h, vm\q)
    EndIf
    If ms < 0                         ; pas de vignette (ou illisible): la miniature gardée par ce programme
      ms = MontrerMiniatureCache(*Fichier)
      mc = Bool(ms >= 0)
    EndIf
    If ms < 0                         ; sinon celle de Windows (son cache, ou fabriquée par la DLL)
      ms = MontrerMiniatureWindows(f)
      mw = Bool(ms >= 0)
    EndIf
    If ms < 0: MontrerApercu(1): EndIf  ; rien: le cadre vide (pas l'image du fichier d'avant)
  EndIf
  If pos + nflux > n
    OublierFichier()
    Journal("«" + GetFilePart(f) + "»: fichier coupé.")
    ProcedureReturn 0
  EndIf
  ; le premier octet du flux dit sa version: ce programme ne relit que les siennes (5: « Rapide », 6: « Moyen »)
  vflux = PeekA(*Fichier + pos)
  If vflux <> #VersionFlux And vflux <> #VersionFlux6
    OublierFichier()
    Journal("«" + GetFilePart(f) + "» a été fait par une autre version du programme (flux " + Str(vflux) + "): cette version ne relit que ses propres fichiers.")
    ProcedureReturn 0
  EndIf
  FluxPos = pos: FluxTaille = nflux
  FichierEnCours = f
  TailleSource = n
  TypeCharge = 2
  If ModeTache: ProcedureReturn 1: EndIf
  Journal("Fichier «" + GetFilePart(f) + "»: " + Str(ImgW) + " x " + Str(ImgH) + ", " + StringField("RVB,RVBA", ImgNC - 2, ",") + ", " + Nombre(n) + " octets, niveau " + StringField("Rapide,Moyen", 1 + Bool(nflux >= 2 And PeekA(*Fichier + pos + 1) & 16), ",") + ".")
  If options & 1
    Journal("  aperçu: " + TexteVignette(va\l, va\h, va\q, va\n))
    SetGadgetText(#G_InfoApercu, "aperçu du fichier: " + Nombre(va\n) + " octets")
  ElseIf options & 2
    SetGadgetText(#G_InfoApercu, "aperçu: la miniature du fichier")
  ElseIf mc
    SetGadgetText(#G_InfoApercu, "aperçu: la miniature gardée par ce programme")
  ElseIf mw
    SetGadgetText(#G_InfoApercu, "aperçu: la miniature de Windows")
  Else
    SetGadgetText(#G_InfoApercu, "pas d'aperçu dans ce fichier")
  EndIf
  If options & 2
    If options & 1
      Journal("  miniature pour l'Explorateur (rangée par les versions 4.5 à 5.0): " + TexteVignette(vm\l, vm\h, vm\q, vm\n))
    Else
      Journal("  miniature pour l'Explorateur (rangée par les versions 4.5 à 5.0), qui sert d'aperçu: " + TexteVignette(vm\l, vm\h, vm\q, vm\n))
    EndIf
  EndIf
  If mc
    Journal("  pas d'aperçu dans le fichier: sa miniature, gardée par ce programme, affichée en " + Str(ms) + " ms")
  ElseIf mw
    Journal("  pas d'aperçu dans le fichier: la miniature de Windows, affichée en " + Str(ms) + " ms")
  ElseIf options & 3
    If ms >= 0
      Journal("  aperçu affiché en " + Str(ms) + " ms")
    Else
      Journal("  aperçu illisible (vignette abîmée): « Décompresser » refait quand même l'image")
    EndIf
  Else
    Journal("  ce fichier n'a pas d'aperçu, et Windows n'a pas encore sa miniature (affiche son dossier une fois dans l'Explorateur)")
  EndIf
  ProcedureReturn 1
EndProcedure

; --- lance la décompression du fichier .pbsic chargé ---
Procedure LancerDecompression()
  Protected mo.q
  If TypeCharge <> 2 Or *Fichier = 0 Or Tache <> #Tache_Aucune: ProcedureReturn 0: EndIf
  Liberer()
  ImgNC = PeekA(*Fichier + 9): ImgW = Lire32(*Fichier + 10): ImgH = Lire32(*Fichier + 14): CRC = Lire32(*Fichier + 18)
  TailleBrute = ImgW * ImgH * ImgNC
  FillMemory(@Relecture, SizeOf(Calcul), 0)
  Relecture\b[2] = ImgW: Relecture\b[3] = ImgH: Relecture\b[4] = ImgNC
  TailleMem = ImageCM(0, @Relecture + OffsetOf(Calcul\b))
  ; les fils de la relecture: un par couleur, 3 au plus ; un seul si le fichier a été fait en mode « taux maxi »
  ; (le 2e octet du flux le dit)
  NbFilsD = 1
  If FluxTaille >= 2
    NbFilsD = CountCPUs(#PB_System_ProcessCPUs)
    If NbFilsD > #FilsRelecture: NbFilsD = #FilsRelecture: EndIf
    If NbFilsD < 1: NbFilsD = 1: EndIf
    If PeekA(*Fichier + FluxPos + 1) & 8: NbFilsD = 1: EndIf
  EndIf
  *Relu = AllocateMemory(TailleBrute + 64)
  *MemV = AllocateMemory(TailleMem + 64)
  If TailleMem <= 0 Or *Relu = 0 Or *MemV = 0
    Liberer()
    Journal("Pas assez de mémoire pour décompresser «" + GetFilePart(FichierEnCours) + "».")
    ProcedureReturn 0
  EndIf
  Arret = 0: AvanceV = 0
  Relecture\b[0] = *MemV: Relecture\b[1] = TailleMem + 64
  Relecture\b[5] = *Relu
  Relecture\b[6] = *Fichier + FluxPos: Relecture\b[7] = FluxTaille
  Relecture\b[8] = @AvanceV: Relecture\b[9] = @Arret
  mo = TailleMem / 1048576
  Journal("Décompression de «" + GetFilePart(FichierEnCours) + "»: " + Str(ImgW) + " x " + Str(ImgH) + ", " + StringField("RVB,RVBA", ImgNC - 2, ",") + ", sans perte, mémoire de travail environ " + Nombre(mo) + " Mo, " + Str(NbFilsD) + " fil(s)")
  SetGadgetAttribute(#G_Avance, #PB_ProgressBar_Maximum, ImgH)
  SetGadgetState(#G_Avance, 0)
  SetGadgetText(#G_Etat, "Décompression...")
  Tache = #Tache_Decompresser
  Boutons()
  Fil = CreateThread(@Travail(), 0)
  If Fil = 0: Travail(0): EndIf      ; pas de fil possible: le travail se fait ici (la fenêtre attend)
  ProcedureReturn 1
EndProcedure

; --- la fin d'une compression: écrit le fichier, donne les résultats ---
Procedure FinirCompression()
  Protected n.q = TacheResultat, f.s, fic, na.q, attendu.q
  If n = -2 Or Arret <> 0: Journal("Arrêté."): Liberer(): ProcedureReturn: EndIf
  If n <= 0: Journal("Échec: le codeur n'a pas pu travailler (pas assez de mémoire?)."): Liberer(): ProcedureReturn: EndIf
  If TacheVerif <> 1
    Journal("ERREUR: la relecture ne redonne pas l'image (code " + Str(Relecture\resultat) + "). Fichier non écrit.")
    Liberer()
    ProcedureReturn
  EndIf
  ; écrit sous un nom provisoire (le nom choisi par le programme, plus « .tmp »), mis à sa place une fois complet
  f = SortieImposee + ".tmp"
  fic = CreateFile(#PB_Any, f)
  If fic = 0: Journal("Impossible d'écrire «" + f + "»."): Liberer(): ProcedureReturn: EndIf
  ; l'en-tête (ses options disent si l'aperçu suit), l'aperçu (s'il y en a un), puis le flux
  PokeA(*Flux + 8, Bool(BlocA\taille > 0))
  WriteData(fic, *Flux, #TailleEntete)
  na = EcrireBloc(fic, @BlocA)
  WriteData(fic, *Flux + #TailleEntete, n)
  attendu = #TailleEntete + na + n
  FlushFileBuffers(fic)
  If Lof(fic) <> attendu
    CloseFile(fic)
    DeleteFile(f)
    Journal("ERREUR: «" + GetFilePart(SortieImposee) + "» n'a pas pu être écrit en entier (disque plein?).")
    Liberer()
    ProcedureReturn
  EndIf
  CloseFile(fic)
  f = Placer(f, SortieImposee, RemplacerImpose)
  If f = ""
    Journal("ERREUR: impossible de mettre «" + GetFilePart(SortieImposee) + "» à sa place (ouvert par un autre programme?).")
    Liberer()
    ProcedureReturn
  EndIf
  n = attendu
  TacheOK = 1: SortieFinale = f: TailleFinale = n
  VersParent("W " + Str(n) + " " + f)          ; le fichier est à sa place (même si la copie est arrêtée juste après)
  ; la miniature, faite depuis l'image encore en mémoire et gardée dans le cache de ce programme (pas de décompression)
  EcrireMiniatureCache(PeekL(*Flux + 18) & $FFFFFFFF, PeekL(*Flux + 22) & $FFFFFFFF)
  If na > 0
    Journal("Écrit: «" + GetFilePart(f) + "», " + Nombre(n) + " octets: l'image " + Nombre(n - na) + " octets, plus " + Nombre(na) + " octets d'aperçu")
  Else
    Journal("Écrit: «" + GetFilePart(f) + "», " + Nombre(n) + " octets (l'image seule, sans aperçu)")
  EndIf
  If RemplacerImpose: Journal("  il remplace l'ancien «" + GetFilePart(f) + "»"): EndIf
  Journal("  image brute: " + Nombre(TailleBrute) + " octets, fichier d'origine (" + UCase(GetExtensionPart(FichierEnCours)) + "): " + Nombre(TailleSource) + " octets")
  Journal("  taux: " + Pourcent(n, TailleBrute) + " de l'image brute, " + Pourcent(n, TailleSource) + " du fichier d'origine, " + ReplaceString(StrD(8.0 * n / (ImgW * ImgH), 3), ".", ",") + " bits par pixel")
  If Parallele = 1
    Journal("  temps: " + Secondes(TacheT1) + " en tout (compression sur " + Str(NbFils) + " fil(s), et relecture en même temps sur " + Str(NbFilsV) + " autre(s)), relu et vérifié: identique")
  Else
    Journal("  compression: " + Secondes(TacheT1) + ", relecture: " + Secondes(TacheT2) + " (pas de quoi relire en même temps), relu et vérifié: identique")
  EndIf
  If EssaisFaits
    Journal("  ordre des canaux: " + StringField("vert rouge bleu (l'habituel),vert bleu rouge,rouge vert bleu,rouge bleu vert,bleu vert rouge,bleu rouge vert", OrdreChoisi + 1, ",") + " - choisi par " + Str(NbEssais) + " essais sur un échantillon (" + Secondes(TacheTE) + ", comptés dans le temps)")
  EndIf
  If PleinChoisi
    If #ModeTaux = 2
      Journal("  mode «taux maxi» choisi pour cette image (sur l'échantillon: " + Nombre(EssaiT1) + " octets contre " + Nombre(EssaiT0) + "): ce fichier se décompressera sur un seul cœur")
    Else
      Journal("  mode «taux maxi» (#ModeTaux = 1): ce fichier se décompressera sur un seul cœur")
    EndIf
  EndIf
  If na > 0
    Journal("  aperçu: " + TexteVignette(BlocA\largeur, BlocA\hauteur, BlocA\q, na) + " (" + Pourcent(na, n) + " du fichier)")
  EndIf
  Journal("  sa miniature (" + Str(#MiniVue) + " pixels) est gardée par ce programme: à l'ouverture et dans l'Explorateur, rien à décompresser")
  If FindString("jpg jpeg", LCase(GetExtensionPart(FichierEnCours)))
    Journal("  (un JPEG a déjà perdu des détails: compresser ses pixels sans perte donne normalement plus gros que lui)")
  EndIf
  Liberer()
EndProcedure

; --- la fin d'une décompression: refait l'image, l'enregistre en PNG ---
Procedure FinirDecompression()
  Protected r = TacheResultat, f.s
  If r = -2 Or Arret <> 0: Journal("Arrêté."): Liberer(): ProcedureReturn: EndIf
  If r = -3: Journal("ERREUR: l'image refaite ne correspond pas à son empreinte (fichier abîmé?)."): Liberer(): ProcedureReturn: EndIf
  If r <> 1: Journal("Échec: fichier abîmé, ou pas assez de mémoire."): Liberer(): ProcedureReturn: EndIf
  If ImgNC = 4
    If CreateImage(#Img_Sortie, ImgW, ImgH, 32, #PB_Image_Transparent) = 0: Journal("Pas assez de mémoire pour l'image."): Liberer(): ProcedureReturn: EndIf
  Else
    If CreateImage(#Img_Sortie, ImgW, ImgH, 24) = 0: Journal("Pas assez de mémoire pour l'image."): Liberer(): ProcedureReturn: EndIf
  EndIf
  EcrirePixels(#Img_Sortie, *Relu, ImgW, ImgH, ImgNC)
  Liberer()
  ; écrite sous un nom provisoire (le nom choisi par le programme, plus « .tmp »), mise à sa place une fois complète
  f = SortieImposee + ".tmp"
  If SaveImage(#Img_Sortie, f, #PB_ImagePlugin_PNG) = 0
    FreeImage(#Img_Sortie)
    DeleteFile(f)
    Journal("Image refaite, mais impossible d'écrire «" + GetFilePart(SortieImposee) + "» (disque plein?).")
    ProcedureReturn
  EndIf
  FreeImage(#Img_Sortie)
  f = Placer(f, SortieImposee, RemplacerImpose)
  If f = ""
    Journal("ERREUR: impossible de mettre «" + GetFilePart(SortieImposee) + "» à sa place (ouvert par un autre programme?).")
    ProcedureReturn
  EndIf
  TacheOK = 1: SortieFinale = f: TailleFinale = FileSize(f)
  VersParent("W " + Str(TailleFinale) + " " + f)   ; le fichier est à sa place (même si la copie est arrêtée juste après)
  Journal("Refaite et vérifiée (empreinte CRC32 bonne) en " + Secondes(TacheT1) + " sur " + Str(NbFilsD) + " fil(s), enregistrée: «" + GetFilePart(f) + "», " + Nombre(TailleFinale) + " octets (PNG)")
  If RemplacerImpose: Journal("  elle remplace l'ancien «" + GetFilePart(f) + "»"): EndIf
EndProcedure

; --- charge un fichier: .pbsic -> à décompresser ; sinon une image -> à compresser ---
Procedure Charger(f.s)
  Protected r
  If LCase(GetExtensionPart(f)) = "pbsic"
    r = ChargerPbsic(f)
  Else
    r = ChargerImage(f)
  EndIf
  If r = 0: MontrerApercu(1): EndIf   ; échec: rien n'est chargé, le cadre est vidé
  ProcedureReturn r
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
; La liste des fichiers et le lot (le programme) ; une copie « /tache » (un fichier)
; ------------------------------------------------------------------------------------------------------------------

; --- une taille de fichier en texte court: 512 o, 3,4 Ko, 1,2 Mo, 2,35 Go ---
Procedure.s TexteOctets(n.q)
  If n < 1024: ProcedureReturn Str(n) + " o": EndIf
  If n < 1048576: ProcedureReturn ReplaceString(StrD(n / 1024.0, 1), ".", ",") + " Ko": EndIf
  If n < 1073741824: ProcedureReturn ReplaceString(StrD(n / 1048576.0, 1), ".", ",") + " Mo": EndIf
  ProcedureReturn ReplaceString(StrD(n / 1073741824.0, 2), ".", ",") + " Go"
EndProcedure

; --- une quantité de mémoire: 432 Mo, 1,7 Go ---
Procedure.s TexteMemoire(n.q)
  If n < 1073741824: ProcedureReturn Str((n + 524287) / 1048576) + " Mo": EndIf
  ProcedureReturn ReplaceString(StrD(n / 1073741824.0, 1), ".", ",") + " Go"
EndProcedure

; --- une durée: 12,34 s, ou 3 min 05 s ---
Procedure.s TexteDuree(ms.q)
  If ms < 60000: ProcedureReturn Secondes(ms): EndIf
  ProcedureReturn Str(ms / 60000) + " min " + RSet(Str((ms / 1000) % 60), 2, "0") + " s"
EndProcedure

; --- nombres de 4 et 2 octets, octet de poids fort d'abord (en-têtes PNG, JPEG) ---
Procedure.q LireBE32(*p)
  ProcedureReturn (PeekA(*p) << 24) | (PeekA(*p + 1) << 16) | (PeekA(*p + 2) << 8) | PeekA(*p + 3)
EndProcedure

Procedure LireBE16(*p)
  ProcedureReturn (PeekA(*p) << 8) | PeekA(*p + 1)
EndProcedure

; --- la mémoire du travail d'un fichier (en octets, au plus), comme LancerCompression et LancerDecompression la
; prennent. Type 1, compresser une image w x h à nc canaux: les deux mémoires du codeur (la compression et la relecture
; en même temps), les essais, l'image lue et ses pixels (2 x 4 octets par pixel), les pixels à coder, le flux et l'image
; relue. Type 2, décompresser un .pbsic de taille octets: la mémoire du codeur, le fichier, l'image relue, l'image à
; enregistrer et le codeur PNG. Plus le programme lui-même ---
Procedure.q MemoireTravail(type, w, h, nc, taille.q)
  Protected c.Calcul, tm.q, te.q, px.q = w, m.q, essais = 6
  px = px * h
  c\b[2] = w: c\b[3] = h: c\b[4] = nc
  tm = ImageCM(0, @c + OffsetOf(Calcul\b))
  If tm <= 0: ProcedureReturn 0: EndIf
  If type = 1
    te = ImageCM(6, @c + OffsetOf(Calcul\b))
    If te < 0: te = 0: EndIf
    If #ModeTaux = 2: essais = 12: EndIf
    m = 2 * tm + essais * te + px * (8 + 3 * nc) + px * nc / 16 + 65536
  Else
    m = tm + taille + px * (nc + 8)
  EndIf
  ProcedureReturn m + 25165824             ; le programme lui-même (environ 24 Mo)
EndProcedure

; --- lit l'en-tête d'un fichier, sans décoder l'image: son type, ses dimensions, ses canaux, sa taille, la mémoire de
; son travail. PNG, JPEG, BMP, GIF, TGA et .pbsic: par leur en-tête ; un autre format (TIFF...): l'image est décodée une
; fois. Renvoie 1, ou 0 (ni une image lisible, ni un .pbsic) ---
Procedure ExaminerFichier(f.s, *l.Ligne)
  Protected fic, *h, lu, n.q, pos.q, k, m, img
  fic = ReadFile(#PB_Any, f, #PB_File_SharedRead)
  If fic = 0: ProcedureReturn 0: EndIf
  n = Lof(fic)
  *h = AllocateMemory(64)
  If *h = 0: CloseFile(fic): ProcedureReturn 0: EndIf
  lu = ReadData(fic, *h, 64)
  *l\taille = n: *l\w = 0: *l\h = 0: *l\nc = 3: *l\type = 1
  If lu >= #TailleEntete And PeekS(*h, 5, #PB_Ascii) = "PBSIC"                ; un .pbsic: tout est dans son en-tête
    *l\type = 2
    *l\nc = PeekA(*h + 9): *l\w = Lire32(*h + 10): *l\h = Lire32(*h + 14)
    If *l\nc <> 3 And *l\nc <> 4: *l\w = 0: EndIf
  ElseIf lu >= 26 And PeekL(*h) = $474E5089 And PeekL(*h + 4) = $0A1A0A0D      ; PNG
    *l\w = LireBE32(*h + 16): *l\h = LireBE32(*h + 20)
    If PeekA(*h + 25) = 4 Or PeekA(*h + 25) = 6                               ; gris ou couleur, avec transparence
      *l\nc = 4
    Else                                    ; transparence par une couleur ou dans la palette: un bloc « tRNS » avant les pixels
      pos = 8
      For k = 1 To 1000
        If pos + 8 > n: Break: EndIf
        FileSeek(fic, pos)
        If ReadData(fic, *h, 8) <> 8: Break: EndIf
        If PeekS(*h + 4, 4, #PB_Ascii) = "tRNS": *l\nc = 4: Break: EndIf
        If PeekS(*h + 4, 4, #PB_Ascii) = "IDAT": Break: EndIf
        pos = pos + 12 + LireBE32(*h)
      Next
    EndIf
  ElseIf lu >= 30 And PeekA(*h) = $42 And PeekA(*h + 1) = $4D                  ; BMP
    *l\w = PeekL(*h + 18): *l\h = Abs(PeekL(*h + 22))
    If PeekU(*h + 28) = 32: *l\nc = 4: EndIf
  ElseIf lu >= 10 And PeekS(*h, 4, #PB_Ascii) = "GIF8"                         ; GIF (une couleur peut être transparente)
    *l\w = PeekU(*h + 6): *l\h = PeekU(*h + 8): *l\nc = 4
  ElseIf lu >= 4 And PeekA(*h) = $FF And PeekA(*h + 1) = $D8                   ; JPEG: son bloc « SOF » donne la taille
    pos = 2
    For k = 1 To 1000
      If pos + 9 > n: Break: EndIf
      FileSeek(fic, pos)
      If ReadData(fic, *h, 9) <> 9 Or PeekA(*h) <> $FF: Break: EndIf
      m = PeekA(*h + 1)
      If m = $FF: pos = pos + 1: Continue: EndIf                                ; octet de remplissage
      If m >= $C0 And m <= $CF And m <> $C4 And m <> $C8 And m <> $CC
        *l\h = LireBE16(*h + 5): *l\w = LireBE16(*h + 7)
        Break
      EndIf
      If m = $01 Or (m >= $D0 And m <= $D8): pos = pos + 2: Continue: EndIf      ; marqueurs sans longueur
      If m = $D9 Or m = $DA: Break: EndIf
      pos = pos + 2 + LireBE16(*h + 2)
    Next
  ElseIf lu >= 18 And LCase(GetExtensionPart(f)) = "tga"                      ; TGA (pas de signature)
    *l\w = PeekU(*h + 12): *l\h = PeekU(*h + 14)
    If PeekA(*h + 16) = 32: *l\nc = 4: EndIf
  EndIf
  CloseFile(fic)
  FreeMemory(*h)
  If *l\w < 1 Or *l\h < 1                   ; un autre format (TIFF...), ou un en-tête pas compris: l'image est décodée
    If *l\type = 2: ProcedureReturn 0: EndIf
    img = LoadImage(#PB_Any, f)
    If img = 0: ProcedureReturn 0: EndIf
    *l\w = ImageWidth(img): *l\h = ImageHeight(img)
    If ImageDepth(img) = 32: *l\nc = 4: Else: *l\nc = 3: EndIf
    FreeImage(img)
  EndIf
  *l\memoire = MemoireTravail(*l\type, *l\w, *l\h, *l\nc, *l\taille)
  ProcedureReturn 1
EndProcedure

; --- les colonnes de la ligne i: Fichier, Taille, Après, Gain, Mémoire, État, Produit ; sa couleur ---
Procedure MajLigne(i)
  Protected *l.Ligne = @Lignes(i), e.s, apres.s, gain.s, produit.s, c = -1, k
  Select *l\etat
    Case #E_Pret: e = StringField("à compresser,à décompresser", *l\type, ",")
    Case #E_EnFile: e = "en attente"
    Case #E_EnCours: e = Str(*l\avance / 10) + " %"
    Case #E_Fait: e = "fait": c = RGB(0, 120, 0)
    Case #E_Erreur: e = "erreur": c = RGB(200, 0, 0)
    Case #E_Passe: e = "passé (existe)": c = RGB(120, 120, 120)
    Case #E_Arrete: e = "arrêté": c = RGB(170, 90, 0)
  EndSelect
  If *l\etat = #E_Fait
    apres = TexteOctets(*l\tailleSortie)
    If *l\type = 1 And *l\taille > 0
      gain = ReplaceString(StrD(100.0 * (*l\tailleSortie - *l\taille) / *l\taille, 1), ".", ",") + " %"
      If *l\tailleSortie > *l\taille: gain = "+" + gain: EndIf
    EndIf
  EndIf
  If *l\etat = #E_Fait Or *l\etat = #E_EnFile Or *l\etat = #E_EnCours Or *l\etat = #E_Passe
    produit = GetFilePart(*l\sortie)
  EndIf
  SetGadgetItemText(#G_Liste, i, GetFilePart(*l\chemin), 0)
  SetGadgetItemText(#G_Liste, i, TexteOctets(*l\taille), 1)
  SetGadgetItemText(#G_Liste, i, apres, 2)
  SetGadgetItemText(#G_Liste, i, gain, 3)
  SetGadgetItemText(#G_Liste, i, TexteMemoire(*l\memoire), 4)
  SetGadgetItemText(#G_Liste, i, e, 5)
  SetGadgetItemText(#G_Liste, i, produit, 6)
  If c = -1: c = GetSysColor_(#COLOR_WINDOWTEXT): EndIf
  For k = 0 To 6
    SetGadgetItemColor(#G_Liste, i, #PB_Gadget_FrontColor, c, k)
  Next
EndProcedure

; --- ajoute un fichier à la liste, s'il n'y est pas déjà ; depuisDossier: seulement les extensions connues, sans
; message pour les autres. Renvoie 1 s'il est ajouté ---
Procedure AjouterFichier(f.s, depuisDossier)
  Protected i, e.s = LCase(GetExtensionPart(f)), l.Ligne
  If depuisDossier And FindString(" png jpg jpeg bmp gif tga tif tiff pbsic ", " " + e + " ") = 0: ProcedureReturn 0: EndIf
  If Right(LCase(f), 10) = ".pbsic.tmp" Or Right(LCase(f), 8) = ".png.tmp": ProcedureReturn 0: EndIf   ; (provisoire)
  For i = 0 To NbLignes - 1
    If LCase(Lignes(i)\chemin) = LCase(f): ProcedureReturn 0: EndIf
  Next
  If ExaminerFichier(f, @l) = 0
    If depuisDossier = 0: Journal("«" + GetFilePart(f) + "»: ni une image lisible, ni un fichier .pbsic."): EndIf
    ProcedureReturn 0
  EndIf
  l\chemin = f: l\etat = #E_Pret
  ReDim Lignes(NbLignes)
  CopyStructure(@l, @Lignes(NbLignes), Ligne)
  AddGadgetItem(#G_Liste, NbLignes, GetFilePart(f))
  NbLignes = NbLignes + 1
  MajLigne(NbLignes - 1)
  ProcedureReturn 1
EndProcedure

; --- ajoute les images et les .pbsic d'un dossier, sous-dossiers compris ; renvoie leur nombre ---
Procedure AjouterDossier(d.s)
  Protected dir, nom.s, n
  If Right(d, 1) <> "\": d = d + "\": EndIf
  dir = ExamineDirectory(#PB_Any, d, "*.*")
  If dir = 0: ProcedureReturn 0: EndIf
  While NextDirectoryEntry(dir)
    nom = DirectoryEntryName(dir)
    If DirectoryEntryType(dir) = #PB_DirectoryEntry_Directory
      If nom <> "." And nom <> "..": n = n + AjouterDossier(d + nom): EndIf
    ElseIf AjouterFichier(d + nom, 1)
      n = n + 1
    EndIf
  Wend
  FinishDirectory(dir)
  ProcedureReturn n
EndProcedure

; --- la ligne active de la liste (celle du dernier clic ou des flèches), -1 si aucune (LVM_GETNEXTITEM, LVNI_FOCUSED) ---
Procedure LigneActive()
  Protected i = SendMessage_(GadgetID(#G_Liste), $100C, -1, 1)
  If i < 0 Or i >= NbLignes: ProcedureReturn -1: EndIf
  ProcedureReturn i
EndProcedure

; --- 1 si la ligne i est choisie ---
Procedure Choisie(i)
  ProcedureReturn Bool(GetGadgetItemState(#G_Liste, i) & #PB_ListIcon_Selected)
EndProcedure

; --- montre l'image de la ligne i (son aperçu pour un .pbsic) ---
Procedure MontrerLigne(i)
  If i < 0 Or i >= NbLignes: ProcedureReturn: EndIf
  LigneMontree = i
  Charger(Lignes(i)\chemin)
EndProcedure

; --- « Fichiers à la fois » en Auto, selon les cœurs logiques du PC: compression, un fichier pour 8 (chacun prend 4 à 5
; fils pour coder et 3 pour relire en même temps) ; décompression, un pour 3 (3 fils, ou 1 en « taux maxi ») ---
Procedure AutoALaFois(type)
  Protected n, c = CountCPUs(#PB_System_ProcessCPUs)
  If type = 1: n = c / 8: Else: n = c / 3: EndIf
  If n < 1: n = 1: EndIf
  If n > #ALaFoisMax: n = #ALaFoisMax: EndIf
  ProcedureReturn n
EndProcedure

; --- combien de fichiers à la fois pour un travail de ce type: le réglage, ou Auto ---
Procedure LimiteALaFois(type)
  Protected n = GetGadgetState(#G_ALaFois)
  If n < 1 Or n > #ALaFoisMax: n = AutoALaFois(type): EndIf
  ProcedureReturn n
EndProcedure

Procedure NbEnCours()
  Protected i, n
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours: n + 1: EndIf
  Next
  ProcedureReturn n
EndProcedure

; --- 1 s'il y a des fichiers en cours ou en attente ---
Procedure Occupe()
  Protected i
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours Or Lignes(i)\etat = #E_EnFile: ProcedureReturn 1: EndIf
  Next
  ProcedureReturn 0
EndProcedure

; --- la mémoire, à côté du réglage: pendant le travail, celle prise par les copies en cours ; sinon le pire cas pour le
; nombre choisi (les fichiers les plus gourmands qui restent à faire, ensemble) ; et la mémoire libre du PC. En rouge si
; elle ne suffit pas (les fichiers attendront alors leur tour) ---
Procedure MontrerMemoire()
  Protected i, k, n, type = 2, enCours, rouge, t.s
  Protected pire.q, prise.q, libre.q = MemoryStatus(#PB_System_FreePhysical)
  Protected NewList m.q()
  Static dejaRouge = -1
  If ModeTache: ProcedureReturn: EndIf
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours
      enCours + 1
      If Lignes(i)\memVue > 0: prise = prise + Lignes(i)\memVue: Else: prise = prise + Lignes(i)\memoire: EndIf
    ElseIf Lignes(i)\etat <> #E_Fait
      AddElement(m()): m() = Lignes(i)\memoire
      If Lignes(i)\type = 1: type = 1: EndIf
    EndIf
  Next
  If enCours > 0
    t = "Mémoire: " + TexteMemoire(prise) + " prise par " + Str(enCours) + " fichier(s) en cours - libre: " + TexteMemoire(libre)
    rouge = Bool(libre < #MargeMemoire)
  ElseIf ListSize(m()) > 0
    n = LimiteALaFois(type)
    SortList(m(), #PB_Sort_Descending)
    ForEach m()
      If k < n: pire = pire + m(): k + 1: EndIf
    Next
    t = "Mémoire: au plus " + TexteMemoire(pire) + " pour " + Str(k) + " fichier(s) à la fois"
    If GetGadgetState(#G_ALaFois) < 1: t + " (Auto)": EndIf
    t + " - libre: " + TexteMemoire(libre)
    If pire + #MargeMemoire > libre: rouge = 1: t + " - pas assez: des fichiers attendront leur tour": EndIf
  Else
    t = "Mémoire libre: " + TexteMemoire(libre)
  EndIf
  If GetGadgetText(#G_Memoire) <> t: SetGadgetText(#G_Memoire, t): EndIf
  If rouge <> dejaRouge
    dejaRouge = rouge
    If rouge
      SetGadgetColor(#G_Memoire, #PB_Gadget_FrontColor, RGB(200, 0, 0))
    Else
      SetGadgetColor(#G_Memoire, #PB_Gadget_FrontColor, #PB_Default)
    EndIf
  EndIf
EndProcedure

; --- le tri de la liste (un clic sur le titre d'une colonne ; encore un clic: dans l'autre sens). L'ordre de la liste
; est aussi l'ordre de traitement: triée par taille, les petits fichiers passent d'abord ---

; --- compare deux textes (déjà en minuscules) dans l'ordre « naturel »: les nombres par leur valeur (image2 avant
; image10) ; renvoie -1, 0 ou 1 ---
Procedure ComparerNaturel(a.s, b.s)
  Protected *x.Character = @a, *y.Character = @b, ca, cb, na.s, nb.s
  Repeat
    ca = *x\c: cb = *y\c
    If ca = 0 Or cb = 0: Break: EndIf
    If ca >= '0' And ca <= '9' And cb >= '0' And cb <= '9'     ; deux nombres: par leur valeur
      na = "": nb = ""
      While *x\c >= '0' And *x\c <= '9': na + Chr(*x\c): *x + SizeOf(Character): Wend
      While *y\c >= '0' And *y\c <= '9': nb + Chr(*y\c): *y + SizeOf(Character): Wend
      na = LTrim(na, "0"): nb = LTrim(nb, "0")
      If Len(na) < Len(nb): ProcedureReturn -1: EndIf
      If Len(na) > Len(nb): ProcedureReturn 1: EndIf
      If na < nb: ProcedureReturn -1: EndIf
      If na > nb: ProcedureReturn 1: EndIf
      Continue
    EndIf
    If ca < cb: ProcedureReturn -1: EndIf
    If ca > cb: ProcedureReturn 1: EndIf
    *x + SizeOf(Character): *y + SizeOf(Character)
  ForEver
  If ca = cb: ProcedureReturn 0: EndIf
  If ca = 0: ProcedureReturn -1: EndIf
  ProcedureReturn 1
EndProcedure

; --- le rang d'un état, pour trier par « État »: en cours, en attente, à faire, erreur, arrêté, passé, fait ---
Procedure RangEtat(e)
  Select e
    Case #E_EnCours: ProcedureReturn 0
    Case #E_EnFile: ProcedureReturn 1
    Case #E_Pret: ProcedureReturn 2
    Case #E_Erreur: ProcedureReturn 3
    Case #E_Arrete: ProcedureReturn 4
    Case #E_Passe: ProcedureReturn 5
  EndSelect
  ProcedureReturn 6
EndProcedure

; --- compare les lignes a et b selon la colonne du tri (TriColonne, TriSens: 1 croissant, -1 décroissant) ; renvoie
; -1, 0 ou 1. Les lignes sans valeur dans la colonne (« Après », « Gain » et « Produit » d'un fichier pas fait) vont
; toujours à la fin ---
Procedure ComparerLignes(a, b)
  Protected va.q, vb.q, sa, sb, r
  Select TriColonne
    Case 0
      ProcedureReturn TriSens * ComparerNaturel(LCase(GetFilePart(Lignes(a)\chemin)), LCase(GetFilePart(Lignes(b)\chemin)))
    Case 1
      va = Lignes(a)\taille: vb = Lignes(b)\taille
    Case 2
      sa = Bool(Lignes(a)\etat <> #E_Fait): sb = Bool(Lignes(b)\etat <> #E_Fait)
      va = Lignes(a)\tailleSortie: vb = Lignes(b)\tailleSortie
    Case 3
      sa = Bool(Lignes(a)\etat <> #E_Fait Or Lignes(a)\type <> 1 Or Lignes(a)\taille < 1)
      sb = Bool(Lignes(b)\etat <> #E_Fait Or Lignes(b)\type <> 1 Or Lignes(b)\taille < 1)
      If sa = 0: va = (Lignes(a)\tailleSortie - Lignes(a)\taille) * 1000000 / Lignes(a)\taille: EndIf
      If sb = 0: vb = (Lignes(b)\tailleSortie - Lignes(b)\taille) * 1000000 / Lignes(b)\taille: EndIf
    Case 4
      va = Lignes(a)\memoire: vb = Lignes(b)\memoire
    Case 5
      va = RangEtat(Lignes(a)\etat): vb = RangEtat(Lignes(b)\etat)
    Case 6
      sa = Bool(Lignes(a)\sortie = "" Or Lignes(a)\etat = #E_Pret)
      sb = Bool(Lignes(b)\sortie = "" Or Lignes(b)\etat = #E_Pret)
      If sa <> sb: ProcedureReturn sa - sb: EndIf
      If sa: ProcedureReturn 0: EndIf
      ProcedureReturn TriSens * ComparerNaturel(LCase(GetFilePart(Lignes(a)\sortie)), LCase(GetFilePart(Lignes(b)\sortie)))
    Default
      ProcedureReturn 0
  EndSelect
  If sa <> sb: ProcedureReturn sa - sb: EndIf               ; sans valeur: à la fin, dans les deux sens
  If sa: ProcedureReturn 0: EndIf
  If va < vb: r = -1: ElseIf va > vb: r = 1: EndIf
  ProcedureReturn TriSens * r
EndProcedure

; --- tri par fusion des indices ordre(g) à ordre(d) (stable: à égalité, l'ordre d'avant est gardé) ---
Procedure TrierIndices(Array ordre.i(1), Array tmp.i(1), g, d)
  Protected m, i, j, k
  If d <= g: ProcedureReturn: EndIf
  m = (g + d) / 2
  TrierIndices(ordre(), tmp(), g, m)
  TrierIndices(ordre(), tmp(), m + 1, d)
  i = g: j = m + 1: k = g
  While i <= m And j <= d
    If ComparerLignes(ordre(j), ordre(i)) < 0
      tmp(k) = ordre(j): j + 1
    Else
      tmp(k) = ordre(i): i + 1
    EndIf
    k + 1
  Wend
  While i <= m: tmp(k) = ordre(i): i + 1: k + 1: Wend
  While j <= d: tmp(k) = ordre(j): j + 1: k + 1: Wend
  For k = g To d: ordre(k) = tmp(k): Next
EndProcedure

; --- la flèche du tri dans le titre de la colonne triée (HDF_SORTUP / HDF_SORTDOWN), aucune dans les autres ---
Procedure MontrerFlecheTri()
  Protected entete = SendMessage_(GadgetID(#G_Liste), $101F, 0, 0), k, fmt   ; LVM_GETHEADER
  Protected *hd = AllocateMemory(128)                                         ; HDITEM: mask (0), fmt (28) en x64
  If entete = 0 Or *hd = 0: ProcedureReturn: EndIf
  For k = 0 To 6
    FillMemory(*hd, 128, 0)
    PokeL(*hd, 4)                                                              ; HDI_FORMAT
    If SendMessage_(entete, $120B, k, *hd)                                     ; HDM_GETITEMW
      fmt = PeekL(*hd + 28) & ~($400 | $200)
      If k = TriColonne
        If TriSens > 0: fmt = fmt | $400: Else: fmt = fmt | $200: EndIf       ; HDF_SORTUP, HDF_SORTDOWN
      EndIf
      PokeL(*hd, 4): PokeL(*hd + 28, fmt)
      SendMessage_(entete, $120C, k, *hd)                                      ; HDM_SETITEMW
    EndIf
  Next
  FreeMemory(*hd)
EndProcedure

; --- trie la liste selon TriColonne et TriSens (rien si aucun tri) ; les lignes choisies, la ligne active et l'image
; affichée suivent leur fichier. Renvoie la nouvelle place de la ligne suivre ---
Procedure AppliquerTri(suivre = -1)
  Protected n = NbLignes, k, active = LigneActive(), *it
  If TriColonne < 0 Or n < 2: ProcedureReturn suivre: EndIf
  Protected Dim ordre.i(n - 1)
  Protected Dim tmp.i(n - 1)
  Protected Dim place.i(n - 1)
  Protected Dim etaitChoisie.i(n - 1)
  Protected Dim copie.Ligne(n - 1)
  For k = 0 To n - 1
    ordre(k) = k
    etaitChoisie(k) = Choisie(k)
  Next
  TrierIndices(ordre(), tmp(), 0, n - 1)
  For k = 0 To n - 1
    CopyStructure(@Lignes(ordre(k)), @copie(k), Ligne)
    place(ordre(k)) = k
  Next
  For k = 0 To n - 1
    CopyStructure(@copie(k), @Lignes(k), Ligne)
  Next
  SendMessage_(GadgetID(#G_Liste), #WM_SETREDRAW, 0, 0)
  For k = 0 To n - 1
    MajLigne(k)
    If etaitChoisie(ordre(k)): SetGadgetItemState(#G_Liste, k, #PB_ListIcon_Selected): Else: SetGadgetItemState(#G_Liste, k, 0): EndIf
  Next
  If active >= 0                                  ; la ligne active (LVM_SETITEMSTATE, LVIS_FOCUSED) suit son fichier
    *it = AllocateMemory(128)
    If *it
      PokeL(*it + 12, 1): PokeL(*it + 16, 1)      ; LVITEM: state (12), stateMask (16)
      SendMessage_(GadgetID(#G_Liste), $102B, place(active), *it)
      FreeMemory(*it)
    EndIf
  EndIf
  SendMessage_(GadgetID(#G_Liste), #WM_SETREDRAW, 1, 0)
  InvalidateRect_(GadgetID(#G_Liste), 0, 1)
  If LigneMontree >= 0 And LigneMontree < n: LigneMontree = place(LigneMontree): EndIf
  If suivre >= 0 And suivre < n: ProcedureReturn place(suivre): EndIf
  ProcedureReturn suivre
EndProcedure

; --- ajoute des fichiers et des dossiers (séparés par Chr(10), comme EventDropFiles) ; la première ligne ajoutée est
; choisie et affichée ---
Procedure AjouterChemins(liste.s)
  Protected i, f.s, n, premiere = NbLignes
  For i = 1 To CountString(liste, Chr(10)) + 1
    f = StringField(liste, i, Chr(10))
    If f = "": Continue: EndIf
    If FileSize(f) = -2
      SetGadgetText(#G_Etat, "Ajout du dossier «" + GetFilePart(RTrim(f, "\")) + "»...")
      UpdateWindow_(GadgetID(#G_Etat))
      n = n + AjouterDossier(f)
    ElseIf FileSize(f) >= 0
      n = n + AjouterFichier(f, 0)
    Else
      Journal("Introuvable: «" + f + "».")
    EndIf
  Next
  If LotEnCours = 0: SetGadgetText(#G_Etat, "Prêt."): EndIf
  If n > 1
    Journal(Str(n) + " fichiers ajoutés à la liste (" + Str(NbLignes) + " en tout).")
  ElseIf n = 0 And liste <> ""
    Journal("Rien d'ajouté: déjà dans la liste, ou ni image ni .pbsic.")
  EndIf
  If n > 0
    premiere = AppliquerTri(premiere)              ; (la liste triée: les fichiers ajoutés prennent leur place)
    For i = 0 To NbLignes - 1
      SetGadgetItemState(#G_Liste, i, 0)
    Next
    SetGadgetState(#G_Liste, premiere)
    SetGadgetItemState(#G_Liste, premiere, #PB_ListIcon_Selected)
    SendMessage_(GadgetID(#G_Liste), $1013, premiere, 0)      ; LVM_ENSUREVISIBLE
    MontrerLigne(premiere)
  EndIf
  Boutons()
  MontrerMemoire()
EndProcedure

; --- retire la ligne i (pas si elle est en cours ou en attente) ; renvoie 1 si elle est retirée ---
Procedure RetirerLigne(i)
  Protected k
  If i < 0 Or i >= NbLignes: ProcedureReturn 0: EndIf
  If Lignes(i)\etat = #E_EnCours Or Lignes(i)\etat = #E_EnFile: ProcedureReturn 0: EndIf
  For k = i To NbLignes - 2
    CopyStructure(@Lignes(k + 1), @Lignes(k), Ligne)
  Next
  NbLignes = NbLignes - 1
  ResetStructure(@Lignes(NbLignes), Ligne)
  RemoveGadgetItem(#G_Liste, i)
  If LigneMontree = i
    LigneMontree = -1
  ElseIf LigneMontree > i
    LigneMontree = LigneMontree - 1
  EndIf
  ProcedureReturn 1
EndProcedure

; --- retire les lignes choisies (tout = 1: toutes), sauf celles en cours ou en attente ---
Procedure Retirer(tout)
  Protected i, n
  For i = NbLignes - 1 To 0 Step -1
    If tout Or Choisie(i)
      n = n + RetirerLigne(i)
    EndIf
  Next
  If n = 0 And Occupe(): Journal("Les lignes en cours ou en attente restent dans la liste."): EndIf
  Boutons()
  MontrerMemoire()
EndProcedure

; --- 1 si f est déjà pris par la liste: la source d'une ligne (même la sienne), ou le fichier à produire d'une autre
; ligne en attente ou en cours ---
Procedure NomPris(f.s, sauf)
  Protected i
  f = LCase(f)
  For i = 0 To NbLignes - 1
    If LCase(Lignes(i)\chemin) = f: ProcedureReturn 1: EndIf
    If i <> sauf And (Lignes(i)\etat = #E_EnFile Or Lignes(i)\etat = #E_EnCours) And LCase(Lignes(i)\sortie) = f
      ProcedureReturn 1
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; --- choisit le fichier que produira la ligne i: le nom de sa source, en .pbsic ou en .png ; pris par la liste: nom_2,
; nom_3... ; sur le disque, selon « Si le fichier existe déjà »: Renommer (nom_2...), Remplacer, ou Passer (renvoie 0).
; Un nom dont le fichier provisoire existe (un autre programme y écrit peut-être) est pris aussi ---
Procedure ReserverNom(i)
  Protected base.s, ext.s, f.s, k = 1, choix = GetGadgetState(#G_Existe)
  base = GetPathPart(Lignes(i)\chemin) + GetFilePart(Lignes(i)\chemin, #PB_FileSystem_NoExtension)
  ext = StringField(".pbsic,.png", Lignes(i)\type, ",")
  f = base + ext
  Lignes(i)\remplacer = 0
  Repeat
    If NomPris(f, i) = 0 And FileSize(f + ".tmp") = -1
      If FileSize(f) = -1: Break: EndIf
      If k = 1 And FileSize(f) >= 0
        If choix = 1: Lignes(i)\remplacer = 1: Break: EndIf
        If choix = 2: Lignes(i)\sortie = f: ProcedureReturn 0: EndIf
      EndIf
    EndIf
    k + 1
    f = base + "_" + Str(k) + ext
  ForEver
  Lignes(i)\sortie = f
  ProcedureReturn 1
EndProcedure

; --- la fin d'un lot: la fenêtre clignote dans la barre des tâches (jusqu'à ce qu'elle passe devant), si elle n'est pas
; devant ---
Procedure Clignoter()
  Protected lib, clignote.ProtoClignote, info.InfoClignote
  If GetForegroundWindow_() = WindowID(#Fenetre): ProcedureReturn: EndIf
  lib = OpenLibrary(#PB_Any, "user32.dll")
  If lib
    clignote = GetFunction(lib, "FlashWindowEx")
    If clignote
      info\cbSize = SizeOf(InfoClignote)
      info\hwnd = WindowID(#Fenetre)
      info\dwFlags = 14                 ; FLASHW_TRAY | FLASHW_TIMERNOFG
      clignote(@info)
    EndIf
    CloseLibrary(lib)
  EndIf
EndProcedure

; --- l'avancement du lot: la barre (en millièmes du lot: chaque fichier compte pareil) et le texte d'état ---
Procedure MontrerLot()
  Protected i, enCours, enFile, pm.q, t.s
  If LotEnCours = 0: ProcedureReturn: EndIf
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours: enCours + 1: pm = pm + Lignes(i)\avance: EndIf
    If Lignes(i)\etat = #E_EnFile: enFile + 1: EndIf
  Next
  If LotTotal < 1: LotTotal = 1: EndIf
  If GetGadgetAttribute(#G_Avance, #PB_ProgressBar_Maximum) <> 1000
    SetGadgetAttribute(#G_Avance, #PB_ProgressBar_Minimum, 0)
    SetGadgetAttribute(#G_Avance, #PB_ProgressBar_Maximum, 1000)
  EndIf
  SetGadgetState(#G_Avance, (LotFinis * 1000 + pm) / LotTotal)
  t = "Lot: " + Str(LotFinis) + " / " + Str(LotTotal) + " fini(s), " + Str(enCours) + " en cours, " + Str(enFile) + " en attente"
  If AttenteMemoire: t + " - le suivant attend assez de mémoire libre": EndIf
  If GetGadgetText(#G_Etat) <> t: SetGadgetText(#G_Etat, t): EndIf
EndProcedure

; --- la fin d'un lot: son bilan dans le journal ---
Procedure FinirLot()
  Protected t.s, b.s
  If LotFaitsC: b + ", " + Str(LotFaitsC) + " image(s) compressée(s): " + Nombre(LotAvant) + " octets -> " + Nombre(LotApres) + " (" + Pourcent(LotApres, LotAvant) + " des fichiers d'origine)": EndIf
  If LotFaitsD: b + ", " + Str(LotFaitsD) + " image(s) refaite(s)": EndIf
  If LotErreurs: b + ", " + Str(LotErreurs) + " erreur(s)": EndIf
  If LotPasses: b + ", " + Str(LotPasses) + " passé(s)": EndIf
  If LotArretes: b + ", " + Str(LotArretes) + " arrêté(s)": EndIf
  t = "Lot fini en " + TexteDuree(ElapsedMilliseconds() - LotT0)
  If b <> "": t + ":" + Mid(b, 2): EndIf
  Journal("")
  Journal(t + ".")
  LotEnCours = 0: AttenteMemoire = 0
  SetGadgetState(#G_Avance, 0)
  SetGadgetText(#G_Etat, "Prêt.")
  Clignoter()
EndProcedure

; --- un message de la copie de la ligne i: « J » une ligne du journal (gardée pour sa fin), « P » l'avancement,
; « W taille nom » son fichier est écrit et à sa place, « F ok taille nom » sa fin ---
Procedure LigneDeTache(i, t.s)
  Protected a.s, b.s, v
  t = RTrim(t, #CR$)
  Select Left(t, 2)
    Case "J "
      Lignes(i)\journal = Lignes(i)\journal + Mid(t, 3) + #LF$
    Case "P "
      v = Val(Mid(t, 3))
      If v <> Lignes(i)\avance
        Lignes(i)\avance = v
        SetGadgetItemText(#G_Liste, i, Str(v / 10) + " %", 5)
      EndIf
    Case "W "
      b = StringField(t, 2, " ")
      Lignes(i)\fini = 1
      Lignes(i)\tailleSortie = Val(b)
      Lignes(i)\sortie = Mid(t, Len("W " + b + " ") + 1)
    Case "F "
      a = StringField(t, 2, " "): b = StringField(t, 3, " ")
      If Val(a) = 1
        Lignes(i)\fini = 1
        Lignes(i)\tailleSortie = Val(b)
        Lignes(i)\sortie = Mid(t, Len("F " + a + " " + b + " ") + 1)
      ElseIf Lignes(i)\fini <> 1
        Lignes(i)\fini = -1
      EndIf
  EndSelect
EndProcedure

; --- la fin de la copie de la ligne i (arretee = 1: « Arrêter »): son résultat dans la liste et dans le bilan du lot,
; ses lignes du journal d'un bloc. Un fichier annoncé « W » est fait: il a été écrit, vérifié et mis à sa place ---
Procedure FinirLigne(i, arretee = 0)
  Protected k, code = -1, n
  If Lignes(i)\prog
    If arretee = 0: code = ProgramExitCode(Lignes(i)\prog): EndIf
    CloseProgram(Lignes(i)\prog)
    Lignes(i)\prog = 0
  EndIf
  If Lignes(i)\hproc: CloseHandle_(Lignes(i)\hproc): Lignes(i)\hproc = 0: EndIf
  If arretee And Lignes(i)\fini <> 1           ; (arrêtée après avoir mis son fichier en place: il est fait)
    Lignes(i)\etat = #E_Arrete
    LotArretes + 1
    Lignes(i)\journal = Lignes(i)\journal + "«" + GetFilePart(Lignes(i)\chemin) + "»: arrêté, rien d'écrit." + #LF$
  ElseIf Lignes(i)\fini = 1
    Lignes(i)\etat = #E_Fait
    If Lignes(i)\type = 1
      LotFaitsC + 1
      LotAvant = LotAvant + Lignes(i)\taille
      LotApres = LotApres + Lignes(i)\tailleSortie
    Else
      LotFaitsD + 1
    EndIf
  Else
    Lignes(i)\etat = #E_Erreur
    LotErreurs + 1
    If Lignes(i)\fini = 0
      Lignes(i)\journal = Lignes(i)\journal + "ERREUR: «" + GetFilePart(Lignes(i)\chemin) + "»: la copie du programme qui le faisait s'est arrêtée sans finir (code " + Str(code) + ")." + #LF$
    EndIf
  EndIf
  If Lignes(i)\etat <> #E_Fait And Lignes(i)\sortie <> ""
    DeleteFile(Lignes(i)\sortie + ".tmp")           ; rien de provisoire ne reste
  EndIf
  LotFinis + 1
  Journal("")
  If FindString(Lignes(i)\journal, "«" + GetFilePart(Lignes(i)\chemin) + "»") = 0   ; (un message sans le nom du fichier)
    Journal("«" + GetFilePart(Lignes(i)\chemin) + "»:")
  EndIf
  n = CountString(Lignes(i)\journal, #LF$)
  For k = 1 To n
    Journal(StringField(Lignes(i)\journal, k, #LF$))
  Next
  Lignes(i)\journal = ""
  MajLigne(i)
  Boutons()
EndProcedure

; --- lance une copie de ce programme sur la ligne i (invisible ; elle se met elle-même en priorité basse) ---
Procedure LancerLigne(i)
  Protected exe.s = ProgramFilename(), p.s, q.s = Chr(34)
  p = "/tache " + Str(Lignes(i)\type) + " " + q + Lignes(i)\chemin + q + " " + q + Lignes(i)\sortie + q + " " + Str(Lignes(i)\niveau) + " " + Str(Lignes(i)\apercu) + " " + Str(Lignes(i)\qualite) + " " + Str(Lignes(i)\remplacer)
  Lignes(i)\journal = "": Lignes(i)\fini = 0: Lignes(i)\avance = 0: Lignes(i)\memVue = 0: Lignes(i)\hproc = 0
  Lignes(i)\prog = RunProgram(exe, p, GetPathPart(exe), #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)
  If Lignes(i)\prog = 0
    Lignes(i)\etat = #E_Erreur
    LotErreurs + 1: LotFinis + 1
    Journal("«" + GetFilePart(Lignes(i)\chemin) + "»: impossible de lancer une copie de ce programme.")
    MajLigne(i)
    ProcedureReturn 0
  EndIf
  Lignes(i)\hproc = OpenProcess_(#ProcessusAcces, 0, ProgramID(Lignes(i)\prog))
  Lignes(i)\etat = #E_EnCours
  MajLigne(i)
  ProcedureReturn 1
EndProcedure

; --- lance les fichiers en attente, dans l'ordre de la liste (celui du tri), tant que « Fichiers à la fois » le permet. Garde-fou de
; la mémoire: celle du suivant, plus ce que les copies en cours n'ont pas encore pris (leur estimation moins ce qu'elles
; ont déjà), plus #MargeMemoire, doit tenir dans la mémoire libre ; sinon il attend qu'une copie finisse (s'il est seul,
; il part quand même: il dira s'il manque de mémoire) ---
Procedure Ordonner()
  Protected i, k, n, besoin.q
  AttenteMemoire = 0
  Repeat
    i = -1
    For k = 0 To NbLignes - 1
      If Lignes(k)\etat = #E_EnFile: i = k: Break: EndIf
    Next
    If i < 0: Break: EndIf
    n = NbEnCours()
    If n >= LimiteALaFois(Lignes(i)\type): Break: EndIf
    If n > 0
      besoin = Lignes(i)\memoire + #MargeMemoire
      For k = 0 To NbLignes - 1
        If Lignes(k)\etat = #E_EnCours And Lignes(k)\memoire > Lignes(k)\memVue
          besoin = besoin + Lignes(k)\memoire - Lignes(k)\memVue
        EndIf
      Next
      If besoin > MemoryStatus(#PB_System_FreePhysical): AttenteMemoire = 1: Break: EndIf
    EndIf
    LancerLigne(i)
  ForEver
EndProcedure

; --- suit les copies en cours: leurs messages, et leur fin ---
Procedure SuivreTaches()
  Protected i
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours And Lignes(i)\prog
      While AvailableProgramOutput(Lignes(i)\prog) > 0
        LigneDeTache(i, ReadProgramString(Lignes(i)\prog))
      Wend
      If ProgramRunning(Lignes(i)\prog) = 0
        FinirLigne(i)
      EndIf
    EndIf
  Next
EndProcedure

; --- la mémoire prise par chaque copie en cours (tout ce qu'elle a alloué) ---
Procedure MesurerMemoire()
  Protected i, cm.CompteursMemoire
  If MemoireProcessus = 0: ProcedureReturn: EndIf
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours And Lignes(i)\hproc
      cm\cb = SizeOf(CompteursMemoire)
      If MemoireProcessus(Lignes(i)\hproc, @cm, SizeOf(CompteursMemoire))
        Lignes(i)\memVue = cm\reservee
      EndIf
    EndIf
  Next
EndProcedure

; --- « Compresser » (type 1) ou « Décompresser » (2): toutes les lignes de ce type qui restent à faire (pas « fait »),
; ou (choisies = 1, menu de la liste) les lignes choisies de ce type, même « fait ». Les réglages sont pris maintenant,
; les noms réservés, puis elles attendent leur tour. Pendant un lot, elles le rejoignent ---
Procedure LancerLot(type, choisies = 0)
  Protected i, n, passes, niveau, avecApercu, qualite, t.s
  niveau = Bool(GetGadgetState(#G_Moyen))
  avecApercu = Bool(GetGadgetState(#G_AvecApercu))
  qualite = GetGadgetState(#G_Qualite)
  If LotEnCours = 0
    LotEnCours = 1: LotT0 = ElapsedMilliseconds()
    LotTotal = 0: LotFinis = 0: LotFaitsC = 0: LotFaitsD = 0: LotErreurs = 0: LotPasses = 0: LotArretes = 0
    LotAvant = 0: LotApres = 0
  EndIf
  For i = 0 To NbLignes - 1
    If Lignes(i)\type = type And Lignes(i)\etat <> #E_EnCours And Lignes(i)\etat <> #E_EnFile
      If (choisies = 0 And Lignes(i)\etat <> #E_Fait) Or (choisies = 1 And Choisie(i))
        Lignes(i)\niveau = niveau: Lignes(i)\apercu = avecApercu: Lignes(i)\qualite = qualite
        Lignes(i)\tailleSortie = 0
        LotTotal + 1
        If ReserverNom(i)
          Lignes(i)\etat = #E_EnFile
          n + 1
        Else
          Lignes(i)\etat = #E_Passe
          LotPasses + 1: LotFinis + 1: passes + 1
          Journal("«" + GetFilePart(Lignes(i)\chemin) + "»: passé, «" + GetFilePart(Lignes(i)\sortie) + "» existe déjà.")
        EndIf
        MajLigne(i)
      EndIf
    EndIf
  Next
  If n + passes = 0
    If LotTotal = 0: LotEnCours = 0: EndIf
    Journal("Rien à " + StringField("compresser,décompresser", type, ",") + ".")
  ElseIf n > 0
    t = Str(n) + " fichier(s) à " + StringField("compresser,décompresser", type, ",")
    If type = 1
      t + " (niveau " + StringField("Rapide,Moyen", niveau + 1, ",")
      If avecApercu: t + ", avec un aperçu de qualité " + Str(qualite): Else: t + ", sans aperçu": EndIf
      t + ")"
    EndIf
    t + ", " + Str(LimiteALaFois(type)) + " à la fois"
    If GetGadgetState(#G_ALaFois) < 1: t + " (Auto)": EndIf
    Journal("")
    Journal(t + ", en priorité basse.")
  EndIf
  Ordonner()
  Boutons()
  MontrerMemoire()
EndProcedure

; --- « Arrêter »: les copies en cours sont arrêtées tout de suite (rien d'écrit, un fichier qui existait n'est pas
; touché), les lignes en attente redeviennent « à faire » ---
Procedure ArreterLot()
  Protected i, a, b
  For i = 0 To NbLignes - 1
    If Lignes(i)\etat = #E_EnCours
      If Lignes(i)\prog: KillProgram(Lignes(i)\prog): EndIf
      If Lignes(i)\hproc: WaitForSingleObject_(Lignes(i)\hproc, 5000): EndIf   ; (son fichier provisoire est fermé)
      If Lignes(i)\prog
        While AvailableProgramOutput(Lignes(i)\prog) > 0
          LigneDeTache(i, ReadProgramString(Lignes(i)\prog))
        Wend
      EndIf
      FinirLigne(i, 1)
      a + 1
    ElseIf Lignes(i)\etat = #E_EnFile
      Lignes(i)\etat = #E_Pret
      Lignes(i)\sortie = ""
      LotTotal = LotTotal - 1
      MajLigne(i)
      b + 1
    EndIf
  Next
  If a + b > 0
    Journal("")
    Journal("Arrêté: " + Str(a) + " fichier(s) en cours abandonné(s), " + Str(b) + " pas lancé(s) (ils restent à faire).")
  EndIf
  Boutons()
EndProcedure

; --- montre le fichier produit par la ligne i (son aperçu pour un .pbsic) ---
Procedure VoirProduit(i)
  If i < 0 Or i >= NbLignes: ProcedureReturn: EndIf
  If Lignes(i)\etat = #E_Fait And FileSize(Lignes(i)\sortie) >= 0
    Charger(Lignes(i)\sortie)
    LigneMontree = -1                 ; (un clic sur la ligne remontrera sa source)
  EndIf
EndProcedure

; --- ouvre dans l'Explorateur le dossier de la ligne i, son fichier produit (sinon sa source) choisi ---
Procedure OuvrirDossier(i)
  Protected f.s
  If i < 0 Or i >= NbLignes: ProcedureReturn: EndIf
  f = Lignes(i)\chemin
  If Lignes(i)\etat = #E_Fait And FileSize(Lignes(i)\sortie) >= 0: f = Lignes(i)\sortie: EndIf
  RunProgram("explorer.exe", "/select," + Chr(34) + f + Chr(34), "")
EndProcedure

; --- le menu du clic droit sur la liste ---
Procedure MenuDeLaListe()
  Protected i, c, d, retirables, cur = LigneActive(), fait
  For i = 0 To NbLignes - 1
    If Choisie(i)
      If Lignes(i)\etat <> #E_EnCours And Lignes(i)\etat <> #E_EnFile
        retirables + 1
        If Lignes(i)\type = 1: c + 1: Else: d + 1: EndIf
      EndIf
    EndIf
  Next
  If cur >= 0 And cur < NbLignes
    fait = Bool(Lignes(cur)\etat = #E_Fait And FileSize(Lignes(cur)\sortie) >= 0)
  EndIf
  DisableMenuItem(#Menu_Liste, #M_CompresserChoisies, Bool(c = 0))
  DisableMenuItem(#Menu_Liste, #M_DecompresserChoisies, Bool(d = 0))
  DisableMenuItem(#Menu_Liste, #M_Voir, 1 - fait)
  DisableMenuItem(#Menu_Liste, #M_Dossier, Bool(cur < 0))
  DisableMenuItem(#Menu_Liste, #M_RetirerLigne, Bool(retirables = 0))
  DisplayPopupMenu(#Menu_Liste, WindowID(#Fenetre))
EndProcedure

; --- les réglages gardés d'un lancement à l'autre (« Fichiers à la fois », « Si le fichier existe déjà », le tri), dans le
; dossier de ce programme (%LOCALAPPDATA%\PB-SuperImageCompressor\Reglages.ini) ---
Procedure LireReglages()
  Protected a, e
  If OpenPreferences(DossierMiniatures() + "Reglages.ini")
    a = ReadPreferenceLong("FichiersALaFois", 0)
    e = ReadPreferenceLong("SiLeFichierExiste", 0)
    TriColonne = ReadPreferenceLong("TriColonne", -1)
    TriSens = ReadPreferenceLong("TriSens", 1)
    ClosePreferences()
  EndIf
  If TriColonne < -1 Or TriColonne > 6: TriColonne = -1: EndIf
  If TriSens <> -1: TriSens = 1: EndIf
  If a < 0 Or a > #ALaFoisMax: a = 0: EndIf
  If e < 0 Or e > 2: e = 0: EndIf
  SetGadgetState(#G_ALaFois, a)
  SetGadgetState(#G_Existe, e)
EndProcedure

Procedure EcrireReglages()
  If FileSize(DossierMiniatures()) <> -2: CreateDirectory(DossierMiniatures()): EndIf
  If CreatePreferences(DossierMiniatures() + "Reglages.ini")
    WritePreferenceLong("FichiersALaFois", GetGadgetState(#G_ALaFois))
    WritePreferenceLong("SiLeFichierExiste", GetGadgetState(#G_Existe))
    WritePreferenceLong("TriColonne", TriColonne)
    WritePreferenceLong("TriSens", TriSens)
    ClosePreferences()
  EndIf
EndProcedure

; --- un clic sur le titre de la colonne c: trie par elle (la même encore: dans l'autre sens) ; gardé dans les réglages ---
Procedure TrierListe(c)
  If c < 0 Or c > 6: ProcedureReturn: EndIf
  If c = TriColonne
    TriSens = -TriSens
  Else
    TriColonne = c: TriSens = 1
  EndIf
  AppliquerTri()
  MontrerFlecheTri()
  EcrireReglages()
EndProcedure

; --- les messages de Windows à la fenêtre: un clic sur le titre d'une colonne de la liste (LVN_COLUMNCLICK) devient
; l'événement #Evt_Tri, avec la colonne (NMHDR: hwndFrom (0), code (16) ; NMLISTVIEW: iSubItem (28) ; en x64) ---
Procedure RappelFenetre(hwnd, message, wParam, lParam)
  If message = #WM_NOTIFY And lParam
    If PeekI(lParam) = GadgetID(#G_Liste) And PeekL(lParam + 16) = -108
      PostEvent(#Evt_Tri, #Fenetre, #G_Liste, 0, PeekL(lParam + 28))
    EndIf
  EndIf
  ProcedureReturn #PB_ProcessPureBasicEvents
EndProcedure

; --- une copie de ce programme, lancée par lui avec « /tache type entrée sortie niveau aperçu qualité remplacer »
; (type: 1 compresser, 2 décompresser ; sortie: le nom choisi par le programme ; remplacer: 1 pour « Remplacer »).
; Sa fenêtre reste invisible. Elle fait UN fichier, exactement comme un fichier seul (le même code): elle le charge, le
; compresse ou le décompresse, envoie au programme son avancement et ses lignes du journal, écrit le fichier sous un nom
; provisoire et le met à sa place, envoie sa fin (« F ok taille nom ») et se termine (code 0: fichier écrit) ---
Procedure ExecuterTache()
  Protected type = Val(ProgramParameter(1)), f.s = ProgramParameter(2), ok, pm, avant = -10, code
  SortieImposee = ProgramParameter(3)
  SetGadgetState(#G_Moyen, Bool(Val(ProgramParameter(4)) = 1))
  SetGadgetState(#G_Rapide, Bool(Val(ProgramParameter(4)) <> 1))
  SetGadgetState(#G_AvecApercu, Bool(Val(ProgramParameter(5)) = 1))
  SetGadgetState(#G_Qualite, Val(ProgramParameter(6)))
  RemplacerImpose = Bool(Val(ProgramParameter(7)) = 1)
  If Charger(f)
    If TypeCharge = 1 And type = 1
      ok = LancerCompression()
    ElseIf TypeCharge = 2 And type = 2
      ok = LancerDecompression()
    Else
      Journal("«" + GetFilePart(f) + "» n'est plus " + StringField("une image,un fichier .pbsic", type, ",") + ".")
    EndIf
  EndIf
  If ok
    VersParent("P 0")
    Repeat
      WaitWindowEvent(50)               ; (la fenêtre invisible répond quand même à Windows)
      If IsThread(Fil) = 0: Break: EndIf
      If Tache = #Tache_Compresser
        pm = (AvanceC + AvanceV) * 1000 / (2 * ImgH)
      Else
        pm = AvanceV * 1000 / ImgH
      EndIf
      If pm / 10 <> avant / 10: VersParent("P " + Str(pm)): avant = pm: EndIf   ; (un message par pour cent)
    ForEver
    If Tache = #Tache_Compresser: FinirCompression(): Else: FinirDecompression(): EndIf
    Tache = #Tache_Aucune
  EndIf
  OublierFichier()
  VersParent("F " + Str(TacheOK) + " " + Str(TailleFinale) + " " + SortieFinale)
  code = 1 - TacheOK
  End code
EndProcedure

; ------------------------------------------------------------------------------------------------------------------
; Le programme
; ------------------------------------------------------------------------------------------------------------------

Define ev, f.s, i, liste.s, drapeaux, quitter, mesure.q

PreparerCRC()
CoInitialize_(0)                     ; COM, pour demander à Windows la miniature d'un fichier

; une copie lancée par le programme pour faire un fichier: invisible, en priorité basse, elle parle par sa sortie standard
If CountProgramParameters() >= 8 And ProgramParameter(0) = "/tache"
  ModeTache = 1
  SortieStd = GetStdHandle_(-11)    ; STD_OUTPUT_HANDLE
  SetPriorityClass_(GetCurrentProcess_(), $4000)   ; BELOW_NORMAL_PRIORITY_CLASS
EndIf

drapeaux = #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_ScreenCentered
If ModeTache: drapeaux | #PB_Window_Invisible: EndIf
If OpenWindow(#Fenetre, 0, 0, 1610, 878, NomProgramme + " - compresseur d'images sans perte (.pbsic)", drapeaux) = 0
  If ModeTache: VersParent("J Impossible d'ouvrir la fenêtre (invisible) de la copie."): VersParent("F 0 0 "): EndIf
  End 1
EndIf
TextGadget(#G_Aide, 10, 10, 1590, 20, "Ajoute (ou glisse ici) des images et des fichiers .pbsic, ou des dossiers ; « Compresser » fait toutes les images qui restent, « Décompresser » tous les .pbsic (le clic droit: seulement les lignes choisies). Un clic sur une ligne montre son image.")
ButtonGadget(#G_Ajouter, 10, 38, 110, 30, "Ajouter...")
GadgetToolTip(#G_Ajouter, "Ajoute des images à compresser et des fichiers .pbsic à décompresser (plusieurs d'un coup) ; tu peux aussi glisser des fichiers ou des dossiers dans la fenêtre (sous-dossiers compris)")
ButtonGadget(#G_Retirer, 125, 38, 90, 30, "Retirer")
GadgetToolTip(#G_Retirer, "Retire de la liste les lignes choisies, sauf celles en cours ou en attente (touche Suppr). Rien n'est effacé du disque")
ButtonGadget(#G_Vider, 220, 38, 80, 30, "Vider")
GadgetToolTip(#G_Vider, "Retire toutes les lignes de la liste, sauf celles en cours ou en attente. Rien n'est effacé du disque")
ButtonGadget(#G_Compresser, 310, 38, 120, 30, "Compresser")
GadgetToolTip(#G_Compresser, "Compresse toutes les images de la liste qui restent à faire (le clic droit: seulement les lignes choisies), chacune dans un .pbsic à côté d'elle, écrit seulement après vérification")
ButtonGadget(#G_Decompresser, 435, 38, 120, 30, "Décompresser")
GadgetToolTip(#G_Decompresser, "Refait les images de tous les .pbsic de la liste qui restent à faire (le clic droit: seulement les lignes choisies) ; empreinte contrôlée, enregistrées en PNG à côté")
ButtonGadget(#G_Arreter, 560, 38, 90, 30, "Arrêter")
GadgetToolTip(#G_Arreter, "Arrête tout: les fichiers en cours sont abandonnés (rien d'écrit, un fichier qui existait n'est pas touché), ceux en attente restent à faire")
ProgressBarGadget(#G_Avance, 660, 42, 940, 22, 0, 100)
FrameGadget(#G_Niveau, 10, 72, 300, 44, "Niveau de compression")
OptionGadget(#G_Rapide, 24, 90, 120, 20, "Rapide")
GadgetToolTip(#G_Rapide, "Le plus rapide (Dofus: environ 12 s chez toi, 1 119 786 octets)")
OptionGadget(#G_Moyen, 150, 90, 150, 20, "Moyen")
GadgetToolTip(#G_Moyen, "Environ 2,5 % plus petit, environ 2 fois plus long (Dofus: environ 24 s chez toi, 1 090 578 octets)")
SetGadgetState(#G_Rapide, 1)
FrameGadget(#G_Plusieurs, 320, 72, 1280, 44, "Plusieurs fichiers")
TextGadget(#G_TexteALaFois, 334, 92, 108, 20, "Fichiers à la fois:")
ComboBoxGadget(#G_ALaFois, 444, 88, 70, 24)
AddGadgetItem(#G_ALaFois, -1, "Auto")
For i = 1 To #ALaFoisMax
  AddGadgetItem(#G_ALaFois, -1, Str(i))
Next
SetGadgetState(#G_ALaFois, 0)
GadgetToolTip(#G_ALaFois, "Combien de fichiers traiter en même temps. Auto: selon les cœurs du PC. Se change pendant le travail (pour les fichiers suivants). Les fichiers tournent en priorité basse: tes autres programmes passent d'abord")
TextGadget(#G_TexteExiste, 530, 92, 150, 20, "Si le fichier existe déjà:")
ComboBoxGadget(#G_Existe, 682, 88, 110, 24)
AddGadgetItem(#G_Existe, -1, "Renommer")
AddGadgetItem(#G_Existe, -1, "Remplacer")
AddGadgetItem(#G_Existe, -1, "Passer")
SetGadgetState(#G_Existe, 0)
GadgetToolTip(#G_Existe, "Si le .pbsic (ou le .png) à écrire existe déjà. Renommer: nom_2, nom_3... Remplacer: l'ancien n'est remplacé qu'une fois le nouveau écrit et vérifié. Passer: le fichier n'est pas traité. Un fichier de la liste n'est jamais remplacé")
TextGadget(#G_Memoire, 806, 92, 786, 20, "")
GadgetToolTip(#G_Memoire, "La mémoire du travail: au pire (les fichiers les plus gourmands qui restent, ensemble), ou pendant le travail celle vraiment prise. Un fichier n'est lancé que s'il reste assez de mémoire libre")
CheckBoxGadget(#G_AvecApercu, 10, 126, 280, 24, "Inclure un aperçu (pour ce programme)")
SetGadgetState(#G_AvecApercu, #PB_Checkbox_Unchecked)   ; décochée au départ: l'Explorateur et ce programme ont la miniature de Windows
GadgetToolTip(#G_AvecApercu, "Ajoute au fichier une petite image (environ 3 Ko), que ce programme montre dès qu'il ouvre le fichier, avant de le décompresser")
TextGadget(#G_TexteQualite, 300, 130, 70, 20, "")
TrackBarGadget(#G_Qualite, 370, 126, 240, 26, 1, 100)
SetGadgetState(#G_Qualite, #QualiteApercu)
GadgetToolTip(#G_Qualite, "Qualité de l'aperçu: plus haut, plus net mais plus gros. Le cadre le montre, pour l'image affichée, tel que ce programme le montrera")
TextGadget(#G_InfoApercu, 620, 130, 980, 20, "")
ButtonGadget(#G_Lier, 10, 156, 300, 26, "Lier les .pbsic à ce programme")
GadgetToolTip(#G_Lier, "Pour ton compte Windows: un double-clic sur un .pbsic l'ouvre dans ce programme, et l'Explorateur montre leurs miniatures (sans rien ajouter au fichier)")
ButtonGadget(#G_Delier, 320, 156, 120, 26, "Les délier")
GadgetToolTip(#G_Delier, "Plus de double-clic ni de miniatures (à faire avant de remplacer PBSIC_Miniatures.dll)")
TextGadget(#G_Etat, 450, 160, 1150, 20, "Prêt.")
ListIconGadget(#G_Liste, 10, 188, 600, #ApercuH + 4, "Fichier", 150, #PB_ListIcon_MultiSelect | #PB_ListIcon_FullRowSelect | #PB_ListIcon_GridLines | #PB_ListIcon_AlwaysShowSelection)
AddGadgetColumn(#G_Liste, 1, "Taille", 62)
AddGadgetColumn(#G_Liste, 2, "Après", 62)
AddGadgetColumn(#G_Liste, 3, "Gain", 54)
AddGadgetColumn(#G_Liste, 4, "Mémoire", 60)
AddGadgetColumn(#G_Liste, 5, "État", 80)
AddGadgetColumn(#G_Liste, 6, "Produit", 104)
GadgetToolTip(#G_Liste, "Clic sur le titre d'une colonne: trier (encore un clic: dans l'autre sens ; l'ordre de la liste est l'ordre de traitement). Clic: voir l'image ; double-clic: voir le fichier produit ; clic droit: faire les lignes choisies, ouvrir le dossier... ; Ctrl+A: tout choisir ; Suppr: retirer")
ImageGadget(#G_Apercu, 620, 188, #ApercuL + 4, #ApercuH + 4, 0, #PB_Image_Border)
ListViewGadget(#G_Journal, 10, 712, 1590, 156)

If ModeTache: ExecuterTache(): EndIf   ; une copie: elle fait son fichier et se termine (ne revient pas)

EnableWindowDrop(#Fenetre, #PB_Drop_Files, #PB_Drag_Copy)
If CreatePopupMenu(#Menu_Liste)
  MenuItem(#M_CompresserChoisies, "Compresser les lignes choisies")
  MenuItem(#M_DecompresserChoisies, "Décompresser les lignes choisies")
  MenuBar()
  MenuItem(#M_Voir, "Voir le fichier produit")
  MenuItem(#M_Dossier, "Ouvrir son dossier")
  MenuBar()
  MenuItem(#M_RetirerLigne, "Retirer de la liste")
EndIf
AddKeyboardShortcut(#Fenetre, #PB_Shortcut_Delete, #M_Retirer)
AddKeyboardShortcut(#Fenetre, #PB_Shortcut_Control | #PB_Shortcut_A, #M_ToutChoisir)
i = OpenLibrary(#PB_Any, "kernel32.dll")    ; la mémoire prise par une copie (Windows 7 et plus ; sinon psapi.dll)
If i: MemoireProcessus = GetFunction(i, "K32GetProcessMemoryInfo"): EndIf
If MemoireProcessus = 0
  i = OpenLibrary(#PB_Any, "psapi.dll")
  If i: MemoireProcessus = GetFunction(i, "GetProcessMemoryInfo"): EndIf
EndIf
LireReglages()
MontrerFlecheTri()
SetWindowCallback(@RappelFenetre(), #Fenetre)   ; un clic sur le titre d'une colonne: le tri
MontrerQualite(0)
Boutons()
MontrerMemoire()

Journal(NomProgramme + " - compresseur d'images sans perte (fichiers .pbsic), avec le codeur Rapide V4.")
Journal("Ce PC: " + Str(CountCPUs(#PB_System_ProcessCPUs)) + " cœurs logiques, " + TexteMemoire(MemoryStatus(#PB_System_TotalPhysical)) + " de mémoire. Ce programme relit les fichiers de ses versions 4.0 à " + #Version + " (niveaux « Rapide » et « Moyen »), et ceux du même codeur faits par PB-SuperImageCompressor Expérimental (« Très rapide » et « Rapide », sans perte).")
Journal("Plusieurs fichiers à la fois: chacun est fait par une copie invisible de ce programme, en priorité basse ; « Fichiers à la fois » en Auto: " + Str(AutoALaFois(1)) + " en compression, " + Str(AutoALaFois(2)) + " en décompression sur ce PC.")
Journal("« Inclure un aperçu »: une petite image ajoutée au fichier (environ 0,3 % à la qualité 15), que ce programme montre dès l'ouverture.")
Journal("Miniatures dans l'Explorateur (« Lier les .pbsic à ce programme »): la DLL décompresse le fichier une fois, Windows garde la miniature dans son cache ; rien d'ajouté au fichier.")
CompilerIf #ModeTaux = 0
  Journal("Mode (#ModeTaux = 0): fichiers toujours décompressés sur 3 cœurs.")
CompilerEndIf
CompilerIf #ModeTaux = 1
  Journal("Mode «taux maxi» (#ModeTaux = 1): fichiers un peu plus petits, mais décompressés sur un seul cœur.")
CompilerEndIf
CompilerIf #ModeTaux = 2
  Journal("Mode automatique: fichiers décompressés sur 3 cœurs, sauf les images où le mode «taux maxi» (un seul cœur) gagne assez.")
CompilerEndIf
CompilerIf #PB_Compiler_Debugger
  Journal("ATTENTION: le débogueur est actif, la compression sera très lente.")
  Journal("Pour la vraie vitesse: désactive le débogueur (ou crée un exécutable).")
CompilerEndIf
CompilerIf Defined(PB_Compiler_Optimizer, #PB_Constant)
  CompilerIf #PB_Compiler_Optimizer = 0
    Journal("ATTENTION: «Optimiser le code généré» n'est pas coché: la compression sera plusieurs fois plus lente.")
  CompilerEndIf
CompilerEndIf

NettoyerMiniatures()                 ; les miniatures déposées oubliées
VerifierLien()                       ; les .pbsic liés à un programme ou une DLL qui n'existe plus: liés à ceux-ci

; les fichiers donnés au lancement (double-clic sur un .pbsic lié à ce programme, fichiers glissés sur son icône): dans
; la liste, le premier affiché
If CountProgramParameters() > 0
  liste = ""
  For i = 0 To CountProgramParameters() - 1
    liste + ProgramParameter(i) + Chr(10)
  Next
  AjouterChemins(liste)
EndIf

Repeat
  ev = WaitWindowEvent(50)
  Select ev
    Case #PB_Event_WindowDrop
      AjouterChemins(EventDropFiles())
    Case #Evt_Tri
      TrierListe(EventData())
    Case #PB_Event_Menu
      Select EventMenu()
        Case #M_Retirer, #M_RetirerLigne
          Retirer(0)
        Case #M_ToutChoisir
          For i = 0 To NbLignes - 1
            SetGadgetItemState(#G_Liste, i, #PB_ListIcon_Selected)
          Next
          Boutons()
        Case #M_CompresserChoisies
          LancerLot(1, 1)
        Case #M_DecompresserChoisies
          LancerLot(2, 1)
        Case #M_Voir
          VoirProduit(LigneActive())
        Case #M_Dossier
          OuvrirDossier(LigneActive())
      EndSelect
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #G_Ajouter
          f = OpenFileRequester("Images à compresser, ou fichiers .pbsic à décompresser (plusieurs: Ctrl ou Maj)", "", "Images et fichiers .pbsic|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.tga;*.tif;*.tiff;*.pbsic|Images|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.tga;*.tif;*.tiff|Fichiers .pbsic|*.pbsic|Tous les fichiers|*.*", 0, #PB_Requester_MultiSelection)
          liste = ""
          While f <> ""
            liste + f + Chr(10)
            f = NextSelectedFilename()
          Wend
          If liste <> "": AjouterChemins(liste): EndIf
        Case #G_Retirer
          Retirer(0)
        Case #G_Vider
          Retirer(1)
        Case #G_Compresser
          LancerLot(1)
        Case #G_Decompresser
          LancerLot(2)
        Case #G_Arreter
          ArreterLot()
        Case #G_AvecApercu
          MontrerQualite(1)
          Boutons()
        Case #G_Qualite
          MontrerQualite(1)
        Case #G_Lier
          LierFichiers()
        Case #G_Delier
          DelierFichiers()
        Case #G_ALaFois, #G_Existe
          EcrireReglages()
          MontrerMemoire()
        Case #G_Liste
          Select EventType()
            Case #PB_EventType_Change, #PB_EventType_LeftClick
              i = LigneActive()
              If i >= 0 And i <> LigneMontree
                If Choisie(i): MontrerLigne(i): EndIf
              EndIf
            Case #PB_EventType_LeftDoubleClick
              VoirProduit(LigneActive())
            Case #PB_EventType_RightClick
              MenuDeLaListe()
          EndSelect
          Boutons()
      EndSelect
    Case #PB_Event_CloseWindow
      If Occupe() = 0
        quitter = 1
      ElseIf MessageRequester(NomProgramme, "Des fichiers sont en cours ou en attente. Tout arrêter et quitter ?" + #LF$ + "(rien n'est écrit pour les fichiers en cours)", #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) = #PB_MessageRequester_Yes
        ArreterLot()
        quitter = 1
      EndIf
  EndSelect
  ; le lot: les messages des copies, leur fin, les suivants à lancer, l'avancement
  If LotEnCours
    SuivreTaches()
    Ordonner()
    If Occupe() = 0
      FinirLot()
      Boutons()
    Else
      MontrerLot()
    EndIf
  EndIf
  ; la mémoire (deux fois par seconde)
  If ElapsedMilliseconds() - mesure >= 500
    mesure = ElapsedMilliseconds()
    MesurerMemoire()
    MontrerMemoire()
  EndIf
Until quitter

End

; IDE Options = PureBasic 6.41 (Windows - x64)
; CursorPosition = 5033
; Folding = -------------------
; Optimizer
; EnableThread
; EnableXP
; EnableUser
; DPIAware
; EnableOnError
; Executable = PB-SuperImageCompressor.exe
; DisableDebugger
; Compiler = PureBasic 6.41 - C Backend (Windows - x64)
; EnableCompileCount = 8
; EnableBuildCount = 2
; EnableExeConstant