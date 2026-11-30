; PB-SuperImageCompressor — bêta 10.9.1 (22 novembre 2026)
; Compresse une image, sans perte ou quasi sans perte, dans un fichier .pbsic, puis la refait en PNG, BMP ou JPEG.
;
; À compiler avec PureBasic 6.41 (ou plus récent), Windows x64, dans les options du compilateur :
;   - Compilateur : C (obligatoire : les deux codeurs sont écrits en lignes « ! ») ;
;   - « Créer un exécutable threadsafe » coché (le travail se fait dans un fil, la fenêtre reste vivante) ;
;   - « Optimiser le code généré » coché (sinon les codeurs sont beaucoup plus lents).
; Les fichiers ImageCM12.pbi, ImageCM13.pbi, JpegCM2.pbi, JpegCM3.pbi, JpegCM4.pbi, Previsualisation.pbi, ClaudeImg2.pbi,
; ClaudeImg2C.pbi, Recherche.pbi, ImageOrigine.pbi et (bêta 10.1) VoixQ.pbi doivent être dans le même dossier que ce
; fichier.
; (bêta 10.1) Le Quatuor (case « 4e voix », avec « ClaudeImg2 aussi ») : le Trio + une 4e voix (VoixQ.pbi : le codeur
; d'essai de la plante, qui devine chaque couleur par des moindres carrés refaits à chaque pixel) sur son propre fil,
; et un nouvel étage final dans notre codeur (ImageCM13.pbi, appel 13) qui mêle les quatre avis. Fichier : codeur 31,
; version 11 du format ; le flux du Trio commence par 2 au lieu de 1, suivi de l'empreinte (4 octets) de la façon de
; compter de la voix et de l'étage final (nombres à virgule) : un programme qui compte autrement refuse le fichier
; (#ErrCompte) au lieu de sortir une image fausse. Sans la case : exactement les fichiers de la 10.0.
; (bêta 10.2) La 4e voix du Quatuor se partage entre plusieurs cœurs : son fil et des fils d'aide (VoixQ.pbi, appels 4,
; 5 et 6 ; FilsVoix) font ensemble le gros travail de chaque couleur, et ses sommes se font 4 nombres à la fois (AVX2).
; Mêmes calculs, mêmes fichiers que la 10.1, quel que soit le nombre de fils (la 10.2 relit les fichiers du Quatuor de
; la 10.1 et inversement, même empreinte). Seul ce qui touche au Quatuor change.
; (bêta 10.3) La 4e voix encore plus rapide (VoixQ.pbi seulement) : 2,3 fois la vitesse de la 10.1 sur un seul cœur, et
; moins de travail pour son propre fil ; toujours les mêmes calculs et les mêmes fichiers que la 10.1.
; (bêta 10.4) La 4e voix encore un peu plus rapide, surtout en compression (VoixQ.pbi) ; et les messages de fin du Trio
; et du Quatuor disent, en compression comme en décompression, combien de temps ClaudeImg2 (mesuré par
; ClaudeImg2C.pbi) et la 4e voix ont attendu notre codeur : celui qui attend le moins est celui qui freine les autres.
; Toujours les mêmes calculs et les mêmes fichiers que la 10.1.
; (bêta 10.5) ClaudeImg2 (ClaudeImg2C.pbi) range lui aussi ses grosses tables (plusieurs Go dans le Trio) en grandes
; pages de 2 Mo, avec le même droit « Verrouiller les pages en mémoire » que notre codeur depuis la bêta 8.6 ; sans ce
; droit, comme avant. Mesuré dans l'atelier : relecture du Trio 13 à 25 % plus rapide. Mêmes fichiers.
; (bêta 10.6) Chez David, la 10.5 n'a rien gagné : à la relecture, ClaudeImg2 attend notre codeur un tiers du temps.
; La 10.6 mesure le reste (combien notre codeur attend ClaudeImg2 et la voix, combien ClaudeImg2 attend ses propres
; fils, les attentes de plus de 0,6 ms) et le dit à la fin du Trio et du Quatuor. Rien d'autre ne change. Mêmes
; fichiers.
; (bêta 10.7) Mesure de David en 10.6 : notre codeur attend ClaudeImg2 48 % du temps et ClaudeImg2 l'attend 33 % : le
; temps se perd dans les passages de main. À la décompression d'un Trio ou d'un Quatuor, quand chaque fil a son
; processeur logique, les fils attendent activement plus longtemps (environ 77 µs) avant de rendre la main à Windows.
; Mêmes fichiers.
; (bêta 10.8) Mesure de David en 10.7 : 1 min 08 s ; ClaudeImg2 passe 24 % de son temps dans environ 2 300 attentes de plus
; de 0,6 ms (une toutes les 30 ms environ) : notre codeur s'arrête. La 10.8 mesure ces arrêts et ce que notre codeur
; attendait alors ; son fil des moindres carrés attend aussi activement (essai). Mêmes fichiers.
; (bêta 10.9) Le Quatuor compte autrement (« façon 1 », flux du Trio version 3) : l'étage final a 9 mélangeurs au lieu
; de 4 et apprend un peu plus vite au début ; la 4e voix prend des réglages refaits sur de vraies images (ceux d'avant
; venaient de la plante 80 x 71). Les fichiers du Quatuor de la 10.1 à la 10.8 (version 2) se relisent comme avant.
; (bêta 10.9.1) Essai sur le temps de la décompression du Trio et du Quatuor (mêmes fichiers) : le fil principal de notre
; codeur n'est plus placé sur le processeur logique 0 (le cœur de celui-ci passe en dernier) ; quand chaque fil a son
; processeur, les fils principaux de notre codeur et de ClaudeImg2 et la réserve de notre codeur tournent en priorité
; « au-dessus de la normale » pendant la décompression (Windows ne leur prend plus leur processeur pour un autre fil).
; Fichier en UTF-8 avec BOM, fins de ligne LF.
;
; Format .pbsic, version 1 (petit-boutiste) : 0 «PBSIC» ; 5 version (1) ; 6 codeur (12 = rapide, 13 = maximum) ;
; 7 qualité (0 = sans perte, 1, 2, 4 = ±N) ; 8 options (bit 0 = grande mémoire (fichiers d'avant la bêta 4.6),
; bit 1 = dégradés préservés, bits 2 à 4 = code mémoire du codeur maximum (bêta 4.6)) ;
; 9 canaux (3 = RGB, 4 = RGBA) ; 10 largeur (4 octets) ; 14 hauteur ; 18 CRC32 des pixels refaits (RGB ou RGBA, ligne
; par ligne, de haut en bas) ; 22 taille du flux ; 26 flux du codeur.
; (bêta 4.7) Un flux «duo» du codeur maximum le dit lui-même (son premier octet : version 5 du codeur) : le format du
; fichier ne change pas.
; (bêta 4.9) Codeur c59 : flux de version 6, et 7 en duo (les flux 1 à 5 des bêtas d'avant se relisent toujours).
; (bêta 5.0) Codeur c61 : flux de version 10, et 11 en duo (les flux 1 à 7 des bêtas d'avant se relisent toujours ; les
; versions 8 et 9 n'ont existé que dans l'atelier).
; (bêta 5.3) Codeur 20 : un fichier JPEG rangé tel quel, sans perte, par JpegCM2. 9 canaux (3) ; 10 largeur et 14
; hauteur de l'image (pour l'affichage) ; 18 CRC32 du FICHIER .jpg (pas des pixels) ; 22 taille du flux ; le flux :
; la taille du fichier .jpg (8 octets), puis le flux de JpegCM2 (version 2). La décompression rend le .jpg exact.
; (bêta 6.0) Codeur 21 : pareil, mais le flux est celui de JpegCM3 (version 3). Les fichiers du codeur 20 se relisent
; toujours (par JpegCM2).
; (bêta 6.1) Codeur 22 : pareil, flux de JpegCM4 (version 4), le mode JPEG « maximum » (Maximum + Extrême cochés).
; (bêta 5.4) Qualité « Grille » : octet 7 = 128 + le pas de la grille (3, 5 ou 9 : écart au plus 1, 2 ou 4). Le flux est
; celui de l'image des NUMÉROS de niveau (chaque couleur arrondie au multiple du pas le plus proche, puis divisée par le
; pas ; l'alpha tel quel), rangée sans perte ; le CRC32 (18) est celui de ces numéros. Relecture : numéro x pas (au plus
; 255).
; (bêta 6.4) Version 2 du format (octet 5) : les fichiers du codeur maximum c64 (flux 14 et 15 ; leur octet d'options :
; bit 0 = réseau, bit 1 = 8 moindres carrés, bit 2 = image lue par colonnes) et ceux de ClaudeImg2. Les bêtas d'avant
; ne savent pas les relire et le disent. Le codeur rapide et les JPEG écrivent toujours la version 1 ; les fichiers de
; version 1 se relisent tous.
; (bêta 6.4.1) Version 3 du format : les fichiers du codeur maximum c65 (octet d'options du flux : bit 3 = colonnes
; lues en quart de tour) ; la 6.4 ne les ouvre pas. ClaudeImg2 garde la version 2. Les versions 1 à 3 se relisent.
; (bêta 6.5) Version 4 du format : les fichiers du codeur maximum c66 (octet d'options du flux : bit 4 = la 2e vue) ;
; la 6.4.1 ne les ouvre pas. Les versions 1 à 4 se relisent.
; (bêta 6.4) Codeur 30 : ClaudeImg2, le codeur sans perte de « l'autre Claude » (ClaudeImg2.pbi), RGB seulement : 7
; qualité (0) ; 8 options (0) ; 9 canaux (3) ; 18 CRC32 des pixels ; 26 son flux (son en-tête de 29 octets : largeur,
; hauteur, ses réglages, dont la taille de ses tables : la relecture demande la même mémoire que la compression).
; (bêta 6.7) Version 5 du format : le Trio (codeur 31) : notre codeur maximum (le maître de son Duo) et ClaudeImg2 (à la
; place de notre esclave) codent l'image ensemble, bit par bit ; seul le maître écrit. RGB seulement : 7 qualité (0) ;
; 8 options (bits 2 à 4 : code mémoire du maître) ; 9 canaux (3) ; 18 CRC32 des pixels ; 22 taille du flux ; 26 le
; flux : 1 (version du Trio), la façon de compter de ClaudeImg2 (0 à 15), la taille n de son en-tête (33), notre profil
; (bit 0 : ses décisions « égal à gauche / au-dessus ») ; son en-tête (n octets : ses réglages, dont la taille de ses
; tables) ; le flux de Duo du maître (version 15). La relecture fait les deux ensemble. Les bêtas d'avant ne l'ouvrent
; pas (version 5) ; les fichiers du codeur maximum restent en version 4.
; (bêta 7.0) Version 6 du format : les fichiers dont le flux de notre codeur maximum (c67) se sert des longues
; répétitions (octet d'options du flux : bit 5), seul (codeur 13) ou comme maître du Trio (codeur 31) ; la 6.9.1 et
; les bêtas d'avant ne les ouvrent pas. Les autres fichiers gardent leur version (codeur 13 sans elles, en ±N par
; exemple : 4 ; le Trio sans elles : 5). Les versions 1 à 6 se relisent.
; (bêta 7.1) Version 7 du format : les fichiers dont le flux de ClaudeImg2 porte ses « réglages fins » (sa version
; finale : leur nombre à l'octet 28 de son en-tête, puis numéro + 4 octets chacun), seul (codeur 30) ou esclave du Trio
; (codeur 31) ; la 7.0 et les bêtas d'avant ne les ouvrent pas. Les versions 1 à 7 se relisent.
; (bêta 7.2) Version 8 du format : les fichiers dont le flux de notre codeur maximum a l'a priori prudent (c68 : octet
; des options du flux, bit 6), seul (codeur 13) ou maître du Trio (codeur 31) ; la 7.1 et les bêtas d'avant ne les
; ouvrent pas. Les versions 1 à 8 se relisent.

; Bêta 2 : le ±N aussi avec le codeur maximum (le codeur rapide choisit l'image refaite, le codeur maximum la range
; sans perte) ; la vérification se fait pendant la compression (la relecture lit le flux pendant qu'il s'écrit) ; avec
; «dégradés préservés», le sans perte est fait en même temps et gardé à la place s'il est plus petit.
; Bêta 3 : le codeur maximum (c46) fait ses «moindres carrés» sur un deuxième cœur (son fil d'aide) : environ 18 % plus
; rapide, en compression comme en décompression, et exactement les mêmes fichiers qu'avant.
; Bêta 4 : le codeur maximum (c47) partage le travail de CHAQUE BIT entre plusieurs cœurs (sa «réserve de fils») :
; mêmes fichiers, octet pour octet, quel que soit le nombre de cœurs ; seule la vitesse change. Réglage «Cœurs».
; En ±N avec l'effort Maximum, l'avancement dit «Étape 1 sur 2» puis «Étape 2 sur 2».
; Bêta 4.1 : bouton «Tester les cœurs…» : le programme compresse tout seul un morceau de l'image avec 1, 2, 4, 8, 12 et 16
; cœurs, mesure les temps et les attentes entre cœurs (le codeur les compte), écrit un rapport texte à côté de l'image,
; et garde le nombre de cœurs le plus rapide pour «Auto» (fichier PB-SuperImageCompressor.ini dans le dossier de
; l'utilisateur).
; Bêta 4.2 : le codeur maximum (c48) soulage son cœur principal (mêmes fichiers, octet pour octet) : à partir de 4 cœurs,
; le cœur principal ne calcule plus sa part de chaque bit (il fait seulement ce qui ne se partage pas), les échanges
; entre cœurs sont écrits d'un bloc, les autres cœurs préparent à l'avance les deux suites possibles du bit suivant, et
; la couche du milieu est calculée 4 et 8 nombres à la fois. Le test des cœurs essaie aussi la part du cœur principal
; et le placement des fils (chacun sur son propre cœur physique, les plus proches d'abord), compte plus de choses, et
; garde le meilleur réglage pour «Auto».
; Bêta 4.3 : codeur maximum c50 (mêmes fichiers, octet pour octet) : la préparation de chaque couleur allégée (le fil des
; moindres carrés calcule d'avance le pixel suivant ; des calculs 8 à la fois), les moindres carrés partagés entre DEUX
; fils d'aide (à partir de 2 cœurs), et une option «poids par groupe» (les données de chaque cœur d'un seul tenant en
; mémoire). Le test des cœurs essaie 8 réglages entre 8 et 16 cœurs placés. Les options de compilation sont à la fin du
; fichier (l'éditeur de PureBasic les relit : compilateur C, threadsafe, optimiseur).
; Bêta 4.4 : codeur maximum c52 (mêmes fichiers) : un échange de moins entre cœurs à chaque bit, le contrôle des
; «heurts» du bit 4 fait d'avance, sommes 8 à la fois, préchargement des cases du bit 3 ; option «sans préchargement» ;
; mesures de l'échange entre cœurs. Avec plusieurs codeurs maximum en même temps («Vérifier», «Dégradés préservés») et
; «Auto» : chacun sa part des cœurs physiques et un seul fil d'aide (test 4.3 : 7 + 7 cœurs = 28,0 s contre 12 + 12 =
; 35,0 s). Test des cœurs à 9 essais.
; Bêta 4.6.1 : liste «Niveau» (Auto, 1 à 8 : la mémoire du codeur Maximum, de 256 Mo à 32 Go ; Auto ≈ 4 Ko par pixel) ;
; sous l'aperçu, la mémoire pour compresser et pour décompresser, et le temps estimé ; bouton «Tester les niveaux…»
; (l'image entière à chaque niveau, chaque fichier relu en même temps ; rapport texte) ; taux de compression et taille
; estimée affichés pendant la compression ; l'estimation du temps restant part du début du codage.
; Bêta 4.7 : le profil (photo ou synthétique) est choisi par l'échantillon, même quand plus de 80 % des pixels sont
; égaux à leur voisin (avant, le profil synthétique était imposé : casino −1,56 % ainsi).
; Bêta 4.7 : case «Duo» (avec Extrême, en sans perte ; codeur c57) : l'image est codée deux fois en même temps, avec
; Extrême, et sans Extrême en apprenant plus lentement, et le codeur mêle les deux prévisions bit par bit ; la
; relecture refait les deux codages (deux fois la mémoire d'un codage).
; Sans «Duo», les fichiers sont les mêmes qu'en 4.6, octet pour octet.
; Bêta 4.8 : le Duo aussi en ±N avec l'effort Maximum (la 2e étape, où le codeur maximum range l'image refaite sans
; perte) ; avec «Dégradés préservés», le sans perte fait en même temps l'est aussi (4 codages à la fois).
; Bêta 4.9 : codeur maximum c59 : il reconnaît les motifs répétés n'importe où dans la partie déjà codée de l'image :
; sur la même ligne, sur la même colonne, presque pareils (recherche approchée lointaine), et les copies TOURNÉES ou
; RETOURNÉES (quarts de tour, miroirs, diagonales) ; il apprend tout seul quand s'y fier. Fichiers lisibles par la
; bêta 4.9 et les suivantes seulement ; les anciens fichiers se relisent toujours.
; Bêta 5.0 : codeur maximum c61 : chaque case de sa mémoire garde l'histoire de ses derniers bits sous forme d'un
; «état» (la méthode de paq8px), et ce que chaque état annonce est appris pendant le codage ; deux étages de correction
; de plus (selon les motifs trouvés, et selon les erreurs récentes du codeur) ; les couleurs codées juste avant servent
; aussi de contexte. Avec Extrême seulement : un petit réseau de neurones apprend PENDANT le codage (et de la même façon
; pendant la relecture), partagé entre les cœurs de la réserve, mêmes fichiers quel que soit leur nombre. Fichiers
; lisibles par la bêta 5.0 et les suivantes seulement ; les anciens fichiers se relisent toujours.
; Bêta 5.1 : le réseau d'Extrême plus rapide (toute sa chaîne de calcul en AVX2 quand le processeur l'a) ; exactement
; les mêmes fichiers que la 5.0 (la 5.0 relit ceux de la 5.1, et l'inverse).
; Bêta 5.2 : le réseau de neurones devient une case à part, «Réseau» (codeur maximum c62) : il sert avec Maximum seul,
; avec Extrême, avec le Duo et en ±N ; Extrême sans réseau retrouve à peu près la vitesse de la 4.9. Flux 12 et 13
; (duo) avec un octet d'options ; Maximum sans réseau et Extrême + Réseau gardent les flux 10 et 11 de la 5.0 (mêmes
; fichiers, relus par les 5.0 et 5.1). Fenêtre redimensionnable et agrandissable, l'aperçu suit sa taille ; pendant la
; compression, la partie déjà codée de l'image se colore sur l'aperçu (couleur au choix) ; nouvel agencement.
; Bêta 6.0 : les fichiers JPEG sont rangés par JpegCM3 (codeur 21) au lieu de JpegCM2 : un peu plus petits pour les
; coefficients, et beaucoup plus pour les métadonnées (EXIF, XMP, Photoshop, ICC) ; les .pbsic JPEG des bêtas 5.3 à 5.9
; (codeur 20) se relisent toujours par JpegCM2. Et le choix du profil : en cas d'égalité sur l'échantillon (moins de
; 0,1 % d'écart), les deux profils sont refaits sur un échantillon deux fois plus grand.
; Bêta 6.1 : le mode JPEG « maximum » : avec Maximum et Extrême cochés, un fichier JPEG est rangé par JpegCM4 (codeur
; 22) : JpegCM3 + beaucoup plus de contextes (prédiction intra, couleur prédite par la luminance...), plus petit et
; bien plus lent ; sinon par JpegCM3, comme en 6.0. Les .pbsic JPEG des codeurs 20, 21 et 22 se relisent.
; Bêta 6.2 : bouton « Prévisualiser… » (Previsualisation.pbi) : le résultat d'un réglage sur toute l'image, tes
; zones côte à côte (original | résultat) au zoom x1 à x8, une loupe qui suit la souris, les écarts grossis,
; plusieurs écarts côte à côte, la taille exacte avec l'effort Rapide ; « Compresser avec ce réglage ». Les cases ±8,
; ±16 et ±32 alignées sous ±1, ±2 et ±4. JpegCM4.pbi : environ 20 % plus rapide (mêmes fichiers).
; Bêta 6.3 : les info-bulles sur plusieurs lignes et affichées 32 secondes (ReglerBulles), leurs textes revus ; la
; prévisualisation plus claire (« Comparer 3 écarts » avec le rôle et la taille de chaque colonne, le zoom qui baisse
; pour que toutes les colonnes tiennent, une phrase qui explique la vue).
; Bêta 6.4 : codeur maximum c64, avec deux idées prises à ClaudeImg2 (le codeur de « l'autre Claude ») : deux
; prévisions de plus par « moindres carrés » entre les couleurs, et la lecture de l'image par colonnes quand elle est
; meilleure (le sens se choisit sur l'échantillon ; avec Extrême, l'image est codée en même temps par lignes et par
; colonnes, et le plus petit est gardé : ce 2e codage remplace celui du 2e réglage, qui ne gagnait jamais). Nouveau
; format (version 2) pour ces fichiers ; tous les anciens se relisent. Case « ClaudeImg2 aussi » (sans perte, effort
; Maximum) : son codeur entier (ClaudeImg2.pbi, sur un cœur, très lent) code l'image en même temps que le nôtre, et le
; plus petit fichier est gardé (avec « Vérifier », relu et vérifié avant d'être gardé).
; Bêta 6.4.1 : le choix du sens de lecture sur l'échantillon est enlevé (il se trompait sur les images entières : Dofus
; et Sacred) : par lignes, comme avant. Avec Extrême (sans Duo), le 2e codage en même temps lit l'image en quart de
; tour (comme ClaudeImg2 ; codeur c65, Dofus entière : quart de tour -0,29 %, transposée -0,13 % ; chiffres corrigés en
; 6.5, ils étaient inversés) et le plus petit est gardé. Format version 3 pour les fichiers du codeur maximum.
; Bêta 6.5 : codeur maximum c66, avec la « 2e vue » (l'idée qui donne son avance à ClaudeImg2, le codeur de « l'autre
; Claude ») : toutes nos prévisions sont aussi calculées sur l'image vue autrement (les vraies couleurs quand on code des
; différences, des différences quand on code les vraies couleurs), puis ramenées. 14 morceaux : -0,27 % (12 sur 14
; gagnent ; une capture très sombre perd 0,4 %) ; Dofus entière -0,52 % (avec le réseau -0,45 %) ; Sacred entière
; -0,29 % ; environ 5 à 8 % plus lent (2 cœurs). Format version 4 pour les fichiers du codeur maximum.
; Bêta 6.5.1 : avec Extrême + Duo + « ClaudeImg2 aussi », l'avancement affichait « Notre codeur a fini: 35 octets »
; (la taille de l'esclave du Duo, qui n'écrit presque rien) : corrigé (bogue d'affichage depuis la 6.4 ; le fichier
; gardé était le bon).
; Bêta 6.6 : ClaudeImg2 en C (ClaudeImg2C.pbi) : les mêmes calculs que sa version PureBasic, mêmes fichiers ; ses 12
; essais en même temps sur plusieurs cœurs, puis l'image entière plusieurs fois plus vite. Une fois par session, sa
; version PureBasic (toujours là, ClaudeImg2.pbi) fait quelques calculs et un morceau de 16 x 16 pixels pour vérifier
; que la version C compte pareil. Les anciens fichiers de ClaudeImg2 se relisent (par la version C, sinon par la
; version PureBasic). Le temps restant de ClaudeImg2 est juste (il se comptait depuis le début de notre codage).
; En Extrême + Duo (sans perte), un 2e duo lit l'image par colonnes en même temps si la mémoire le permet ; le plus
; petit des deux est gardé.
; Bêta 6.6.1 : ClaudeImg2 (sa version C) partage presque tout son travail entre ses fils (avant : un peu plus de la
; moitié) : ses moindres carrés, la préparation de ses histogrammes, la recherche et la mise à jour de ses contextes.
; Mêmes fichiers, octet pour octet.
; Bêta 6.7 : le Trio. Avec « ClaudeImg2 aussi », ClaudeImg2 ne code plus l'image seul : il devient l'esclave du Duo de
; notre codeur (à la place de notre esclave sans Extrême) ; notre codeur mêle ses prévisions et les siennes bit par bit
; et écrit seul le fichier. ClaudeImg2 suit nos réglages (l'ordre et la soustraction des couleurs, nos décisions « égal
; à gauche / au-dessus ») : plus d'essais pour lui. Le Trio tourne en même temps que notre codage habituel (le duo, les
; deux codages d'Extrême, ou le codage simple) et le plus petit est gardé : jamais plus gros qu'avant. En codant,
; ClaudeImg2 vérifie que ses bits sont ceux que code notre codeur (sinon le Trio est abandonné : son fichier ne se
; relirait pas) ; avec « Vérifier », le fichier du Trio est relu (les deux ensemble) avant d'être gardé. Si la mémoire
; ne permet pas le Trio, ClaudeImg2 code l'image seul, comme avant. La mémoire affichée compte tout ce qui tourne en
; même temps (le 2e duo par colonnes, le Trio ; un seul calcul pour la fenêtre et le lancement) ; le texte de la case
; « ClaudeImg2 aussi » est juste (il disait « un cœur » depuis la 6.6) ; l'avancement montre les deux duos.
; Bêta 6.8 : la mémoire des réglages (l'idée de David) : après une compression sans perte avec l'effort Maximum, le
; programme retient dans un petit fichier (PB-SuperImageCompressor_memoire.txt, à côté du .ini ; une ligne par image)
; ce qui a gagné (le duo par lignes ou par colonnes, Extrême par lignes ou par colonnes, le codage simple, le Trio) et
; les réglages trouvés sur l'échantillon. La fois suivante, pour la même image (même empreinte) avec les mêmes
; options : pas d'essais, et seul le gagnant est refait, au même niveau de mémoire : le même fichier, plus vite et avec
; moins de mémoire. Effacer ce fichier fait tout réessayer. Le contrôle de la version C de ClaudeImg2 dit si PureBasic
; compile avec le FMA (la multiplication et l'addition en une seule instruction : sa version PureBasic compte alors un
; peu autrement ; la version C, notre codeur et le Trio n'en dépendent pas).
; Bêta 6.9 : la « Recherche » (l'idée de David ; Recherche.pbi) : un bouton « Recherche… » compte combien de suites de
; pixels reviennent dans l'image ouverte (les 8 positions de l'image, chacune lue comme un seul ruban : une suite peut
; passer d'une ligne à la suivante ; des suites de 1 à 16 pixels, puis de plus en plus longues, jusqu'à ce que plus rien
; ne revienne) ; le rapport est montré et enregistré à côté de l'image ; rien n'est compressé. La mémoire des réglages
; aussi pour les ±N, la grille et les zones (effort Maximum) : grille et zones comme le sans perte (le même gagnant
; refait seul) ; ±N habituel : pas d'essais, et avec « Dégradés préservés », seul le gagnant (le ±N ou le sans perte).
; Bêta 6.9.1 : l'avancement juste quand notre codeur lit l'image par colonnes (signalé par David) : il avance colonne
; par colonne, et le programme rapportait ses lignes à la hauteur de l'image : sur une image plus large que haute, 100 %
; trop tôt, une « Taille actuelle » et un taux de compression trop beaux, un temps restant faux (l'inverse sur une image
; plus haute que large) ; de même à la décompression d'un fichier lu par colonnes. Sur l'aperçu (demande de David), la
; lecture par colonnes se colore en bande verticale (de gauche à droite, ou de droite à gauche en quart de tour), avec
; sa couleur à elle (la liste « par colonnes ») ; quand les deux sens se font en même temps, les deux bandes se voient.
; Mêmes fichiers, octet pour octet.
; Bêta 7.0 : codeur maximum c67, plus sûr de lui dans les longues répétitions (accord de David) : ses tables qui
; retrouvent « où ce motif est déjà apparu » gardent 16 candidats au lieu d'un (même mémoire) ; il prend d'abord ceux
; dont les voisins sont vraiment les mêmes, puis la plus longue correspondance, et essaie aussi le même décalage que la
; dernière longue copie. Rien de plus n'est codé (un bit dans l'octet d'options du flux). Mesuré : capture de programme
; -0,55 % (Extrême + Réseau), le reste à peu près égal. Les fichiers qui s'en servent prennent la version 6 du format.
; Avec Réseau sans Extrême (demande de David), en sans perte, l'image est aussi codée par lignes et par colonnes en
; même temps, et le plus petit est gardé, comme avec Extrême (deux fois la mémoire : la fenêtre le dit).
; Bêta 7.1 : ClaudeImg2 dans la version finale de « l'autre Claude » (11 novembre ; ses records Dofus 1 046 044 et
; Sacred 2 3 064 094) : ses « réglages fins » par profil (la force de l'a priori de ses histogrammes, leur oubli, ses
; compteurs plus lents, la vitesse de départ et de fin de son mélangeur ; pour le profil Sacred 2, ses contextes dans
; l'espace « moitié »), seul et comme esclave du Trio. Ses fichiers les écrivent dans leur en-tête : version 7 du format.
; Bêta 10.0 (19 novembre 2026) : les plans d'origine des images sorties d'un JPEG (ImageOrigine.pbi, PlansJpeg).
; Un PNG fait à partir d'un JPEG a été calculé, pixel par pixel, à partir de trois nombres (Y, Cb, Cr) par une formule
; connue. En effort Maximum, sans perte, le programme reconnaît ces images au lancement et remplace le rouge, vert, bleu
; par ces trois nombres AVANT tout le reste : les essais, Extrême, le Duo, le Trio et ClaudeImg2 travaillent dessus comme
; sur n'importe quelle image. Mesuré dans l'atelier sur un morceau de 11 images de David : de -2,3 à -12,2 %, -5,2 % en
; tout. Les pixels que la formule ne rend pas sont notés à part, à la fin du fichier. Ces fichiers portent la version 10
; du format (octet 7 de l'en-tête : $40) ; les autres images ne changent pas.
;
; Bêta 9.9 (19 novembre 2026) : les plans d'origine des images Photo CD (ImageOrigine.pbi, AppelOrigine).
; Une image sortie d'un Photo CD Kodak (les 24 images « kodim » des comparaisons, par exemple) a été fabriquée à partir de
; trois plans : une luminance en pleine taille et deux couleurs en demi-taille. En effort Maximum, sans perte, le programme
; reconnaît ces images, retrouve les trois plans et les range à la place du rouge, vert, bleu : environ 20 % d'octets en
; moins sur ces images (mesuré dans l'atelier, relecture identique). Les autres images ne changent pas (mêmes fichiers).
; Pour ces images : ni Duo, ni Trio, ni ClaudeImg2 (ils rangent le rouge, vert, bleu), et « Vérifier » relit après le codage
; (pas en même temps). Leurs fichiers portent la version 9 du format : les bêtas d'avant les refusent proprement.
;
; Bêta 9.8 (18 novembre 2026) : la file d'attente. Les codeurs ne changent pas (mêmes fichiers, même vitesse).
; Plusieurs images choisies ensemble (« Ouvrir une image… » avec plusieurs fichiers, ou plusieurs fichiers glissés sur la
; fenêtre) : « Compresser… » les compresse l'une après l'autre avec les réglages affichés. Pareil pour plusieurs fichiers
; .pbsic et « Décompresser… ». Une seule question au départ : le dossier où ranger les fichiers faits (et, si des fichiers
; de même nom y sont déjà, s'il faut les remplacer ou garder les deux). Ensuite plus aucune question : tout ce qui en
; aurait posé une (Demander) est noté dans le rapport écrit dans le dossier. Un fichier qui échoue n'arrête pas les
; autres ; « Arrêter » arrête toute la file. Avec un seul fichier choisi, rien ne change.
;
; Bêta 9.7 (17 novembre 2026) : la bêta 9.6 corrigée. Mêmes fichiers à l'octet près, même vitesse.
; Le contrôleur de fils a trouvé dans la 9.6, après sa livraison, une lecture faite pendant une écriture : sur la première
; ligne de l'image, l'aide qui prépare d'avance les écarts des places lisait la dernière couleur du pixel de gauche pendant
; que le cœur principal la décodait (sur cette ligne, les voisins du dessus n'existent pas et c'est le pixel de gauche qui
; les remplace). Sans effet sur l'image : sur les deux premières lignes aucune place n'est en jeu, la valeur lue ne sert
; pas. La 9.7 ne lance plus ce travail d'avance pour ces deux lignes. La 9.6 mesurée par David (17 novembre, 13 h 05) :
; Dofus entier en 1 min 40 s (2 min 10 s avec la 9.2) ; test : 20,0 s contre 22,0 s « comme la 9.5 » dans les essais
; mesurés, 19,7 s contre 19,1 s dans les essais sans mesure : contradictoire, les écarts d'un essai à l'autre sur son PC
; (jusqu'à 17 % pour un même code) dépassent ce qu'on cherche à mesurer. Solide : 25,3 s -> 19 à 20 s depuis la 9.2.
;
; Bêta 9.6 (17 novembre 2026) : la décompression du Maximum, « les aides d'avance ». Mêmes fichiers à l'octet près.
; La 9.5 mesurée par David (test des cœurs du 17 novembre, 11 h 44) : décompression sans mesure 19,7 s, contre 21,7 s comme
; la 9.4, 22,5 s comme la 9.3 et 25,3 s comme la 9.2 (la préparation en deux temps : 8,9 % ; en tout 22 %). Ce que le
; rapport a montré : le cœur principal attendait encore les aides 0,46 microseconde par couleur (places 0,24, filtres
; 0,22), restait bloqué au début de chaque pixel le temps qu'une aide se libère, et les aides rendaient la main à
; Windows dès 18 microsecondes sans travail (leur cœur pouvait alors être pris par autre chose). La 9.6 : les aides font
; tout leur travail d'avance, pendant les bits. Filtres et moindres carrés : toute la part qui ne dépend pas de la couleur
; en cours, le cœur principal n'ajoutant que les termes de la couleur décodée. Recherche des places : les écarts de
; toutes les places sans le seul terme encore inconnu (la dernière couleur du pixel de gauche), le cœur principal
; ajoutant ce terme et rangeant les 8 meilleures. Le cœur principal n'attend plus une aide. Les aides attendent un
; travail bien plus longtemps avant de rendre la main. Test des cœurs : « comme la 9.5 », « comme la 9.4 », « comme la 9.2 ».
;
; Bêta 9.5 (17 novembre 2026) : la décompression du Maximum, « la préparation en deux temps ». Mêmes fichiers à l'octet près.
; La 9.4 mesurée par David (test des cœurs du 17 novembre, 10 h 03) : décompression sans mesure 19,7 s, contre 21,3 s sans
; les aides et 24,2 s sans rien (aides 7,5 %, en tout 18,5 %) ; Dofus entier en 1 min 42 s (2 min 10 s avec la 9.2). Ce que
; le rapport a montré : le cœur principal attendait encore la 2e vue faite par une aide, et entre le décodage d'une couleur
; et l'envoi de la suivante il faisait encore 6 microsecondes de travail pendant que les 13 autres cœurs l'attendaient,
; alors que lui-même attend 3 microsecondes au début de chaque couleur. La 9.5 remplit cette attente : il y fait les mises
; à jour de la couleur d'avant, et d'avance tout ce qui, pour la couleur suivante, ne dépend pas de la couleur en cours
; (voisins, prédicteurs du plan, ceux du plan de la 2e vue, erreurs moyennes, poids du prédicteur pondéré). Après le
; décodage il ne reste que la part qui dépend de la couleur décodée ; la 2e vue n'est plus donnée à une aide (plus
; d'attente), les aides gardent la recherche des places, les filtres et les moindres carrés. Mêmes calculs, mêmes
; résultats, dans un autre ordre. Test des cœurs : 23 essais, dont « comme la 9.4 », « comme la 9.3 », « comme la 9.2 ».
;
; Bêta 9.4 (17 novembre 2026) : la décompression du Maximum, « les aides de préparation ». Mêmes fichiers à l'octet près.
; La 9.3 mesurée par David (test des cœurs du 16 novembre, 21 h 43) : décompression sans mesure 22,9 s -> 20,1 s (12 % de
; gagné : le pari 8 %, l'avance locale 4 %) ; le codeur a gardé le réglage « hardi », 5,5 étapes sur 8 partent sur un pari,
; 0,6 % de paris perdus. Ce que le rapport a montré : la préparation de chaque couleur est le plus gros morceau où un seul
; cœur travaille (7,4 microsecondes sur 26), et 8, 12 ou 14 cœurs décompressent à la même vitesse.
; 1) ImageCM13.pbi (codeur c79), décompression :
;    a) LES AIDES DE PRÉPARATION : deux des cœurs (les plus proches du cœur principal) ne partagent plus les bits. Dès
;       qu'une couleur est décodée, ils font pour la suivante trois morceaux de la préparation que le cœur principal
;       faisait seul : la recherche des places (pour le pixel suivant, d'avance, une moitié de la fenêtre chacun), la
;       2e vue, les filtres et les moindres carrés (0,9 microseconde chacun chez David). Le cœur principal fait le reste
;       pendant ce temps, puis prend leurs résultats. Mêmes calculs, faits ailleurs : l'image relue est la même.
;       Seulement à partir de 12 cœurs (en dessous, les bits ont besoin de tous). b[14] bits 41 et 42 : 0 réglage
;       automatique, 1 jamais, 2 toujours.
;    b) Le réglage automatique de la 9.3 a une 3e dimension (les aides : sans, avec) et rend ses temps par réglage.
; 2) « Test des cœurs » : 21 essais. Décompression seule : 14, 12 et 8 cœurs ; 14 cœurs sans rien (ni pari, ni avance, ni
;    aides) ; 14 cœurs sans les aides ; puis trois essais SANS AUCUNE MESURE : tout (usage normal), sans les aides (comme
;    la 9.3), sans rien (comme la 9.2). Le rapport écrit les temps que le codeur a mesurés pour chacun de ses réglages.
;
; Bêta 9.3 (16 novembre 2026) : la décompression du Maximum, « le pari ». Mêmes fichiers à l'octet près.
; Mesuré par David avec la 9.2 : Dofus décompressé en 2 min 10 s environ (2 min 18 s avec la 9.1).
; 1) Codeur Maximum (ImageCM13.pbi, c78) :
;    a) LE PARI (décompression). Quand les 17 mélangeurs sont d'accord, le bit est presque sûr avant d'être décodé (juste
;       à 99,7 % sur Dofus au réglage prudent) : les autres cœurs partent tout de suite sur ce bit, pendant que le cœur
;       principal fait la 2e couche, les APM et le décodage. Si le bit décodé est autre, chaque cœur défait l'étape (il a
;       gardé ce qu'elle a changé) et la refait : les nombres sont toujours ceux d'une décompression sans pari. C'est le
;       pendant de l'envoi d'avance de la compression (bêta 8.5). Jamais après les bits 4 et 0. Avec le pari, la part du
;       cœur principal passe au cœur voisin, comme à la compression.
;    b) L'AVANCE LOCALE (décompression). Pendant qu'il attend l'étape suivante, chaque cœur devine le bit d'après ses
;       propres sommes et prépare le bit d'après ; si le bit est le bon il ne lui reste presque rien à faire, sinon il défait.
;    c) LE RÉGLAGE SE FAIT TOUT SEUL : pendant la décompression, le codeur essaie tour à tour ses réglages (pari : sans,
;       prudent, moyen, hardi ; avance : sans, avec), se chronomètre, et garde le plus rapide sur cette machine. Si rien ne
;       gagne, il garde « sans ». b[14] bits 36 à 38 et 39-40 : réglages imposés (test des cœurs).
;    d) Une mise à jour de poids sur deux était faite avec une erreur nulle, donc pour rien (la ligne était lue et
;       réécrite telle quelle) : elle est sautée. Compression et décompression.
;    e) Une division remplacée par une table dans la mise à jour des APM ; trois petites mises à jour du cœur principal
;       faites après l'envoi de l'étape ; l'en-tête de la couleur suivante et les lignes des moindres carrés demandés
;       d'avance en écriture (prefetchw) ; les mesures du test ne gênent plus les autres cœurs (trois champs déplacés).
; 2) « Test des cœurs » : 20 essais, dont sept de décompression seule : 14, 12 et 8 cœurs ; 14 cœurs sans pari ni avance ;
;    14 cœurs avec le pari sans l'avance ; et deux essais à 14 cœurs SANS AUCUNE MESURE, comme en usage normal (avec le
;    réglage automatique, puis sans pari) : ce sont eux qui disent le vrai gain. Le rapport dit ce que le codeur a gardé.
;
; Bêta 9.2 (15 novembre 2026) : le travail que le cœur principal fait seul (mesuré sur un cœur avant et après).
; Mesuré par David avec la 9.1 : les entrées des deux cas ne gagnent rien (30,7 s avec, 30,8 s sans), la part déplacée non
; plus (bêta 8.10). Les autres cœurs y gagnent 0,4 µs par bit, mais ils prennent l'étape suivante plus tard et le cœur
; principal perd autant. A la décompression, ces deux nouveautés ne sont donc plus faites (le codeur les garde, sur demande).
; 1) Codeur Maximum (ImageCM13.pbi, c77), mêmes fichiers à l'octet près :
;    a) erreurs moyennes des prédicteurs : le chargement de 8 octets rangeait 16 zéros puis 8 octets en mémoire et relisait
;       16 octets au même endroit, ce que le processeur ne sait pas faire sans attendre (6 fois par tour, 38 tours par
;       couleur). Corrigé : 7 fois moins de cycles sur ce calcul (2 240-2 970 -> 290-400). Chez David la section prenait
;       1,8 µs sur les 39 d'une couleur à la décompression. La même faute ralentissait la prise des couleurs préparées à
;       la compression.
;    b) l'horloge du processeur (lente sur les Ryzen) n'est plus lue que pendant le test des cœurs : 80 lectures par
;       couleur en moins sur le cœur principal, 4 par bit sur chaque autre cœur.
;    c) à la décompression, plus de lecture d'avance des 40 confiances des correspondances (0,35 µs par couleur) ;
;    d) deux petites boucles du cœur principal calculées 8 ou 32 nombres à la fois.
; 2) « Test des cœurs » : 16 essais, dont trois de décompression seule (14, 12 et 8 cœurs).
;
; Bêta 9.1 (14 novembre 2026) : la décompression, deuxième étape.
; (Elle suit la 8.10 : David ne veut pas de numéro en X.10. Les versions vont de X.0 à X.9, puis (X+1).0.)
; 1) Codeur Maximum (ImageCM13.pbi, c76), mêmes fichiers à l'octet près : à la décompression, « les entrées des deux cas ».
;    Pendant que le cœur principal décode un bit, chaque cœur de la réserve calcule les entrées du bit suivant pour les deux
;    valeurs possibles (0 et 1), et les sommes des mélangeurs dont la ligne de poids change. Quand le bit arrive, il ne lui
;    reste que les poids et les sommes des lignes qui ne changent pas. C'est le pendant, pour la décompression, des entrées
;    d'avance de la bêta 8.9. Dans un même demi-octet seulement (bits 6, 5, 4, 2, 1, 0). b[14] bit 34 : sans.
; 2) « Test des cœurs » : 18 essais, dont cinq de décompression seule (14 cœurs ; 14 sans les deux cas ; 14 comme la 8.9 ;
;    12 cœurs ; 8 cœurs).
;    Mesuré par David avec la 8.10 : la part du cœur principal déplacée ne change rien à la décompression (28,1 s avec et
;    sans) : ce sont les autres cœurs qui freinent (prise de l'étape 0,6 µs, travail 1,25, retard de fin 0,33 par bit).
; 3) Essai : les lignes d'erreurs des prédicteurs du pixel suivant sont appelées d'avance (section « erreurs moyennes »
;    de la préparation : 2,2 µs par couleur à la décompression).
;
; Bêta 8.10 (14 novembre 2026) : la décompression, première étape.
; 1) Codeur Maximum (ImageCM13.pbi, c75), mêmes fichiers à l'octet près : à la décompression aussi, la part du cœur principal
;    (ses 20 entrées de chaque bit) passe au cœur le plus proche, comme à la compression depuis la bêta 8.9. La décision est
;    prise après la lecture de l'en-tête du fichier (pas avec le réseau, pas en duo). b[14] bit 33 : la part reste chez lui.
; 2) « Test des cœurs » : 16 essais, dont trois de décompression seule (14 cœurs ; 14 cœurs sans la part déplacée ; 8 cœurs).
;    Leurs lignes dans tous les tableaux sont les mesures de la décompression (le codeur les écrit aussi à la relecture).
;
; Bêta 8.9 (14 novembre 2026) :
; 0) CORRECTION d'une faute des bêtas 8.5 à 8.8 (codeurs c70 à c73) : Maximum avec « Réseau » sans « Duo », à 2 cœurs ou
;    plus, donnait un fichier qui ne se relisait pas (l'envoi d'avance faisait calculer le réseau dans le mauvais ordre).
;    Le fichier est de nouveau celui de la bêta 8.3, à l'octet près.
; 1) Codeur Maximum (ImageCM13.pbi, c74), mêmes fichiers à l'octet près : le travail de chaque bit des cœurs de la réserve
;    réordonné. a) Le report (compression et relecture) : les poids des mélangeurs dont la ligne ne ressert pas au bit suivant
;    sont mis à jour après les 17 sommes. b) Les entrées d'avance (compression) : dès qu'un cœur a rendu ses sommes, il fait
;    tout ce qui ne dépend que de la valeur du bit suivant, connue d'avance (cases, bornes, entrées du bit d'après).
;    c) La part des bits du cœur principal (ses 20 entrées) passe à un autre cœur (compression).
;    b[14] bit 32 : sans a ni b (test des cœurs : deux essais de comparaison).
; 2) Deux compressions à la fois (lignes et colonnes) sans « Vérifier » : chacune a 6 cœurs + 2 fils des moindres carrés
;    (avant : 7 + 1). Avec un seul fil, les moindres carrés (28 µs par couleur) étaient devenus le frein.
; 3) « Test des cœurs » : 13 essais refaits (10 cœurs ; 6 cœurs ; deux essais sans les entrées d'avance).
; 4) Message de fin : le temps des essais sur l'échantillon s'affiche aussi pour le codage dans les deux sens (dans la
;    8.8 il n'était écrit que pour le codage simple : erreur de ma part).
; Bêta 8.8 (14 novembre 2026) :
; 1) Codeur Maximum (ImageCM13.pbi, c73) : LA PRÉPARATION D'AVANCE, à la compression sans perte (pas en Duo, pas avec le
;    Réseau). À la compression tous les pixels sont connus : un cœur de la réserve (le dernier) prépare les couleurs
;    suivantes (prédicteurs, recherche des places, 2e vue, filtres, moindres carrés, erreurs moyennes) pendant que le cœur
;    principal et les autres codent. Avant, le cœur principal faisait ce travail seul et tous les autres l'attendaient.
;    Mêmes fichiers à l'octet près ; la relecture ne change pas (elle ne connaît pas les pixels d'avance).
;    Le programme n'a rien à lancer de plus : le codeur prend pour cela le dernier fil de sa réserve, quand elle a au moins
;    5 cœurs (en dessous, un cœur de plus pour partager les bits vaut mieux).
;    b[14] bit 30 : sans la préparation d'avance (test des cœurs : deux essais de comparaison).
; 2) « Test des cœurs » : 13 essais (les deux derniers sans la préparation d'avance, pour comparer), une colonne et un
;    tableau de plus (b[15] nombres 140 à 145).
; 3) Message de fin : le temps des essais sur l'échantillon est écrit à part.
; Bêta 8.7 (14 novembre 2026) :
; 1) Codeur Maximum (ImageCM13.pbi, c72) : les tables d'histogrammes de chaque prédicteur sont décalées d'une ligne de cache en
;    mémoire. Avant, elles étaient à un multiple de 4 Ko l'une de l'autre : leurs lignes tombaient sur les mêmes cases de la
;    mémoire rapide du processeur et se chassaient. Mêmes fichiers à l'octet près ; ici 7 % de temps en moins à un fil.
; 2) Grandes pages : toujours prises quand Windows les donne (mesuré par David en usage réel : 6 % de moins au niveau 4 Go,
;    12 % au niveau 8 Go). Le test des cœurs ne décide plus : ses essais « sans » ne servent qu'à comparer.
; Bêta 8.6 (14 novembre 2026) :
; 1) Maximum seul, sans perte : l'image est codée en même temps par lignes et par colonnes, le plus petit est gardé (demande de
;    David ; avant : seulement avec Extrême ou Réseau). Mesuré : Dofus −0,28 %. Aucun changement de format. La mémoire de
;    compression double, les deux codages se partagent les cœurs. Mémoire des réglages : version 4.
; 2) La mémoire de travail des codeurs en grandes pages de 2 Mo quand Windows le permet (droit « Verrouiller les pages en
;    mémoire »), sinon comme avant. « Test des cœurs » essaie avec et sans (réglages « GrandesPages »).
; 3) « Une copie de l'étape par cœur » (bêta 8.5) est retirée : 9 % plus lent au test (ImageCM13.pbi, c71).
; Bêta 8.5 (14 novembre 2026) : le codeur Maximum (ImageCM13.pbi, c70) plus rapide à plusieurs cœurs, sans changer un octet de ses fichiers.
; 1) Compression seule : le bit à coder est connu d'avance, donc le cœur principal envoie l'étape suivante aux autres cœurs dès
;    que les 17 mélangeurs ont leur sortie, et fait sa 2e couche, ses APM et son codage pendant qu'ils travaillent.
; 2) Compression et relecture : chaque cœur reçoit sa propre copie de l'étape (b[14] bit 30 : une seule pour tous, comme avant).
;    « Test des cœurs » essaie les deux et garde le plus rapide (réglage « EtapeParCoeur »).
; 3) L'essai de la bêta 8.4 (histogrammes appelés d'avance) est retiré : sans effet.
; 4) « Test des cœurs » : 11 essais, et trois tableaux de plus (b[14] bit 29 : 192 nombres de mesure) : la préparation de chaque
;    couleur partie par partie, l'attente du cœur principal étape par étape, le travail des autres cœurs phase par phase.
; 5) L'avancement coloré sur l'aperçu compte aussi le Trio (signalé par David : rien ne s'affichait quand le Trio tournait seul).
; Bêta 8.4 (13 novembre 2026) : le codeur Maximum (ImageCM13.pbi, c69) un peu plus rapide, sans changer un octet de ses fichiers.
; 1) La recherche des 8 places ressemblantes autour du pixel : les écarts de toute une ligne de la fenêtre calculés ensemble.
; 2) Un essai, à juger avec « Test des cœurs » : avec le préchargement, chaque cœur appelle d'avance les histogrammes de la
;    couleur. La colonne « préchargement » (oui / non) du test compare donc aussi cet essai.
; Rien d'autre ne change dans ce fichier.
; Bêta 8.3 (13 novembre 2026) : « Rapide » sans perte était trop lent (1 min sur Dofus au lieu de 30 s) et ne prenait qu'un cœur
; pour sa relecture : la 8.2 lui imposait le mode « taux maxi ». Il passe en mode « 3 cœurs » (un fil par couleur pour compresser,
; un par couleur pour relire en même temps) ; sa 1re couleur lit les deux autres canaux sur les lignes du dessus.
; Ses fichiers sont au format 6 du codeur ImageTR : les histogrammes des écarts tiennent en 128 octets au lieu de 512 (62 cases :
; fines autour de l'écart nul, larges au loin) : même taille à ±0,05 % près sur les captures et les images de jeux, 3 fois moins
; de défauts de cache. « Très rapide » ne change pas (format 5, fichiers identiques à l'octet près). Les fichiers « Rapide » de la
; bêta 8.2 (format 5, taux maxi) se relisent ; ils ne s'écrivent plus.
; Bêta 8.2 (13 novembre 2026) : le nouvel effort « Rapide » en sans perte = le codeur « Très rapide » à son niveau 1 (ImageTR.pbi) :
; 16 grands mélangeurs au lieu de 8 et les prédicteurs du codeur maximum qu'il n'avait pas (voisins lointains, bloc « x2 »,
; groupes de la 1re couleur) ; toujours en mode « taux maxi » (décompression sur un cœur). Pas de bandes : l'image est codée
; d'un seul tenant. Mesuré : -2,2 % sur 139 morceaux d'images, -3,0 % sur Dofus (1 086 530 octets), pour 2,1 à 2,3 fois le temps
; de « Très rapide ». Fichiers : codeur 40, comme « Très rapide » ; le bit 4 du 2e octet du flux dit le niveau 1. Les fichiers
; « Très rapide » de la bêta 8 se relisent, et la bêta 8.2 les refait identiques. Avec ±N, « Rapide » reste le codeur v12.8.
; Bêta 8.1 (13 novembre 2026) : la couleur d'avancement sur l'aperçu pendant une compression « Très rapide ».
; Bêta 8 (demande de David, 13 novembre 2026) : un 3e effort, « Très rapide », en sans perte seulement : le codeur
; ImageTR (ImageTR.pbi) : plus petit et plus rapide que « Rapide », un fil par canal pour compresser, la
; relecture en même temps sur d'autres fils. Ses fichiers : version 1 du format, codeur 40 ; le flux dit sa version (5) et
; son mode (2e octet, bit 3 : « taux maxi », relu sur un seul cœur ; sinon « 3 cœurs »). Les bêtas d'avant ne les lisent
; pas, et le disent. Rien d'autre ne change : tous les fichiers d'avant se relisent.
; Bêta 7.2 : codeur maximum c68 (demande de David, 12 novembre) : en sans perte, ses histogrammes des écarts sont plus
; « prudents » au début (un a priori de 2 de chaque côté au lieu de 0,5 : l'idée de « l'autre Claude », réglée chez
; nous). Mesuré : -0,07 % sur 14 morceaux (avec ou sans Réseau, presque tous gagnent), -0,016 à -0,035 % sur les images
; entières (Dofus, Sacred 2, capture de programme), même temps. Rien de plus n'est codé (un bit dans l'octet d'options
; du flux). Les fichiers qui s'en servent prennent la version 8 du format.
; Bêta 5.3 : les fichiers JPEG ne sont plus décodés : JpegCM2 (le recompresseur JPEG sans perte du Compresseur PB v12.7)
; range le fichier .jpg lui-même (ses coefficients, recodés par mélange de contextes), environ 20 à 30 % plus petit que
; lui (avant : ses pixels, souvent 2 à 6 fois PLUS gros que le .jpg). La compression est toujours relue et vérifiée, et
; la décompression rend le fichier .jpg exact, octet pour octet. Un JPEG que JpegCM2 ne sait pas lire est compressé
; comme avant (ses pixels). Les autres images ne changent pas.
; Bêta 5.4 : case « Grille » (l'idée de David : un « délavé calculé ») : avec ±1, ±2 ou ±4, au lieu de garder des
; valeurs paires et de choisir la moins chère (le ±N habituel), chaque couleur est arrondie au niveau le plus proche d'une
; grille régulière (un niveau tous les 3, 5 ou 9 : même écart maximal) ; l'image des numéros de niveau est rangée sans
; perte (avec tout ce que fait le sans perte : Maximum, Extrême, Duo, Réseau, Vérifier), et la décompression remonte les
; couleurs. Souvent plus petit sur les images chargées (jeux, photos) ; des marches possibles sur les dégradés lisses.
; Bêta 5.5 : « Grille » devient une liste : non (le ±N habituel), oui (la grille de la 5.4), Auto (par défaut) : la grille
; seulement si l'image a moins de 40 % de zones lisses (pixels dont les 8 voisins sont, pour chaque couleur, à 3 près),
; sinon le ±N habituel (les dégradés, les films, les captures d'écran y gardent leur finesse). Même format de fichier.
; Bêta 5.6 : « Grille: zones » (le délavé PAR ZONES) : chaque pixel reçoit son pas de grille selon la texture autour de
; lui : avec ±2, une grille de 5 (écart 2) dans les zones texturées (herbe, feuillage, pierres, grain) et de 3 (écart 1)
; ailleurs ; avec ±4, 9 / 6 / 3 ; avec ±1, la grille de 3 partout. Les zones calmes (dégradés, ciel, aplats, peau)
; gardent l'écart 1. Les couleurs refaites sont rangées sans perte : même format, même décompression (la 5.5 les relit).
; Bêta 5.7 : codeur maximum c63b : le sans perte un peu plus petit (environ 0,3 %) : un petit mélangeur de plus à la
; fin (il apprend comment combiner les étages de correction), une « liaison directe » dans le mélangeur qui combine
; (idée de paq8px), et le réseau de neurones voit aussi ses propres erreurs récentes et plus de voisins des couleurs
; déjà codées. Nouvelle version du flux (14, Duo 15) ; tous les anciens fichiers se relisent comme avant.
; Bêta 5.8 : « Grille: zones » avec ±1 et ±4 : toutes les couleurs délavées sont des multiples de 3 (grilles de 3, 6
; et 9 ; 255 = 85 x 3) : on range leurs NUMÉROS (couleur ÷ 3), comme « Grille: oui » ; même image, fichier plus petit.
; En-tête : octet 7 = $80 | 3 (une grille de 3 pour la décompression) ; les zones dans les bits 5 à 7 des options.
; Bêta 5.9 : ±8, ±16 et ±32 (trois cases de plus) ; les codeurs acceptent N = 16 et 32 (ImageCM12 v12.9, ImageCM13
; c63c : seule la règle de l'écart permis change, au codage : 1 jusqu'à 3, 2 jusqu'à 8, 4 jusqu'à 16, 8 jusqu'à 32,
; 16 jusqu'à 64, N au-delà). Grille : pas 2N + 1. Zones : calme 3 ; ±8 : 9 et 15 ; ±16 : 15 et 33 ; ±32 : 33 et 63.

EnableExplicit

CompilerIf #PB_Compiler_Backend <> #PB_Backend_C
  CompilerError "PB-SuperImageCompressor a besoin du compilateur C (Options du compilateur > Compilateur: C)."
CompilerEndIf
CompilerIf Not #PB_Compiler_Thread
  CompilerError "Cochez «Créer un exécutable threadsafe» dans les options du compilateur."
CompilerEndIf
CompilerIf #PB_Compiler_Processor <> #PB_Processor_x64
  CompilerError "PB-SuperImageCompressor se compile en 64 bits (x64) seulement."
CompilerEndIf

XIncludeFile "ImageOrigine.pbi" ; (bêta 9.9) Procedure.q ImageOrigine(op.q, *b) : les plans d'origine d'une image Photo CD (ne laisse aucune macro C)
XIncludeFile "ImageTR.pbi"     ; (bêta 8) Procedure.q ImageTR(op.q, *b) : le codeur « Très rapide », sans perte (le premier : il ne définit aucune macro C)
XIncludeFile "ImageCM12.pbi"   ; Procedure.q ImageCM12(op.q, *b) : codeur rapide (v12.8), sans perte et ±N
XIncludeFile "ImageCM13.pbi"   ; Procedure.q ImageCM13(op.q, *b) : codeur maximum (ImageCM 13 bêta), sans perte
XIncludeFile "JpegCM2.pbi"     ; (bêta 5.3) Procedure.q JpegCM2(op, *b) : les fichiers JPEG, sans perte (Compresseur PB v12.7)
XIncludeFile "JpegCM3.pbi"     ; (bêta 6.0) Procedure.q JpegCM3(op, *b) : la suite de JpegCM2 (mêmes opérations)
XIncludeFile "JpegCM4.pbi"     ; (bêta 6.1) Procedure.q JpegCM4(op, *b) : le mode JPEG maximum (mêmes opérations)
XIncludeFile "ClaudeImg2.pbi"  ; (bêta 6.4) module ClaudeImg2 : le codeur de « l'autre Claude » (sans perte, RGB, un cœur)
XIncludeFile "ClaudeImg2C.pbi" ; (bêta 6.6) Procedure.q ClaudeImg2C(op.q, *b) : le même en C (rapide ; ses essais sur plusieurs cœurs)
XIncludeFile "VoixQ.pbi"       ; (bêta 10.1) Procedure.q VoixQ(op.q, *b) : la 4e voix du Quatuor

UsePNGImageDecoder() : UseJPEGImageDecoder() : UseTIFFImageDecoder() : UseTGAImageDecoder() : UseGIFImageDecoder()
UsePNGImageEncoder() : UseJPEGImageEncoder()

#NomLogiciel = "PB-SuperImageCompressor"
#VersionLogiciel = "bêta 10.9.1"
#VersionFormat = 11                    ; (bêta 10.1) la plus récente version du format : le Quatuor (codeur 31, flux du Trio en version 2)
#VersionFormat10 = 10                  ; (bêta 10.0) les plans d'origine d'une image sortie d'un JPEG
#VersionFormat9 = 9                    ; (bêta 9.9) les plans d'origine d'une image Photo CD
#VersionFormat8 = 8                    ; (bêta 7.2) un flux c68 avec l'a priori prudent
#VersionFormat7 = 7                    ; (bêta 7.1) ClaudeImg2 avec ses réglages fins
#VersionFormat6 = 6                    ; (bêta 7.0) un flux c67 avec les longues répétitions
#VersionFormat5 = 5                    ; (bêta 6.7) le Trio (codeur 31) ; (bêta 7.0) quand son maître ne s'en sert pas
#VersionFormat4 = 4                    ; (bêta 6.5) codeur maximum c66 (2e vue) : ses fichiers restent en version 4
#VersionFormat2 = 2                    ; (bêta 6.4) ClaudeImg2 (et le codeur maximum c64 de la 6.4)
#VersionFormat1 = 1                    ; (bêta 6.4) le codeur rapide et les JPEG écrivent toujours la version 1
#TailleTete = 26
#CodeurRapide = 12
#CodeurMaximum = 13
#SeuilLisse = 0.40                      ; (bêta 5.5) « Grille: Auto » : la grille si moins de 40 % de zones lisses
#CodeurJpeg = 20                       ; (bêta 5.3) un fichier JPEG rangé tel quel par JpegCM2
#CodeurJpeg3 = 21                      ; (bêta 6.0) un fichier JPEG rangé tel quel par JpegCM3
#CodeurJpeg4 = 22                      ; (bêta 6.1) un fichier JPEG rangé tel quel par JpegCM4 (Maximum + Extrême)
#CodeurClaudeImg2 = 30                 ; (bêta 6.4) ClaudeImg2, le codeur sans perte de « l'autre Claude » (RGB)
#CodeurTrio = 31                       ; (bêta 6.7) le Trio : notre codeur maximum (maître du Duo) et ClaudeImg2 (l'esclave)
#CodeurTresRapide = 40                 ; (bêta 8) le codeur « Très rapide » (ImageTR.pbi), sans perte ; son flux dit sa version (5) et son mode
#VersionMemoire = 4                    ; (bêta 6.8) la version de la mémoire des réglages : à changer quand le gagnant peut changer ; (bêta 7.0) 2 : le codeur c67 ; (bêta 7.2) 3 : le codeur c68 ; (bêta 8.6) 4 : le Maximum seul dans les deux sens
#TrioTete = 4                          ; (bêta 6.7) l'en-tête du Trio dans son flux (version, façon de compter, taille
                                       ; de l'en-tête de ClaudeImg2, notre profil)
#FaconQuatuor = 1                      ; (bêta 10.9) la façon de compter du Quatuor pour les nouveaux fichiers (flux du Trio version 2 + elle)
#QuatuorTete = 8                       ; (bêta 10.1) l'en-tête du flux du Quatuor : celui du Trio (version 2), puis l'empreinte de sa façon de compter (4 octets)
#CoeursMax = 16                        ; fils au plus pour un codeur maximum (le codeur n'en prend pas plus)
#BitExtreme = $80000000                ; (bêta 4.5) bit 31 des réglages du codeur maximum : Extrême
#BitDuo = $1000000000                  ; (bêta 4.7) bit 36 : duo (deux codages complets de l'image, mêlés bit par bit)
#BitEsclave = $2000000000              ; (bêta 4.7) bit 37 : l'esclave du duo (le codage sans Extrême, n'écrit rien)
#BitReseau = $4000000000              ; (bêta 5.2) bit 38 : le réseau de neurones (case «Réseau»)
#BitColonnes = $8000000000            ; (bêta 6.4) bit 39 : le codeur maximum (c64) lit l'image par colonnes
#BitQuartDeTour = $10000000000        ; (bêta 6.4.1) bit 40 (avec le bit 39) : les colonnes en quart de tour (c65)
#DuoPlaceFin = 128                     ; (bêta 4.7) place du drapeau «fin» dans le bloc commun du duo (début aligné sur 64)
#DuoPlaceAttente = 136                 ; (bêta 10.4) l'esclave du Trio y écrit à la fin ses cycles d'attente, puis (+ 8) ses cycles en tout
#DuoPlaceMaitre = 152                  ; (bêta 10.6) notre codeur (le maître) y écrit à la fin ses cycles d'attente de ClaudeImg2, (+ 8) de la voix, (+ 16) en tout, (+ 24) ses attentes longues (ClaudeImg2 | voix << 32)
#DuoPlaceAides = 184                   ; (bêta 10.6) ClaudeImg2 y écrit ses cycles d'attente de ses propres fils d'aide (48 bits du bas) et ses attentes longues du maître (16 bits du haut)
#DuoPlaceActive = 8                    ; (bêta 10.7) le programme y écrit l'attente active demandée (cycles de l'horloge ; 0 : comme avant), lue par notre codeur et ClaudeImg2 en commençant
#DuoPlaceLongues = 72                  ; (bêta 10.7) notre codeur y écrit le temps (cycles) de ses attentes longues de ClaudeImg2, (+ 8) de la voix ; ClaudeImg2, (+ 16) celui des siennes
#CyclesAttenteActive = 262144          ; (bêta 10.7) 2^18 cycles de l'horloge : environ 77 µs à 3,4 GHz
Global AttenteActiveTrio = 0           ; (bêta 10.7) 1 : la décompression du Trio en cours a demandé l'attente active plus longue
#DuoPlaceArrets = 16                   ; (bêta 10.8) notre codeur y écrit : le temps de ses arrêts (plus de 0,6 ms entre deux bits), (+ 8) leur nombre, ce qu'il attendait pendant : (+ 16) ses fils, (+ 24) son fil des moindres carrés, (+ 32) ClaudeImg2 ou la voix ; (+ 40) son attente de ses fils en tout
#DuoPlaceOls = 96                      ; (bêta 10.8) notre codeur : son attente de son fil des moindres carrés en tout
#DuoPlaceAidesLongues = 104            ; (bêta 10.8) ClaudeImg2 : le temps de ses attentes longues de ses fils, (+ 8) leur nombre
Global MaitrePlace = -1                ; (bêta 10.8) la place du fil principal de notre codeur (-1 : pas placé), pour le message
Global PrioriteTrio = 0                ; (bêta 10.9.1) 1 : la décompression du Trio en cours met ses fils principaux au-dessus de la normale
#VersionDuo = 5                        ; (bêta 4.7) version du flux duo du codeur maximum (son premier octet & 15)
#VersionDuo2 = 7                       ; (bêta 4.9) version du flux duo du codeur c59
#VersionDuo3 = 11                      ; (bêta 5.0) version du flux duo du codeur c61
#VersionDuo4 = 13                      ; (bêta 5.2) version du flux duo du codeur c62 (13 : avec l'octet d'options)
#VersionDuo5 = 15                      ; (bêta 5.7) version du flux duo du codeur c63
#VersionFluxMax = 15                   ; (bêta 5.0) ; (bêta 5.2) 13 ; (bêta 5.7) 15 : la plus récente version du flux du codeur maximum qu'on sait relire

; Codes de résultat d'un travail
#Bon = 0
#ErrCodeur = -1
#ErrArret = -2
#ErrMemoire = -3
#ErrFichier = -4
#ErrVerif = -5
#ErrEmpreinte = -6
#ErrFormat = -7
#ErrCompte = -8                        ; (bêta 10.1) un fichier du Quatuor fait par un programme qui compte autrement
#PasFaite = -100                       ; relecture pas encore faite
#SuiviEchec = -4611686018427387904     ; «suivi» d'un codage qui a échoué (la même valeur que les codeurs)
#MarqueOrigine = $7E                   ; (bêta 9.9) premier octet d'un flux « plans d'origine » (jamais écrit par le codeur maximum : ordre de couleurs 7)
#OrigineTete = 20                      ; (bêta 9.9) son en-tête : marque, version 1, 0, sens, puis 4 nombres de 4 octets (exceptions, octets des exceptions, des couleurs, de Y)
#PasOrigine = -1000                    ; (bêta 9.9) AppelOrigine : cette image ou ce flux ne le concerne pas

Enumeration Fenetres
  #Fen
  #FenPrevu             ; (bêta 6.2) la prévisualisation
  #FenRech              ; (bêta 6.9) la Recherche
EndEnumeration

Enumeration Gadgets
  #G_Ouvrir
  #G_TestCoeurs
  #G_TestMemoire
  #G_Apercu
  #G_Infos
  #G_CadreComp
  #G_TexteQualite
  #G_SansPerte
  #G_PM1
  #G_PM2
  #G_PM4
  #G_PM8             ; (bêta 5.9)
  #G_PM16
  #G_PM32
  #G_Degrades
  #G_Grille          ; (bêta 5.4)
  #G_TexteEffort
  #G_Rapide
  #G_Maximum
  #G_GrandeMem
  #G_MemTexte
  #G_MemInfo
  #G_Extreme
  #G_Duo
  #G_Verifier
  #G_TresRapide      ; (bêta 8)
  #G_Compresser
  #G_TexteCoeurs
  #G_Coeurs
  #G_CadreDecomp
  #G_OuvrirPbsic
  #G_InfosPbsic
  #G_TexteFormat
  #G_Format
  #G_TexteQualiteJPEG
  #G_QualiteJPEG
  #G_Decompresser
  #G_Barre
  #G_Etat
  #G_Arreter
  #G_Resultat
  #G_Glisser            ; (bêta 5.2)
  #G_Reseau
  #G_TexteCouleur
  #G_Couleur
  #G_TexteCouleurCol    ; (bêta 6.9.1) « par colonnes: » et sa liste de couleurs
  #G_CouleurCol
  #G_Prevu              ; (bêta 6.2) « Prévisualiser… »
  #G_ClaudeImg2         ; (bêta 6.4) « ClaudeImg2 aussi »
  #G_Quatuor            ; (bêta 10.1) « 4e voix » : le Quatuor
  #G_Recherche          ; (bêta 6.9) « Recherche… »
  #GP_TexteEcart        ; (bêta 6.2) les éléments de la fenêtre de prévisualisation (de #GP_TexteEcart à #GP_Fermer)
  #GP_Ecart
  #GP_Grille
  #GP_Degrades
  #GP_TexteZoom
  #GP_Zoom1
  #GP_Zoom2
  #GP_Zoom4
  #GP_Zoom8
  #GP_TexteVue
  #GP_VueResultat
  #GP_VueEcarts
  #GP_VuePlusieurs
  #GP_Explication       ; (bêta 6.3) la phrase qui explique la vue
  #GP_Image
  #GP_Aide
  #GP_Defile
  #GP_Zones
  #GP_Infos
  #GP_Effacer
  #GP_Compresser
  #GP_Fermer
  #GR_Texte             ; (bêta 6.9) les éléments de la fenêtre de la Recherche (de #GR_Texte à #GR_Fermer)
  #GR_Etat
  #GR_Barre
  #GR_Arreter
  #GR_Fermer
EndEnumeration

Enumeration #PB_Event_FirstCustomValue
  #Ev_Fini
  #Ev_PrevuFini          ; (bêta 6.2) le calcul de la prévisualisation est fini
  #Ev_RechFini           ; (bêta 6.9) le calcul de la Recherche est fini
EndEnumeration

#Minuterie = 1
#LargeurMin = 1000      ; (bêta 5.2) la taille minimale de la fenêtre
#HauteurMin = 780      ; (bêta 6.2) 720 avant : la ligne de « Prévisualiser… » ; (bêta 6.4) 754 avant : « ClaudeImg2 aussi »

; Les 16 nombres .q passés aux codeurs : 0 mémoire de travail, 1 sa taille, 2 largeur, 3 hauteur, 4 canaux et réglages,
; 5 pixels, 6 données, 7 taille max (op 1) ou taille des données (op 2), 8 adresse du compteur de lignes faites,
; 9 adresse de la demande d'arrêt, 10 adresse du «suivi» (relecture en même temps que la compression) ou 0,
; 11 bloc d'échange du fil d'aide (codeur 13, avec 4 << 16 dans b[4]) ou 0, 12 : 0 (codeur 13, bêta 4.7 : avec le
; bit 36 dans b[4], le bloc commun du duo, mis à zéro avant chaque codage ou relecture), 13 bloc de la réserve de fils
; (codeur 13) ou 0, 14 nombre de fils de la réserve (fil du codeur compris ; bits 8 à 15 : part du fil principal + 1,
; 0 = celle du codeur ; bit 24 : poids par groupe ; bit 25 : deux fils d'aide sur le bloc 11), 15 : 16 nombres de
; mesure (codeur 13) ou 0.
Structure ICAppel
  b.q[16]
EndStructure

; Une façon de ranger l'image. Le travail en fait une, ou deux en même temps : avec «dégradés préservés», le ±N et le
; sans perte (le plus petit des deux est gardé).
Structure Candidat
  codeur.i            ; 12 ou 13
  qualite.i           ; 0, 1, 2, 4 (écrite dans l'en-tête)
  degrades.i          ; 1 = dégradés préservés
  W.i
  H.i
  NC.i
  *pixels             ; l'image à ranger (codeur 12 en ±N : remplacée par l'image refaite à la fin du codage)
  flags.q             ; codeur 12 : canaux | N << 8 | G << 21 (le codeur 13 choisit les siens sur l'échantillon)
  grand.i             ; code mémoire du codeur 13 (0 à 7, bêta 4.6 : choisi par le programme)
  verifier.i
  coeurs.i            ; fils pour chaque codeur maximum de ce candidat (compression, et relecture en même temps)
  *sortie             ; le flux compressé
  taille.q            ; taille du flux, ou code d'erreur (< 0)
  crc.l               ; empreinte de l'image refaite
  etape.i             ; 1 = choix des réglages, 2 = compression (et relecture en même temps), 3 = relecture après
  essaisFaits.i
  nbEssais.i
  lignes.q            ; lignes faites par le codeur
  lignesRelues.q      ; lignes faites par la relecture
  suivi.q             ; octets déjà écrits par le codeur, lus par la relecture (-1 - n à la fin, #SuiviEchec si échec)
  *relu               ; l'image relue
  relecture.i         ; #Bon, un code d'erreur, ou #PasFaite
  extreme.i           ; (bêta 4.5) 1 = Extrême (codeur maximum)
  reseau.i            ; (bêta 5.2) 1 = le réseau de neurones (codeur maximum)
  deuxSens.i          ; (bêta 8.6) 1 = le Maximum en sans perte : les deux façons de lire par colonnes sont essayées aussi (avant : Extrême ou Réseau seulement)
  regle.i             ; (bêta 4.5) 1 = réglages déjà choisis (flags) : pas d'échantillon
  second.q            ; (bêta 4.5) le 2e meilleur réglage trouvé sur l'échantillon
  duo.i               ; (bêta 4.7) 0 ; 1 = le maître du duo (avec Extrême) ; 2 = l'esclave (sans Extrême, n'écrit rien)
  *duoBloc            ; (bêta 4.7) bloc commun du codage en duo (le même pour le maître et l'esclave)
  *duoBlocR           ; (bêta 4.7) bloc commun de la relecture en duo («Vérifier»)
  *source.Candidat    ; (bêta 4.7) le candidat dont la relecture lit le flux (0 : lui-même ; l'esclave relit celui du maître)
  *esclave.Candidat   ; (bêta 4.8) le maître d'un duo : son esclave
EndStructure

; Un essai de réglages du codeur maximum, sur l'échantillon (6 bandes de 16 lignes)
Structure Essai
  W.i
  H.i
  NC.i
  *pixels
  flags.q
  taille.q
  *cand.Candidat      ; le candidat dont on compte les essais faits
  fils.i              ; (bêta 4.3) fils du codeur pour cet essai (le même fichier quel que soit ce nombre)
EndStructure

; Le travail en cours (un seul à la fois), partagé entre le fil de travail et la fenêtre
; (bêta 5.6) « Grille: zones » : nombre de pixels de chaque niveau
Structure ZonesParts
  n.q[3]              ; calme (grille de 3), texturé (grille de 5, ou de 6 avec ±4), très texturé (grille de 9)
EndStructure

Structure Travail
  type.i              ; 1 = compression, 2 = décompression, 3 = test des cœurs, 4 = test des niveaux (bêta 4.6.1),
                      ; 5 = compression d'un fichier JPEG par JpegCM2, 6 = sa décompression (bêta 5.3)
  fichierSortie.s
  W.i
  H.i
  NC.i
  *pixels             ; RGB ou RGBA, W * H * NC octets (compression : l'image ; décompression : l'image refaite)
  qualite.i           ; 0, 1, 2, 4
  degrades.i          ; 1 = dégradés préservés (±N)
  codeur.i            ; 12 ou 13
  grand.i             ; compression : code mémoire du codeur 13 (bêta 4.6) ; relecture : l'octet des options du .pbsic
  verifier.i
  coeurs.i            ; fils pour chaque codeur maximum (le réglage «Cœurs», limité selon les codeurs en même temps)
  *flux               ; décompression : le flux lu dans le fichier
  tailleFlux.q
  crcAttendu.l
  tailleFichier.q     ; compression : taille du .pbsic écrit
  resultat.i
  message.s
  etape.i             ; 2 = compression (l'avancement est dans les candidats), 4 = décompression, 5 = préparation
                      ; des couleurs ±N par le codeur rapide (avant le codeur maximum)
  essaisFaits.i
  nbEssais.i
  lignes.q            ; compteur de lignes faites, écrit par le codeur
  arret.q             ; 1 = arrêt demandé
  debutEtape.q
  debut.q
  tempsEssais.q       ; (bêta 8.8) temps passé avant le codage (les essais sur l'échantillon), 0 s'il n'y en a pas eu
  gardeSansPerte.i    ; 1 = le sans perte, plus petit, a été gardé à la place du ±N avec dégradés préservés
  tailleQ.q           ; alors, la taille du flux ±N
  bancEtape.i         ; test des cœurs : essai en cours (1, 2…), nombre d'essais, cœurs de l'essai en cours, hauteur
  bancNb.i
  bancCoeurs.i
  bancH.i
  fichierRapport.s    ; test des cœurs : le rapport écrit
  bancTexte.s         ; test des cœurs : le réglage le plus rapide, en clair
  extreme.i           ; (bêta 4.5) 1 = Extrême
  reseau.i            ; (bêta 5.2) 1 = le réseau de neurones (case «Réseau»)
  extremeDeux.i       ; (bêta 4.5) 1 = deux réglages codés en même temps (Extrême, sans perte)
  gardeSecond.i       ; (bêta 4.5) 1 = le 2e réglage, plus petit, a été gardé
  tailleAutre.q       ; (bêta 4.5) la taille du flux de l'autre réglage
  duo.i               ; (bêta 4.7) compression : 1 = Extrême en duo ; décompression : 1 = flux duo (version 5)
  *jpeg               ; (bêta 5.3) compression : les octets du fichier .jpg ; décompression : le .jpg refait
  tailleJpeg.q        ; (bêta 5.3) leur nombre
  nbBlocs.q           ; (bêta 5.3) JpegCM2 : le nombre de blocs (l'avancement va de 0 à ce nombre)
  grille.i            ; (bêta 5.4) 0, ou le pas de la grille (3, 5 ou 9)
  grilleAuto.i        ; (bêta 5.5) 1 : « Grille: Auto » a choisi (grille ou ±N habituel)
  partLisse.d         ; (bêta 5.5) la part de l'image dans des zones lisses (0 à 1), -1 si pas mesurée
  zones.i             ; (bêta 5.6) 0, ou l'écart choisi (1, 2 ou 4) quand « Grille: zones » a délavé l'image
  zonesParts.ZonesParts   ; (bêta 5.6) les pixels de chaque niveau
  claude.i            ; (bêta 6.4) compression : 1 = ClaudeImg2 essayé aussi
  claudeGarde.i       ; (bêta 6.4) 1 = le fichier de ClaudeImg2, plus petit, a été gardé
  tailleNotre.q       ; (bêta 6.4) alors, la taille du flux de notre codeur
  claudeMessage.s     ; (bêta 6.4) ce qu'a donné ClaudeImg2, pour le résultat
  jfif.i              ; (bêta 10.0) 0, ou variante + 1 : image sortie d'un JPEG, ses plans Y, Cb, Cr sont à la place des pixels
  *jfifExc            ; (bêta 10.0) le flux de ses exceptions (les pixels que la formule ne rend pas), ou 0
  jfifTaille.q        ; (bêta 10.0) octets de ce flux
  jfifN.q             ; (bêta 10.0) nombre d'exceptions
  jfifEcrit.q         ; (bêta 10.0) octets écrits à la fin du fichier pour elles
  origine.i           ; (bêta 9.9) compression : 1 = image Photo CD (ses plans d'origine sont rangés : ni Duo, ni Trio, ni ClaudeImg2)
  colonnes.i          ; (bêta 6.4) 1 = notre codeur a lu l'image par colonnes
  duoColonnes.i       ; (bêta 6.6) Extrême + Duo, sans perte : 1 = un 2e duo, l'image lue par colonnes, en même temps
  grandColonnes.i     ; (bêta 6.6) son code mémoire (celui du duo par lignes, ou un de moins)
  duoColonnesPas.i    ; (bêta 6.6) 1 = pas assez de mémoire pour ce 2e duo
  trio.i              ; (bêta 6.7) compression : 1 = le Trio (avec « ClaudeImg2 aussi ») ; décompression : un fichier du Trio
  quatuor.i           ; (bêta 10.1) compression : 1 = le Quatuor (le Trio + la 4e voix, case « 4e voix »)
  trioGarde.i         ; (bêta 6.7) 1 = le fichier du Trio, plus petit, a été gardé
  grandTrio.i         ; (bêta 6.7) le code mémoire du maître du Trio
  coeursSeul.i        ; (bêta 6.7) fils de notre codeur pour la vérification du Trio (rien d'autre ne tourne alors)
  memCle.s            ; (bêta 6.8) la mémoire des réglages : la clé de l'image et des options ("" : pas pour ce travail)
  memGagnant.s        ; (bêta 6.8) le gagnant retenu ("" : tout essayer) : DL, DC, EL, EC, S ou T
  memR.q              ; (bêta 6.8) ses réglages retenus (sans le code mémoire), et ceux du 2e sens
  memSecond.q
  memTaille.q         ; (bêta 6.8) la taille et le temps de la fois d'avant
  memTemps.q
  memRtrouve.q        ; (bêta 6.8) les réglages trouvés sur l'échantillon pendant ce travail (à retenir)
  memRetenu.s         ; (bêta 6.8) le gagnant retenu à la fin de ce travail ("" : rien de retenu)
  lignesFlux.q        ; (bêta 6.9.1) décompression : les « lignes » que parcourt la relecture (la largeur si lu par colonnes)
  trNiveau.i          ; (bêta 8.2) 0 : « Très rapide » ; 1 : « Rapide » (le même codeur à son niveau 1)
  trCoeurs.i          ; (bêta 8) « Très rapide » : les cœurs à prendre (le réglage « Cœurs », ou tous)
  trPlein.i           ; 1 : mode « taux maxi » choisi (relecture sur un seul cœur) ; 0 : mode « 3 cœurs »
  trOrdre.i           ; l'ordre des couleurs choisi (0 à 5)
  trFilsC.i           ; fils de la compression
  trFilsV.i           ; fils de la relecture
  trEssais.i          ; nombre d'essais faits sur l'échantillon (0 : aucun)
  trApres.i           ; 1 : la relecture s'est faite après la compression (pas de quoi la faire en même temps)
  trLignesV.q         ; lignes relues
EndStructure

Global Travail.Travail
; (bêta 6.4) ClaudeImg2 essayé en même temps que notre codeur (un seul travail à la fois : son module n'a qu'un état)
Structure TravailCI2
  W.i
  H.i
  *pixels             ; une copie de l'image (R, G, B)
  *sortie             ; son flux
  tailleMax.q
  tables.i            ; ses tables : 2^tables cases (25 à 28)
  essais.q            ; ses essais faits sur les morceaux (12 en tout)
  lignes.q            ; lignes faites (compression, puis vérification)
  octets.q            ; octets déjà écrits
  taille.q            ; la taille de son flux, ou un code d'erreur (< 0) ; 0 pendant le travail
  etape.i             ; 1 = essais et compression, 3 = vérification de son fichier, 4 = fini
  temps.q             ; le temps de sa compression (ms)
  fils.i              ; (bêta 6.6) fils pour ses essais (1 à 13)
  sem.i               ; (bêta 6.6) la façon de compter de sa version C (drapeaux 0 à 15)
  suivant.i           ; (bêta 6.6) le prochain essai à prendre (0 à 11 ; 12 : le contrôle de la version C)
  t.q[13]             ; (bêta 6.6) les tailles de ses 12 essais
  profil.i            ; (bêta 6.6) son choix : profil (0 Dofus, 1 Sacred 2) et sens de lecture (0 lignes, 1 colonnes)
  sens.i
  debutCodage.q       ; (bêta 6.6) le début de son codage de l'image entière (ms), 0 avant
  debutVerif.q        ; (bêta 6.6) le début de la relecture de son fichier (ms)
  filsCodage.i        ; (bêta 6.6) fils de son codage de l'image entière
  filsRelu.i          ; (bêta 6.6) fils de sa dernière relecture (1 : par sa version PureBasic)
  *enTete             ; (bêta 6.7) Trio : son en-tête (écrit par l'appel 8)
  trioProfil.i        ; (bêta 6.7) Trio : son profil (0 : TF=8, nos 2e et 3e couleurs en complément ; 1 : TF=0), O1, O2
  O1.i
  O2.i
  notreProfil.i       ; (bêta 6.7) Trio : notre profil (bit 26 de nos réglages : nos décisions « égal à gauche / au-dessus »)
  tailleTrio.q        ; (bêta 6.7) Trio : la taille de son flux (le tout), ou un code d'erreur (< 0) ; 0 avant la fin
EndStructure
Global CI2.TravailCI2
; (bêta 6.6) les paramètres d'un appel de ClaudeImg2C(op, *b)
Structure AppelCI2
  b.q[16]
EndStructure
Global CI2Sem = -2            ; (bêta 6.6) la façon de compter de la version C pour ce compilateur : drapeaux (0 à 15), -1
                              ; (aucune ne correspond : elle reste juste pour ses fichiers, pas pour ceux de la version
                              ; PureBasic), -2 (pas encore sondée)
Global CI2Controle = 0        ; (bêta 6.6) contrôle de la version C sur un morceau : 0 pas fait, 1 mêmes octets que la
                              ; version PureBasic, 2 pas les mêmes, 3 pas pu le faire
Global Dim TableCRC.l(255)
Global ImageSource = 0        ; numéro de l'image ouverte (0 = aucune)
Global FichierSource.s
Global SourceJpeg = 0         ; (bêta 5.3) 1 : l'image ouverte est un fichier JPEG (rangé tel quel par JpegCM2)
Global TailleSource.q
Global ImageApercu = 0
Global ApercuLignes.q = 0      ; (bêta 5.2) lignes de l'image déjà codées, colorées sur l'aperçu (0 : rien)
Global ApercuH = 1             ; (bêta 5.2) la hauteur de l'image en cours de compression
Global ApercuARefaire = 0      ; (bêta 5.2) 1 : refaire l'aperçu à la taille de la fenêtre (à la prochaine minuterie)
Global ChoixCouleur = 0        ; (bêta 5.2) couleur de l'avancement : 0 rouge, 1 vert fluo, 2 bleu, 3 jaune, 4 magenta, 5 blanc, 6 autre, 7 aucune
Global CouleurAutre = RGB(255, 128, 0)   ; (bêta 5.2) l'«autre couleur» choisie (orange au départ)
Global CouleurAvancement = RGB(255, 0, 0)
Global ChoixCouleurCol = 2     ; (bêta 6.9.1) couleur de l'avancement par colonnes (mêmes choix ; bleu au départ)
Global CouleurAutreCol = RGB(0, 200, 255)   ; (bêta 6.9.1) son «autre couleur» (bleu ciel au départ)
Global CouleurAvancementCol = RGB(0, 90, 255)
Global ApercuCol.q = 0         ; (bêta 6.9.1) colonnes déjà codées par une lecture par colonnes, colorées sur l'aperçu
Global ApercuW.q = 1           ; (bêta 6.9.1) la largeur de l'image en cours de compression
Global ApercuColDroite = 0     ; (bêta 6.9.1) 1 : ces colonnes vont de droite à gauche (quart de tour)
Global FenLargeur = 1200, FenHauteur = 800, FenGrande = 0   ; (bêta 5.2) la taille de la fenêtre, retenue
Global FichierPbsic.s         ; le .pbsic choisi pour la décompression
Global FilTravail = 0
; (bêta 9.8) la file d'attente : plusieurs images compressées, ou plusieurs fichiers .pbsic décompressés, l'un après l'autre
Global NewList ChoixImages.s()   ; les images choisies ensemble (plus d'une : « Compresser… » les fait toutes)
Global NewList ChoixPbsic.s()    ; les fichiers .pbsic choisis ensemble (plus d'un : « Décompresser… » les fait tous)
Global NewList Lot.s()           ; pendant que la file tourne : ce qui reste à faire
Global NewMap LotNoms()          ; les fichiers déjà écrits par cette file (deux images de même nom ne s'écrasent pas)
Global LotMode                   ; 0 : pas de file en cours ; 1 : compression ; 2 : décompression
Global LotTotal, LotNumero, LotBons, LotRemplace
Global LotDossier.s, LotSortie.s, LotSource.s, LotNote.s, LotRapport.s, LotEchecs.s, LotEntete.s
Global LotDebut.q, LotDebutFichier.q, LotOctetsAvant.q, LotOctetsApres.q
Global NbFils = 1
Global NbLogiques = 1         ; processeurs logiques de la machine
Global CoeursAuto = 1         ; le réglage «Auto» : le quart des processeurs logiques, de 1 à 8 (8 sur un 16 cœurs / 32 fils)
Global Verrou = 0          ; mutex du compteur des essais
Global CandQ.Candidat         ; le candidat demandé (sans perte, ou ±N)
Global CandL.Candidat         ; le sans perte fait en même temps (avec «dégradés préservés» seulement)
Global CandQE.Candidat        ; (bêta 4.8) l'esclave du duo de CandQ en ±N (en sans perte, CandL reste son esclave)
Global CandLE.Candidat        ; (bêta 4.8) l'esclave du duo du sans perte fait en même temps (±N, dégradés préservés)
Global CandT.Candidat         ; (bêta 6.7) le maître du Trio (notre codeur ; ClaudeImg2 est son esclave)
Global Deux = 0               ; 1 = deux candidats en même temps
Global *MesureCoeurs = 0      ; test des cœurs : les nombres de mesure du codeur (0 en temps normal)
Global MesureEtendue = 0      ; (bêta 4.3) 1 : *MesureCoeurs a 64 nombres (mesures bit par bit) ; (bêta 4.4) 128 nombres
Global FichierIni.s           ; le réglage «Auto» trouvé par le test des cœurs
Global NiveauLu = 0           ; (bêta 4.6.1) le dernier niveau choisi dans la liste «Niveau» (0 = Auto)
Global Dim VitesseUs.d(15)     ; (bêta 4.6.1) microsecondes par pixel de la dernière compression Maximum sans perte
                              ; (indice : Extrême + 2 × Vérifier + 4 × Duo), pour le temps estimé
Global PartAuto = -1          ; part du fil principal dans le calcul de chaque bit, trouvée par le test (-1 : la règle)
Global PlacementAuto = 0      ; 1 : chaque fil du codeur maximum sur son propre cœur physique (trouvé par le test)
Global BancActif = 0          ; test des cœurs : la part et le placement de l'essai en cours
Global BancPart = -1
Global BancPlace = 0
Global LayAuto = 0            ; (bêta 4.3) 1 : poids rangés par groupe (trouvé par le test)
Global Aide2Auto = 1          ; (bêta 4.3) 1 : deux fils pour les moindres carrés (dès que la réserve est là)
Global PrefAuto = 1           ; (bêta 4.4) 0 : sans préchargement après les étapes (trouvé par le test)
Global PrefDeux = 1           ; (bêta 4.4) le même, quand plusieurs codeurs maximum tournent en même temps
Global UnSeulAide = 0         ; (bêta 4.4) 1 : plusieurs codeurs maximum en même temps (un seul fil d'aide chacun)
Global BancPref = 1
Global GrandesAuto = 1        ; (bêta 8.6) 1 : mémoire de travail des codeurs en grandes pages de 2 Mo si Windows le permet ; (bêta 8.7) toujours 1
Global GrandesDeux = 1        ; (bêta 8.6) le même, quand plusieurs codeurs maximum tournent en même temps
Global BancGrandes = 1
Global BancAvance = 1         ; (bêta 8.8) test des cœurs : 0 = cet essai sans la préparation d'avance du codeur Maximum
Global BancEntrees = 1        ; (bêta 8.9) test des cœurs : 0 = cet essai sans le report des poids ni les entrées d'avance
Global DeuxAides = 0          ; (bêta 8.9) 1 : deux compressions à la fois, chacune avec deux fils des moindres carrés
Global MesureRelecture = 0    ; (bêta 8.10) test des cœurs : 1 = les mesures demandées sont celles de la relecture (essais « relecture seule »)
Global BancPartDeplacee = 1   ; (bêta 8.10) test des cœurs : 0 = cet essai garde la part du cœur principal chez lui (b[14] bit 33)
Global BancDeuxCas = 1        ; (bêta 9.1) test des cœurs : 0 = cette décompression sans les entrées des deux cas (b[14] bit 34)
Global BancB14.q = 0          ; (bêta 9.3) test des cœurs : bits de plus dans b[14] pour cet essai (bit 36 : ni pari ni avance locale ; bit 39 : pari sans avance locale ; (bêta 9.4) bit 41 : sans les aides de préparation ; (bêta 9.5) bit 43 : sans la préparation en deux temps ; (bêta 9.6) bit 45 : sans les aides d'avance)
Global GrandesEtat = -1       ; (bêta 8.6) -1 : pas encore demandé ; 0 : Windows refuse le droit ; 1 : droit obtenu
Global GrandesServies.q       ; (bêta 8.6) blocs obtenus en grandes pages
Global GrandesRefusees.q      ; (bêta 8.6) blocs demandés en grandes pages et retombés en pages ordinaires
Global BancLay = 0
Global BancAide2 = 1
; Placement des fils (Windows) : l'ordre des processeurs logiques (MasquePlace), un par cœur physique, groupés par cache
; de niveau 3 (les cœurs proches), puis les seconds processeurs logiques des mêmes cœurs
Prototype.l ProtoInfosProc(*tampon, *longueur)
Prototype.i ProtoAffinite(fil, masque.i)
Prototype.i ProtoFilCourant()
Prototype.l ProtoPriorite(fil, niveau.l)   ; (bêta 10.9.1) SetThreadPriority
Global Affinite.ProtoAffinite = 0
Global FilCourant.ProtoFilCourant = 0
Global Priorite.ProtoPriorite = 0
Global NbPlaces = 0
Global Dim MasquePlace.q(63)
Global Dim PlacePrise(63)
Global VerrouPlaces = 0
; (bêta 4.3, mesure seulement) placement «serré» : tous les processeurs logiques, cœur après cœur, dans le même ordre
; des cœurs (CoeurSMT : le rang du cœur de chacun)
Global NbSMT = 0
Global Dim MasqueSMT.q(63)
Global Dim CoeurSMT(63)
Global NbCoeursPhysiques = 0   ; (bêta 4.3) 0 : inconnu (hors Windows)

Declare.s TexteErreur(code)
Declare.s TexteCoeurs(n)
Declare Occupe(etat)
Declare EstFichierJpeg(fichier.s)   ; (bêta 5.3) définie plus bas, avant LancerCompression
Declare.s NomJpeg(codeur)           ; (bêta 6.0) définie plus bas, avec AppelJpeg

; ---------------------------------------------------------------- outils

; (bêta 9.8) Un message ou une question à l'utilisateur. Pendant la file d'attente rien n'est affiché : le texte est noté
; pour le rapport et la réponse est « reponseLot » (celle qui convient quand personne n'est là pour répondre).
Procedure Demander(texte.s, drapeaux, reponseLot)
  If LotMode
    LotNote + ReplaceString(texte, #LF$, " ")
    If drapeaux = #PB_MessageRequester_YesNo
      If reponseLot = #PB_MessageRequester_Yes
        LotNote + " [la file d'attente a répondu oui]"
      Else
        LotNote + " [la file d'attente a répondu non: fichier sauté]"
      EndIf
    EndIf
    LotNote + " "
    ProcedureReturn reponseLot
  EndIf
  ProcedureReturn MessageRequester(#NomLogiciel, texte, drapeaux)
EndProcedure

Procedure InitCRC()
  Protected i, j, c.l
  For i = 0 To 255
    c = i
    For j = 1 To 8
      If c & 1
        c = $EDB88320 ! ((c >> 1) & $7FFFFFFF)
      Else
        c = (c >> 1) & $7FFFFFFF
      EndIf
    Next
    TableCRC(i) = c
  Next
EndProcedure

; CRC32 (le même que zlib.crc32)
Procedure.l CalculCRC32(*p, n.q)
  Protected c.l = $FFFFFFFF, i.q
  For i = 0 To n - 1
    c = TableCRC((c ! PeekA(*p + i)) & $FF) ! ((c >> 8) & $00FFFFFF)
  Next
  ProcedureReturn ~c
EndProcedure

; (bêta 5.4) « Grille » : chaque couleur (pas l'alpha) devient le numéro du niveau le plus proche d'une grille de pas
; « pas » (3, 5 ou 9 : écart au plus 1, 2 ou 4) ; à la relecture, elle redevient numéro x pas (au plus 255)
Procedure GrilleVersNumeros(*p, n.q, NC, pas)
  Protected i.q, v
  For i = 0 To n - 1
    If NC = 4 And i % 4 = 3 : Continue : EndIf
    v = PeekA(*p + i)
    PokeA(*p + i, (2 * v + pas) / (2 * pas))
  Next
EndProcedure

Procedure GrilleVersCouleurs(*p, n.q, NC, pas)
  Protected i.q, v
  For i = 0 To n - 1
    If NC = 4 And i % 4 = 3 : Continue : EndIf
    v = PeekA(*p + i) * pas
    If v > 255 : v = 255 : EndIf
    PokeA(*p + i, v)
  Next
EndProcedure

; (bêta 5.6) « Grille: zones » : le délavé PAR ZONES, selon la texture autour de chaque pixel. Avec ±1 : la grille de 3
; partout ; avec ±2 : grille de 5 (écart 2) dans les zones texturées, de 3 (écart 1) ailleurs ; avec ±4 : grille de 9
; (écart 4) dans les zones très texturées, de 6 (écart 3) dans les texturées, de 3 ailleurs (3, 6 et 9 : tous des
; multiples de 3, le codeur s'y retrouve mieux qu'avec 3, 5 et 9). « Texturé au seuil t » : dans la
; fenêtre 5 x 5 autour du pixel (coupée au bord de l'image), plus de la moitié des pixels ont un résidu (4 fois le pixel
; moins ses 4 voisins, la plus forte des 3 couleurs) d'au moins 4 t ; seuils 3 (texturé) et 8 (très texturé). Un contour
; seul (une ligne) n'occupe qu'une petite part de la fenêtre : les dégradés près des contours restent calmes. Puis la
; carte est nettoyée (fermeture puis ouverture 3 x 3 : ni points isolés, ni petits trous). Les couleurs refaites sont
; rangées SANS PERTE : la décompression est celle du sans perte (elle n'a rien à savoir des zones).
; (Recopiée ligne pour ligne dans l'atelier : essai_c/zones_pb.c = la référence outils/zcartes.py, zones_pb.)

Procedure ZonesLarg(x, n, r)           ; nombre de places de la fenêtre sur un axe (coupée au bord)
  Protected a = x - r, b = x + r
  If a < 0 : a = 0 : EndIf
  If b > n - 1 : b = n - 1 : EndIf
  ProcedureReturn b - a + 1
EndProcedure

; *s = le nombre de 1 de *m (W x H octets valant 0 ou 1) dans la fenêtre (2r+1) x (2r+1) coupée au bord ; *tmp : travail
Procedure ZonesFenetre(*m, *s, *tmp, W, H, r)
  Protected x, y, d, xx, yy, c
  For y = 0 To H - 1
    For x = 0 To W - 1
      c = 0
      For d = -r To r
        xx = x + d
        If xx >= 0 And xx < W : c = c + PeekA(*m + y * W + xx) : EndIf
      Next
      PokeA(*tmp + y * W + x, c)
    Next
  Next
  For y = 0 To H - 1
    For x = 0 To W - 1
      c = 0
      For d = -r To r
        yy = y + d
        If yy >= 0 And yy < H : c = c + PeekA(*tmp + yy * W + x) : EndIf
      Next
      PokeA(*s + y * W + x, c)
    Next
  Next
EndProcedure

; en place : dilate (erode = 0 : 1 s'il y a un 1 dans la fenêtre 3 x 3) ou érode (erode = 1 : 1 s'il n'y a que des 1)
Procedure ZonesMorpho(*m, *s, *tmp, W, H, erode)
  Protected x, y, c, n
  ZonesFenetre(*m, *s, *tmp, W, H, 1)
  For y = 0 To H - 1
    For x = 0 To W - 1
      c = PeekA(*s + y * W + x)
      If erode
        n = ZonesLarg(x, W, 1) * ZonesLarg(y, H, 1)
        PokeA(*m + y * W + x, Bool(c = n))
      Else
        PokeA(*m + y * W + x, Bool(c > 0))
      EndIf
    Next
  Next
EndProcedure

; (bêta 5.9) le pas de la grille du niveau nb (0 : calme, 1 : texturé, 2 : très texturé) pour l'écart choisi N ; sauf
; avec ±2 (3 et 5), tous des multiples de 3 (rangés en numéros ÷ 3)
Procedure ZonesPas(N, nb)
  If nb = 0 : ProcedureReturn 3 : EndIf
  Select N
    Case 2 : ProcedureReturn 5
    Case 4 : If nb = 1 : ProcedureReturn 6 : Else : ProcedureReturn 9 : EndIf
    Case 8 : If nb = 1 : ProcedureReturn 9 : Else : ProcedureReturn 15 : EndIf
    Case 16 : If nb = 1 : ProcedureReturn 15 : Else : ProcedureReturn 33 : EndIf
    Case 32 : If nb = 1 : ProcedureReturn 33 : Else : ProcedureReturn 63 : EndIf
  EndSelect
  ProcedureReturn 3
EndProcedure

; (bêta 5.9) l'écart des zones dans les bits 5 à 7 des options : 1, 2, 4 comme en 5.8 ; 8 -> 3, 16 -> 5, 32 -> 6
Procedure ZonesCode(N)
  Select N
    Case 8 : ProcedureReturn 3
    Case 16 : ProcedureReturn 5
    Case 32 : ProcedureReturn 6
  EndSelect
  ProcedureReturn N & 7
EndProcedure

Procedure ZonesN(code)
  Select code
    Case 3 : ProcedureReturn 8
    Case 5 : ProcedureReturn 16
    Case 6 : ProcedureReturn 32
  EndSelect
  ProcedureReturn code
EndProcedure

; *p : W * H pixels de NC octets (3 ou 4 : l'alpha n'est pas touché) ; N : l'écart choisi (1, 2, 4, 8, 16 ou 32) ; *parts : les
; pixels de chaque niveau. Renvoie #False si la mémoire manque (l'image n'est alors pas touchée).
Procedure ZonesDelaver(*p, W, H, NC, N, *parts.ZonesParts)
  Protected npx = W * H, i, x, y, c, k, v, a, t, nf, nb, niveaux, pas, e, base   ; (PureBasic ne distingue pas n et N : nf)
  Protected *r4, *m, *s, *tmp, *z
  *r4 = AllocateMemory(npx) : *m = AllocateMemory(npx) : *s = AllocateMemory(npx) : *tmp = AllocateMemory(npx) : *z = AllocateMemory(npx)
  If *r4 = 0 Or *m = 0 Or *s = 0 Or *tmp = 0 Or *z = 0
    If *r4 : FreeMemory(*r4) : EndIf
    If *m : FreeMemory(*m) : EndIf
    If *s : FreeMemory(*s) : EndIf
    If *tmp : FreeMemory(*tmp) : EndIf
    If *z : FreeMemory(*z) : EndIf
    ProcedureReturn #False
  EndIf
  niveaux = 1
  If N >= 2 : niveaux = 2 : EndIf
  If N >= 4 : niveaux = 3 : EndIf
  For y = 0 To H - 1                    ; 1. le résidu x4, la plus forte des 3 couleurs (au plus 255)
    For x = 0 To W - 1
      a = 0
      For c = 0 To 2
        base = (y * W + x) * NC + c
        v = 4 * PeekA(*p + base)
        If y > 0 : v = v - PeekA(*p + base - W * NC) : Else : v = v - PeekA(*p + base) : EndIf
        If y < H - 1 : v = v - PeekA(*p + base + W * NC) : Else : v = v - PeekA(*p + base) : EndIf
        If x > 0 : v = v - PeekA(*p + base - NC) : Else : v = v - PeekA(*p + base) : EndIf
        If x < W - 1 : v = v - PeekA(*p + base + NC) : Else : v = v - PeekA(*p + base) : EndIf
        If v < 0 : v = -v : EndIf
        If v > a : a = v : EndIf
      Next
      If a > 255 : a = 255 : EndIf
      PokeA(*r4 + y * W + x, a)
    Next
  Next
  For k = 0 To niveaux - 2              ; 2. les niveaux texturés : majorité dans la fenêtre 5 x 5, puis nettoyage
    If k = 0 : t = 12 : Else : t = 32 : EndIf   ; 4 fois le seuil (3, puis 8)
    For i = 0 To npx - 1
      PokeA(*m + i, Bool(PeekA(*r4 + i) >= t))
    Next
    ZonesFenetre(*m, *s, *tmp, W, H, 2)
    For y = 0 To H - 1
      For x = 0 To W - 1
        nf = ZonesLarg(x, W, 2) * ZonesLarg(y, H, 2)
        PokeA(*m + y * W + x, Bool(2 * PeekA(*s + y * W + x) >= nf + 1))
      Next
    Next
    ZonesMorpho(*m, *s, *tmp, W, H, 0) : ZonesMorpho(*m, *s, *tmp, W, H, 1)   ; fermeture
    ZonesMorpho(*m, *s, *tmp, W, H, 1) : ZonesMorpho(*m, *s, *tmp, W, H, 0)   ; ouverture
    For i = 0 To npx - 1
      If PeekA(*m + i) And PeekA(*z + i) = k : PokeA(*z + i, k + 1) : EndIf
    Next
  Next
  For i = 0 To 2 : *parts\n[i] = 0 : Next
  For i = 0 To npx - 1                  ; 3. chaque couleur sur la grille de son niveau (pas l'alpha)
    nb = PeekA(*z + i) : *parts\n[nb] = *parts\n[nb] + 1
    pas = ZonesPas(N, nb)                 ; (bêta 5.9)
    For c = 0 To 2
      v = PeekA(*p + i * NC + c)
      e = ((2 * v + pas) / (2 * pas)) * pas
      If e > 255 : e = 255 : EndIf
      PokeA(*p + i * NC + c, e)
    Next
  Next
  FreeMemory(*r4) : FreeMemory(*m) : FreeMemory(*s) : FreeMemory(*tmp) : FreeMemory(*z)
  ProcedureReturn #True
EndProcedure

; (bêta 5.6) le texte des parts de chaque niveau, pour la fenêtre du résultat
Procedure.s TexteZones()
  Protected tot.q = Travail\zonesParts\n[0] + Travail\zonesParts\n[1] + Travail\zonesParts\n[2], t.s, p
  If tot <= 0 : ProcedureReturn "" : EndIf
  t = "calme (grille de 3, ±1): " + StrF(100.0 * Travail\zonesParts\n[0] / tot, 0) + "%"
  If Travail\zones >= 2                 ; (bêta 5.9) les pas de ZonesPas
    p = ZonesPas(Travail\zones, 1) : t + "; texturé (grille de " + Str(p) + ", ±" + Str(p / 2) + "): " + StrF(100.0 * Travail\zonesParts\n[1] / tot, 0) + "%"
  EndIf
  If Travail\zones >= 4
    p = ZonesPas(Travail\zones, 2) : t + "; très texturé (grille de " + Str(p) + ", ±" + Str(p / 2) + "): " + StrF(100.0 * Travail\zonesParts\n[2] / tot, 0) + "%"
  EndIf
  ProcedureReturn t
EndProcedure

; (bêta 5.5) la part de l'image (0 à 1) dans des zones lisses : les pixels dont les 8 voisins (dans l'image) sont, pour
; chaque couleur (pas l'alpha), à 3 près ou moins ; *p : W * H pixels de NC octets (3 ou 4)
Procedure.d PartLisse(*p, W, H, NC)
  Protected x, y, c, dx, dy, xx, yy, v, lisse, n.q
  If W < 1 Or H < 1 : ProcedureReturn 1.0 : EndIf
  For y = 0 To H - 1
    For x = 0 To W - 1
      lisse = #True
      For dy = -1 To 1
        yy = y + dy
        If yy < 0 Or yy >= H : Continue : EndIf
        For dx = -1 To 1
          xx = x + dx
          If xx < 0 Or xx >= W Or (dx = 0 And dy = 0) : Continue : EndIf
          For c = 0 To 2
            v = PeekA(*p + (y * W + x) * NC + c) - PeekA(*p + (yy * W + xx) * NC + c)
            If v > 3 Or v < -3 : lisse = #False : Break 3 : EndIf
          Next
        Next
      Next
      If lisse : n + 1 : EndIf
    Next
  Next
  ProcedureReturn n / (W * H * 1.0)
EndProcedure

Procedure.s Nombre(n.q)
  ProcedureReturn FormatNumber(n, 0, ",", Chr($A0))
EndProcedure

Procedure.s Duree(ms.q)
  Protected s.q = ms / 1000
  If s < 60
    ProcedureReturn Str(s) + " s"
  EndIf
  ProcedureReturn Str(s / 60) + " min " + RSet(Str(s % 60), 2, "0") + " s"
EndProcedure

; (bêta 4.6.1) Ouvre le fichier des réglages pour y écrire sans effacer les autres groupes (le crée s'il n'existe pas)
Procedure OuvrirReglages()
  If OpenPreferences(FichierIni)
    ProcedureReturn #True
  EndIf
  ProcedureReturn Bool(CreatePreferences(FichierIni) <> 0)
EndProcedure

; Place réservée pour le flux compressé : un peu plus que l'image (une image de bruit grossit d'environ 0,3%)
Procedure.q TailleSortie(n.q)
  ProcedureReturn n + n / 64 + 65536
EndProcedure

; (bêta 7.0) 1 si un flux de notre codeur maximum se sert des longues répétitions (c67 : flux des versions 12 et plus,
; octet des options, bit 5) : son fichier prend la version 6 du format (les bêtas d'avant ne savent pas le relire)
Procedure FluxRepetitions(*flux, taille.q)
  If *flux = 0 Or taille < 3 : ProcedureReturn 0 : EndIf
  If (PeekA(*flux) & 15) >= 12 And (PeekA(*flux + 2) & 32) <> 0 : ProcedureReturn 1 : EndIf
  ProcedureReturn 0
EndProcedure

; (bêta 7.2) 1 si un flux de notre codeur maximum a l'a priori prudent (c68 : flux des versions 12 et plus, octet des
; options, bit 6) : son fichier prend la version 8 du format (la 7.1 et les bêtas d'avant ne savent pas le relire)
Procedure FluxApriori(*flux, taille.q)
  If *flux = 0 Or taille < 3 : ProcedureReturn 0 : EndIf
  If (PeekA(*flux) & 15) >= 12 And (PeekA(*flux + 2) & 64) <> 0 : ProcedureReturn 1 : EndIf
  ProcedureReturn 0
EndProcedure

; (bêta 5.0) un flux duo du codeur maximum : version 5 (c57), 7 (c59) ou 11 (c61)
Procedure EstDuo(premierOctet)
  ProcedureReturn Bool((premierOctet & 15) = #VersionDuo Or (premierOctet & 15) = #VersionDuo2 Or (premierOctet & 15) = #VersionDuo3 Or (premierOctet & 15) = #VersionDuo4 Or (premierOctet & 15) = #VersionDuo5)
EndProcedure

Procedure.q AppelCodeur(numero, op, *b.ICAppel)
  If numero = #CodeurRapide
    ProcedureReturn ImageCM12(op, *b)
  EndIf
  ProcedureReturn ImageCM13(op, *b)
EndProcedure

; Le fil d'aide du codeur maximum (op 3) : il fait les «moindres carrés» pendant que l'autre fil code
Procedure FilAide(*bloc)
  ImageCM13(3, *bloc)
EndProcedure

; Un fil de la réserve du codeur maximum (op 9) : il calcule sa part de chaque bit (*a\b[0] : le bloc de la réserve,
; *a\b[1] : son numéro, de 1 à coeurs - 1)
Procedure FilReserve(*a.ICAppel)
  ImageCM13(9, *a)
EndProcedure

; ---------------------------------------------------------------- placement des fils (Windows)

; Lit la forme du processeur : ses cœurs physiques et ses caches de niveau 3 (sur un Ryzen 5950X : deux groupes de 8
; cœurs). Sans ces renseignements (ou hors Windows) : pas de placement, le système place les fils lui-même.
Procedure PreparerPlacement()
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    Protected lib, infos.ProtoInfosProc, longueur.l, *t, n, i, j, k, rel.l, m.q, nbC, nbL3, b, no, m0.q, nn   ; (bêta 10.9.1) m0, nn
    Protected Dim mp.q(63)                          ; (bêta 10.9.1) le nouvel ordre des places
    Protected Dim coeur.q(63)
    Protected Dim l3.q(63)
    Protected Dim pris(63)
    Protected Dim ordre(63)
    lib = OpenLibrary(#PB_Any, "kernel32.dll")
    If lib = 0 : ProcedureReturn : EndIf
    infos = GetFunction(lib, "GetLogicalProcessorInformation")
    If infos = 0 Or GetFunction(lib, "SetThreadAffinityMask") = 0 Or GetFunction(lib, "GetCurrentThread") = 0 : ProcedureReturn : EndIf
    longueur = 0
    infos(0, @longueur)
    If longueur <= 0 Or longueur > 1000000 : ProcedureReturn : EndIf
    *t = AllocateMemory(longueur + 64)
    If *t = 0 : ProcedureReturn : EndIf
    If infos(*t, @longueur) = 0 : FreeMemory(*t) : ProcedureReturn : EndIf
    n = longueur / 32                               ; SYSTEM_LOGICAL_PROCESSOR_INFORMATION : 32 octets en 64 bits
    For i = 0 To n - 1
      m = PeekQ(*t + i * 32) : rel = PeekL(*t + i * 32 + 8)
      If rel = 0 And nbC < 64 And m <> 0                                          ; un cœur physique
        coeur(nbC) = m : nbC + 1
      ElseIf rel = 2 And PeekA(*t + i * 32 + 16) = 3 And nbL3 < 64 And m <> 0     ; un cache de niveau 3
        l3(nbL3) = m : nbL3 + 1
      EndIf
    Next
    FreeMemory(*t)
    NbCoeursPhysiques = nbC
    If nbC < 2 : ProcedureReturn : EndIf
    For k = 0 To nbL3 - 1                           ; les cœurs, groupe de cache par groupe de cache
      For j = 0 To nbC - 1
        If pris(j) = 0 And (coeur(j) & l3(k)) <> 0 : pris(j) = 1 : ordre(no) = j : no + 1 : EndIf
      Next
    Next
    For j = 0 To nbC - 1                            ; ceux qui ne sont dans aucun groupe connu
      If pris(j) = 0 : pris(j) = 1 : ordre(no) = j : no + 1 : EndIf
    Next
    For i = 0 To no - 1                             ; le premier processeur logique de chaque cœur
      m = coeur(ordre(i))
      For b = 0 To 63
        If m & (1 << b) : MasquePlace(NbPlaces) = 1 << b : NbPlaces + 1 : Break : EndIf
      Next
    Next
    For i = no - 1 To 0 Step -1                     ; puis les autres (deux fils par cœur), en commençant par le dernier
      m = coeur(ordre(i)) : k = 0                   ; cœur : le second fil du cœur du fil principal reste libre le plus longtemps
      For b = 0 To 63
        If m & (1 << b)
          If k And NbPlaces < 64 : MasquePlace(NbPlaces) = 1 << b : NbPlaces + 1 : EndIf
          k = 1
        EndIf
      Next
    Next
    For i = 0 To no - 1                             ; (bêta 4.3) l'ordre «serré» : les processeurs logiques cœur après cœur
      m = coeur(ordre(i))
      For b = 0 To 63
        If m & (1 << b) And NbSMT < 64 : MasqueSMT(NbSMT) = 1 << b : CoeurSMT(NbSMT) = i : NbSMT + 1 : EndIf
      Next
    Next
    ; (bêta 10.9.1) le cœur du processeur logique 0 en dernier, le processeur 0 tout à la fin : Windows le charge le plus
    ; (interruptions) ; en 10.8, le fil principal de notre codeur y était placé et s'arrêtait 24 % du temps sans rien attendre
    If NbPlaces > 2
      For j = 0 To nbC - 1
        If coeur(j) & 1 : m0 = coeur(j) : Break : EndIf
      Next
      For i = 0 To NbPlaces - 1
        If (MasquePlace(i) & m0) = 0 : mp(nn) = MasquePlace(i) : nn + 1 : EndIf
      Next
      For i = 0 To NbPlaces - 1
        If (MasquePlace(i) & m0) <> 0 And (MasquePlace(i) & 1) = 0 : mp(nn) = MasquePlace(i) : nn + 1 : EndIf
      Next
      For i = 0 To NbPlaces - 1
        If MasquePlace(i) & 1 : mp(nn) = MasquePlace(i) : nn + 1 : EndIf
      Next
      If nn = NbPlaces
        For i = 0 To NbPlaces - 1 : MasquePlace(i) = mp(i) : Next
      EndIf
    EndIf
    Affinite = GetFunction(lib, "SetThreadAffinityMask")
    FilCourant = GetFunction(lib, "GetCurrentThread")
    Priorite = GetFunction(lib, "SetThreadPriority")   ; (bêta 10.9.1)
  CompilerEndIf
EndProcedure

; Réserve n places voisines dans l'ordre (le fil du codeur, les fils de sa réserve, son fil d'aide) ; rend la première,
; ou -1 (pas de placement, ou plus assez de places libres : deux codeurs en même temps)
Procedure ReserverPlaces(n)
  Protected i, j, ok, r = -1
  If Affinite = 0 Or FilCourant = 0 Or n < 1 Or n > NbPlaces : ProcedureReturn -1 : EndIf
  LockMutex(VerrouPlaces)
  For i = 0 To NbPlaces - n
    ok = #True
    For j = i To i + n - 1
      If PlacePrise(j) : ok = #False : Break : EndIf
    Next
    If ok
      For j = i To i + n - 1 : PlacePrise(j) = 1 : Next
      r = i : Break
    EndIf
  Next
  UnlockMutex(VerrouPlaces)
  ProcedureReturn r
EndProcedure

Procedure RendrePlaces(r, n)
  Protected j
  If r < 0 : ProcedureReturn : EndIf
  LockMutex(VerrouPlaces)
  For j = r To r + n - 1 : PlacePrise(j) = 0 : Next
  UnlockMutex(VerrouPlaces)
EndProcedure

; (bêta 4.3) placement serré : le premier rang >= k qui commence un autre cœur que le rang k - 1 (NbSMT s'il n'y en a plus)
Procedure CoeurNeufSMT(k)
  While k > 0 And k < NbSMT
    If CoeurSMT(k) <> CoeurSMT(k - 1) : Break : EndIf
    k + 1
  Wend
  ProcedureReturn k
EndProcedure

; La part du fil principal (sur 8 pour chaque fil de la réserve) pour un codeur maximum à nf fils : celle du test des
; cœurs pour «Auto», sinon la règle : à 4 fils et plus, le fil principal ne fait que ce qui ne se partage pas
Procedure PartPour(nf)
  If BancActif : ProcedureReturn BancPart : EndIf
  If nf = CoeursAuto And PartAuto >= 0 : ProcedureReturn PartAuto : EndIf
  If nf >= 4 : ProcedureReturn 0 : EndIf
  ProcedureReturn 5
EndProcedure

Procedure PlacePour(nf)
  If BancActif : ProcedureReturn BancPlace : EndIf
  ProcedureReturn PlacementAuto
EndProcedure

; Compression (op 1) ou décompression (op 2) ; le codeur maximum travaille avec son fil d'aide et, si coeurs >= 2, avec
; sa réserve de fils (coeurs fils en tout pour chaque bit). Mêmes octets dans tous les cas. Sans mémoire ou sans fil
; pour l'aide ou la réserve : le codeur travaille avec ce qu'il a, comme avant.
Procedure.q AppelAvecAideDirect(numero, op, *b.ICAppel, coeurs)   ; (bêta 9.9) était AppelAvecAide
  Protected c.ICAppel, tb.q, *bloc, fil, fil2, r.q, tp.q, *reserve, nf, i, pp, place = -1, ancien.i, lay, aide2, np, serre, k, pref
  Protected Dim fils(0)
  Protected Dim args.ICAppel(0)
  If numero <> #CodeurMaximum
    ProcedureReturn AppelCodeur(numero, op, *b)
  EndIf
  tb = ImageCM13(4, @c)
  If tb > 0 : *bloc = AllocateMemory(tb + 64) : EndIf
  If *bloc : fil = CreateThread(@FilAide(), *bloc) : EndIf
  If fil
    *b\b[4] = *b\b[4] | (4 << 16) : *b\b[11] = *bloc
  EndIf
  nf = coeurs
  If nf > #CoeursMax : nf = #CoeursMax : EndIf
  If nf >= 2
    tp = ImageCM13(10, @c)
    If tp > 0 : *reserve = AllocateMemory(tp + 64) : EndIf
    If *reserve
      ReDim fils(nf - 1) : ReDim args(nf - 1)
      For i = 1 To nf - 1
        args(i)\b[0] = *reserve : args(i)\b[1] = i
        fils(i) = CreateThread(@FilReserve(), @args(i))
        If fils(i) = 0
          nf = i                          ; moins de fils que prévu : le codeur se contente de ceux qui tournent
          Break
        EndIf
      Next
      pp = PartPour(nf)
      If BancActif : lay = BancLay : aide2 = BancAide2 : Else : lay = LayAuto : aide2 = Aide2Auto : EndIf
      If BancActif = 0 And UnSeulAide And DeuxAides = 0 : aide2 = 0 : EndIf   ; (bêta 4.4) plusieurs codeurs : un fil d'aide chacun ; (bêta 8.9) sauf deux compressions sans « Vérifier »
      If BancActif : pref = BancPref : ElseIf UnSeulAide : pref = PrefDeux : Else : pref = PrefAuto : EndIf
      If aide2 And fil                    ; (bêta 4.3) un 2e fil pour les moindres carrés, sur le même bloc
        fil2 = CreateThread(@FilAide(), *bloc)
      EndIf
      *b\b[13] = *reserve : *b\b[14] = nf | ((pp + 1) << 8) | (lay << 24)
      If MesureEtendue And *MesureCoeurs And (op = 1 Or MesureRelecture) : *b\b[14] = *b\b[14] | (1 << 26) | (1 << 28) | (1 << 29) : EndIf   ; (bêta 4.4) 128 nombres ; (bêta 8.5) 192 ; (bêta 9.5) 200 ; (bêta 9.6) 208
      If pref = 0 : *b\b[14] = *b\b[14] | (1 << 27) : EndIf                  ; (bêta 4.4) sans préchargement après les étapes
      If BancActif And BancAvance = 0 : *b\b[14] = *b\b[14] | (1 << 30) : EndIf   ; (bêta 8.8) test des cœurs : sans la préparation d'avance
      If BancActif And BancEntrees = 0 : *b\b[14] = *b\b[14] | $100000000 : EndIf   ; (bêta 8.9) test des cœurs : bit 32, sans le report ni les entrées d'avance
      If BancActif And BancPartDeplacee = 0 : *b\b[14] = *b\b[14] | $200000000 : EndIf   ; (bêta 8.10) test des cœurs : bit 33, la part du cœur principal reste chez lui
      ; (bêta 9.2) le bit 34 de b[14] DEMANDE maintenant les entrées des deux cas à la décompression et le bit 35 la part déplacée (sans effet mesuré : plus faits)
      If BancActif And BancB14 : *b\b[14] = *b\b[14] | BancB14 : EndIf   ; (bêta 9.3) test des cœurs : le pari et l'avance locale imposés (bits 36 à 40) ; en usage normal ils se règlent tout seuls
      If fil2 : *b\b[14] = *b\b[14] | (1 << 25) : EndIf
      If AttenteActiveTrio And (*b\b[4] & #BitDuo) : *b\b[14] = *b\b[14] | (255 << 16) : EndIf   ; (bêta 10.7) les fils de la réserve aussi : environ 76 µs au lieu de 14
      If PlacePour(nf) = 2 And op = 1 And NbSMT > nf And Affinite <> 0 And FilCourant <> 0
        ; (bêta 4.3, test des cœurs seulement) placement serré : le fil principal seul sur son cœur, les fils de la
        ; réserve deux par cœur sur les cœurs suivants, les fils d'aide chacun sur un cœur de plus
        ancien = Affinite(FilCourant(), MasqueSMT(0)) : serre = 1
        k = 2                             ; MasqueSMT(1) : le second fil du cœur du fil principal reste libre
        For i = 1 To nf - 1
          If fils(i) And k < NbSMT : Affinite(ThreadID(fils(i)), MasqueSMT(k)) : EndIf
          k + 1
        Next
        If fil
          k = CoeurNeufSMT(k)
          If k < NbSMT : Affinite(ThreadID(fil), MasqueSMT(k)) : k + 1 : EndIf
        EndIf
        If fil2
          k = CoeurNeufSMT(k)
          If k < NbSMT : Affinite(ThreadID(fil2), MasqueSMT(k)) : EndIf
        EndIf
      ElseIf PlacePour(nf)                ; chaque fil sur son propre cœur physique, les plus proches d'abord
        np = nf + 1 : If fil2 : np + 1 : EndIf
        place = ReserverPlaces(np)
        If place >= 0
          ancien = Affinite(FilCourant(), MasquePlace(place))
          MaitrePlace = place                 ; (bêta 10.8) pour le message de la décompression du Trio
          For i = 1 To nf - 1
            If fils(i) : Affinite(ThreadID(fils(i)), MasquePlace(place + i)) : EndIf
          Next
          If fil : Affinite(ThreadID(fil), MasquePlace(place + nf)) : EndIf
          If fil2 : Affinite(ThreadID(fil2), MasquePlace(place + nf + 1)) : EndIf
        EndIf
      EndIf
    EndIf
  EndIf
  If op = 1 Or MesureRelecture : *b\b[15] = *MesureCoeurs : EndIf   ; test des cœurs : le codeur y écrit ses temps (la relecture : seulement dans les essais « relecture seule », bêta 8.10)
  If PrioriteTrio And Priorite <> 0 And FilCourant <> 0 And (*b\b[4] & #BitDuo)   ; (bêta 10.9.1) au-dessus de la normale : le fil principal et la réserve
    Priorite(FilCourant(), 1)
    If *reserve
      For i = 1 To nf - 1
        If fils(i) : Priorite(ThreadID(fils(i)), 1) : EndIf
      Next
    EndIf
  EndIf
  r = AppelCodeur(numero, op, *b)
  If PrioriteTrio And Priorite <> 0 And FilCourant <> 0 And (*b\b[4] & #BitDuo) : Priorite(FilCourant(), 0) : EndIf   ; (bêta 10.9.1) remis à la normale
  *b\b[15] = 0
  If *reserve
    c\b[0] = *reserve
    ImageCM13(11, @c)                   ; arrête les fils de la réserve (déjà fait par le codeur s'il a fini normalement)
    For i = 1 To nf - 1
      If fils(i) : WaitThread(fils(i)) : EndIf
    Next
    *b\b[13] = 0 : *b\b[14] = 0
    FreeMemory(*reserve)
  EndIf
  If place >= 0
    If ancien : Affinite(FilCourant(), ancien) : EndIf
    RendrePlaces(place, np)
  EndIf
  If serre And ancien : Affinite(FilCourant(), ancien) : EndIf
  If fil
    ImageCM13(6, *bloc)                 ; arrête le(s) fil(s) d'aide (déjà fait par le codeur s'il a fini normalement)
    WaitThread(fil)
    If fil2 : WaitThread(fil2) : EndIf
    *b\b[4] = *b\b[4] & ~(15 << 16) : *b\b[11] = 0
  EndIf
  If *bloc : FreeMemory(*bloc) : EndIf
  ProcedureReturn r
EndProcedure

; ---------------------------------------------------------------- (bêta 9.9) les plans d'origine (images Photo CD)
; Une image sortie d'un Photo CD Kodak a été fabriquée à partir de trois plans : Y en pleine taille, deux couleurs en
; demi-taille. ImageOrigine les retrouve ; on les range (les couleurs comme une image à 2 canaux, Y comme une image à
; 1 canal, par le codeur maximum lui-même) à la place du rouge, vert, bleu. Le flux :
;   octet 0 : #MarqueOrigine ; 1 : version (1) ; 2 : 0 ; 3 : sens (0 à 3) ; 4 à 7 : nombre d'exceptions ; 8 à 11 : octets des
;   exceptions ; 12 à 15 : octets des couleurs ; 16 à 19 : octets de Y ; puis les exceptions, les couleurs, Y.

; 1 si le flux est un flux « plans d'origine »
Procedure FluxOrigine(*flux, taille.q)
  If *flux = 0 Or taille < #OrigineTete : ProcedureReturn 0 : EndIf
  ProcedureReturn Bool(PeekA(*flux) = #MarqueOrigine)
EndProcedure

; L'image (3 couleurs) est-elle une image Photo CD dont on retrouve les plans ? Le calcul complet, fait au lancement d'une
; compression (moins d'une seconde en général ; quelques millisecondes pour une image ordinaire).
Procedure EstOrigine(*pixels, W, H)
  Protected a.ICAppel, t.q, r.q, n.q, *Y, *C, *X, *wo
  n = W * H
  If *pixels = 0 Or W < 16 Or H < 16 : ProcedureReturn 0 : EndIf
  a\b[0] = *pixels : a\b[1] = W : a\b[2] = H
  If ImageOrigine(3, @a) <> 1 : ProcedureReturn 0 : EndIf
  t = ImageOrigine(0, @a)
  If t <= 0 : ProcedureReturn 0 : EndIf
  *Y = AllocateMemory(n + 64, #PB_Memory_NoClear) : *C = AllocateMemory(n + 64, #PB_Memory_NoClear)
  *X = AllocateMemory(n / 8 + 4096, #PB_Memory_NoClear) : *wo = AllocateMemory(t + 64, #PB_Memory_NoClear)
  If *Y And *C And *X And *wo
    a\b[3] = *Y : a\b[4] = *C : a\b[5] = *X : a\b[6] = n / 8 + 4096 : a\b[12] = *wo : a\b[13] = t
    r = ImageOrigine(1, @a)
  EndIf
  If *Y : FreeMemory(*Y) : EndIf
  If *C : FreeMemory(*C) : EndIf
  If *X : FreeMemory(*X) : EndIf
  If *wo : FreeMemory(*wo) : EndIf
  ProcedureReturn Bool(r = 1)
EndProcedure

; Le codeur maximum, op 1 (compression) ou 2 (décompression), pour une image Photo CD : rend ce que rendrait le codeur
; (taille du flux, ou 1 ; -1 ou 0 = échec ; -2 = arrêté), ou #PasOrigine si l'image ou le flux ne le concerne pas (alors
; rien n'a changé : l'appelant fait l'appel habituel). Les deux codages se font l'un après l'autre dans la mémoire de
; travail de l'appelant (prévue pour l'image en 3 couleurs : elle suffit), remise à zéro entre les deux.
; Compression avec un « suivi » : rien n'est publié avant la fin (la relecture en même temps attend, puis relit tout).
Procedure.q AppelOrigine(op, *b.ICAppel, coeurs)
  Protected a.ICAppel, s.ICAppel, s2.ICAppel, W.q, H.q, flags.q, garde.q, n.q, t.q, r.q, bidon.q, suivi.q
  Protected *Y, *C, *X, *wo, *flux, w2.q, h2.q, sens.q, nx.q, nexc.q, nc.q, ny.q, taille.q, place.q
  W = *b\b[2] : H = *b\b[3] : flags = *b\b[4] : n = W * H : *flux = *b\b[6]
  If (flags & 255) <> 3 Or (flags & (#BitDuo | #BitEsclave)) <> 0 Or W < 16 Or H < 16 Or *b\b[0] = 0 Or *b\b[5] = 0 Or *flux = 0
    ProcedureReturn #PasOrigine
  EndIf
  If op = 1
    ; sans perte seulement (bits 8 à 21 : ±N, fil d'aide imposé, vérification), pas en duo (b[12])
    If (flags & $3FFF00) <> 0 Or *b\b[12] <> 0 : ProcedureReturn #PasOrigine : EndIf
    a\b[0] = *b\b[5] : a\b[1] = W : a\b[2] = H
    If ImageOrigine(3, @a) <> 1 : ProcedureReturn #PasOrigine : EndIf   ; une image ordinaire : quelques millisecondes
    t = ImageOrigine(0, @a)
    If t <= 0 : ProcedureReturn #PasOrigine : EndIf
    place = n / 8 + 4096 : taille = *b\b[7] : r = #PasOrigine
    *Y = AllocateMemory(n + 64, #PB_Memory_NoClear) : *C = AllocateMemory(n + 64, #PB_Memory_NoClear)
    *X = AllocateMemory(place, #PB_Memory_NoClear) : *wo = AllocateMemory(t + 64, #PB_Memory_NoClear)
    If *Y And *C And *X And *wo
      a\b[3] = *Y : a\b[4] = *C : a\b[5] = *X : a\b[6] = place : a\b[12] = *wo : a\b[13] = t
      If ImageOrigine(1, @a) = 1
        w2 = a\b[7] : h2 = a\b[8] : sens = a\b[9] : nx = a\b[10] : nexc = a\b[11]
        FreeMemory(*wo) : *wo = 0
        ; les réglages gardés pour les deux codages : bits 26 à 34 (profil, masque, vitesse, Extrême, niveau de mémoire),
        ; 38 (réseau : sans effet ici), 39 et 40 (lecture par colonnes), 41 à 43 (options retirées)
        garde = flags & $FC7FC000000
        s\b[2] = w2 : s\b[3] = h2 : s\b[4] = garde | 2
        s2\b[2] = W : s2\b[3] = H : s2\b[4] = garde | 1
        If taille >= #OrigineTete + nx + 65536 And AppelCodeur(#CodeurMaximum, 0, @s) + 64 <= *b\b[1] And AppelCodeur(#CodeurMaximum, 0, @s2) + 64 <= *b\b[1]
          PokeA(*flux, #MarqueOrigine) : PokeA(*flux + 1, 1) : PokeA(*flux + 2, 0) : PokeA(*flux + 3, sens)
          PokeL(*flux + 4, nexc) : PokeL(*flux + 8, nx)
          CopyMemory(*X, *flux + #OrigineTete, nx)
          ; les couleurs d'abord (leur avancement n'est pas montré), puis Y (son avancement est celui de l'image)
          s\b[0] = *b\b[0] : s\b[1] = *b\b[1] : s\b[5] = *C : s\b[6] = *flux + #OrigineTete + nx : s\b[7] = taille - #OrigineTete - nx
          s\b[8] = @bidon : s\b[9] = *b\b[9]
          nc = AppelAvecAideDirect(#CodeurMaximum, 1, @s, coeurs)
          FillMemory(*b\b[0], *b\b[1], 0)
          If nc > 0
            s2\b[0] = *b\b[0] : s2\b[1] = *b\b[1] : s2\b[5] = *Y : s2\b[6] = *flux + #OrigineTete + nx + nc : s2\b[7] = taille - #OrigineTete - nx - nc
            s2\b[8] = *b\b[8] : s2\b[9] = *b\b[9]
            ny = AppelAvecAideDirect(#CodeurMaximum, 1, @s2, coeurs)
            If ny > 0
              PokeL(*flux + 12, nc) : PokeL(*flux + 16, ny)
              r = #OrigineTete + nx + nc + ny
              If *b\b[10] : PokeQ(*b\b[10], -1 - r) : EndIf   ; le suivi : le flux est fini (la relecture en même temps peut commencer)
            ElseIf ny = -2
              r = -2
            Else
              FillMemory(*b\b[0], *b\b[1], 0)   ; (ne devrait pas arriver) le codage habituel reprend tout
              If *b\b[8] : PokeQ(*b\b[8], 0) : EndIf
            EndIf
          ElseIf nc = -2
            r = -2
          EndIf
        EndIf
      EndIf
    EndIf
    If *Y : FreeMemory(*Y) : EndIf
    If *C : FreeMemory(*C) : EndIf
    If *X : FreeMemory(*X) : EndIf
    If *wo : FreeMemory(*wo) : EndIf
    ProcedureReturn r
  EndIf
  ; op 2 : le flux. Avec un suivi, il n'est lisible qu'une fois fini (valeur négative : -1 - taille)
  If *b\b[10] : suivi = PeekQ(*b\b[10]) : EndIf
  If suivi = #SuiviEchec Or (*b\b[10] And suivi = 0) : ProcedureReturn #PasOrigine : EndIf
  taille = *b\b[7] : If suivi < 0 : taille = -1 - suivi : EndIf
  If taille < #OrigineTete Or PeekA(*flux) <> #MarqueOrigine : ProcedureReturn #PasOrigine : EndIf
  If *b\b[10] And suivi > 0 : ProcedureReturn 0 : EndIf   ; (ne devrait pas arriver : un flux « plans d'origine » n'est publié qu'à la fin)
  If PeekA(*flux + 1) <> 1 Or PeekA(*flux + 2) <> 0 Or PeekA(*flux + 3) > 3 : ProcedureReturn 0 : EndIf   ; version inconnue
  sens = PeekA(*flux + 3)
  nexc = PeekL(*flux + 4) & $FFFFFFFF : nx = PeekL(*flux + 8) & $FFFFFFFF : nc = PeekL(*flux + 12) & $FFFFFFFF : ny = PeekL(*flux + 16) & $FFFFFFFF
  If #OrigineTete + nx + nc + ny > taille Or nexc > n : ProcedureReturn 0 : EndIf
  w2 = (W - ((sens >> 1) & 1) + 1) / 2 : h2 = (H - (sens & 1) + 1) / 2
  *Y = AllocateMemory(n + 64, #PB_Memory_NoClear) : *C = AllocateMemory(w2 * h2 * 2 + 64, #PB_Memory_NoClear)
  r = -1
  If *Y And *C
    garde = flags & $700000000             ; le niveau de mémoire (le reste est écrit dans chaque flux)
    s\b[2] = w2 : s\b[3] = h2 : s\b[4] = garde | 2
    s\b[0] = *b\b[0] : s\b[1] = *b\b[1] : s\b[5] = *C : s\b[6] = *flux + #OrigineTete + nx : s\b[7] = nc
    s\b[8] = @bidon : s\b[9] = *b\b[9]
    r = AppelAvecAideDirect(#CodeurMaximum, 2, @s, coeurs)
    If r = 1
      FillMemory(*b\b[0], *b\b[1], 0)
      s2\b[2] = W : s2\b[3] = H : s2\b[4] = garde | 1
      s2\b[0] = *b\b[0] : s2\b[1] = *b\b[1] : s2\b[5] = *Y : s2\b[6] = *flux + #OrigineTete + nx + nc : s2\b[7] = ny
      s2\b[8] = *b\b[8] : s2\b[9] = *b\b[9]
      r = AppelAvecAideDirect(#CodeurMaximum, 2, @s2, coeurs)
    EndIf
    If r = 1
      a\b[0] = *b\b[5] : a\b[1] = W : a\b[2] = H : a\b[3] = *Y : a\b[4] = *C : a\b[5] = *flux + #OrigineTete : a\b[6] = nx : a\b[9] = sens : a\b[11] = nexc
      r = ImageOrigine(2, @a)
    EndIf
  EndIf
  If *Y : FreeMemory(*Y) : EndIf
  If *C : FreeMemory(*C) : EndIf
  ProcedureReturn r
EndProcedure

; Le codeur avec ses fils d'aide. (bêta 9.9) Le codeur maximum passe d'abord par AppelOrigine (images Photo CD).
Procedure.q AppelAvecAide(numero, op, *b.ICAppel, coeurs)
  Protected r.q
  If numero = #CodeurMaximum And (op = 1 Or op = 2)
    r = AppelOrigine(op, *b, coeurs)
    If r <> #PasOrigine : ProcedureReturn r : EndIf
  EndIf
  ProcedureReturn AppelAvecAideDirect(numero, op, *b, coeurs)
EndProcedure

; ---------------------------------------------------------------- (bêta 10.0) les plans d'origine (images sorties d'un JPEG)
; Un PNG fait à partir d'un JPEG : chaque pixel a été calculé à partir de trois nombres Y, Cb, Cr (conversion de la libjpeg).
; PlansJpeg les retrouve et les met À LA PLACE des pixels (ordre Cb, Y, Cr) avant toute compression : tous les codeurs
; travaillent ensuite dessus comme sur une image ordinaire (comme la grille et ses numéros). L'empreinte de l'en-tête est
; celle des plans. À la décompression, PixelsJpeg refait le rouge, vert, bleu. Les exceptions (pixels que la formule ne
; rend pas) vont à la fin du fichier : 4 octets (leur nombre), 4 octets (taille du flux), le flux.

; Transforme l'image sur place si elle sort d'un JPEG : rend 1 (Travail\jfif, jfifExc, jfifTaille, jfifN remplis), sinon 0
; (l'image n'est pas touchée). Le retour est vérifié par ImageOrigine avant de toucher à l'image.
Procedure PlansJpeg(*pixels, W, H)
  Protected a.ICAppel, v.ICAppel, t.q, r.q, n.q, place.q, *X, *wo, *orig
  If Travail\jfifExc : FreeMemory(Travail\jfifExc) : Travail\jfifExc = 0 : EndIf
  Travail\jfif = 0 : Travail\jfifTaille = 0 : Travail\jfifN = 0
  n = W * H
  If *pixels = 0 Or W < 16 Or H < 16 : ProcedureReturn 0 : EndIf
  a\b[0] = *pixels : a\b[1] = W : a\b[2] = H
  If ImageOrigine(7, @a) <> 1 : ProcedureReturn 0 : EndIf   ; une image ordinaire : quelques millisecondes
  t = ImageOrigine(4, @a)
  If t <= 0 : ProcedureReturn 0 : EndIf
  place = n / 8 + 4096
  *X = AllocateMemory(place, #PB_Memory_NoClear) : *wo = AllocateMemory(t + 64, #PB_Memory_NoClear)
  *orig = AllocateMemory(n * 3 + 64, #PB_Memory_NoClear)
  If *X And *wo And *orig
    CopyMemory(*pixels, *orig, n * 3)
    a\b[5] = *X : a\b[6] = place : a\b[12] = *wo : a\b[13] = t
    r = ImageOrigine(5, @a)
    If r = 1
      ; le retour fait pour de vrai, sur une copie des plans (dans la mémoire de travail, assez grande) : il doit rendre
      ; l'image d'origine au pixel près, exceptions comprises ; sinon on remet l'image et on ne transforme rien
      CopyMemory(*pixels, *wo, n * 3)
      v\b[0] = *wo : v\b[1] = W : v\b[2] = H : v\b[5] = *X : v\b[6] = a\b[10] : v\b[9] = a\b[9] : v\b[11] = a\b[11]
      If ImageOrigine(6, @v) = 1 And CompareMemory(*wo, *orig, n * 3)
        Travail\jfif = a\b[9] + 1 : Travail\jfifTaille = a\b[10] : Travail\jfifN = a\b[11] : Travail\jfifExc = *X : *X = 0
      Else
        CopyMemory(*orig, *pixels, n * 3) : r = 0
      EndIf
    EndIf
  EndIf
  If *X : FreeMemory(*X) : EndIf
  If *wo : FreeMemory(*wo) : EndIf
  If *orig : FreeMemory(*orig) : EndIf
  ProcedureReturn Bool(r = 1)
EndProcedure

; Le retour : des plans (Cb, Y, Cr) au rouge, vert, bleu, sur place, exceptions comprises. Rend 1, ou 0 (flux abîmé).
Procedure PixelsJpeg(*pixels, W, H)
  Protected a.ICAppel
  If *pixels = 0 Or Travail\jfif = 0 Or Travail\jfifExc = 0 : ProcedureReturn 0 : EndIf
  a\b[0] = *pixels : a\b[1] = W : a\b[2] = H : a\b[5] = Travail\jfifExc : a\b[6] = Travail\jfifTaille : a\b[9] = Travail\jfif - 1 : a\b[11] = Travail\jfifN
  ProcedureReturn Bool(ImageOrigine(6, @a) = 1)
EndProcedure

; Écrit la fin d'un fichier « image sortie d'un JPEG » (le nombre d'exceptions, la taille de leur flux, le flux).
; Rend les octets écrits (0 si l'image n'en est pas une), -1 si l'écriture échoue.
Procedure.q EcrireFinJpeg(f)
  Protected *t, r.q
  If Travail\jfif = 0 Or Travail\jfifExc = 0 : ProcedureReturn 0 : EndIf
  *t = AllocateMemory(8)
  If *t = 0 : ProcedureReturn -1 : EndIf
  PokeL(*t, Travail\jfifN) : PokeL(*t + 4, Travail\jfifTaille)
  r = 8 + Travail\jfifTaille
  If WriteData(f, *t, 8) <> 8 Or WriteData(f, Travail\jfifExc, Travail\jfifTaille) <> Travail\jfifTaille : r = -1 : EndIf
  FreeMemory(*t)
  ProcedureReturn r
EndProcedure

; (bêta 4.7) Le bloc commun d'un duo (le maître et l'esclave le partagent), mis à zéro ; 0 s'il manque de la mémoire.
; Un bloc neuf pour chaque codage ou relecture en duo.
Procedure DuoBloc()
  Protected c.ICAppel, t.q
  t = ImageCM13(12, @c)
  If t <= 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn AllocateMemory(t + 64)
EndProcedure

; (bêta 4.7) Dit à l'autre côté du duo de s'arrêter, quand celui-ci n'a pas pu commencer ou a échoué : sans cela, il
; attendrait pour toujours les prévisions ou les bits de celui-ci (le codeur le fait lui-même quand il échoue en route)
Procedure DuoFin(*bloc)
  If *bloc
    PokeQ(((*bloc + 63) & ~63) + #DuoPlaceFin, 1)
  EndIf
EndProcedure

; (bêta 10.4) Le temps que l'esclave du Trio (ClaudeImg2) a passé à attendre notre codeur, en millièmes de son temps (il
; l'écrit dans le bloc du duo en finissant) ; -1 : pas mesuré
Procedure AttenteDuo(*bloc)
  Protected a.q, t.q
  If *bloc = 0 : ProcedureReturn -1 : EndIf
  a = PeekQ(((*bloc + 63) & ~63) + #DuoPlaceAttente) : t = PeekQ(((*bloc + 63) & ~63) + #DuoPlaceAttente + 8)
  If t <= 0 Or a < 0 Or a > t : ProcedureReturn -1 : EndIf
  ProcedureReturn (a * 1000) / t
EndProcedure

; (bêta 10.8) Les arrêts de notre codeur pendant la décompression d'un Trio ou d'un Quatuor (plus de 0,6 ms sans donner de
; bit à ClaudeImg2), ce qu'il attendait pendant ces arrêts, et où tournait son fil principal. Une phrase (précédée d'une
; espace), ou "".
Procedure.s TexteArretsDuo(*bloc)
  Protected *z, tm.q, dgt.q, dgn.q, dgp.q, dgo.q, dga.q, dwp.q, dwo.q, ct.q, alt.q, aln.q, t.s, r.q, m.q, b
  If *bloc = 0 : ProcedureReturn "" : EndIf
  *z = (*bloc + 63) & ~63
  tm = PeekQ(*z + #DuoPlaceMaitre + 16) : ct = PeekQ(*z + #DuoPlaceAttente + 8)
  dgt = PeekQ(*z + #DuoPlaceArrets) : dgn = PeekQ(*z + #DuoPlaceArrets + 8) : dgp = PeekQ(*z + #DuoPlaceArrets + 16)
  dga = PeekQ(*z + #DuoPlaceArrets + 32) : dgo = PeekQ(*z + #DuoPlaceArrets + 24) : dwp = PeekQ(*z + #DuoPlaceArrets + 40)
  dwo = PeekQ(*z + #DuoPlaceOls) : alt = PeekQ(*z + #DuoPlaceAidesLongues) : aln = PeekQ(*z + #DuoPlaceAidesLongues + 8)
  If tm <= 0 Or dgt < 0 Or dgt > tm : ProcedureReturn "" : EndIf
  t = " Arrêts de notre codeur (plus de 0,6 ms sans donner de bit): " + Str(dgn) + ", " + Str(dgt * 100 / tm) + "% du temps"
  If dgt > 0
    r = dgt - dgp - dgo - dga : If r < 0 : r = 0 : EndIf
    t + "; pendant ces arrêts, il attendait ses fils " + Str(dgp * 100 / dgt) + "%, son fil des moindres carrés " + Str(dgo * 100 / dgt) + "%, ClaudeImg2 ou la voix " + Str(dga * 100 / dgt) + "%, rien " + Str(r * 100 / dgt) + "%"
  EndIf
  t + ". En tout, il a attendu ses fils " + Str(dwp * 100 / tm) + "% du temps et son fil des moindres carrés " + Str(dwo * 100 / tm) + "%"
  If ct > 0 : t + "; ClaudeImg2 a eu " + Str(aln) + " attentes de ses fils de plus de 0,6 ms (" + Str(alt * 100 / ct) + "% du temps)" : EndIf
  If MaitrePlace >= 0 And MaitrePlace < 64
    m = MasquePlace(MaitrePlace)
    For b = 0 To 63
      If m & (1 << b) : t + "; fil principal de notre codeur placé sur le processeur logique " + Str(b) : Break : EndIf
    Next
  Else
    t + "; fil principal de notre codeur pas placé"
  EndIf
  If PrioriteTrio And Priorite <> 0 And FilCourant <> 0 : t + "; fils principaux au-dessus de la normale" : EndIf   ; (bêta 10.9.1)
  ProcedureReturn t + "."
EndProcedure

; (bêta 10.6) Les attentes mesurées pendant un Trio ou un Quatuor : celles de notre codeur (ClaudeImg2, la voix), celle de
; ClaudeImg2 pour ses propres fils d'aide, et les attentes de plus de 0,6 ms (un fil que Windows a fait attendre ?).
; Rend une phrase précédée d'une espace, ou "" si rien n'a été mesuré.
Global CI2AttentesTexte.s, RelAttentesTexte.s   ; (bêta 10.6) pour les messages de fin du Trio (compression, décompression)
Procedure.s TexteAttentesDuo(*bloc, quatuor)
  Protected *z, wa.q, wv.q, tm.q, lg.q, ct.q, ca.q, aid.q, lgc.q, t.s, lt1.q, lt2.q
  If *bloc = 0 : ProcedureReturn "" : EndIf
  *z = (*bloc + 63) & ~63
  wa = PeekQ(*z + #DuoPlaceMaitre) : wv = PeekQ(*z + #DuoPlaceMaitre + 8) : tm = PeekQ(*z + #DuoPlaceMaitre + 16) : lg = PeekQ(*z + #DuoPlaceMaitre + 24)
  ct = PeekQ(*z + #DuoPlaceAttente + 8) : ca = PeekQ(*z + #DuoPlaceAides)
  If tm <= 0 Or wa < 0 Or wv < 0 Or wa > tm Or wv > tm : ProcedureReturn "" : EndIf
  t = " Attentes: notre codeur a attendu ClaudeImg2 " + Str(wa * 100 / tm) + "% du temps"
  If quatuor : t + " et la voix " + Str(wv * 100 / tm) + "%" : EndIf
  aid = ca & $FFFFFFFFFFFF : lgc = (ca >> 48) & $FFFF
  If ct > 0 And aid <= ct : t + "; ClaudeImg2 a attendu ses fils d'aide " + Str(aid * 100 / ct) + "%" : EndIf
  t + "; attentes de plus de 0,6 ms: notre codeur " + Str((lg & $FFFFFFFF) + ((lg >> 32) & $FFFFFFFF))
  lt1 = PeekQ(*z + #DuoPlaceLongues) + PeekQ(*z + #DuoPlaceLongues + 8) : lt2 = PeekQ(*z + #DuoPlaceLongues + 16)   ; (bêta 10.7) leur temps
  If lt1 > 0 And lt1 <= tm : t + " (" + Str(lt1 * 100 / tm) + "% du temps)" : EndIf
  t + ", ClaudeImg2 " + Str(lgc)
  If ct > 0 And lt2 > 0 And lt2 <= ct : t + " (" + Str(lt2 * 100 / ct) + "% du temps)" : EndIf
  If PeekQ(*z + #DuoPlaceActive) > 0 : t + "; attente active longue" : EndIf
  ProcedureReturn t + "."

EndProcedure

; Compresse W x H pixels (NC canaux) : rend la taille du flux écrit dans *sortie, ou un code d'erreur (< 0).
; Avec ±N (codeur 12), l'image refaite est écrite dans *pixels. *suivi (ou 0) : le codeur y publie les octets déjà
; écrits, pour une relecture en même temps (FilRelecture). coeurs : fils du codeur maximum pour chaque bit.
; (bêta 8.6) La mémoire de travail d'un codeur en grandes pages de 2 Mo. Les tables du codeur maximum font des centaines de Mo
; lues un peu partout : avec les pages ordinaires de 4 Ko, le processeur perd du temps à retrouver où est chaque page (ici,
; sous Linux : 8 à 10 % de temps en moins avec les grandes pages). Windows ne les donne que si le compte a le droit
; « Verrouiller les pages en mémoire » (et le programme lancé en administrateur) : sinon tout se passe comme avant.
#MemGrandesPages = $20000000          ; MEM_LARGE_PAGES
Structure DroitWindows                ; TOKEN_PRIVILEGES à un seul droit (16 octets)
  nombre.l
  luidBas.l
  luidHaut.l
  attributs.l
EndStructure

; Demande à Windows le droit de verrouiller des pages (rend 1 s'il est accordé)
Procedure DroitGrandesPages()
  Protected jeton.i, d.DroitWindows, ok = 0
  If OpenProcessToken_(GetCurrentProcess_(), $28, @jeton)        ; TOKEN_ADJUST_PRIVILEGES | TOKEN_QUERY
    If LookupPrivilegeValue_(0, "SeLockMemoryPrivilege", @d\luidBas)
      d\nombre = 1 : d\attributs = 2                             ; SE_PRIVILEGE_ENABLED
      If AdjustTokenPrivileges_(jeton, 0, @d, 0, 0, 0)
        If GetLastError_() = 0 : ok = 1 : EndIf                   ; 1300 : le compte n'a pas ce droit
      EndIf
    EndIf
    CloseHandle_(jeton)
  EndIf
  ProcedureReturn ok
EndProcedure

; Alloue la mémoire de travail d'un codeur, remplie de zéros : en grandes pages si c'est voulu et possible (*grand\i = 1),
; sinon comme avant. À rendre avec LibererTravail().
Procedure.i AllouerTravail(taille.q, *grand.Integer, voulu = 1)
  Protected *m, t.q, g
  *grand\i = 0
  If BancActif : g = BancGrandes : ElseIf UnSeulAide : g = GrandesDeux : Else : g = GrandesAuto : EndIf
  If voulu And g And GrandesEtat <> 0 And taille >= $1000000      ; 16 Mo au moins
    If GrandesEtat < 0 : GrandesEtat = DroitGrandesPages() : EndIf
    If GrandesEtat = 1
      t = (taille + $1FFFFF) & ~$1FFFFF                            ; un nombre entier de pages de 2 Mo
      *m = VirtualAlloc_(0, t, $3000 | #MemGrandesPages, 4)        ; MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE : rendue à zéro
      If *m
        *grand\i = 1 : GrandesServies + 1
        ProcedureReturn *m
      EndIf
      GrandesRefusees + 1                                          ; pas assez de mémoire d'un seul tenant : pages ordinaires
    EndIf
  EndIf
  ProcedureReturn AllocateMemory(taille)
EndProcedure

Procedure LibererTravail(*m, grand)
  If *m
    If grand
      VirtualFree_(*m, 0, $8000)                                   ; MEM_RELEASE
    Else
      FreeMemory(*m)
    EndIf
  EndIf
EndProcedure

; Ce que Windows a répondu, pour le rapport du test des cœurs
Procedure.s TexteGrandesPages()
  If GrandesEtat = 1
    ProcedureReturn "disponibles (" + Str(GrandesServies) + " blocs servis, " + Str(GrandesRefusees) + " refusés faute de mémoire d'un seul tenant)"
  ElseIf GrandesEtat = 0
    ProcedureReturn "pas disponibles: il faut donner au compte le droit «Verrouiller les pages en mémoire», rouvrir la session et lancer le programme en administrateur (voir LISEZMOI)"
  EndIf
  ProcedureReturn "pas demandées"
EndProcedure

Procedure.q Compresser(numero, W, H, NC, flags.q, *pixels, *sortie, tailleMax.q, *lignes, *arret, *suivi, coeurs, *duo = 0, grandes = 1)
  Protected b.ICAppel, t.q, *mem, r.q, grand.i
  b\b[2] = W : b\b[3] = H : b\b[4] = flags
  t = AppelCodeur(numero, 0, @b)
  If t <= 0
    ProcedureReturn #ErrCodeur
  EndIf
  *mem = AllouerTravail(t + 64, @grand, grandes)   ; (bêta 8.6) en grandes pages si possible
  If *mem = 0
    ProcedureReturn #ErrMemoire
  EndIf
  b\b[0] = *mem : b\b[1] = t + 64
  b\b[5] = *pixels : b\b[6] = *sortie : b\b[7] = tailleMax
  b\b[8] = *lignes : b\b[9] = *arret : b\b[10] = *suivi
  b\b[12] = *duo                         ; (bêta 4.7) bloc commun du duo, ou 0
  r = AppelAvecAide(numero, 1, @b, coeurs)
  LibererTravail(*mem, grand)
  If r = -2
    ProcedureReturn #ErrArret
  ElseIf r <= 0
    ProcedureReturn #ErrCodeur
  EndIf
  ProcedureReturn r
EndProcedure

; Décompresse un flux dans *pixels (W * H * NC octets) : rend #Bon ou un code d'erreur. *suivi (ou 0) : lire le flux
; pendant que le codeur l'écrit.
Procedure Decompresser(numero, W, H, NC, flags.q, *flux, tailleFlux.q, *pixels, *lignes, *arret, *suivi, coeurs, *duo = 0)
  Protected b.ICAppel, t.q, *mem, r.q, grand.i
  b\b[2] = W : b\b[3] = H : b\b[4] = flags
  t = AppelCodeur(numero, 0, @b)
  If t <= 0
    ProcedureReturn #ErrCodeur
  EndIf
  *mem = AllouerTravail(t + 64, @grand)   ; (bêta 8.6) en grandes pages si possible
  If *mem = 0
    ProcedureReturn #ErrMemoire
  EndIf
  b\b[0] = *mem : b\b[1] = t + 64
  b\b[5] = *pixels : b\b[6] = *flux : b\b[7] = tailleFlux
  b\b[8] = *lignes : b\b[9] = *arret : b\b[10] = *suivi
  b\b[12] = *duo                         ; (bêta 4.7) bloc commun du duo, ou 0
  r = AppelAvecAide(numero, 2, @b, coeurs)
  LibererTravail(*mem, grand)
  If r = -2
    ProcedureReturn #ErrArret
  ElseIf r <> 1
    ProcedureReturn #ErrCodeur
  EndIf
  ProcedureReturn #Bon
EndProcedure

; ---------------------------------------------------------------- pixels <-> images PureBasic

; Lit les pixels d'une image PureBasic en RGBA (4 octets par pixel, de haut en bas) dans *dest (W * H * 4 octets).
Procedure LirePixels(img, *dest)
  Protected W = ImageWidth(img), H = ImageHeight(img), x, y, *buf, pitch, fmt, octets, bgr, inverse, *ligne, *p, *d, alpha
  If StartDrawing(ImageOutput(img)) = 0
    ProcedureReturn #False
  EndIf
  *buf = DrawingBuffer() : pitch = DrawingBufferPitch() : fmt = DrawingBufferPixelFormat()
  If *buf = 0
    StopDrawing()
    ProcedureReturn #False
  EndIf
  If fmt & (#PB_PixelFormat_32Bits_RGB | #PB_PixelFormat_32Bits_BGR)
    octets = 4
    alpha = Bool((fmt & #PB_PixelFormat_NoAlpha) = 0)   ; 32 bits sans transparence : le 4e octet ne sert pas
  ElseIf fmt & (#PB_PixelFormat_24Bits_RGB | #PB_PixelFormat_24Bits_BGR)
    octets = 3
  Else
    StopDrawing()
    ProcedureReturn #False
  EndIf
  bgr = Bool(fmt & (#PB_PixelFormat_24Bits_BGR | #PB_PixelFormat_32Bits_BGR))
  inverse = Bool(fmt & #PB_PixelFormat_ReversedY)
  For y = 0 To H - 1
    If inverse
      *ligne = *buf + (H - 1 - y) * pitch
    Else
      *ligne = *buf + y * pitch
    EndIf
    *d = *dest + y * W * 4
    For x = 0 To W - 1
      *p = *ligne + x * octets
      If bgr
        PokeA(*d, PeekA(*p + 2)) : PokeA(*d + 1, PeekA(*p + 1)) : PokeA(*d + 2, PeekA(*p))
      Else
        PokeA(*d, PeekA(*p)) : PokeA(*d + 1, PeekA(*p + 1)) : PokeA(*d + 2, PeekA(*p + 2))
      EndIf
      If alpha
        PokeA(*d + 3, PeekA(*p + 3))
      Else
        PokeA(*d + 3, 255)
      EndIf
      *d + 4
    Next
  Next
  StopDrawing()
  ProcedureReturn #True
EndProcedure

; Crée une image PureBasic depuis des pixels RGB (NC = 3) ou RGBA (NC = 4) ; rend son numéro, ou 0.
Procedure CreerImage(W, H, NC, *src)
  Protected img, x, y, *buf, pitch, fmt, octets, bgr, inverse, *ligne, *p, *s
  If NC = 4
    img = CreateImage(#PB_Any, W, H, 32, #PB_Image_Transparent)
  Else
    img = CreateImage(#PB_Any, W, H, 24)
  EndIf
  If img = 0
    ProcedureReturn 0
  EndIf
  If StartDrawing(ImageOutput(img)) = 0
    FreeImage(img)
    ProcedureReturn 0
  EndIf
  *buf = DrawingBuffer() : pitch = DrawingBufferPitch() : fmt = DrawingBufferPixelFormat()
  If *buf And fmt & (#PB_PixelFormat_32Bits_RGB | #PB_PixelFormat_32Bits_BGR)
    octets = 4
  ElseIf *buf And fmt & (#PB_PixelFormat_24Bits_RGB | #PB_PixelFormat_24Bits_BGR)
    octets = 3
  Else
    StopDrawing() : FreeImage(img)
    ProcedureReturn 0
  EndIf
  bgr = Bool(fmt & (#PB_PixelFormat_24Bits_BGR | #PB_PixelFormat_32Bits_BGR))
  inverse = Bool(fmt & #PB_PixelFormat_ReversedY)
  For y = 0 To H - 1
    If inverse
      *ligne = *buf + (H - 1 - y) * pitch
    Else
      *ligne = *buf + y * pitch
    EndIf
    *s = *src + y * W * NC
    For x = 0 To W - 1
      *p = *ligne + x * octets
      If bgr
        PokeA(*p, PeekA(*s + 2)) : PokeA(*p + 1, PeekA(*s + 1)) : PokeA(*p + 2, PeekA(*s))
      Else
        PokeA(*p, PeekA(*s)) : PokeA(*p + 1, PeekA(*s + 1)) : PokeA(*p + 2, PeekA(*s + 2))
      EndIf
      If octets = 4
        If NC = 4
          PokeA(*p + 3, PeekA(*s + 3))
        Else
          PokeA(*p + 3, 255)
        EndIf
      EndIf
      *s + NC
    Next
  Next
  StopDrawing()
  ProcedureReturn img
EndProcedure

; ---------------------------------------------------------------- choix des réglages du codeur maximum

; Un essai sur l'échantillon (les essais tournent plusieurs à la fois ; chacun avec *e\fils fils, 1 au moins)
Procedure FilEssai(*e.Essai)
  Protected *copie, *sortie, n.q, nf
  n = (*e\W) * (*e\H) * (*e\NC)
  nf = *e\fils : If nf < 1 : nf = 1 : EndIf
  *copie = AllocateMemory(n + 64)
  *sortie = AllocateMemory(TailleSortie(n))
  If *copie And *sortie
    CopyMemory(*e\pixels, *copie, n)
    *e\taille = Compresser(#CodeurMaximum, *e\W, *e\H, *e\NC, *e\flags, *copie, *sortie, TailleSortie(n), 0, @Travail\arret, 0, nf, 0, 0)   ; (bêta 8.6) sans grandes pages
  Else
    *e\taille = #ErrMemoire
  EndIf
  If *copie : FreeMemory(*copie) : EndIf
  If *sortie : FreeMemory(*sortie) : EndIf
  LockMutex(Verrou) : *e\cand\essaisFaits + 1 : UnlockMutex(Verrou)
EndProcedure

; (bêta 4.3) les fils de chaque essai quand n essais tournent ensemble : les cœurs physiques partagés entre eux (et
; entre les deux candidats s'ils cherchent en même temps), de 1 à 4. Ex. 16 cœurs : 12 essais -> 1 fil chacun ;
; 5 essais -> 3 fils chacun. Le résultat de chaque essai ne dépend pas de ce nombre : le choix est le même.
Procedure FilsParEssai(n)
  Protected c = NbCoeursPhysiques, f
  If c < 1 : c = NbLogiques / 2 : EndIf
  If n < 1 : n = 1 : EndIf
  f = c / (n * (1 + Deux))
  If f < 1 : f = 1 : EndIf
  If f > 4 : f = 4 : EndIf
  ProcedureReturn f
EndProcedure

; Lance les essais d'une étape, NbFils à la fois ; rend #Bon ou un code d'erreur.
Procedure LancerEssais(Array essais.Essai(1), premier, dernier)
  Protected i, j, k
  Protected Dim fils(0)
  i = premier
  While i <= dernier
    k = i + NbFils - 1
    If k > dernier : k = dernier : EndIf
    ReDim fils(k - i)
    For j = i To k
      essais(j)\fils = FilsParEssai(k - i + 1)
      fils(j - i) = CreateThread(@FilEssai(), @essais(j))
      If fils(j - i) = 0 : FilEssai(@essais(j)) : EndIf
    Next
    For j = i To k
      If fils(j - i) : WaitThread(fils(j - i)) : EndIf
    Next
    For j = i To k
      If essais(j)\taille = #ErrMemoire            ; pas assez de mémoire pour plusieurs essais à la fois : refait seul
        LockMutex(Verrou) : essais(j)\cand\essaisFaits - 1 : UnlockMutex(Verrou)
        FilEssai(@essais(j))
      EndIf
      If essais(j)\taille < 0 : ProcedureReturn essais(j)\taille : EndIf
    Next
    i = k + 1
  Wend
  ProcedureReturn #Bon
EndProcedure

; (bêta 6.0) Profil 0 contre profil 1 sur un échantillon deux fois plus grand (12 morceaux de 16 lignes répartis de
; haut en bas), avec la façon tr : rend le profil (0 ou 1), ou un code d'erreur (< 0). Pour les égalités seulement.
Procedure ProfilGrandEchantillon(*c.Candidat, tr)
  Protected W = *c\W, H = *c\H, NC = *c\NC, *pixels = *c\pixels, ligne = W * NC, i, d, r, *ech
  Protected Dim e2.Essai(1)
  *ech = AllocateMemory(W * 192 * NC + 64)
  If *ech = 0 : ProcedureReturn #ErrMemoire : EndIf
  For i = 0 To 11
    d = (2 * i * (H - 16) + 11) / 22      ; = arrondi de i * (H - 16) / 11
    CopyMemory(*pixels + d * ligne, *ech + i * 16 * ligne, 16 * ligne)
  Next
  For i = 0 To 1
    e2(i)\W = W : e2(i)\H = 192 : e2(i)\NC = NC : e2(i)\pixels = *ech : e2(i)\cand = *c
    e2(i)\flags = NC | (tr << 22) | (i << 26)      ; profil 0, puis profil 1 (masque 0, vitesse 0)
  Next
  LockMutex(Verrou) : *c\nbEssais + 2 : UnlockMutex(Verrou)
  r = LancerEssais(e2(), 0, 1)
  FreeMemory(*ech)
  If r <> #Bon : ProcedureReturn r : EndIf
  ProcedureReturn Bool(e2(1)\taille < e2(0)\taille)
EndProcedure

; Choisit, sur l'échantillon, la façon de coder les couleurs (tr), le profil, le masque et la vitesse d'apprentissage,
; exactement comme les mesures de l'atelier (lot_v3.py --tr=echantillon3p --masques=0,1 --lrsel ; pbsic.py).
; (bêta 6.4.1) Le choix entre lignes et colonnes n'est plus fait sur l'échantillon (la 6.4 le faisait : il se
; trompait parfois, sur une capture +4 %) : par lignes. Avec Extrême, l'échantillon choisit seulement LAQUELLE des deux façons
; de lire par colonnes (transposée ou quart de tour : là, il choisit bien, 10 nov.) pour le 2e codage (*c\second), et
; c'est le codage complet des deux qui décide entre lignes et colonnes.
; Rend les réglages (canaux | tr << 22 | réglages << 26), ou un code d'erreur (< 0).
Procedure.q ChoisirReglages(*c.Candidat)
  Protected W = *c\W, H = *c\H, NC = *c\NC, *pixels = *c\pixels, grand = *c\grand
  Protected he, i, d, *ech, ligne = W * NC, r, tr, sb, meilleur, prof, msk, lrs, pv, x, y, *p, egaux.q, total.q
  Protected rep.d, s0.q, s1.q, base.q, sl.q, second, tr2, quart
  Protected Dim essais.Essai(18)
  ; l'échantillon : 6 bandes de 16 lignes réparties de haut en bas (toute l'image si elle est petite)
  If 6 * 16 >= H
    he = H : *ech = AllocateMemory(W * H * NC + 64)
    If *ech = 0 : ProcedureReturn #ErrMemoire : EndIf
    CopyMemory(*pixels, *ech, W * H * NC)
  Else
    he = 96 : *ech = AllocateMemory(W * 96 * NC + 64)
    If *ech = 0 : ProcedureReturn #ErrMemoire : EndIf
    For i = 0 To 5
      d = (2 * i * (H - 16) + 5) / 10      ; = arrondi de i * (H - 16) / 5
      CopyMemory(*pixels + d * ligne, *ech + i * 16 * ligne, 16 * ligne)
    Next
  EndIf
  For i = 0 To 18
    essais(i)\W = W : essais(i)\H = he : essais(i)\NC = NC : essais(i)\pixels = *ech : essais(i)\cand = *c
  Next
  *c\nbEssais = 17 + 2 * Bool(*c\extreme Or *c\reseau Or *c\deuxSens) : *c\essaisFaits = 0   ; (bêta 6.4.1) Extrême : 2 essais de plus ; (bêta 7.0) Réseau aussi
  ; étapes 1 et 2 ensemble (12 essais à la fois, un par cœur s'il y en a assez) : les quatre façons de coder les
  ; couleurs, et les quatre autres ordres des couleurs sans ET avec soustraction (4 essais de plus que le choix en
  ; deux temps, mais une attente de moins ; le choix reste exactement le même)
  essais(0)\flags = NC | (0 << 22) : essais(1)\flags = NC | (8 << 22) : essais(2)\flags = NC | (1 << 22) : essais(3)\flags = NC | (9 << 22)
  For i = 0 To 3
    essais(4 + i)\flags = NC | ((2 + i) << 22)
    essais(8 + i)\flags = NC | ((10 + i) << 22)
  Next
  r = LancerEssais(essais(), 0, 11)
  If r <> #Bon : FreeMemory(*ech) : ProcedureReturn r : EndIf
  meilleur = 0
  For i = 1 To 3
    If essais(i)\taille < essais(meilleur)\taille : meilleur = i : EndIf
  Next
  sb = ((essais(meilleur)\flags >> 22) & 15) & 8
  ; les quatre autres ordres, avec ou sans soustraction selon le meilleur des quatre premiers
  For i = 0 To 3
    If sb : d = 8 + i : Else : d = 4 + i : EndIf
    If essais(d)\taille < essais(meilleur)\taille : meilleur = d : EndIf
  Next
  tr = (essais(meilleur)\flags >> 22) & 15
  s0 = essais(meilleur)\taille
  ; (bêta 4.5) le 2e meilleur des 12 essais (une autre façon de coder les couleurs) : pour «Extrême»
  second = -1
  For i = 0 To 11
    If i <> meilleur And (second < 0 Or essais(i)\taille < essais(second)\taille) : second = i : EndIf
  Next
  tr2 = (essais(second)\flags >> 22) & 15
  ; étape 3 : profil «synthétique», masque des contextes ignorés, vitesse d'apprentissage (essais faits d'avance)
  essais(12)\flags = NC | (tr << 22) | (1 << 26)             ; profil 1
  essais(13)\flags = NC | (tr << 22) | (2 << 26)             ; profil 0, masque 1
  essais(14)\flags = NC | (tr << 22) | (16 << 26)            ; profil 0, masque 0, vitesse 1
  essais(15)\flags = NC | (tr << 22) | ((1 | 16) << 26)      ; profil 1, vitesse 1
  essais(16)\flags = NC | (tr << 22) | ((2 | 16) << 26)      ; profil 0, masque 1, vitesse 1
  If *c\extreme Or *c\reseau Or *c\deuxSens                  ; (bêta 8.6) le Maximum seul aussi ; (bêta 6.4.1) les deux façons de lire par colonnes ; (bêta 7.0) Réseau aussi
    essais(17)\flags = NC | (tr << 22) | #BitColonnes                     ; transposée
    essais(18)\flags = NC | (tr << 22) | #BitColonnes | #BitQuartDeTour   ; quart de tour
    r = LancerEssais(essais(), 12, 18)
  Else
    r = LancerEssais(essais(), 12, 16)
  EndIf
  FreeMemory(*ech)
  If r <> #Bon : ProcedureReturn r : EndIf
  s1 = essais(12)\taille
  ; part des pixels égaux à leur voisin de gauche ou du dessus (toute l'image)
  For y = 1 To H - 1
    *p = *pixels + y * ligne + NC
    For x = 1 To W - 1
      If CompareMemory(*p, *p - NC, NC) Or CompareMemory(*p, *p - ligne, NC)
        egaux + 1
      EndIf
      *p + NC
    Next
  Next
  total = (W - 1) * (H - 1)
  If total > 0 : rep = egaux * 1.0 / total : EndIf
  ; (bêta 4.7) plus de profil 1 imposé au-delà de 80 % de pixels égaux à leur voisin : l'échantillon décide (10 images
  ; sur 10, il choisit comme l'image entière ; jeu_casino : profil 0 −1,56 % sur l'image entière)
  If rep < 0.50 And s1 > s0 * 0.995
    prof = 0
  ElseIf s1 < s0
    prof = 1
  Else
    prof = 0
  EndIf
  ; (bêta 6.0) les deux profils presque à égalité (moins de 0,1 % d'écart) : l'échantillon de 6 morceaux ne sait pas
  ; choisir (« Type de puce SSD » : 33 373 contre 33 377 octets ; sur l'image entière, le profil 1 gagne 0,34 %) ; on
  ; refait les deux profils sur 12 morceaux. Le masque et la vitesse se choisissent ensuite comme avant.
  If rep >= 0.50 And Abs(s1 - s0) * 1000 < s0 And 12 * 16 < H
    r = ProfilGrandEchantillon(*c, tr)
    If r < 0 : ProcedureReturn r : EndIf
    prof = r
  EndIf
  If prof = 0
    base = s0 : msk = 0
    If essais(13)\taille < base : msk = 1 : base = essais(13)\taille : EndIf
    If msk = 1 : sl = essais(16)\taille : Else : sl = essais(14)\taille : EndIf
  Else
    base = s1 : msk = 0 : sl = essais(15)\taille
  EndIf
  lrs = Bool(sl < base)
  pv = prof | (msk << 1) | (lrs << 4)
  ; (bêta 6.4) le 2e codage d'Extrême : les mêmes réglages, l'image lue par colonnes (le 2e réglage ne gagnait jamais) ;
  ; (bêta 6.4.1) transposée ou en quart de tour, la plus petite des deux sur l'échantillon
  quart = Bool((*c\extreme Or *c\reseau Or *c\deuxSens) And essais(18)\taille > 0 And essais(18)\taille < essais(17)\taille)   ; (bêta 7.0) Réseau aussi
  *c\second = NC | (tr << 22) | (pv << 26) | (grand << 32) | #BitColonnes | (quart * #BitQuartDeTour)
  If *c\reseau : *c\second = *c\second | #BitReseau : EndIf       ; (bêta 5.2) le réseau, aussi pour le 2e codage
  If *c\extreme
    *c\second = *c\second | #BitExtreme
    If *c\reseau : ProcedureReturn NC | (tr << 22) | (pv << 26) | (grand << 32) | #BitExtreme | #BitReseau : EndIf
    ProcedureReturn NC | (tr << 22) | (pv << 26) | (grand << 32) | #BitExtreme
  EndIf
  If *c\reseau : ProcedureReturn NC | (tr << 22) | (pv << 26) | (grand << 32) | #BitReseau : EndIf
  ProcedureReturn NC | (tr << 22) | (pv << 26) | (grand << 32)
EndProcedure

; ---------------------------------------------------------------- les candidats (codage, et relecture en même temps)

; Relit le flux PENDANT que le codeur l'écrit (le «suivi» des codeurs) : sur un processeur à plusieurs cœurs, la
; vérification ne coûte presque pas de temps en plus. L'image relue est comparée après, quand les deux ont fini.
Procedure FilRelecture(*c.Candidat)
  Protected b.ICAppel, t.q, *mem, r.q, n.q, flags.q, *src.Candidat, grand.i
  *src = *c
  If *c\source : *src = *c\source : EndIf    ; (bêta 4.7) duo : l'esclave relit le flux du maître
  n = (*c\W) * (*c\H) * (*c\NC)
  flags = *c\NC
  If *c\codeur = #CodeurMaximum : flags = flags | (*c\grand << 32) | (*c\flags & (#BitColonnes | #BitQuartDeTour)) : EndIf   ; (bêta 4.6) code mémoire ; (bêta 6.4) le sens de lecture ; (6.4.1) quart de tour
  If *c\duo                                  ; (bêta 4.7) duo : la relecture du maître, ou celle de l'esclave
    flags = flags | #BitDuo
    If *c\duo = 2 : flags = flags | #BitEsclave : EndIf
  EndIf
  b\b[2] = *c\W : b\b[3] = *c\H : b\b[4] = flags
  t = AppelCodeur(*c\codeur, 0, @b)
  If t > 0 : *mem = AllouerTravail(t + 64, @grand) : EndIf   ; (bêta 8.6)
  If *c\relu = 0 : *c\relu = AllocateMemory(n + 64) : EndIf
  If t <= 0 Or *mem = 0 Or *c\relu = 0
    If *mem : LibererTravail(*mem, grand) : EndIf
    If *c\duo : DuoFin(*c\duoBlocR) : EndIf   ; (bêta 4.7) l'autre relecture du duo ne doit pas attendre celle-ci
    *c\relecture = #ErrMemoire          ; pas assez de mémoire pour deux codeurs à la fois : relecture après
    ProcedureReturn
  EndIf
  ; le codeur 13 lit l'octet 1 du flux (drapeau «grande mémoire») avant d'attendre le suivi : attendre qu'il soit écrit
  While *src\suivi >= 0 And *src\suivi < 2 And Travail\arret = 0
    Delay(1)
  Wend
  b\b[0] = *mem : b\b[1] = t + 64 : b\b[5] = *c\relu : b\b[6] = *src\sortie : b\b[7] = TailleSortie(n)
  b\b[8] = @*c\lignesRelues : b\b[9] = @Travail\arret : b\b[10] = @*src\suivi
  If *c\duo : b\b[12] = *c\duoBlocR : EndIf  ; (bêta 4.7)
  r = AppelAvecAide(*c\codeur, 2, @b, *c\coeurs)
  LibererTravail(*mem, grand)
  If r <> 1 And *c\duo : DuoFin(*c\duoBlocR) : EndIf
  If r = 1
    *c\relecture = #Bon
  ElseIf Travail\arret
    *c\relecture = #ErrArret
  Else
    *c\relecture = #ErrVerif
  EndIf
EndProcedure

; Relecture après la compression (quand elle n'a pas pu se faire en même temps)
Procedure RelireApres(*c.Candidat)
  Protected n.q, flags.q, r, *src.Candidat
  *src = *c
  If *c\source : *src = *c\source : EndIf    ; (bêta 4.7) duo : l'esclave relit le flux du maître
  n = (*c\W) * (*c\H) * (*c\NC)
  If *c\relu = 0 : *c\relu = AllocateMemory(n + 64) : EndIf
  If *c\relu = 0
    If *c\duo : DuoFin(*c\duoBlocR) : EndIf   ; (bêta 4.7) l'autre relecture du duo ne doit pas attendre celle-ci
    *c\relecture = #ErrMemoire
    ProcedureReturn
  EndIf
  flags = *c\NC
  If *c\codeur = #CodeurMaximum : flags = flags | (*c\grand << 32) | (*c\flags & (#BitColonnes | #BitQuartDeTour)) : EndIf   ; (bêta 4.6) code mémoire ; (bêta 6.4) le sens de lecture ; (6.4.1) quart de tour
  If *c\duo                                  ; (bêta 4.7) duo
    flags = flags | #BitDuo
    If *c\duo = 2 : flags = flags | #BitEsclave : EndIf
  EndIf
  *c\etape = 3 : *c\lignesRelues = 0
  r = Decompresser(*c\codeur, *c\W, *c\H, *c\NC, flags, *src\sortie, *src\taille, *c\relu, @*c\lignesRelues, @Travail\arret, 0, *c\coeurs, *c\duoBlocR)
  If r <> #Bon And *c\duo : DuoFin(*c\duoBlocR) : EndIf
  If r = #Bon Or r = #ErrArret Or r = #ErrMemoire
    *c\relecture = r
  Else
    *c\relecture = #ErrVerif
  EndIf
EndProcedure

; Un candidat : choix des réglages (codeur 13), puis compression, avec la relecture en même temps si «Vérifier»
Procedure FilCandidat(*c.Candidat)
  Protected n.q, flags.q, fil
  n = (*c\W) * (*c\H) * (*c\NC)
  *c\relecture = #PasFaite
  *c\sortie = AllocateMemory(TailleSortie(n))
  If *c\sortie = 0
    *c\taille = #ErrMemoire
    If *c\duo                            ; (bêta 4.7) l'autre côté du duo (codage et relecture) ne doit pas attendre celui-ci
      DuoFin(*c\duoBloc) : DuoFin(*c\duoBlocR) : *c\suivi = #SuiviEchec
    EndIf
    ProcedureReturn
  EndIf
  If *c\codeur = #CodeurMaximum And *c\regle = 0
    *c\etape = 1
    flags = ChoisirReglages(*c)
    If flags < 0
      *c\taille = flags
      ProcedureReturn
    EndIf
    *c\flags = flags                   ; (bêta 6.4) pour la relecture en même temps (le sens de lecture : bit 39)
    If *c = @CandQ : Travail\tempsEssais = ElapsedMilliseconds() - Travail\debut : EndIf   ; (bêta 8.8) le temps des essais, pour le message de fin
  Else
    flags = *c\flags
  EndIf
  *c\lignes = 0 : *c\lignesRelues = 0 : *c\suivi = 0 : *c\etape = 2
  If *c = @CandQ : Travail\debutEtape = ElapsedMilliseconds() : EndIf   ; (bêta 4.6.1) le temps restant se compte depuis le début du codage
  If *c\verifier
    fil = CreateThread(@FilRelecture(), *c)
    If fil = 0 And *c\duo : DuoFin(*c\duoBlocR) : EndIf   ; (bêta 4.7) l'autre relecture du duo ne doit pas attendre
  EndIf
  *c\taille = Compresser(*c\codeur, *c\W, *c\H, *c\NC, flags, *c\pixels, *c\sortie, TailleSortie(n), @*c\lignes, @Travail\arret, @*c\suivi, *c\coeurs, *c\duoBloc)
  If *c\taille <= 0 And *c\duo : DuoFin(*c\duoBloc) : EndIf   ; (bêta 4.7) l'autre codage du duo ne doit pas attendre
  If *c\taille <= 0 And *c\suivi >= 0
    *c\suivi = #SuiviEchec            ; le codeur n'a pas fini son flux : libérer la relecture qui l'attend
  EndIf
  If fil : WaitThread(fil) : EndIf
  If *c\taille > 0
    *c\crc = CalculCRC32(*c\pixels, n)
    If *c\verifier
      If *c\duo = 0 And (fil = 0 Or *c\relecture = #ErrMemoire)   ; (bêta 4.7) duo : les deux relectures après, ensemble
        RelireApres(*c)
      EndIf
      If *c\relecture = #Bon And CompareMemory(*c\relu, *c\pixels, n) = 0
        *c\relecture = #ErrVerif
      EndIf
    EndIf
  EndIf
EndProcedure

Procedure LibererCandidat(*c.Candidat)
  If *c\pixels : FreeMemory(*c\pixels) : *c\pixels = 0 : EndIf
  If *c\sortie : FreeMemory(*c\sortie) : *c\sortie = 0 : EndIf
  If *c\relu : FreeMemory(*c\relu) : *c\relu = 0 : EndIf
EndProcedure

; Prépare un candidat sur une copie de l'image (rend #False s'il manque de la mémoire)
Procedure PreparerCandidat(*c.Candidat, codeur, qualite, degrades, flags.q)
  Protected n.q = Travail\W * Travail\H * Travail\NC
  FillMemory(*c, SizeOf(Candidat), 0)
  *c\codeur = codeur : *c\qualite = qualite : *c\degrades = degrades : *c\flags = flags
  *c\W = Travail\W : *c\H = Travail\H : *c\NC = Travail\NC
  *c\grand = Travail\grand : *c\verifier = Travail\verifier : *c\relecture = #PasFaite
  If codeur = #CodeurMaximum : *c\extreme = Travail\extreme : *c\reseau = Travail\reseau : EndIf   ; (bêta 5.2) le réseau
  If codeur = #CodeurMaximum And Travail\qualite = 0 : *c\deuxSens = 1 : EndIf   ; (bêta 8.6)
  *c\coeurs = Travail\coeurs
  *c\pixels = AllocateMemory(n + 64)
  If *c\pixels = 0
    ProcedureReturn #False
  EndIf
  CopyMemory(Travail\pixels, *c\pixels, n)
  ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------- les fils de travail

; (bêta 4.7) Duo avec «Vérifier», quand les relectures n'ont pas pu se faire pendant la compression (mémoire, fil) :
; les deux relectures du duo, ensemble, après (un bloc commun neuf)
Procedure RelireDuoApres(*m.Candidat, *s.Candidat)
  Protected *bloc, fil, n.q = Travail\W * Travail\H * Travail\NC
  *bloc = DuoBloc()
  *m\duoBlocR = *bloc : *s\duoBlocR = *bloc
  *m\relecture = #PasFaite : *s\relecture = #PasFaite
  If *bloc
    fil = CreateThread(@RelireApres(), *s)
  EndIf
  If fil = 0
    *m\relecture = #ErrMemoire
  Else
    RelireApres(*m)
    WaitThread(fil)
    If *m\relecture = #Bon And CompareMemory(*m\relu, *m\pixels, n) = 0 : *m\relecture = #ErrVerif : EndIf
    If *s\relecture = #Bon And CompareMemory(*s\relu, *s\pixels, n) = 0 : *s\relecture = #ErrVerif : EndIf
  EndIf
  If *bloc : FreeMemory(*bloc) : EndIf
  *m\duoBlocR = 0 : *s\duoBlocR = 0
EndProcedure

; (bêta 4.8) Un duo : le maître *m (réglages r, avec Extrême) et son esclave *s (les mêmes sans Extrême ; il apprend plus
; lentement, et, avec --bm, à l'autre vitesse quand l'échantillon les trouve proches) codent l'image en même temps, pas à
; pas, sur deux fils ; seul le maître écrit le flux. Avec «Vérifier», leurs deux relectures de même, pendant la
; compression (ou après, ensemble, si la mémoire a manqué). Le duo du sans perte de la 4.7 passe par ici (mêmes fichiers).
Procedure FaireDuo(*m.Candidat, *s.Candidat, r.q)
  Protected fil2, *blocC, *blocR
  *m\flags = r | #BitDuo : *m\regle = 1 : *m\duo = 1 : *m\esclave = *s
  *s\flags = (r & ~#BitExtreme & ~#BitReseau) | #BitDuo | #BitEsclave : *s\regle = 1 : *s\duo = 2 : *s\source = *m   ; (bêta 5.2) jamais de réseau dans l'esclave
  *blocC = DuoBloc() : *m\duoBloc = *blocC : *s\duoBloc = *blocC
  If *m\verifier
    *blocR = DuoBloc() : *m\duoBlocR = *blocR : *s\duoBlocR = *blocR
  EndIf
  If *blocC And (*m\verifier = 0 Or *blocR)
    fil2 = CreateThread(@FilCandidat(), *s)
  EndIf
  If fil2
    FilCandidat(*m)
    WaitThread(fil2)
    If *m\verifier And *m\taille > 0 And *s\taille > 0 And Travail\arret = 0
      If *m\relecture = #PasFaite Or *m\relecture = #ErrMemoire Or *s\relecture = #PasFaite Or *s\relecture = #ErrMemoire
        If *blocR : FreeMemory(*blocR) : *blocR = 0 : EndIf
        RelireDuoApres(*m, *s)
      EndIf
    EndIf
  Else
    *m\taille = #ErrMemoire
  EndIf
  If *blocC : FreeMemory(*blocC) : EndIf
  If *blocR : FreeMemory(*blocR) : EndIf
  *m\duoBloc = 0 : *s\duoBloc = 0 : *m\duoBlocR = 0 : *s\duoBlocR = 0
EndProcedure

; (bêta 6.6) Le 2e duo d'Extrême + Duo en sans perte (CandQE, avec CandLE pour esclave) : l'image lue par colonnes, sur un
; autre fil, en même temps que le duo par lignes (CandQ et CandL)
Global DuoColonnesR.q
Procedure FilDuoColonnes(rien)
  FaireDuo(@CandQE, @CandLE, DuoColonnesR)
EndProcedure

; (bêta 4.8) Le sans perte fait en même temps qu'un ±N en duo (dégradés préservés) : ses réglages sur l'échantillon, puis
; son duo (avec CandLE pour esclave), sur un autre fil
Procedure FilPaireDuo(*m.Candidat)
  Protected r.q
  *m\etape = 1
  If *m\regle                           ; (bêta 6.9) la mémoire des réglages : les réglages retenus, pas d'essais
    r = *m\flags
  Else
    r = ChoisirReglages(*m)
  EndIf
  If r < 0
    *m\taille = r
    ProcedureReturn
  EndIf
  FaireDuo(*m, *m\esclave, r)
EndProcedure

; (bêta 4.8) Un duo est bon si le maître ET l'esclave ont fini, et, avec «Vérifier», si leurs deux relectures redonnent
; l'image ; sinon, le code d'erreur à montrer
Procedure DuoErreur(*m.Candidat)
  Protected *s.Candidat = *m\esclave
  If *m\taille < 0
    If *s                                ; la vraie cause : l'esclave a manqué de mémoire (il a arrêté le maître)
      If *s\taille = #ErrMemoire : ProcedureReturn #ErrMemoire : EndIf
    EndIf
    ProcedureReturn *m\taille
  EndIf
  If *s = 0 : ProcedureReturn #ErrCodeur : EndIf
  If *s\taille <= 0
    If *s\taille < 0 : ProcedureReturn *s\taille : EndIf
    ProcedureReturn #ErrCodeur
  EndIf
  If *m\verifier And *m\relecture <> #Bon : ProcedureReturn *m\relecture : EndIf
  If *s\verifier And *s\relecture <> #Bon : ProcedureReturn *s\relecture : EndIf
  ProcedureReturn #Bon
EndProcedure

; (bêta 6.4) Les tables de ClaudeImg2 pour une image W x H : les plus grandes (2^28 : son meilleur réglage, 4,6 Go) qui
; tiennent dans reste (la mémoire libre moins ce que prendront nos codeurs), en en laissant un dixième ; 0 si aucune
Procedure TablesClaudeImg2(W, H, reste.q)
  Protected t
  For t = 28 To 25 Step -1
    If ClaudeImg2::Memoire(W, H, t) <= reste / 10 * 9 : ProcedureReturn t : EndIf
  Next
  ProcedureReturn 0
EndProcedure

; (bêta 10.5) Les grandes pages pour ClaudeImg2 (sa version C range elle-même ses tables, plusieurs Go dans le Trio) :
; avec le droit « Verrouiller les pages en mémoire » (le même que pour notre codeur, bêta 8.6), on lui donne les adresses de
; VirtualAlloc et VirtualFree (appel 0 : b[1] = 1, b[2], b[3]) ; il prend alors en grandes pages de 2 Mo ses tables de
; 16 Mo et plus, sinon comme avant. Mêmes calculs, mêmes fichiers. Une fois par session.
Global LibNoyauCI2, GrandesCI2Faites   ; (bêta 10.5) kernel32 (reste ouverte) ; 1 : ClaudeImg2 a reçu ce qu'il faut (appel 0)
Global CI2GPAvant.q, CI2GPTexte.s, RelCI2GPTexte.s   ; (bêta 10.5) pour les messages de fin du Trio
Procedure GrandesPagesCI2(*a.AppelCI2)
  If GrandesAuto = 0 : ProcedureReturn : EndIf
  If GrandesEtat < 0 : GrandesEtat = DroitGrandesPages() : EndIf
  If GrandesEtat <> 1 : ProcedureReturn : EndIf
  If LibNoyauCI2 = 0 : LibNoyauCI2 = OpenLibrary(#PB_Any, "kernel32.dll") : EndIf
  If LibNoyauCI2
    *a\b[2] = GetFunction(LibNoyauCI2, "VirtualAlloc") : *a\b[3] = GetFunction(LibNoyauCI2, "VirtualFree")
    If *a\b[2] And *a\b[3] : *a\b[1] = 1 : EndIf
  EndIf
EndProcedure

; (bêta 10.5) Avant une relecture par ClaudeImg2 (qui n'a pas toujours besoin de l'appel 0) : lui donner les grandes pages
Procedure PreparerCI2Relecture()
  Protected a.AppelCI2
  If GrandesCI2Faites = 0
    GrandesPagesCI2(@a)
    ClaudeImg2C(0, @a)                    ; b[0] = 0 : sans la sonde, seulement les tables fixes et les grandes pages
    GrandesCI2Faites = 1
  EndIf
EndProcedure

; (bêta 10.5) Combien de tables de ClaudeImg2 ont eu leurs grandes pages (appel 12 : servies | refusées << 32), et le
; morceau de message qui le dit pour un codage (depuis « avant »)
Procedure.q CompteGrandesCI2()
  Protected a.AppelCI2
  ProcedureReturn ClaudeImg2C(12, @a)
EndProcedure

Procedure.s TexteGrandesCI2(avant.q)
  Protected apres.q = CompteGrandesCI2(), sv.q, rf.q
  sv = (apres & $FFFFFFFF) - (avant & $FFFFFFFF) : rf = (apres >> 32) - (avant >> 32)
  If rf > 0 : ProcedureReturn ", sans grandes pages pour " + Str(rf) + " de ses tables (Windows n'avait pas assez de mémoire d'un seul tenant)" : EndIf
  If sv > 0 : ProcedureReturn ", en grandes pages" : EndIf
  ProcedureReturn ""
EndProcedure

; (bêta 6.6) La façon de compter de la version C de ClaudeImg2 pour ce compilateur, une fois par session : sa version
; PureBasic fait les lignes sensibles (ClaudeImg2::Sonde), la version C compare (appel 0). Rend les drapeaux (0 à 15),
; ou -1 si aucune façon ne correspond.
Procedure SemClaudeImg2()
  Protected *res, a.AppelCI2
  If CI2Sem = -2
    *res = AllocateMemory(256)
    If *res = 0 : ProcedureReturn -1 : EndIf
    ClaudeImg2::Sonde(*res)
    a\b[0] = *res
    GrandesPagesCI2(@a) : GrandesCI2Faites = 1   ; (bêta 10.5) les grandes pages, avec le même appel
    CI2Sem = ClaudeImg2C(0, @a)
    FreeMemory(*res)
  EndIf
  ProcedureReturn CI2Sem
EndProcedure

; (bêta 6.6) Le contrôle de la version C, une fois par session : un morceau de 16 x 16 pixels du centre de l'image, ses 2
; profils, fait par sa version PureBasic et par la version C ; mêmes octets attendus (CI2Controle : 1 oui, 2 non, 3 pas pu)
Procedure ControleCI2()
  Protected *x, *y, p, ta.q, tb.q, a.AppelCI2, r = 1
  *x = AllocateMemory(70000) : *y = AllocateMemory(70000)
  If *x = 0 Or *y = 0
    r = 3
  Else
    For p = 0 To 1
      ta = ClaudeImg2::Morceau(CI2\pixels, CI2\W, CI2\H, *x, 70000, p)
      a\b[0] = CI2\pixels : a\b[1] = CI2\W : a\b[2] = CI2\H : a\b[3] = *y : a\b[4] = 70000 : a\b[5] = p : a\b[6] = CI2\sem
      tb = ClaudeImg2C(4, @a)
      If ta <= 0 Or tb <= 0
        r = 3
      ElseIf ta <> tb Or CompareMemory(*x, *y, ta) = 0
        r = 2
      EndIf
      If r <> 1 : Break : EndIf
    Next
  EndIf
  If *x : FreeMemory(*x) : EndIf
  If *y : FreeMemory(*y) : EndIf
  CI2Controle = r
EndProcedure

; (bêta 6.6) Un fil des essais de ClaudeImg2 (version C) : prend l'essai suivant (0 à 11 ; 12 : le contrôle de la version
; C, s'il n'est pas encore fait dans cette session) jusqu'au dernier
Procedure FilEssaiCI2(rien)
  Protected n, a.AppelCI2
  Repeat
    LockMutex(Verrou) : n = CI2\suivant : CI2\suivant = n + 1 : UnlockMutex(Verrou)
    If n > 12 : Break : EndIf
    If n = 12
      If CI2Controle = 0 And Travail\arret = 0 : ControleCI2() : EndIf
    ElseIf Travail\arret = 0
      a\b[0] = CI2\pixels : a\b[1] = CI2\W : a\b[2] = CI2\H : a\b[3] = n : a\b[4] = CI2\sem : a\b[5] = @Travail\arret
      CI2\t[n] = ClaudeImg2C(1, @a)
      LockMutex(Verrou) : CI2\essais = CI2\essais + 1 : UnlockMutex(Verrou)
    EndIf
  ForEver
EndProcedure

; (bêta 6.6) Un fil d'aide de la version C de ClaudeImg2 (appel 6) : il fait sa part de chaque bit de l'image entière
Procedure FilAideCI2(*bloc)
  ClaudeImg2C(6, *bloc)
EndProcedure

; (bêta 6.6) Combien de fils en tout pour l'image entière de ClaudeImg2 (sa version C ; mêmes octets avec 1 ou 16 fils).
; Un peu plus de la moitié de son travail se partage entre les fils (mesuré : 56 %), le reste non : 8 fils le rendent
; environ 2 fois plus rapide, et au-delà il ne gagne presque plus rien. seul = 0 : en même temps que nos codeurs (ils
; prennent les cœurs : la moitié des cœurs physiques, au plus 8) ; seul = 1 : rien d'autre ne tourne (au plus 8).
Procedure FilsCI2(seul)
  Protected c = NbCoeursPhysiques, n
  If c < 1 : c = NbLogiques / 2 : EndIf
  If c < 1 : c = 1 : EndIf
  If seul : n = c : Else : n = c / 2 : EndIf
  If n > 8 : n = 8 : EndIf
  If n < 1 : n = 1 : EndIf
  ProcedureReturn n
EndProcedure

; (bêta 6.6) Compression (op 2) ou relecture (op 3) de l'image entière par la version C de ClaudeImg2, sur nf fils en
; tout : celui qui appelle et nf - 1 fils d'aide, qui font chacun leur part de chaque bit (mêmes octets avec 1 ou 16
; fils). Sans mémoire ou sans fil de plus : sur ceux qu'on a. Rend ce que rend l'appel.
Procedure.q AppelCI2Fils(op, *a.AppelCI2, nf)
  Protected *bloc, k = 8, i, n = 1, r.q
  Protected Dim fil(16)
  If op = 2 : k = 12 : EndIf
  If op = 8 : k = 14 : EndIf             ; (bêta 6.7) le Trio : codage de l'esclave
  If op = 9 : k = 10 : EndIf             ; (bêta 6.7) le Trio : sa relecture
  *a\b[k] = 0 : *a\b[k + 1] = 1
  If nf > 16 : nf = 16 : EndIf
  If nf >= 2 : *bloc = AllocateMemory(ClaudeImg2C(7, 0)) : EndIf
  If *bloc
    For i = 1 To nf - 1
      fil(i) = CreateThread(@FilAideCI2(), *bloc)
      If fil(i) = 0 : Break : EndIf
      n = n + 1
    Next
    If n >= 2 : *a\b[k] = *bloc : *a\b[k + 1] = n : EndIf
  EndIf
  If op = 2 Or op = 8 : CI2\filsCodage = n : Else : CI2\filsRelu = n : EndIf
  r = ClaudeImg2C(op, *a)                ; à la fin, les fils d'aide s'arrêtent d'eux-mêmes (même après une erreur)
  For i = 1 To 16
    If fil(i) : WaitThread(fil(i)) : EndIf
  Next
  If *bloc : FreeMemory(*bloc) : EndIf
  ProcedureReturn r
EndProcedure

; (bêta 6.4) Le fil de ClaudeImg2 : son choix des réglages (12 petits essais), puis l'image entière, pendant que notre
; codeur travaille (ses codes d'erreur sont les nôtres : -1 échec, -2 arrêté, -3 mémoire). (bêta 6.6) Par sa version C :
; ses essais en même temps sur CI2\fils fils, puis l'image entière sur FilsCI2(0) fils.
Procedure FilClaudeImg2(rien)
  Protected t0.q = ElapsedMilliseconds(), i, nf, q, r.q, tot.q, meilleur.q = -1, a.AppelCI2
  Protected Dim fil(12)
  CI2\etape = 1 : CI2\debutCodage = 0
  CI2\sem = SemClaudeImg2()
  If CI2\sem < 0 : CI2\sem = 15 : EndIf     ; aucune façon ne correspond : la version C reste juste pour ses fichiers
  CI2\suivant = 0 : CI2\essais = 0
  For i = 0 To 12 : CI2\t[i] = 0 : Next
  nf = CI2\fils
  If nf < 1 : nf = 1 : EndIf
  If nf > 13 : nf = 13 : EndIf
  For i = 1 To nf - 1
    fil(i) = CreateThread(@FilEssaiCI2(), 0)
  Next
  FilEssaiCI2(0)
  For i = 1 To nf - 1
    If fil(i) : WaitThread(fil(i)) : EndIf
  Next
  ; son choix : la plus petite somme des 3 morceaux (à égalité, la première ; même ordre que lui)
  r = 0
  For q = 0 To 3
    tot = 0
    For i = 0 To 2
      If CI2\t[q * 3 + i] <= 0 And r = 0 : r = CI2\t[q * 3 + i] : EndIf
      tot = tot + CI2\t[q * 3 + i]
    Next
    If r = 0 And (meilleur < 0 Or tot < meilleur) : meilleur = tot : CI2\profil = q / 2 : CI2\sens = q % 2 : EndIf
  Next
  If Travail\arret : r = #ErrArret : EndIf
  If r = 0
    a\b[0] = CI2\pixels : a\b[1] = CI2\W : a\b[2] = CI2\H : a\b[3] = CI2\sortie : a\b[4] = CI2\tailleMax : a\b[5] = CI2\tables
    a\b[6] = CI2\profil : a\b[7] = CI2\sens : a\b[8] = CI2\sem : a\b[9] = @CI2\lignes : a\b[10] = @CI2\octets : a\b[11] = @Travail\arret
    CI2\debutCodage = ElapsedMilliseconds()
    r = AppelCI2Fils(2, @a, FilsCI2(0))
  EndIf
  If r = 0 : r = #ErrCodeur : EndIf
  CI2\taille = r
  CI2\temps = ElapsedMilliseconds() - t0
  CI2\etape = 4
EndProcedure

; (bêta 6.6) Le temps restant de ClaudeImg2 (ms), compté depuis le début de son codage (ou de la relecture de son
; fichier) ; -1 pendant ses essais (pas encore d'estimation), 0 s'il a fini
Procedure.q ResteClaudeImg2()
  Protected f.d, t.q
  If CI2\H <= 0 Or CI2\etape = 4 : ProcedureReturn 0 : EndIf
  If CI2\etape = 3
    t = ElapsedMilliseconds() - CI2\debutVerif
  ElseIf CI2\debutCodage > 0
    t = ElapsedMilliseconds() - CI2\debutCodage
  Else
    ProcedureReturn -1
  EndIf
  f = CI2\lignes * 1.0 / CI2\H
  If f <= 0.02 : ProcedureReturn -1 : EndIf
  If f >= 1 : ProcedureReturn 0 : EndIf
  ProcedureReturn t * (1 - f) / f
EndProcedure

; (bêta 6.6) Relit un flux de ClaudeImg2 dans *pixels : par la version C ; un ancien fichier (fait par sa version
; PureBasic : octet des options à 0) qu'elle ne relit pas juste (empreinte crc) l'est par la version PureBasic (lente).
; Rend 1 (relu ; l'empreinte est vérifiée ensuite), 0 (flux abîmé), -2 (arrêté), -3 (mémoire).
Procedure.q RelireClaudeImg2(*flux, taille.q, *pixels, W, H, options, crc.l)
  Protected a.AppelCI2, r.q, sem
  PreparerCI2Relecture()                  ; (bêta 10.5) ses grandes pages
  If options & $80 <> 0
    sem = options & 15
  Else
    sem = SemClaudeImg2()
  EndIf
  If sem >= 0
    a\b[0] = *flux : a\b[1] = taille : a\b[2] = *pixels : a\b[3] = W : a\b[4] = H : a\b[5] = sem : a\b[6] = @Travail\lignes : a\b[7] = @Travail\arret
    r = AppelCI2Fils(3, @a, FilsCI2(1))
    If options & $80 <> 0 Or r = -2 Or r = -3 : ProcedureReturn r : EndIf
    If r = 1 And CalculCRC32(*pixels, W * H * 3) = crc : ProcedureReturn 1 : EndIf
  EndIf
  Travail\lignes = 0 : CI2\filsRelu = 1
  ProcedureReturn ClaudeImg2::Decompresser(*flux, taille, *pixels, W, H, @Travail\lignes, @Travail\arret)
EndProcedure

; (bêta 6.6) Ce que dit le contrôle de la version C de ClaudeImg2 (pour le résultat)
Procedure.s TexteControleCI2()
  Select CI2Controle
    Case 1 : ProcedureReturn "version C, vérifiée: mêmes octets que sa version PureBasic"
    Case 2                               ; (bêta 6.8) avec le diagnostic de la compilation (appel 11)
      If ClaudeImg2C(11, 0) & 33
        ProcedureReturn "version C; sa version PureBasic compte un peu autrement chez toi: PureBasic la compile avec le FMA (multiplication et addition en une seule instruction); la version C n'en dépend pas, son fichier est juste"
      EndIf
      ProcedureReturn "version C; attention: pas les mêmes octets que sa version PureBasic sur le morceau de contrôle (son fichier reste juste: la version C le relit)"
    Case 3 : ProcedureReturn "version C; le contrôle contre sa version PureBasic n'a pas pu se faire"
  EndSelect
  ProcedureReturn "version C"
EndProcedure

; (bêta 6.4) Relit le flux de ClaudeImg2 et le compare à l'image : #Bon ou un code d'erreur
Procedure VerifierClaudeImg2()
  Protected *relu, r.q, n.q = CI2\W * CI2\H * 3, a.AppelCI2
  *relu = AllocateMemory(n + 64)
  If *relu = 0 : ProcedureReturn #ErrMemoire : EndIf
  CI2\lignes = 0 : CI2\etape = 3 : CI2\debutVerif = ElapsedMilliseconds()
  a\b[0] = CI2\sortie : a\b[1] = CI2\taille : a\b[2] = *relu : a\b[3] = CI2\W : a\b[4] = CI2\H : a\b[5] = CI2\sem : a\b[6] = @CI2\lignes : a\b[7] = @Travail\arret
  r = AppelCI2Fils(3, @a, FilsCI2(1))    ; (bêta 6.6) par la version C, sur plusieurs fils (avant : sa version PureBasic, aussi lente que sa compression)
  If r = 1
    If CompareMemory(*relu, CI2\pixels, n)
      r = #Bon
    Else
      r = #ErrVerif
    EndIf
  ElseIf r = -2
    r = #ErrArret
  ElseIf r = -3
    r = #ErrMemoire
  Else
    r = #ErrVerif
  EndIf
  FreeMemory(*relu)
  CI2\etape = 4
  ProcedureReturn r
EndProcedure

; ---------------------------------------------------------------- (bêta 6.7) le Trio
; Notre codeur maximum (CandT : le maître de son Duo, avec les réglages trouvés pour notre codage habituel) et ClaudeImg2
; (l'esclave : l'appel 8 de sa version C, sur sa propre copie de l'image, rangée dans notre ordre des couleurs par
; l'appel 10) codent l'image ensemble, bit par bit : à chaque bit, ClaudeImg2 donne sa probabilité, notre codeur la mêle
; à la sienne et écrit seul le flux. Le flux du Trio : son en-tête (#TrioTete octets), celui de ClaudeImg2 (33), le flux
; de Duo du maître. ClaudeImg2 vérifie en codant que ses bits sont ceux de notre codeur (sinon : erreur, et « fin »).

; Le fil de l'esclave du Trio (codage : appel 8 ; relecture : appel 9), sur ses fils ; à la fin, « fin » dans le bloc du
; Duo : le maître ne doit plus l'attendre (s'il lui manque des bits, il s'arrête au lieu d'attendre pour toujours)
Structure EsclaveTrio
  op.i
  a.AppelCI2
  *bloc
  nf.i
  r.q
EndStructure
Global EscT.EsclaveTrio
Global TrioR.q                ; les réglages du maître du Trio (ceux de notre codage habituel)

; (bêta 10.1) le Quatuor : le Trio + une 4e voix (VoixQ.pbi). La voix suit notre codeur bit par bit, sur son propre fil
; et par son propre bloc d'échange ; l'étage final de notre codeur (ImageCM13, appel 13) mêle les quatre avis.
Global VoixT.AppelCI2         ; (bêta 10.1) les paramètres du fil de la voix (une seule voix à la fois)
Global EmpreinteQ1.q = -1     ; (bêta 10.9) celle de la façon 1
Global EmpreinteQ.q = -1      ; (bêta 10.1) l'empreinte de la façon de compter du Quatuor (voix + étage final), 32 bits

Procedure FilVoixQ(*a.AppelCI2)
  *a\b[15] = VoixQ(1, *a)          ; (bêta 10.2) rend le temps passé à attendre notre codeur (millièmes)
EndProcedure
Global VoixFilsQ, VoixAttenteQ    ; (bêta 10.2) la dernière compression du Quatuor : fils de la voix, son attente (millièmes)
Global CI2AttenteQ = -1          ; (bêta 10.4) la dernière compression du Trio : l'attente de ClaudeImg2 (millièmes ; -1 : pas mesurée)
Global RelQuatuor, RelVoixFils, RelVoixAttente = -1, RelAttenteCI2 = -1   ; (bêta 10.4) la dernière relecture du Trio : Quatuor ou non, fils et attente de la voix, attente de ClaudeImg2

; (bêta 10.2) Les fils d'aide de la 4e voix : une réserve commune (appel 6 : sa taille ; appel 4 : un fil d'aide ; appel 5 :
; les arrêter). Le fil de la voix et ses aides font ensemble le gros travail de chaque couleur ; mêmes nombres quel que
; soit leur nombre. Une seule voix à la fois (comme VoixT).
Structure AidesVoix
  *reserve
  n.i                 ; fils d'aide lancés
  fil.i[16]
EndStructure
Global AidesV.AidesVoix

Procedure FilAideVoixQ(*reserve)
  Protected c.AppelCI2
  c\b[0] = *reserve
  VoixQ(4, @c)
EndProcedure

; Combien de fils en tout pour la voix (le sien compris). seul = 0 : en même temps que nos autres codages et ClaudeImg2
; (un tiers des cœurs physiques) ; seul = 1 : relecture ou vérification, seul le Quatuor tourne (la moitié). Au plus 8 :
; au-delà, le travail que la voix fait seule (le mélange de ses lois, ses bits) l'empêche d'aller plus vite.
Procedure FilsVoix(seul)
  Protected c = NbCoeursPhysiques, n
  If c < 1 : c = NbLogiques / 2 : EndIf
  If seul : n = c / 2 : Else : n = c / 3 : EndIf
  If n > 8 : n = 8 : EndIf
  If n < 1 : n = 1 : EndIf
  ProcedureReturn n
EndProcedure

; Lance les fils d'aide pour nf fils en tout et met la réserve dans les paramètres de la voix (b[9], b[10]) ; sans
; mémoire ou sans fil : la voix seule (mêmes nombres)
Procedure DemarrerAidesVoix(*v.AppelCI2, nf)
  Protected i, c.AppelCI2, f
  AidesV\reserve = 0 : AidesV\n = 0 : *v\b[9] = 0 : *v\b[10] = 1
  If nf > 16 : nf = 16 : EndIf
  If nf < 2 : ProcedureReturn : EndIf
  AidesV\reserve = AllocateMemory(VoixQ(6, @c) + 64)   ; mise à zéro par AllocateMemory
  If AidesV\reserve = 0 : ProcedureReturn : EndIf
  For i = 1 To nf - 1
    f = CreateThread(@FilAideVoixQ(), AidesV\reserve)
    If f : AidesV\fil[AidesV\n] = f : AidesV\n + 1 : EndIf
  Next
  If AidesV\n = 0
    FreeMemory(AidesV\reserve) : AidesV\reserve = 0
    ProcedureReturn
  EndIf
  *v\b[9] = AidesV\reserve : *v\b[10] = AidesV\n + 1
EndProcedure

; Arrête les fils d'aide de la voix (après la fin de son fil)
Procedure ArreterAidesVoix()
  Protected i, c.AppelCI2
  If AidesV\reserve
    c\b[0] = AidesV\reserve
    VoixQ(5, @c)
    For i = 0 To AidesV\n - 1 : WaitThread(AidesV\fil[i]) : Next
    FreeMemory(AidesV\reserve)
  EndIf
  AidesV\reserve = 0 : AidesV\n = 0
EndProcedure

; L'empreinte de la façon de compter du Quatuor : la voix sur une petite image fabriquée, et l'étage final sur des
; nombres fabriqués. Faite une fois, au lancement (la voix ne doit pas tourner deux fois en même temps).
Procedure.q EmpreinteQuatuor(facon = 0)
  Protected c.AppelCI2, a.q, b.q
  If facon = 1                            ; (bêta 10.9) la façon 1 : la voix avec ses nouveaux réglages, l'étage final à 9 mélangeurs
    If EmpreinteQ1 < 0
      c\b[11] = 1 : a = VoixQ(3, @c) & $FFFFFFFF
      FillMemory(@c, SizeOf(AppelCI2), 0) : c\b[3] = 1 : b = ImageCM13(14, @c) & $FFFFFFFF
      EmpreinteQ1 = (a ! (((b << 7) | (b >> 25)) & $FFFFFFFF)) & $FFFFFFFF
    EndIf
    ProcedureReturn EmpreinteQ1
  EndIf
  If EmpreinteQ < 0
    a = VoixQ(3, @c) & $FFFFFFFF
    b = ImageCM13(14, @c) & $FFFFFFFF
    EmpreinteQ = (a ! (((b << 7) | (b >> 25)) & $FFFFFFFF)) & $FFFFFFFF
  EndIf
  ProcedureReturn EmpreinteQ
EndProcedure

; La taille de l'en-tête du flux du Trio : 4 (le Trio, version 1) ou 8 (le Quatuor, version 2 ou 3 : + l'empreinte)
Procedure TeteTrio(*p)
  If PeekA(*p) = 2 Or PeekA(*p) = 3 : ProcedureReturn #QuatuorTete : EndIf   ; (bêta 10.9) 3 : la façon 1
  ProcedureReturn #TrioTete
EndProcedure

; Le nom du codage fait avec ClaudeImg2 pour les messages : le Trio ou le Quatuor
; (bêta 10.2) Pour le message de fin du Quatuor : les fils de la 4e voix et le temps qu'elle a passé à attendre notre
; codeur (beaucoup : elle n'a pas freiné ; presque rien : c'est elle que tout le monde attendait)
Procedure.s TexteVoixQ()
  If Travail\quatuor = 0 Or VoixFilsQ < 1 : ProcedureReturn "" : EndIf
  ProcedureReturn "; la 4e voix sur " + TexteCoeurs(VoixFilsQ) + " (elle a attendu notre codeur " + Str(VoixAttenteQ / 10) + "% du temps)"
EndProcedure

; (bêta 10.4) Pour les messages de fin du Trio : le temps que ClaudeImg2 a passé à attendre notre codeur (beaucoup : il n'a
; pas freiné ; presque rien : c'est lui que les autres attendaient)
Procedure.s TexteAttenteCI2(pm)
  If pm < 0 : ProcedureReturn "" : EndIf
  ProcedureReturn " (il a attendu notre codeur " + Str(pm / 10) + "% du temps)"
EndProcedure

Procedure.s NomTrio()
  If Travail\quatuor : ProcedureReturn "Quatuor (le Trio et la 4e voix, mêlés bit par bit)" : EndIf
  ProcedureReturn "Trio (notre codeur et ClaudeImg2 " + "mêlés bit par bit)"
EndProcedure

Procedure FilEsclaveTrio(*e.EsclaveTrio)
  If PrioriteTrio And Priorite <> 0 And FilCourant <> 0 : Priorite(FilCourant(), 1) : EndIf   ; (bêta 10.9.1) le fil principal de ClaudeImg2 au-dessus de la normale (décompression)
  *e\r = AppelCI2Fils(*e\op, @*e\a, *e\nf)
  DuoFin(*e\bloc)
EndProcedure

; Le code d'erreur d'un Trio qui n'a pas fini (maître : taille ou code ; esclave : ce qu'a rendu l'appel 8 ou 9)
Procedure ErreurTrio(maitre.q, esclave.q)
  If Travail\arret : ProcedureReturn #ErrArret : EndIf
  If maitre = #ErrMemoire Or esclave = -3 : ProcedureReturn #ErrMemoire : EndIf
  ProcedureReturn #ErrCodeur
EndProcedure

; Le fil du Trio : le maître (notre codeur, ici) et l'esclave (ClaudeImg2, sur son fil) ; à la fin, le flux du Trio
; (en-tête du Trio, celui de ClaudeImg2, le flux du maître) dans CI2\sortie, sa taille dans CI2\tailleTrio
Procedure FilTrio(rien)
  Protected t0.q = ElapsedMilliseconds(), fil, lt, *vb, *vim, filV, tt, c.AppelCI2, tr
  VoixFilsQ = 0 : VoixAttenteQ = 0 : CI2AttenteQ = -1     ; (bêta 10.2) ; (bêta 10.4) ClaudeImg2
  CI2\sem = SemClaudeImg2()
  If CI2\sem < 0 : CI2\sem = 15 : EndIf     ; aucune façon ne correspond : la version C reste juste pour ses fichiers
  CI2GPAvant = CompteGrandesCI2() : CI2GPTexte = ""   ; (bêta 10.5)
  CI2AttentesTexte = ""                 ; (bêta 10.6)
  CandT\flags = (TrioR & ~$700000000) | (CandT\grand << 32) | #BitDuo   ; son propre code mémoire
  CandT\regle = 1 : CandT\duo = 1 : CandT\verifier = 0
  CandT\duoBloc = DuoBloc()
  CI2\lignes = 0 : CI2\debutCodage = ElapsedMilliseconds() : CI2\etape = 2
  If CandT\duoBloc = 0
    CI2\tailleTrio = #ErrMemoire
  Else
    If Travail\quatuor                    ; (bêta 10.1) le Quatuor : la 4e voix sur son fil, avec son bloc d'échange
      *vb = AllocateMemory(VoixQ(0, @c) + 64) : *vim = AllocateMemory(CandT\W * CandT\H * 3 + 64)
      If *vb And *vim
        tr = (TrioR >> 22) & 15
        c\b[0] = CandT\pixels : c\b[1] = CandT\W : c\b[2] = CandT\H : c\b[3] = tr : c\b[4] = 0 : c\b[5] = *vim
        VoixQ(2, @c)                       ; l'image de la voix : dans l'ordre des couleurs de notre codeur
        FillMemory(@VoixT, SizeOf(AppelCI2), 0)
        VoixT\b[0] = CandT\W : VoixT\b[1] = CandT\H : VoixT\b[2] = 0 : VoixT\b[3] = *vim : VoixT\b[4] = *vb
        If tr & 8 : VoixT\b[5] = 1 : VoixT\b[6] = 255 - CI2\O1 : VoixT\b[7] = 255 - CI2\O2 : EndIf   ; nos différences et nos décalages
        VoixT\b[8] = CI2\notreProfil : VoixT\b[11] = #FaconQuatuor   ; (bêta 10.9) la façon de compter
        DemarrerAidesVoix(@VoixT, FilsVoix(0))   ; (bêta 10.2) la voix sur plusieurs cœurs
        filV = CreateThread(@FilVoixQ(), @VoixT)
        If filV = 0 : ArreterAidesVoix() : EndIf
      EndIf
      If filV                             ; sans son fil : le Trio ordinaire
        FillMemory(@c, SizeOf(AppelCI2), 0)
        c\b[0] = CandT\duoBloc : c\b[1] = *vb : c\b[3] = #FaconQuatuor   ; (bêta 10.9) la façon de compter
        ImageCM13(13, @c)                  ; l'étage final du Quatuor, dans le bloc du Duo
      EndIf
    EndIf
    FillMemory(@EscT, SizeOf(EsclaveTrio), 0)
    EscT\op = 8 : EscT\bloc = CandT\duoBloc : EscT\nf = FilsCI2(0)
    EscT\a\b[0] = CI2\pixels : EscT\a\b[1] = CI2\W : EscT\a\b[2] = CI2\H : EscT\a\b[3] = CI2\enTete : EscT\a\b[4] = 128   ; (bêta 7.1) 64 avant : ses réglages fins allongent son en-tête
    EscT\a\b[5] = CI2\tables : EscT\a\b[6] = CI2\trioProfil : EscT\a\b[7] = CI2\O1 : EscT\a\b[8] = CI2\O2
    EscT\a\b[9] = CI2\notreProfil : EscT\a\b[10] = CandT\duoBloc : EscT\a\b[11] = CI2\sem
    EscT\a\b[12] = @CI2\lignes : EscT\a\b[13] = @Travail\arret
    fil = CreateThread(@FilEsclaveTrio(), @EscT)
    If fil = 0
      CI2\tailleTrio = #ErrMemoire
    Else
      FilCandidat(@CandT)
      DuoFin(CandT\duoBloc)               ; l'esclave ne doit plus attendre le maître
      WaitThread(fil)
      CI2AttenteQ = AttenteDuo(CandT\duoBloc)   ; (bêta 10.4) écrite par l'esclave en finissant
      CI2GPTexte = TexteGrandesCI2(CI2GPAvant)   ; (bêta 10.5) ses tables en grandes pages ?
      CI2AttentesTexte = TexteAttentesDuo(CandT\duoBloc, Bool(filV <> 0))   ; (bêta 10.6) qui a attendu qui
    EndIf
    If filV : DuoFin(*vb) : WaitThread(filV) : ArreterAidesVoix() : VoixFilsQ = VoixT\b[10] : VoixAttenteQ = VoixT\b[15] : EndIf   ; (bêta 10.1) la voix non plus ; (bêta 10.2) ses fils d'aide
    If fil
      lt = EscT\r
      If filV : tt = #QuatuorTete : Else : tt = #TrioTete : EndIf
      If CandT\taille > 0 And lt >= 33 And lt <= 73   ; (bêta 7.1) 29 + 5 x 8 réglages fins + 4
        CI2\tailleTrio = tt + lt + CandT\taille
        CI2\sortie = AllocateMemory(CI2\tailleTrio + 64)
        If CI2\sortie
          PokeA(CI2\sortie, 1) : PokeA(CI2\sortie + 1, CI2\sem) : PokeA(CI2\sortie + 2, lt) : PokeA(CI2\sortie + 3, CI2\notreProfil)
          If filV : PokeA(CI2\sortie, 2 + #FaconQuatuor) : PokeL(CI2\sortie + 4, EmpreinteQuatuor(#FaconQuatuor)) : EndIf   ; (bêta 10.1) le Quatuor : version 2, l'empreinte ; (bêta 10.9) version 3 : la façon 1
          CopyMemory(CI2\enTete, CI2\sortie + tt, lt)
          CopyMemory(CandT\sortie, CI2\sortie + tt + lt, CandT\taille)
        Else
          CI2\tailleTrio = #ErrMemoire
        EndIf
      Else
        CI2\tailleTrio = ErreurTrio(CandT\taille, EscT\r)
      EndIf
    EndIf
    FreeMemory(CandT\duoBloc) : CandT\duoBloc = 0
    If *vb : FreeMemory(*vb) : EndIf
    If *vim : FreeMemory(*vim) : EndIf
  EndIf
  CI2\temps = ElapsedMilliseconds() - t0
  CI2\etape = 4
EndProcedure

; Lance le Trio sur son fil, quand les réglages r de notre codeur sont trouvés : l'image de ClaudeImg2 (appel 10 : notre
; ordre des couleurs ; avec notre soustraction, son profil 0 et nos décalages) ; rend le fil, ou 0 (CI2\tailleTrio dit
; pourquoi)
Procedure DemarrerTrio(r.q)
  Protected a.AppelCI2, rp.q, fil
  a\b[0] = CandT\pixels : a\b[1] = CandT\W : a\b[2] = CandT\H : a\b[3] = (r >> 22) & 15 : a\b[4] = CI2\pixels
  rp = ClaudeImg2C(10, @a)
  If rp < 0
    CI2\tailleTrio = #ErrCodeur : CI2\etape = 4
    ProcedureReturn 0
  EndIf
  CI2\trioProfil = rp & 255 : CI2\O1 = (rp >> 8) & 255 : CI2\O2 = (rp >> 16) & 255
  CI2\notreProfil = (r >> 26) & 1
  TrioR = r
  fil = CreateThread(@FilTrio(), 0)
  If fil = 0 : CI2\tailleTrio = #ErrMemoire : CI2\etape = 4 : EndIf
  ProcedureReturn fil
EndProcedure

; Relit un flux du Trio (*p, taille octets) dans *pixels (W x H, RGB) : notre codeur (le maître, code mémoire m, sur
; coeurs fils) et ClaudeImg2 (appel 9, sur nfC fils ; l'image qu'il refait ne sert pas) ensemble. Rend #Bon ou un code
; d'erreur.
Procedure RelireTrio(*p, taille.q, *pixels, W, H, m, coeurs, nfC, *lignes, *lignesC)
  Protected lt, *bloc, *px2, fil, r, tt, v, *vb, filV, *mm, c.AppelCI2, gpAvant.q, nfV
  If taille < #TrioTete + 33 + 2 : ProcedureReturn #ErrCodeur : EndIf
  v = PeekA(*p) : tt = TeteTrio(*p) : lt = PeekA(*p + 2)
  RelQuatuor = Bool(v = 2 Or v = 3) : RelVoixFils = 0 : RelVoixAttente = -1 : RelAttenteCI2 = -1   ; (bêta 10.4) pour le message de fin
  PreparerCI2Relecture() : gpAvant = CompteGrandesCI2() : RelCI2GPTexte = ""   ; (bêta 10.5) les grandes pages de ClaudeImg2
  RelAttentesTexte = ""                   ; (bêta 10.6)
  If (v <> 1 And v <> 2 And v <> 3) Or lt < 33 Or lt > 73 Or taille <= tt + lt + 3 : ProcedureReturn #ErrCodeur : EndIf   ; (bêta 7.1) 73 : ses réglages fins ; (bêta 10.1) 2 : le Quatuor
  If v >= 2 And (PeekL(*p + 4) & $FFFFFFFF) <> EmpreinteQuatuor(v - 2) : ProcedureReturn #ErrCompte : EndIf   ; (bêta 10.9) v - 2 : la façon   ; (bêta 10.1) compté autrement : refusé
  *bloc = DuoBloc() : *px2 = AllocateMemory(W * H * 3 + 64)
  If v >= 2 : *vb = AllocateMemory(VoixQ(0, @c) + 64) : EndIf
  If *bloc = 0 Or *px2 = 0 Or (v >= 2 And *vb = 0)
    If *bloc : FreeMemory(*bloc) : EndIf
    If *px2 : FreeMemory(*px2) : EndIf
    If *vb : FreeMemory(*vb) : EndIf
    ProcedureReturn #ErrMemoire
  EndIf
  ; (bêta 10.7) chaque fil a-t-il son processeur logique ? (notre codeur : ses fils + 2 fils des moindres carrés au plus ;
  ; ClaudeImg2 ; la voix ; 2 de marge pour la fenêtre et Windows) : alors l'attente active plus longue, sans risque
  nfV = 0 : If v >= 2 : nfV = FilsVoix(1) : EndIf
  AttenteActiveTrio = Bool(coeurs + 2 + nfC + nfV + 2 <= NbLogiques)
  PrioriteTrio = AttenteActiveTrio        ; (bêta 10.9.1) même condition : chaque fil a son processeur
  MaitrePlace = -1                        ; (bêta 10.8) mise par AppelAvecAideDirect si notre codeur est placé
  If AttenteActiveTrio : PokeQ(((*bloc + 63) & ~63) + #DuoPlaceActive, #CyclesAttenteActive) : EndIf
  If v >= 2                               ; (bêta 10.1) le Quatuor : la voix relit avec nous (ses réglages : ceux de notre flux)
    *mm = *p + tt + lt
    FillMemory(@VoixT, SizeOf(AppelCI2), 0)
    VoixT\b[0] = W : VoixT\b[1] = H : VoixT\b[2] = 1 : VoixT\b[3] = 0 : VoixT\b[4] = *vb
    If (PeekA(*mm) >> 4) & 8 : VoixT\b[5] = 1 : VoixT\b[6] = PeekA(*mm + 3) : VoixT\b[7] = PeekA(*mm + 4) : EndIf   ; nos 2 décalages
    VoixT\b[8] = PeekA(*p + 3) & 1 : VoixT\b[11] = v - 2   ; (bêta 10.9) la façon de compter du fichier
    DemarrerAidesVoix(@VoixT, FilsVoix(1))   ; (bêta 10.2) la voix sur plusieurs cœurs
    filV = CreateThread(@FilVoixQ(), @VoixT)
    If filV = 0
      ArreterAidesVoix()
      FreeMemory(*bloc) : FreeMemory(*px2) : FreeMemory(*vb)
      ProcedureReturn #ErrMemoire
    EndIf
    c\b[0] = *bloc : c\b[1] = *vb : c\b[3] = v - 2   ; (bêta 10.9) la façon de compter du fichier
    ImageCM13(13, @c)
  EndIf
  FillMemory(@EscT, SizeOf(EsclaveTrio), 0)
  EscT\op = 9 : EscT\bloc = *bloc : EscT\nf = nfC
  EscT\a\b[0] = *p + tt : EscT\a\b[1] = lt : EscT\a\b[2] = *px2 : EscT\a\b[3] = W : EscT\a\b[4] = H
  EscT\a\b[5] = PeekA(*p + 3) & 1 : EscT\a\b[6] = *bloc : EscT\a\b[7] = PeekA(*p + 1) & 15
  EscT\a\b[8] = *lignesC : EscT\a\b[9] = @Travail\arret
  fil = CreateThread(@FilEsclaveTrio(), @EscT)
  If fil = 0
    r = #ErrMemoire
  Else
    r = Decompresser(#CodeurMaximum, W, H, 3, 3 | (m << 32) | #BitDuo, *p + tt + lt, taille - tt - lt, *pixels, *lignes, @Travail\arret, 0, coeurs, *bloc)
    DuoFin(*bloc)                         ; l'esclave ne doit plus attendre le maître
    WaitThread(fil)
    RelAttenteCI2 = AttenteDuo(*bloc)     ; (bêta 10.4)
    RelCI2GPTexte = TexteGrandesCI2(gpAvant)   ; (bêta 10.5)
    RelAttentesTexte = TexteAttentesDuo(*bloc, Bool(v >= 2)) + TexteArretsDuo(*bloc)   ; (bêta 10.6) qui a attendu qui ; (bêta 10.8) les arrêts de notre codeur
    If r = #Bon And EscT\r <> 1 : r = ErreurTrio(#Bon, EscT\r) : EndIf
  EndIf
  If filV : DuoFin(*vb) : WaitThread(filV) : ArreterAidesVoix() : RelVoixFils = VoixT\b[10] : RelVoixAttente = VoixT\b[15] : EndIf   ; (bêta 10.1) la voix non plus ; (bêta 10.2) ses fils d'aide ; (bêta 10.4) son attente
  If *vb : FreeMemory(*vb) : EndIf
  FreeMemory(*bloc) : FreeMemory(*px2)
  AttenteActiveTrio = 0                   ; (bêta 10.7) seulement pour cette décompression
  PrioriteTrio = 0                        ; (bêta 10.9.1) de même
  ProcedureReturn r
EndProcedure

; « Vérifier » : relit le flux du Trio (rien d'autre ne tourne alors) et le compare à l'image : #Bon ou un code d'erreur
Procedure VerifierTrio()
  Protected *relu, r, n.q = CI2\W * CI2\H * 3, nf
  *relu = AllocateMemory(n + 64)
  If *relu = 0 : ProcedureReturn #ErrMemoire : EndIf
  CI2\lignes = 0 : CandT\lignesRelues = 0 : CI2\etape = 3 : CI2\debutVerif = ElapsedMilliseconds()
  nf = Travail\coeursSeul
  If nf < 1 : nf = 1 : EndIf
  r = RelireTrio(CI2\sortie, CI2\tailleTrio, *relu, CI2\W, CI2\H, CandT\grand & 7, nf, FilsCI2(1), @CandT\lignesRelues, @CI2\lignes)
  If r = #Bon And CompareMemory(*relu, CandT\pixels, n) = 0 : r = #ErrVerif : EndIf
  FreeMemory(*relu)
  CI2\etape = 4
  ProcedureReturn r
EndProcedure

; La part faite par le Trio, de 0 à 1 (son maître avance au pas de son esclave)
Procedure.d PartTrio()
  Protected f.d
  If CI2\H <= 0 : ProcedureReturn 0 : EndIf
  Select CI2\etape
    Case 2 : f = CandT\lignes * 1.0 / CI2\H
    Case 3 : f = CandT\lignesRelues * 1.0 / CI2\H
    Case 4 : f = 1
  EndSelect
  If f > 1 : f = 1 : EndIf
  ProcedureReturn f
EndProcedure

; Le temps restant du Trio (ms), compté depuis le début de son codage (ou de sa vérification) ; -1 sans estimation
Procedure.q ResteTrio()
  Protected f.d, t.q
  If CI2\H <= 0 Or CI2\etape = 4 : ProcedureReturn 0 : EndIf
  If CI2\etape = 3
    t = ElapsedMilliseconds() - CI2\debutVerif
  ElseIf CI2\etape = 2 And CI2\debutCodage > 0
    t = ElapsedMilliseconds() - CI2\debutCodage
  Else
    ProcedureReturn -1
  EndIf
  f = PartTrio()
  If f <= 0.02 : ProcedureReturn -1 : EndIf
  If f >= 1 : ProcedureReturn 0 : EndIf
  ProcedureReturn t * (1 - f) / f
EndProcedure

; ---------------------------------------------------------------- (bêta 6.8) la mémoire des réglages
; Pour chaque image compressée sans perte avec l'effort Maximum : ce qui a gagné et les réglages trouvés sur
; l'échantillon, retenus dans PB-SuperImageCompressor_memoire.txt (une ligne par image, ajoutée à la fin ; au
; chargement, la dernière ligne d'une clé gagne). La clé : la version de la mémoire, l'empreinte (CRC32) et la taille de
; l'image, et les options qui changent le gagnant (Extrême, Duo, Réseau, ClaudeImg2). Gagnants : DL / DC le duo par
; lignes / par colonnes ; EL / EC Extrême sans Duo par lignes / par colonnes ; S le codage simple ; T le Trio.
; (bêta 6.9) Aussi pour les ±N, la grille et les zones (la clé porte en plus Q qualité, G grille, Z zones, P dégradés
; préservés ; grille et zones : l'empreinte est celle de l'image à ranger). Grille et zones : les gagnants du sans perte
; (sauf T). ±N habituel : Q le ±N, L le sans perte fait en même temps (« Dégradés préservés ») ; « second » = les
; réglages de ce sans perte.
Structure MemReglage
  r.q
  second.q
  gagnant.s
  taille.q
  temps.q
EndStructure
Global NewMap MemReglages.MemReglage()
Global FichierMemoire.s

Procedure ChargerMemoire()
  Protected f, l.s, cle.s
  f = ReadFile(#PB_Any, FichierMemoire)
  If f = 0 : ProcedureReturn : EndIf
  While Eof(f) = 0
    l = ReadString(f, #PB_UTF8)
    If l = "" Or Left(l, 1) = "#" Or CountString(l, #TAB$) < 5 : Continue : EndIf
    cle = StringField(l, 1, #TAB$)
    MemReglages(cle)\r = Val("$" + StringField(l, 2, #TAB$)) : MemReglages()\second = Val("$" + StringField(l, 3, #TAB$))
    MemReglages()\gagnant = StringField(l, 4, #TAB$) : MemReglages()\taille = Val(StringField(l, 5, #TAB$)) : MemReglages()\temps = Val(StringField(l, 6, #TAB$))
  Wend
  CloseFile(f)
EndProcedure

; Retient le gagnant d'une image (dans la mémoire et à la fin du fichier)
Procedure RetenirReglages(cle.s, r.q, second.q, g.s, taille.q, temps.q)
  Protected f, neuf = Bool(FileSize(FichierMemoire) < 0)
  MemReglages(cle)\r = r : MemReglages()\second = second : MemReglages()\gagnant = g : MemReglages()\taille = taille : MemReglages()\temps = temps
  f = OpenFile(#PB_Any, FichierMemoire)
  If f
    FileSeek(f, Lof(f))
    If neuf : WriteStringN(f, "# PB-SuperImageCompressor: mémoire des réglages (une ligne par image; effacer ce fichier fait tout réessayer)", #PB_UTF8) : EndIf
    WriteStringN(f, cle + #TAB$ + Hex(r, #PB_Quad) + #TAB$ + Hex(second, #PB_Quad) + #TAB$ + g + #TAB$ + Str(taille) + #TAB$ + Str(temps), #PB_UTF8)
    CloseFile(f)
  EndIf
EndProcedure

; La clé d'une image et des options (Travail\extreme, duo et reseau doivent être fixés)
Procedure.s CleMemoire(*pixels, W, H, NC, claude)
  Protected crc.l = CalculCRC32(*pixels, W * H * NC), cle.s
  cle = "v" + Str(#VersionMemoire) + "|" + RSet(Hex(crc, #PB_Long), 8, "0") + "|" + Str(W) + "x" + Str(H) + "x" + Str(NC) + "|E" + Str(Travail\extreme) + "D" + Str(Travail\duo) + "R" + Str(Travail\reseau) + "C" + Str(claude & 1)
  If claude & 2 : cle + "|Q4" : EndIf   ; (bêta 10.1) le Quatuor : ses propres réglages retenus
  If Travail\qualite > 0 Or Travail\grille Or Travail\zones   ; (bêta 6.9) ±N, grille, zones : leurs réglages aussi
    cle + "|Q" + Str(Travail\qualite) + "G" + Str(Travail\grille) + "Z" + Str(Travail\zones) + "P" + Str(Travail\degrades)
  EndIf
  ProcedureReturn cle
EndProcedure

; Les réglages retenus pour un candidat (avec son code mémoire) ; fixe aussi ceux de son 2e sens (*c\second)
Procedure.q MemoireReglages(*c.Candidat)
  *c\second = (Travail\memSecond & ~$700000000) | (*c\grand << 32)
  ProcedureReturn (Travail\memR & ~$700000000) | (*c\grand << 32)
EndProcedure

; Le gagnant en clair
Procedure.s NomGagnant(g.s)
  Select g
    Case "DL" : ProcedureReturn "le duo par lignes"
    Case "DC" : ProcedureReturn "le duo par colonnes"
    Case "EL"
      If Travail\extreme : ProcedureReturn "Extrême par lignes" : EndIf
      ProcedureReturn "le codage par lignes"          ; (bêta 7.0) Réseau sans Extrême : les deux sens aussi
    Case "EC"
      If Travail\extreme : ProcedureReturn "Extrême par colonnes" : EndIf
      ProcedureReturn "le codage par colonnes"
    Case "S" : ProcedureReturn "le codage simple"
    Case "T"
      If Travail\quatuor : ProcedureReturn "le Quatuor" : EndIf   ; (bêta 10.1)
      ProcedureReturn "le Trio"
    Case "Q" : ProcedureReturn "le ±" + Str(Travail\qualite)                       ; (bêta 6.9)
    Case "L" : ProcedureReturn "le sans perte fait avec «Dégradés préservés»"     ; (bêta 6.9)
  EndSelect
  ProcedureReturn g
EndProcedure

Procedure FilCompression(rien)
  Protected n.q, *tmp, r.q, fil2, *c.Candidat, f, *tete, options, qNC.q, *blocC, *blocR, fil3, rc.q, crcC.l, filT, g.s, secondM.q
  n = Travail\W * Travail\H * Travail\NC
  Travail\resultat = #Bon : Travail\gardeSansPerte = 0 : Travail\tailleQ = 0 : Travail\message = ""
  Travail\gardeSecond = 0 : Travail\tailleAutre = 0
  Travail\claudeGarde = 0 : Travail\tailleNotre = 0 : Travail\claudeMessage = "" : Travail\colonnes = 0   ; (bêta 6.4)
  Travail\trioGarde = 0 : CI2\tailleTrio = 0   ; (bêta 6.7)
  If Travail\claude And Travail\trio     ; (bêta 6.7) le Trio : son maître (CandT, une copie de l'image), l'image de
    ; ClaudeImg2 (faite quand nos réglages sont trouvés : DemarrerTrio) et son en-tête
    CI2\pixels = AllocateMemory(n + 64) : CI2\enTete = AllocateMemory(128) : CI2\etape = 0
    If CI2\pixels = 0 Or CI2\enTete = 0 Or PreparerCandidat(@CandT, #CodeurMaximum, 0, 0, Travail\NC) = #False
      LibererCandidat(@CandT) : CI2\tailleTrio = #ErrMemoire : CI2\etape = 4
    Else
      CandT\grand = Travail\grandTrio
    EndIf
  EndIf
  If Travail\claude And Travail\trio = 0   ; (bêta 6.4) ClaudeImg2 en même temps, sur son propre fil (une copie de l'image)
    CI2\tailleMax = TailleSortie(n)
    CI2\pixels = AllocateMemory(n + 64) : CI2\sortie = AllocateMemory(CI2\tailleMax)
    If CI2\pixels And CI2\sortie
      CopyMemory(Travail\pixels, CI2\pixels, n)
      fil3 = CreateThread(@FilClaudeImg2(), 0)
    EndIf
    If fil3 = 0 : CI2\taille = #ErrMemoire : CI2\etape = 4 : EndIf
  EndIf
  Travail\etape = 2 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
  Deux = Bool(Travail\qualite > 0 And Travail\degrades And Travail\memGagnant <> "Q")   ; (bêta 6.9) la mémoire : le ±N seul
  Travail\extremeDeux = Bool(Travail\qualite = 0 And Travail\codeur = #CodeurMaximum And Travail\memGagnant <> "EL" And Travail\memGagnant <> "EC" And Travail\memGagnant <> "T")   ; (bêta 6.8) pas avec un seul gagnant retenu ; (bêta 7.0) aussi Réseau sans Extrême
  qNC = Travail\NC | (Travail\qualite << 8) | (Travail\degrades << 21)   ; réglages du codeur rapide (±N)
  If Travail\codeur = #CodeurRapide
    r = PreparerCandidat(@CandQ, #CodeurRapide, Travail\qualite, Travail\degrades, qNC)
  Else
    r = PreparerCandidat(@CandQ, #CodeurMaximum, Travail\qualite, Travail\degrades, Travail\NC)
  EndIf
  If r And Deux
    r = PreparerCandidat(@CandL, Travail\codeur, 0, 0, Travail\NC)
  EndIf
  If r And Travail\extremeDeux
    r = PreparerCandidat(@CandL, #CodeurMaximum, 0, 0, Travail\NC)
  EndIf
  If r And Travail\extremeDeux And Travail\duo And Travail\duoColonnes   ; (bêta 6.6) le 2e duo (par colonnes) et son esclave
    If PreparerCandidat(@CandQE, #CodeurMaximum, 0, 0, Travail\NC) = #False Or PreparerCandidat(@CandLE, #CodeurMaximum, 0, 0, Travail\NC) = #False
      LibererCandidat(@CandQE) : LibererCandidat(@CandLE) : Travail\duoColonnes = 0 : Travail\duoColonnesPas = 1
    EndIf
  EndIf
  If r And Travail\duo And Travail\qualite > 0            ; (bêta 4.8) ±N en duo : l'esclave de la 2e étape
    r = PreparerCandidat(@CandQE, #CodeurMaximum, Travail\qualite, Travail\degrades, Travail\NC)
    If r And Deux                                            ; et celui du sans perte fait en même temps
      r = PreparerCandidat(@CandLE, #CodeurMaximum, 0, 0, Travail\NC)
    EndIf
  EndIf
  If r = #False
    Travail\resultat = #ErrMemoire
  ElseIf Travail\memGagnant = "T"
    ; (bêta 6.8) la mémoire des réglages : seul le Trio est refait, avec les réglages retenus (ni essais, ni notre
    ; codage habituel)
    If Travail\trio And CI2\tailleTrio = 0 : filT = DemarrerTrio(MemoireReglages(@CandQ)) : EndIf
    If filT = 0                           ; il n'a pas pu commencer : pas d'autre fichier
      Travail\resultat = CI2\tailleTrio
      If Travail\resultat >= 0 : Travail\resultat = #ErrCodeur : EndIf
    EndIf
  ElseIf Travail\extremeDeux
    ; (bêta 4.5) Extrême : l'échantillon une seule fois (tous les cœurs pour ses essais), puis l'image entière codée
    ; en même temps avec les deux meilleurs réglages ; le plus petit est gardé
    CandQ\etape = 1
    If Travail\memGagnant <> ""          ; (bêta 6.8) la mémoire des réglages : pas d'essais
      r = MemoireReglages(@CandQ)
      If Travail\memGagnant = "DC" : r = CandQ\second : EndIf   ; seul le duo par colonnes (à la place de celui par lignes)
    Else
      r = ChoisirReglages(@CandQ)
      If r >= 0 : Travail\tempsEssais = ElapsedMilliseconds() - Travail\debut : EndIf   ; (bêta 8.9) le temps des essais, pour le message de fin
      If r >= 0 : Travail\memRtrouve = r : EndIf
    EndIf
    If r >= 0 And Travail\trio And CI2\tailleTrio = 0 : filT = DemarrerTrio(r) : EndIf   ; (bêta 6.7) le Trio, en même temps
    If r < 0
      CandQ\taille = r
    ElseIf Travail\duo
      ; (bêta 4.7) duo : le maître (le réglage trouvé, avec Extrême) et l'esclave (le même, sans Extrême) codent l'image
      ; en même temps, pas à pas, sur deux fils ; seul le maître écrit le flux. Pas de 2e réglage. (bêta 4.8) FaireDuo.
      Deux = 1
      If Travail\duoColonnes
        ; (bêta 6.6) en même temps, le 2e duo : les mêmes réglages, l'image lue par colonnes (transposée ou en quart de
        ; tour : le sens trouvé sur l'échantillon pour le 2e codage d'Extrême), sa table au niveau grandColonnes
        DuoColonnesR = (CandQ\second & ~$700000000) | (Travail\grandColonnes << 32)
        CandQE\grand = Travail\grandColonnes : CandLE\grand = Travail\grandColonnes
        fil2 = CreateThread(@FilDuoColonnes(), 0)
        If fil2 = 0 : CandQE\taille = #ErrMemoire : EndIf
      EndIf
      FaireDuo(@CandQ, @CandL, r)
      If fil2 : WaitThread(fil2) : EndIf
    Else
      CandQ\flags = r : CandQ\regle = 1
      CandL\flags = CandQ\second : CandL\regle = 1
      Deux = 1
      fil2 = CreateThread(@FilCandidat(), @CandL)
      FilCandidat(@CandQ)
      If fil2
        WaitThread(fil2)
      Else
        FilCandidat(@CandL)
      EndIf
    EndIf
    If CandQ\taille < 0
      Travail\resultat = CandQ\taille
      If Travail\duo And CandL\taille = #ErrMemoire : Travail\resultat = #ErrMemoire : EndIf   ; (bêta 4.7) la vraie cause
    ElseIf Travail\duo And CandL\taille <= 0
      Travail\resultat = #ErrCodeur      ; (bêta 4.7) l'esclave a échoué (ne devrait pas arriver si le maître a fini)
      If CandL\taille < 0 : Travail\resultat = CandL\taille : EndIf
    ElseIf CandQ\verifier And CandQ\relecture <> #Bon
      Travail\resultat = CandQ\relecture
    ElseIf Travail\duo And CandL\verifier And CandL\relecture <> #Bon
      Travail\resultat = CandL\relecture   ; (bêta 4.7) la relecture de l'esclave doit aussi redonner l'image
    EndIf
  Else
    ; avec «dégradés préservés», le sans perte se fait en même temps, sur un autre fil ((bêta 4.8) en duo avec le Duo)
    If Travail\memGagnant = "L"            ; (bêta 6.9) la mémoire : seul le sans perte (il avait gagné), ses réglages retenus
      CandL\flags = (Travail\memSecond & ~$700000000) | (CandL\grand << 32) : CandL\regle = 1
    EndIf
    If Deux And Travail\duo
      CandL\esclave = @CandLE
      fil2 = CreateThread(@FilPaireDuo(), @CandL)
    ElseIf Deux
      fil2 = CreateThread(@FilCandidat(), @CandL)
    EndIf
    ; ±N avec le codeur maximum : le codeur rapide choisit d'abord l'image refaite (son flux n'est pas gardé), puis
    ; le codeur maximum range cette image sans perte
    If Travail\qualite > 0 And Travail\codeur = #CodeurMaximum And Travail\memGagnant <> "L"   ; (bêta 6.9) pas si seul le sans perte
      Travail\etape = 5 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
      *tmp = AllocateMemory(TailleSortie(n))
      If *tmp
        r = Compresser(#CodeurRapide, Travail\W, Travail\H, Travail\NC, qNC, CandQ\pixels, *tmp, TailleSortie(n), @Travail\lignes, @Travail\arret, 0, 1)
        FreeMemory(*tmp)
      Else
        r = #ErrMemoire
      EndIf
      If r < 0 : CandQ\taille = r : EndIf
      Travail\etape = 2 : Travail\debutEtape = ElapsedMilliseconds()
    EndIf
    If CandQ\taille = 0 And Travail\memGagnant <> "" And Travail\memGagnant <> "L"   ; (bêta 6.8) la mémoire des réglages : les réglages retenus, pas d'essais
      CandQ\flags = MemoireReglages(@CandQ) : CandQ\regle = 1
      If Travail\memGagnant = "EC" : CandQ\flags = CandQ\second : EndIf
    EndIf
    If CandQ\taille = 0 And Travail\trio And CI2\tailleTrio = 0
      ; (bêta 6.7) le Trio (sans perte, sans Extrême) : nos réglages d'abord (comme dans FilCandidat), puis le Trio sur
      ; son fil, en même temps que notre codage
      CandQ\etape = 1
      r = ChoisirReglages(@CandQ)
      If r >= 0 : Travail\tempsEssais = ElapsedMilliseconds() - Travail\debut : EndIf   ; (bêta 8.9) le temps des essais, pour le message de fin
      If r < 0
        CandQ\taille = r
      Else
        CandQ\flags = r : CandQ\regle = 1 : Travail\memRtrouve = r
        filT = DemarrerTrio(r)
      EndIf
    EndIf
    If CandQ\taille = 0 And Travail\duo And Travail\memGagnant <> "L"
      ; (bêta 4.8) ±N en duo : l'esclave range la même image refaite ; les réglages sur l'échantillon de cette image
      CopyMemory(CandQ\pixels, CandQE\pixels, n)
      CandQ\etape = 1
      If Travail\memGagnant <> ""          ; (bêta 6.9) la mémoire des réglages : les réglages retenus, pas d'essais
        r = CandQ\flags
      Else
        r = ChoisirReglages(@CandQ)
        If r >= 0 : Travail\tempsEssais = ElapsedMilliseconds() - Travail\debut : EndIf   ; (bêta 8.9) le temps des essais, pour le message de fin
        If r >= 0 : Travail\memRtrouve = r : EndIf   ; (bêta 6.9) pour la mémoire
      EndIf
      If r < 0
        CandQ\taille = r
      Else
        FaireDuo(@CandQ, @CandQE, r)
      EndIf
    ElseIf CandQ\taille = 0 And Travail\memGagnant <> "L"
      FilCandidat(@CandQ)
    EndIf
    If fil2
      WaitThread(fil2)
    ElseIf Deux And Travail\duo
      FilPaireDuo(@CandL)                ; pas de fil de plus : le sans perte après
    ElseIf Deux
      FilCandidat(@CandL)                ; pas de fil de plus : le sans perte après
    EndIf
    ; le candidat demandé doit être bon (et relu juste avec «Vérifier») ; (bêta 4.8) en duo, son esclave aussi
    If Travail\memGagnant = "L"            ; (bêta 6.9) seul le sans perte (le gagnant retenu) : c'est lui qui doit être bon
      If CandL\taille <= 0
        Travail\resultat = CandL\taille
        If Travail\resultat = 0 : Travail\resultat = #ErrCodeur : EndIf
        If Travail\duo And CandLE\taille = #ErrMemoire : Travail\resultat = #ErrMemoire : EndIf
      ElseIf Travail\duo
        Travail\resultat = DuoErreur(@CandL)
      ElseIf CandL\verifier And CandL\relecture <> #Bon
        Travail\resultat = CandL\relecture
      EndIf
    ElseIf CandQ\taille < 0
      Travail\resultat = CandQ\taille
      If Travail\duo And CandQE\taille = #ErrMemoire : Travail\resultat = #ErrMemoire : EndIf
    ElseIf Travail\duo
      Travail\resultat = DuoErreur(@CandQ)
    ElseIf CandQ\verifier And CandQ\relecture <> #Bon
      Travail\resultat = CandQ\relecture
    EndIf
  EndIf
  *c = @CandQ
  If Travail\resultat = #Bon And Travail\duo And Travail\qualite = 0   ; (bêta 4.8) en ±N, la suite compare au sans perte
    ; (bêta 4.7) duo : seul le maître a écrit un flux (l'esclave, quelques octets sans valeur) : il est gardé
    If Travail\duoColonnes                ; (bêta 6.6) le duo par colonnes est gardé s'il est plus petit (et bon, son esclave aussi)
      r = DuoErreur(@CandQE)
      If r = #Bon And CandQE\taille > 0
        If CandQE\taille < CandQ\taille
          *c = @CandQE : Travail\gardeSecond = 1 : Travail\tailleAutre = CandQ\taille
        Else
          Travail\tailleAutre = CandQE\taille
        EndIf
      ElseIf r <> #ErrArret
        Travail\message = "Le duo dans l'autre sens de lecture (par colonnes), fait en même temps, a échoué (" + TexteErreur(r) + "): le duo par lignes est gardé."
      EndIf
    EndIf
  ElseIf Travail\resultat = #Bon And Travail\extremeDeux
    ; (bêta 4.5) le 2e réglage est gardé s'il est plus petit (et bon)
    If CandL\taille > 0 And (CandL\verifier = 0 Or CandL\relecture = #Bon)
      If CandL\taille < CandQ\taille
        *c = @CandL : Travail\gardeSecond = 1 : Travail\tailleAutre = CandQ\taille
      Else
        Travail\tailleAutre = CandL\taille
      EndIf
    Else
      r = CandL\taille
      If r > 0 : r = CandL\relecture : EndIf
      If r <> #ErrArret
        Travail\message = "Le codage dans l'autre sens de lecture, fait en même temps, a échoué (" + TexteErreur(r) + "): le 1er est gardé."   ; (bêta 6.4)
      EndIf
    EndIf
  ElseIf Travail\resultat = #Bon And Travail\memGagnant = "L"   ; (bêta 6.9) seul le sans perte a été refait : il est gardé
    *c = @CandL : Travail\gardeSansPerte = 1 : Travail\tailleQ = 0
  ElseIf Travail\resultat = #Bon And Deux
    ; le sans perte est gardé s'il est plus petit (et bon ; (bêta 4.8) en duo, son esclave aussi)
    If CandL\taille > 0 And (CandL\verifier = 0 Or CandL\relecture = #Bon) And (Travail\duo = 0 Or DuoErreur(@CandL) = #Bon)
      If CandL\taille <= CandQ\taille
        *c = @CandL : Travail\gardeSansPerte = 1 : Travail\tailleQ = CandQ\taille
      EndIf
    Else
      r = CandL\taille
      If r > 0 : r = CandL\relecture : EndIf
      If Travail\duo : r = DuoErreur(@CandL) : EndIf   ; (bêta 4.8) le duo du sans perte : le maître ou son esclave
      If r <> #ErrArret
        Travail\message = "Le sans perte essayé en même temps a échoué (" + TexteErreur(r) + "): le ±" + Str(Travail\qualite) + " est gardé."
      EndIf
    EndIf
  EndIf
  If Travail\resultat = #Bon And *c\codeur = #CodeurMaximum   ; (bêta 6.4) le sens de lecture de notre fichier
    Travail\colonnes = Bool(*c\flags & #BitColonnes)
  EndIf
  ; (bêta 6.4) ClaudeImg2 essayé en même temps : attendre qu'il ait fini ; son fichier est gardé s'il est plus petit que
  ; le nôtre (avec «Vérifier», d'abord relu et comparé à l'image : ça prend à peu près le temps de sa compression)
  If fil3
    If Travail\resultat <> #Bon : Travail\arret = 1 : EndIf   ; notre compression a échoué : ClaudeImg2 s'arrête aussi
    WaitThread(fil3)
    If Travail\resultat = #Bon
      If CI2\taille > 0 And CI2\taille < *c\taille
        rc = #Bon
        If Travail\verifier
          Travail\debutEtape = ElapsedMilliseconds()
          rc = VerifierClaudeImg2()
        EndIf
        If rc = #Bon
          Travail\claudeGarde = 1 : Travail\tailleNotre = *c\taille
          Travail\claudeMessage = "ClaudeImg2 (le codeur de «l'autre Claude») a été essayé en même temps: son fichier est plus petit, il est gardé (" + ClaudeImg2::TexteReglages(CI2\sortie, CI2\taille) + "; notre codeur: " + Nombre(#TailleTete + *c\taille) + " octets; " + TexteControleCI2() + ", sur " + TexteCoeurs(CI2\filsCodage) + "; " + Duree(CI2\temps) + ")."
        ElseIf rc = #ErrArret
          Travail\resultat = #ErrArret
        Else
          Travail\claudeMessage = "ClaudeImg2: son fichier (" + Nombre(#TailleTete + CI2\taille) + " octets) est plus petit, mais ne se relit pas juste (" + TexteErreur(rc) + "): le nôtre est gardé."
        EndIf
      ElseIf CI2\taille > 0
        Travail\claudeMessage = "ClaudeImg2 (le codeur de «l'autre Claude») a été essayé en même temps: " + Nombre(#TailleTete + CI2\taille) + " octets (" + ClaudeImg2::TexteReglages(CI2\sortie, CI2\taille) + "; " + TexteControleCI2() + ", sur " + TexteCoeurs(CI2\filsCodage) + "; " + Duree(CI2\temps) + "), plus gros: le nôtre est gardé."
      ElseIf CI2\taille <> #ErrArret
        Travail\claudeMessage = "ClaudeImg2 n'a pas pu compresser l'image (" + TexteErreur(CI2\taille) + "): le nôtre est gardé."
      EndIf
    EndIf
  ElseIf Travail\claude And Travail\trio = 0
    Travail\claudeMessage = "ClaudeImg2 n'a pas pu commencer (pas assez de mémoire): le nôtre est gardé."
  EndIf
  ; (bêta 6.7) le Trio : attendre qu'il ait fini ; son fichier est gardé s'il est plus petit que notre codage habituel
  ; (avec « Vérifier », d'abord relu, les deux codeurs ensemble, et comparé à l'image : à peu près le temps du Trio)
  If filT
    If Travail\resultat <> #Bon : Travail\arret = 1 : EndIf   ; notre compression a échoué : le Trio s'arrête aussi
    WaitThread(filT)
    If Travail\resultat = #Bon
      If CI2\tailleTrio > 0 And (CI2\tailleTrio < *c\taille Or Travail\memGagnant = "T")   ; (bêta 6.8) seul le Trio : gardé
        rc = #Bon
        If Travail\verifier
          Travail\debutEtape = ElapsedMilliseconds()
          rc = VerifierTrio()
        EndIf
        If rc = #Bon And Travail\memGagnant = "T"   ; (bêta 6.8)
          Travail\trioGarde = 1
          Travail\claudeMessage = NomTrio() + ": ClaudeImg2 sur " + TexteCoeurs(CI2\filsCodage) + CI2GPTexte + TexteAttenteCI2(CI2AttenteQ) + TexteVoixQ() + "; " + Duree(CI2\temps) + "." + CI2AttentesTexte
        ElseIf rc = #Bon
          Travail\trioGarde = 1 : Travail\tailleNotre = *c\taille
          Travail\claudeMessage = NomTrio() + ", fait en même temps: plus petit, il est gardé (notre codage habituel: " + Nombre(#TailleTete + *c\taille) + " octets; ClaudeImg2 sur " + TexteCoeurs(CI2\filsCodage) + CI2GPTexte + TexteAttenteCI2(CI2AttenteQ) + TexteVoixQ() + "; " + Duree(CI2\temps) + ")." + CI2AttentesTexte
        ElseIf rc = #ErrArret
          Travail\resultat = #ErrArret
        ElseIf Travail\memGagnant = "T"     ; (bêta 6.8) seul le Trio : pas d'autre fichier
          Travail\resultat = rc
        Else
          Travail\claudeMessage = "Le Trio est plus petit (" + Nombre(#TailleTete + CI2\tailleTrio) + " octets), mais ne se relit pas juste (" + TexteErreur(rc) + "): notre codage habituel est gardé."
        EndIf
      ElseIf CI2\tailleTrio > 0
        Travail\claudeMessage = NomTrio() + ", fait en même temps: " + Nombre(#TailleTete + CI2\tailleTrio) + " octets, plus gros: notre codage habituel est gardé (ClaudeImg2 sur " + TexteCoeurs(CI2\filsCodage) + CI2GPTexte + TexteAttenteCI2(CI2AttenteQ) + TexteVoixQ() + "; " + Duree(CI2\temps) + ")." + CI2AttentesTexte
      ElseIf Travail\memGagnant = "T"       ; (bêta 6.8) seul le Trio : pas d'autre fichier
        Travail\resultat = CI2\tailleTrio
        If Travail\resultat >= 0 : Travail\resultat = #ErrCodeur : EndIf
      ElseIf CI2\tailleTrio <> #ErrArret
        Travail\claudeMessage = "Le Trio n'a pas pu se faire (" + TexteErreur(CI2\tailleTrio) + "): notre codage habituel est gardé."
      EndIf
    EndIf
  ElseIf Travail\claude And Travail\trio And Travail\resultat = #Bon And CI2\tailleTrio < 0 And CI2\tailleTrio <> #ErrArret
    Travail\claudeMessage = "Le Trio n'a pas pu commencer (" + TexteErreur(CI2\tailleTrio) + "): notre codage habituel est gardé."
  EndIf
  If Travail\resultat = #Bon
    *tete = AllocateMemory(#TailleTete)
    options = (*c\degrades << 1) | ((*c\grand & 7) << 2)   ; (bêta 4.6) bits 2 à 4 : code mémoire
    options | (ZonesCode(Travail\zones) << 5)                ; (bêta 5.8) bits 5 à 7 : « Grille: zones », pour l'affichage ; (bêta 5.9) ZonesCode
    PokeS(*tete, "PBSIC", 5, #PB_Ascii | #PB_String_NoZero)
    If *c\codeur = #CodeurRapide         ; (bêta 6.4) le codeur rapide : la version 1 (lisible par toutes les bêtas)
      PokeA(*tete + 5, #VersionFormat1)
    ElseIf FluxApriori(*c\sortie, *c\taille)   ; (bêta 7.2) c68 avec l'a priori prudent : la version 8
      PokeA(*tete + 5, #VersionFormat8)
    ElseIf FluxRepetitions(*c\sortie, *c\taille)   ; (bêta 7.0) c67 avec les longues répétitions : la version 6
      PokeA(*tete + 5, #VersionFormat6)
    Else
      PokeA(*tete + 5, #VersionFormat4)   ; (bêta 6.7) la version 4 (la 6.6.1 les relit) ; (bêta 7.0) sans les longues répétitions
    EndIf
    If *c\codeur = #CodeurMaximum And FluxOrigine(*c\sortie, *c\taille)   ; (bêta 9.9) les plans d'origine d'une image Photo CD : la version 9
      PokeA(*tete + 5, #VersionFormat9)
      If Travail\claudeMessage = ""
        Travail\claudeMessage = "Image sortie d'un Photo CD Kodak: ses trois plans d'origine (une luminance, deux couleurs en demi-taille) sont rangés à la place du rouge, vert, bleu. Pour ces images, ni Duo, ni Trio, ni ClaudeImg2."
      EndIf
    EndIf
    PokeA(*tete + 6, *c\codeur) : PokeA(*tete + 7, *c\qualite)
    If Travail\grille : PokeA(*tete + 7, $80 | Travail\grille) : EndIf   ; (bêta 5.4) « Grille »
    If Travail\zones And Travail\grille = 0 : PokeA(*tete + 7, Travail\zones) : EndIf   ; (bêta 5.6) « Grille: zones » : se relit comme un ±N ; (bêta 5.8) avec les numéros : une grille de 3
    PokeA(*tete + 8, options) : PokeA(*tete + 9, *c\NC)
    PokeL(*tete + 10, *c\W) : PokeL(*tete + 14, *c\H) : PokeL(*tete + 18, *c\crc) : PokeL(*tete + 22, *c\taille)
    If Travail\trioGarde                  ; (bêta 6.7) le fichier du Trio : codeur 31, version 5, son flux
      crcC = CalculCRC32(CandT\pixels, n)
      PokeA(*tete + 5, #VersionFormat5) : PokeA(*tete + 6, #CodeurTrio) : PokeA(*tete + 7, 0) : PokeA(*tete + 8, (CandT\grand & 7) << 2) : PokeA(*tete + 9, 3)
      If CI2\tailleTrio > TeteTrio(CI2\sortie)      ; (bêta 7.0) son maître avec les longues répétitions : la version 6 (octet 2 du flux du Trio : la taille de l'en-tête de ClaudeImg2)
        If FluxRepetitions(CI2\sortie + TeteTrio(CI2\sortie) + PeekA(CI2\sortie + 2), CI2\tailleTrio - TeteTrio(CI2\sortie) - PeekA(CI2\sortie + 2)) : PokeA(*tete + 5, #VersionFormat6) : EndIf
        If PeekA(CI2\sortie + 2) > 28 And PeekA(CI2\sortie + TeteTrio(CI2\sortie) + 28) <> 0 : PokeA(*tete + 5, #VersionFormat7) : EndIf   ; (bêta 7.1) son esclave avec ses réglages fins : la version 7
        If FluxApriori(CI2\sortie + TeteTrio(CI2\sortie) + PeekA(CI2\sortie + 2), CI2\tailleTrio - TeteTrio(CI2\sortie) - PeekA(CI2\sortie + 2)) : PokeA(*tete + 5, #VersionFormat8) : EndIf   ; (bêta 7.2) son maître avec l'a priori prudent : la version 8 (en dernier : la plus haute)
      EndIf
      If PeekA(CI2\sortie) = 2 : PokeA(*tete + 5, #VersionFormat) : EndIf   ; (bêta 10.1) le Quatuor : la version 11
      PokeL(*tete + 18, crcC) : PokeL(*tete + 22, CI2\tailleTrio)
    EndIf
    If Travail\claudeGarde                ; (bêta 6.4) le fichier de ClaudeImg2 : codeur 30, son flux
      crcC = CalculCRC32(CI2\pixels, n)
      PokeA(*tete + 5, #VersionFormat2) : PokeA(*tete + 6, #CodeurClaudeImg2) : PokeA(*tete + 7, 0) : PokeA(*tete + 8, $80 | CI2\sem) : PokeA(*tete + 9, 3)   ; (bêta 6.6) options : flux de la version C
      If CI2\taille > 29 And PeekA(CI2\sortie + 28) <> 0 : PokeA(*tete + 5, #VersionFormat7) : EndIf   ; (bêta 7.1) avec ses réglages fins : la version 7
      PokeL(*tete + 18, crcC) : PokeL(*tete + 22, CI2\taille)
    EndIf
    If Travail\jfif And Travail\jfifExc   ; (bêta 10.0) image sortie d'un JPEG, quel que soit le codeur gardé : la version 10, l'octet 7
      PokeA(*tete + 5, #VersionFormat10) : PokeA(*tete + 7, $40 | (Travail\jfif - 1))
      If Travail\claudeMessage <> "" : Travail\claudeMessage + #LF$ : EndIf
      Travail\claudeMessage + "Image sortie d'un JPEG: ses trois plans d'origine (une luminance, deux couleurs) sont rangés à la place du rouge, vert, bleu."
    EndIf
    f = CreateFile(#PB_Any, Travail\fichierSortie)
    If f And Travail\trioGarde            ; (bêta 6.7)
      If WriteData(f, *tete, #TailleTete) <> #TailleTete Or WriteData(f, CI2\sortie, CI2\tailleTrio) <> CI2\tailleTrio
        Travail\resultat = #ErrFichier
      EndIf
      Travail\jfifEcrit = EcrireFinJpeg(f)   ; (bêta 10.0)
      If Travail\jfifEcrit < 0 : Travail\resultat = #ErrFichier : Travail\jfifEcrit = 0 : EndIf
      CloseFile(f)
      Travail\tailleFichier = #TailleTete + CI2\tailleTrio + Travail\jfifEcrit
    ElseIf f And Travail\claudeGarde      ; (bêta 6.4)
      If WriteData(f, *tete, #TailleTete) <> #TailleTete Or WriteData(f, CI2\sortie, CI2\taille) <> CI2\taille
        Travail\resultat = #ErrFichier
      EndIf
      Travail\jfifEcrit = EcrireFinJpeg(f)   ; (bêta 10.0)
      If Travail\jfifEcrit < 0 : Travail\resultat = #ErrFichier : Travail\jfifEcrit = 0 : EndIf
      CloseFile(f)
      Travail\tailleFichier = #TailleTete + CI2\taille + Travail\jfifEcrit
    ElseIf f
      If WriteData(f, *tete, #TailleTete) <> #TailleTete Or WriteData(f, *c\sortie, *c\taille) <> *c\taille
        Travail\resultat = #ErrFichier
      EndIf
      Travail\jfifEcrit = EcrireFinJpeg(f)   ; (bêta 10.0)
      If Travail\jfifEcrit < 0 : Travail\resultat = #ErrFichier : Travail\jfifEcrit = 0 : EndIf
      CloseFile(f)
      Travail\tailleFichier = #TailleTete + *c\taille + Travail\jfifEcrit
    Else
      Travail\resultat = #ErrFichier
    EndIf
    FreeMemory(*tete)
  EndIf
  ; (bêta 6.8) la mémoire des réglages : après une recherche complète, retenir le gagnant (pas ClaudeImg2 seul : ses
  ; essais restent les siens)
  If Travail\resultat = #Bon And Travail\memCle <> "" And Travail\memGagnant = ""
    g = "" : secondM = CandQ\second
    If Travail\trioGarde
      g = "T"
    ElseIf Travail\claudeGarde
      g = ""
    ElseIf Travail\qualite > 0              ; (bêta 6.9) le ±N habituel : lui (Q) ou le sans perte fait en même temps (L)
      If Travail\gardeSansPerte : g = "L" : Else : g = "Q" : EndIf
      If Travail\duo = 0 : Travail\memRtrouve = CandQ\flags : EndIf   ; (en duo : trouvé avant FaireDuo)
      secondM = 0
      If Deux : secondM = CandL\flags : EndIf
    ElseIf Travail\duo
      If *c = @CandQE : g = "DC" : Else : g = "DL" : EndIf
    ElseIf Travail\extremeDeux
      If *c = @CandL : g = "EC" : Else : g = "EL" : EndIf
    ElseIf *c = @CandQ
      g = "S" : Travail\memRtrouve = CandQ\flags
    EndIf
    If g <> "" And Travail\memRtrouve <> 0
      RetenirReglages(Travail\memCle, Travail\memRtrouve & ~$700000000, secondM & ~$700000000, g, Travail\tailleFichier, ElapsedMilliseconds() - Travail\debut)
      Travail\memRetenu = g
    EndIf
  EndIf
  LibererCandidat(@CandQ) : LibererCandidat(@CandL) : LibererCandidat(@CandQE) : LibererCandidat(@CandLE)   ; (bêta 4.8)
  If CI2\pixels : FreeMemory(CI2\pixels) : CI2\pixels = 0 : EndIf   ; (bêta 6.4)
  If CI2\sortie : FreeMemory(CI2\sortie) : CI2\sortie = 0 : EndIf
  LibererCandidat(@CandT)                                            ; (bêta 6.7) le Trio
  If CI2\enTete : FreeMemory(CI2\enTete) : CI2\enTete = 0 : EndIf
  PostEvent(#Ev_Fini)
EndProcedure

; (bêta 4.7) L'esclave de la décompression d'un flux duo : il refait le codage sans Extrême, pas à pas avec le maître
; (l'image qu'il refait ne sert pas)
; ---------------------------------------------------------------- (bêta 8) « Très rapide » : le codeur ImageTR
; Sans perte seulement. Un flux par canal, plus un pour l'étage « pixel » : un fil par flux pour compresser. Deux modes,
; choisis pour chaque image par 12 essais sur un échantillon (les 6 ordres des couleurs dans les 2 modes) : « 3 cœurs »
; (la relecture avance sur 3 cœurs, un par couleur) et « taux maxi » (plus petit sur les captures et les dessins, relu sur
; un seul cœur). La relecture suit la compression, en même temps, sur d'autres fils : le fichier n'est écrit que si elle
; redonne l'image.
#TRSeuilTauxMaxi = 1                   ; « taux maxi » est pris s'il gagne plus que ça (en millièmes) sur l'échantillon
#TRTravailTauxMaxi = 650000            ; (bêta 8.3) « Rapide » : le plus gros travail (en pixels « pleins ») codé en « taux maxi » : la moitié de Dofus
#TRFilsRelecture = 3                   ; la relecture « 3 cœurs » : un fil par couleur
#TRVersionFlux = 5                     ; le premier octet du flux : « Très rapide » (et « Rapide » de la bêta 8.2)
#TRVersionFlux6 = 6                    ; (bêta 8.3) « Rapide » : format 6 (histogrammes resserrés)
#TRTailleSuivi = 256                   ; le bloc du suivi (la relecture lit les flux pendant que la compression les écrit)

Structure AppelTR
  b.q[16]           ; les 16 nombres du codeur
  resultat.q
EndStructure

Global TRCodage.AppelTR, TRRelecture.AppelTR
Global Dim TREssais.AppelTR(11)        ; les 12 essais
Global Dim TRMemEssai.i(11)
Global Dim TRFilsE.i(11)
Global Dim TRFilsC.i(5)
Global Dim TRFilsV.i(5)
Global VitesseTR.d                     ; microsecondes par pixel de la dernière compression « Très rapide »
Global VitesseRapide.d                 ; (bêta 8.2) la même, pour « Rapide » sans perte (niveau 1)
Global TRDepart.q                      ; les fils de relecture : 0 ils attendent, 1 au travail, -1 rien à faire

Procedure FilTRTravail(*b)
  ImageTR(3, *b)
EndProcedure

; un fil de la relecture : créé avant que la relecture soit préparée, il attend le départ
Procedure FilTRRelecture(*b)
  While TRDepart = 0
    Delay(1)
  Wend
  If TRDepart = 1 : ImageTR(3, *b) : EndIf
EndProcedure

Procedure FilTREssai(*t.AppelTR)
  *t\resultat = ImageTR(5, *t)
EndProcedure

; Prépare la relecture TRRelecture et lance ses fils. Chaque groupe de canaux attend le précédent : il faut que TOUS les
; fils existent, donc ils sont créés d'abord (ils attendent le départ) et la relecture est préparée pour le nombre de
; fils obtenus. avecCeFil : 1 si ce fil-ci est l'un d'eux (il appelle alors ImageTR(3, @TRRelecture) juste après).
; Renvoie le résultat de la préparation (1 : bon), ou -9 s'il n'y a aucun fil. Dans tous les cas : TRAttendreRelecture().
Procedure.q TRLancerRelecture(n, avecCeFil)
  Protected i, crees = 0, r.q
  TRDepart = 0
  For i = 0 To 5
    TRFilsV(i) = 0
  Next
  For i = 1 To n - avecCeFil
    TRFilsV(i) = CreateThread(@FilTRRelecture(), @TRRelecture)
    If TRFilsV(i) : crees + 1 : EndIf
  Next
  If crees + avecCeFil < 1
    TRDepart = -1
    ProcedureReturn -9
  EndIf
  TRRelecture\b[13] = crees + avecCeFil
  r = ImageTR(2, @TRRelecture)
  If r = 1 : TRDepart = 1 : Else : TRDepart = -1 : EndIf
  ProcedureReturn r
EndProcedure

Procedure TRAttendreRelecture()
  Protected i
  For i = 0 To 5
    If TRFilsV(i) : WaitThread(TRFilsV(i)) : TRFilsV(i) = 0 : EndIf
  Next
EndProcedure

; Relit un flux « Très rapide » dans *pixels (décompression d'un fichier). Renvoie #Bon ou un code d'erreur.
Procedure RelireTresRapide(*flux, taille.q, *pixels, W, H, NC, coeurs, *lignes, *arret)
  Protected t.q, *mem, r.q, n, res = #Bon
  FillMemory(@TRRelecture, SizeOf(AppelTR), 0)
  If taille < 2 Or (PeekA(*flux) <> #TRVersionFlux And PeekA(*flux) <> #TRVersionFlux6)   ; (bêta 8.3) les deux formats
    ProcedureReturn #ErrFormat
  EndIf
  TRRelecture\b[2] = W : TRRelecture\b[3] = H : TRRelecture\b[4] = NC
  t = ImageTR(0, @TRRelecture)
  If t <= 0 : ProcedureReturn #ErrFormat : EndIf
  *mem = AllocateMemory(t + 64)
  If *mem = 0 : ProcedureReturn #ErrMemoire : EndIf
  n = #TRFilsRelecture
  If n > coeurs : n = coeurs : EndIf
  If PeekA(*flux + 1) & 8 : n = 1 : EndIf          ; « taux maxi » : un seul fil
  If n < 1 : n = 1 : EndIf
  TRRelecture\b[0] = *mem : TRRelecture\b[1] = t + 64 : TRRelecture\b[5] = *pixels
  TRRelecture\b[6] = *flux : TRRelecture\b[7] = taille
  TRRelecture\b[8] = *lignes : TRRelecture\b[9] = *arret
  r = TRLancerRelecture(n, 1)
  If r = 1
    ImageTR(3, @TRRelecture)
    TRAttendreRelecture()
    r = ImageTR(4, @TRRelecture)
  Else
    TRAttendreRelecture()
  EndIf
  If r = -2
    res = #ErrArret
  ElseIf r <> 1
    res = #ErrCodeur
  EndIf
  FreeMemory(*mem)
  ProcedureReturn res
EndProcedure

; (bêta 8.3) « Rapide » : le mode « taux maxi » est-il permis pour cette image ? Il est plus petit, mais il se relit sur un seul
; cœur : environ 2,5 fois le temps du mode « 3 cœurs ». Il n'est permis que si le travail estimé reste sous #TRTravailTauxMaxi :
; travail = pixels de l'image x poids ; poids = bits par pixel de l'échantillon / 3, tenu entre 0,15 et 1 (une image qui se
; compresse bien se code plus vite : ses pixels recopiés ne coûtent presque rien). octetsEchantillon : le meilleur essai « 3 cœurs » ;
; octetsTauxMaxi : le meilleur essai « taux maxi », qui doit gagner au moins 4 octets (en dessous, l'écart ne veut rien dire).
; L'échantillon d'un essai : 9 morceaux de (W / 3, 80 au plus) x (H / 3, 80 au plus) pixels, comme dans ImageTR.pbi.
Procedure TRTauxMaxiPermis(W, H, octetsEchantillon.q, octetsTauxMaxi.q)
  Protected sw.q, sh.q, np.q, bpp.q, poids.q, travail.q
  sw = W / 3 : If sw > 80 : sw = 80 : EndIf
  sh = H / 3 : If sh > 80 : sh = 80 : EndIf
  np = 9 * sw * sh
  If np <= 0 Or octetsEchantillon <= 0 : ProcedureReturn 0 : EndIf
  If octetsEchantillon - octetsTauxMaxi < 4 : ProcedureReturn 0 : EndIf
  bpp = octetsEchantillon * 8000 / np        ; en millièmes de bit par pixel
  poids = bpp / 3                            ; en millièmes
  If poids < 150 : poids = 150 : EndIf
  If poids > 1000 : poids = 1000 : EndIf
  travail = W * H
  travail = travail * poids / 1000
  If travail <= #TRTravailTauxMaxi : ProcedureReturn 1 : EndIf
  ProcedureReturn 0
EndProcedure

; Le fil de la compression « Très rapide » : les essais, la compression et sa relecture en même temps, puis le .pbsic
Procedure FilCompressionTR(rien)
  Protected n.q, tm.q, te.q, i, m, ordre, ordre0, ordre1, defaut.q, meilleur.q, r.q, t0.q, t1.q, taille.q = -1, resRelu.q = 0
  Protected *flux, *relu, *memC, *memV, *suivi, tailleFlux.q, nc, nv, nd, parallele, ok, f, crc.l, permis
  Travail\resultat = #Bon : Travail\message = ""
  Travail\etape = 2 : Travail\lignes = 0 : Travail\trLignesV = 0 : Travail\debutEtape = ElapsedMilliseconds()
  Travail\trPlein = 0 : Travail\trOrdre = 0 : Travail\trEssais = 0 : Travail\trApres = 0
  n = Travail\W * Travail\H * Travail\NC
  crc = CalculCRC32(Travail\pixels, n)
  FillMemory(@TRCodage, SizeOf(AppelTR), 0)
  FillMemory(@TRRelecture, SizeOf(AppelTR), 0)
  TRCodage\b[2] = Travail\W : TRCodage\b[3] = Travail\H : TRCodage\b[4] = Travail\NC
  tm = ImageTR(0, @TRCodage)
  te = ImageTR(6, @TRCodage)
  tailleFlux = TailleSortie(n)
  *flux = AllocateMemory(#TailleTete + tailleFlux)
  *relu = AllocateMemory(n + 64)
  If tm > 0 : *memC = AllocateMemory(tm + 64) : EndIf
  *suivi = AllocateMemory(#TRTailleSuivi)
  If tm <= 0 Or *flux = 0 Or *relu = 0 Or *memC = 0 Or *suivi = 0
    Travail\resultat = #ErrMemoire
  Else
    *memV = AllocateMemory(tm + 64)    ; une 2e mémoire pour relire en même temps ; sinon la relecture se fera après
    parallele = Bool(*memV <> 0)
    ; 1) les 12 essais sur un échantillon : 6 ordres des couleurs, dans les 2 modes (essais 6 à 11 : « taux maxi »)
    If te > 0
      ok = 1
      For i = 0 To 11
        TRMemEssai(i) = AllocateMemory(te + 64)
        If TRMemEssai(i) = 0 : ok = 0 : EndIf
      Next
      If ok
        For i = 0 To 11
          FillMemory(@TREssais(i), SizeOf(AppelTR), 0)
          TREssais(i)\b[0] = TRMemEssai(i) : TREssais(i)\b[1] = te + 64
          TREssais(i)\b[2] = Travail\W : TREssais(i)\b[3] = Travail\H : TREssais(i)\b[4] = Travail\NC
          TREssais(i)\b[5] = Travail\pixels : TREssais(i)\b[9] = @Travail\arret
          If i >= 6
            TREssais(i)\b[14] = i - 6 + 8
          Else
            TREssais(i)\b[14] = i
          EndIf
          TREssais(i)\b[14] = TREssais(i)\b[14] + 16 * Travail\trNiveau   ; (bêta 8.2) les essais au niveau demandé
          TRFilsE(i) = CreateThread(@FilTREssai(), @TREssais(i))
          If TRFilsE(i) = 0 : FilTREssai(@TREssais(i)) : EndIf
        Next
        For i = 0 To 11
          If TRFilsE(i) : WaitThread(TRFilsE(i)) : TRFilsE(i) = 0 : EndIf
        Next
        ordre0 = 0 : ordre1 = 0 : t0 = 0 : t1 = 0
        For m = 0 To 1
          defaut = TREssais(m * 6)\resultat
          ordre = 0
          meilleur = 0
          If defaut > 0
            meilleur = defaut
            For i = 1 To 5
              r = TREssais(m * 6 + i)\resultat
              If r > 0 And r < meilleur
                meilleur = r
                ordre = i
              EndIf
            Next
            If meilleur * 1000 > defaut * 998   ; un autre ordre que l'habituel doit gagner au moins 0,2 %
              ordre = 0
              meilleur = defaut
            EndIf
          EndIf
          If m = 0
            t0 = meilleur : ordre0 = ordre
          Else
            t1 = meilleur : ordre1 = ordre
          EndIf
        Next
        If t0 > 0
          Travail\trEssais = 12
          Travail\trOrdre = ordre0
          permis = 1
          If Travail\trNiveau : permis = TRTauxMaxiPermis(Travail\W, Travail\H, t0, t1) : EndIf   ; (bêta 8.3) « Rapide » : « taux maxi » seulement sur une image assez petite ou assez facile
          If permis And t1 > 0 And t1 * 1000 < t0 * (1000 - #TRSeuilTauxMaxi)
            Travail\trPlein = 1
            Travail\trOrdre = ordre1
          EndIf
        EndIf
      EndIf
      For i = 0 To 11
        If TRMemEssai(i) : FreeMemory(TRMemEssai(i)) : TRMemEssai(i) = 0 : EndIf
      Next
    EndIf
    ; 2) les fils : la relecture, un par couleur (un seul en « taux maxi ») ; la compression, un par flux
    nd = #TRFilsRelecture
    If nd > Travail\trCoeurs : nd = Travail\trCoeurs : EndIf
    If Travail\trPlein : nd = 1 : EndIf
    If nd < 1 : nd = 1 : EndIf
    nv = 0
    nc = Travail\trCoeurs
    If parallele
      nv = Travail\trCoeurs / 2
      If nv > nd : nv = nd : EndIf
      If nv < 1 : nv = 1 : EndIf
      nc = Travail\trCoeurs - nv
    EndIf
    If nc > Travail\NC + 1 : nc = Travail\NC + 1 : EndIf
    If nc < 1 : nc = 1 : EndIf
    Travail\trFilsC = nc : Travail\trFilsV = nv
    ; 3) la compression, et la relecture qui la suit
    TRCodage\b[0] = *memC : TRCodage\b[1] = tm + 64 : TRCodage\b[5] = Travail\pixels
    TRCodage\b[6] = *flux + #TailleTete : TRCodage\b[7] = tailleFlux
    TRCodage\b[8] = @Travail\lignes : TRCodage\b[9] = @Travail\arret
    TRCodage\b[14] = Travail\trOrdre + 8 * Travail\trPlein + 16 * Travail\trNiveau
    TRRelecture\b[2] = Travail\W : TRRelecture\b[3] = Travail\H : TRRelecture\b[4] = Travail\NC
    TRRelecture\b[5] = *relu : TRRelecture\b[8] = @Travail\trLignesV : TRRelecture\b[9] = @Travail\arret
    If parallele
      TRCodage\b[10] = *suivi
      TRRelecture\b[0] = *memV : TRRelecture\b[1] = tm + 64 : TRRelecture\b[10] = *suivi
    EndIf
    If Travail\arret = 0 And ImageTR(1, @TRCodage) = 1
      If parallele = 1
        r = TRLancerRelecture(nv, 0)
        If r = -9
          parallele = 0                    ; aucun fil pour relire en même temps : après
        ElseIf r <> 1
          parallele = -1                   ; (ne devrait pas arriver) relecture impossible : rien ne sera écrit
        EndIf
      EndIf
      For i = 1 To nc - 1
        TRFilsC(i) = CreateThread(@FilTRTravail(), @TRCodage)
      Next
      ImageTR(3, @TRCodage)                ; ce fil prend aussi des flux (tous, si aucun autre fil n'a pu être créé)
      For i = 1 To nc - 1
        If TRFilsC(i) : WaitThread(TRFilsC(i)) : TRFilsC(i) = 0 : EndIf
      Next
      taille = ImageTR(4, @TRCodage)       ; le flux assemblé (ou l'échec, que la relecture apprend aussi)
      TRAttendreRelecture()
      If parallele = 1
        resRelu = ImageTR(4, @TRRelecture)
      ElseIf parallele = 0 And taille > 0
        Travail\trApres = 1 : Travail\trFilsV = nd
        FillMemory(*memC, tm + 64, 0)
        TRRelecture\b[0] = *memC : TRRelecture\b[1] = tm + 64
        TRRelecture\b[6] = *flux + #TailleTete : TRRelecture\b[7] = taille : TRRelecture\b[10] = 0
        If TRLancerRelecture(nd, 1) = 1
          ImageTR(3, @TRRelecture)
          TRAttendreRelecture()
          resRelu = ImageTR(4, @TRRelecture)
        Else
          TRAttendreRelecture()
        EndIf
      EndIf
    EndIf
    If Travail\arret Or taille = -2
      Travail\resultat = #ErrArret
    ElseIf taille <= 0
      Travail\resultat = #ErrCodeur
    ElseIf resRelu <> 1
      Travail\resultat = #ErrVerif
    ElseIf CompareMemory(*relu, Travail\pixels, n) = 0
      Travail\resultat = #ErrVerif
    Else
      ; l'en-tête du .pbsic, juste avant le flux
      PokeS(*flux, "PBSIC", 5, #PB_Ascii | #PB_String_NoZero)
      PokeA(*flux + 5, #VersionFormat1) : PokeA(*flux + 6, #CodeurTresRapide) : PokeA(*flux + 7, 0)
      PokeA(*flux + 8, 0) : PokeA(*flux + 9, Travail\NC)
      PokeL(*flux + 10, Travail\W) : PokeL(*flux + 14, Travail\H)
      PokeL(*flux + 18, crc) : PokeL(*flux + 22, taille)
      f = CreateFile(#PB_Any, Travail\fichierSortie)
      If f
        If WriteData(f, *flux, #TailleTete + taille) <> #TailleTete + taille : Travail\resultat = #ErrFichier : EndIf
        CloseFile(f)
        Travail\tailleFichier = #TailleTete + taille
      Else
        Travail\resultat = #ErrFichier
      EndIf
    EndIf
  EndIf
  If *flux : FreeMemory(*flux) : EndIf
  If *relu : FreeMemory(*relu) : EndIf
  If *memC : FreeMemory(*memC) : EndIf
  If *memV : FreeMemory(*memV) : EndIf
  If *suivi : FreeMemory(*suivi) : EndIf
  PostEvent(#Ev_Fini)
EndProcedure

Structure DuoEsclave
  flags.q
  *pixels
  lignes.q
  *bloc
  r.i
EndStructure
Global DuoEsc.DuoEsclave

Procedure FilDuoEsclave(*d.DuoEsclave)
  *d\r = Decompresser(#CodeurMaximum, Travail\W, Travail\H, Travail\NC, *d\flags, Travail\flux, Travail\tailleFlux, *d\pixels, @*d\lignes, @Travail\arret, 0, Travail\coeurs, *d\bloc)
  If *d\r <> #Bon : DuoFin(*d\bloc) : EndIf
EndProcedure

Procedure FilDecompression(rien)
  Protected n.q, r, codeur = Travail\codeur, flags.q, i.q, v, fil
  n = Travail\W * Travail\H * Travail\NC
  Travail\resultat = #Bon
  Travail\pixels = AllocateMemory(n + 64)
  If Travail\pixels = 0
    Travail\resultat = #ErrMemoire
  Else
    Travail\etape = 4 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
    If codeur = #CodeurMaximum
      flags = Travail\NC | ((Travail\grand & 1) << 29) | (((Travail\grand >> 2) & 7) << 32)   ; (bêta 4.6) grand = octet des options
    Else
      flags = Travail\NC
    EndIf
    If codeur = #CodeurTresRapide          ; (bêta 8) un fichier « Très rapide »
      r = RelireTresRapide(Travail\flux, Travail\tailleFlux, Travail\pixels, Travail\W, Travail\H, Travail\NC, Travail\trCoeurs, @Travail\lignes, @Travail\arret)
    ElseIf codeur = #CodeurClaudeImg2      ; (bêta 6.4) un fichier de ClaudeImg2 : son module le relit (sur un cœur) ; (bêta 6.6) sa version C
      r = RelireClaudeImg2(Travail\flux, Travail\tailleFlux, Travail\pixels, Travail\W, Travail\H, Travail\grand, Travail\crcAttendu)
      If r = 1
        r = #Bon
      ElseIf r = -2
        r = #ErrArret
      ElseIf r = -3
        r = #ErrMemoire
      Else
        r = #ErrCodeur
      EndIf
    ElseIf codeur = #CodeurTrio            ; (bêta 6.7) un fichier du Trio : notre codeur et ClaudeImg2 ensemble
      r = RelireTrio(Travail\flux, Travail\tailleFlux, Travail\pixels, Travail\W, Travail\H, (Travail\grand >> 2) & 7, Travail\coeurs, FilsCI2(0), @Travail\lignes, @CI2\lignes)
    ElseIf Travail\duo
      ; (bêta 4.7) flux duo : le maître et l'esclave relisent ensemble, pas à pas (deux fois la mémoire d'un codage)
      FillMemory(@DuoEsc, SizeOf(DuoEsclave), 0)
      flags = flags | #BitDuo
      DuoEsc\flags = flags | #BitEsclave : DuoEsc\bloc = DuoBloc() : DuoEsc\pixels = AllocateMemory(n + 64)
      r = #ErrMemoire
      If DuoEsc\bloc And DuoEsc\pixels
        fil = CreateThread(@FilDuoEsclave(), @DuoEsc)
      EndIf
      If fil
        r = Decompresser(codeur, Travail\W, Travail\H, Travail\NC, flags, Travail\flux, Travail\tailleFlux, Travail\pixels, @Travail\lignes, @Travail\arret, 0, Travail\coeurs, DuoEsc\bloc)
        If r <> #Bon : DuoFin(DuoEsc\bloc) : EndIf
        WaitThread(fil)
        If r = #Bon And DuoEsc\r <> #Bon : r = DuoEsc\r : EndIf
      EndIf
      If DuoEsc\pixels : FreeMemory(DuoEsc\pixels) : DuoEsc\pixels = 0 : EndIf
      If DuoEsc\bloc : FreeMemory(DuoEsc\bloc) : DuoEsc\bloc = 0 : EndIf
    Else
      r = Decompresser(codeur, Travail\W, Travail\H, Travail\NC, flags, Travail\flux, Travail\tailleFlux, Travail\pixels, @Travail\lignes, @Travail\arret, 0, Travail\coeurs)
    EndIf
    If r <> #Bon
      Travail\resultat = r
    Else
      If Travail\grille                         ; (bêta 5.4) « Grille » : l'empreinte est celle des numéros, puis numéro x pas
        If CalculCRC32(Travail\pixels, n) <> Travail\crcAttendu
          Travail\resultat = #ErrEmpreinte
        Else
          GrilleVersCouleurs(Travail\pixels, n, Travail\NC, Travail\grille)
        EndIf
      Else
        If Travail\qualite = 3                    ; ancien essai «divisé par 3» (fichiers de l'atelier seulement)
          For i = 0 To n - 1
            If Travail\NC = 4 And i % 4 = 3 : Continue : EndIf
            v = PeekA(Travail\pixels + i) * 3
            If v > 255 : v = 255 : EndIf
            PokeA(Travail\pixels + i, v)
          Next
        EndIf
        If CalculCRC32(Travail\pixels, n) <> Travail\crcAttendu
          Travail\resultat = #ErrEmpreinte
        EndIf
        If Travail\resultat = #Bon And Travail\jfif   ; (bêta 10.0) image sortie d'un JPEG : des plans au rouge, vert, bleu
          If Travail\NC <> 3 Or PixelsJpeg(Travail\pixels, Travail\W, Travail\H) = 0 : Travail\resultat = #ErrEmpreinte : EndIf
        EndIf
      EndIf
    EndIf
  EndIf
  PostEvent(#Ev_Fini)
EndProcedure

; ---------------------------------------------------------------- le test des cœurs

Procedure.s Pourcent(a.q, b.q)
  If b <= 0 : ProcedureReturn "-" : EndIf
  ProcedureReturn ReplaceString(StrF(100.0 * a / b, 1), ".", ",") + "%"
EndProcedure

; Le réglage d'un essai du test, en clair
Procedure.s TexteReglage(t, pp, pl, lay = 0, a2 = 1, rl = 0, pf = 1, gp = 1)
  Protected r.s = TexteCoeurs(t)
  If t >= 2
    If pp = 0 : r + ", le cœur principal sans part" : Else : r + ", part du cœur principal " + Str(pp) : EndIf
    If pl = 2 : r + ", fils placés serrés (deux par cœur)" : ElseIf pl : r + ", fils placés" : EndIf
    If lay : r + ", poids par groupe" : EndIf
    If a2 = 0 : r + ", un seul fil pour les moindres carrés" : EndIf
    If pf = 0 : r + ", sans préchargement" : EndIf
    If gp = 0 : r + ", sans grandes pages" : EndIf   ; (bêta 8.6)
  EndIf
  If rl : r + ", avec la relecture en même temps" : EndIf
  ProcedureReturn r
EndProcedure

; Compresse un morceau de 512 x 512 au centre de l'image (ou l'image entière si elle est plus petite) avec plusieurs
; réglages : nombre de cœurs (1 à 16, sans dépasser le processeur) ; part du cœur principal (5 : il calcule aussi sa
; part de chaque bit, comme en bêta 4.1 ; 0 : il fait seulement ce qui ne se partage pas) ; placement (chaque fil sur
; son propre cœur physique, les plus proches d'abord). Mesure les temps et ce que le codeur compte, vérifie que le
; fichier est le même, écrit le rapport et garde le réglage le plus rapide pour «Auto».
; (bêta 4.3, pour mesurer seulement : jamais gardés pour «Auto») placement serré (deux fils par cœur, tous sur les cœurs
; voisins) ; compression et relecture en même temps («Vérifier»), chacune avec ce nombre de cœurs.
Procedure FilBanc(rien)
  Protected W = Travail\W, H = Travail\H, NC = Travail\NC, cw, ch, x0, y0, *crop, *sortie, n.q, i, j, nb, f, best, ok, k, v.q
  Protected taille.q, crc.l, crc1.l, taille1.q, texte.s, ligne.s, t, pp, pl, m0.q, ly, a2, rl, filR, *relu, bestR, pf, ne.q, u, gp, tot.d, gav.q, av, ea, pd, dc
  Protected mesure.ICAppel, cr.Candidat
  Protected bw.q, sm, iA, iB, iC, iD  ; (bêta 9.3 à 9.5)
  Protected Dim cfgT(22)
  Protected Dim cfgP(22)
  Protected Dim cfgL(22)
  Protected Dim cfgY(22)
  Protected Dim cfgA(22)
  Protected Dim cfgR(22)
  Protected Dim cfgF(22)
  Protected Dim cfgG(22)              ; (bêta 8.6) grandes pages demandées
  Protected Dim cfgV(22)              ; (bêta 8.8) préparation d'avance demandée
  Protected Dim cfgE(22)              ; (bêta 8.9) report et entrées d'avance demandés
  Protected Dim cfgD(22)              ; (bêta 8.10) la part du cœur principal déplacée (0 : elle reste chez lui)
  Protected Dim cfgC(22)              ; (bêta 9.1) les entrées des deux cas à la décompression (0 : sans)
  Protected Dim cfgW.q(22)            ; (bêta 9.3) bits de plus dans b[14] (le pari, l'avance locale)
  Protected Dim cfgM(22)              ; (bêta 9.3) 1 : la décompression de cet essai sans aucune mesure, comme en usage normal
  Protected Dim gs(22)                ; (bêta 8.6) grandes pages obtenues pour cet essai
  Protected Dim temps.q(22)
  Protected Dim tailles.q(22)
  Protected Dim memes(22)
  Protected Dim relOK(22)
  Protected Dim m.q(22, 207)
  Protected *mes = AllocateMemory(208 * 8)   ; (bêta 9.6) 208 nombres
  cw = W : ch = H
  If cw > 512 : cw = 512 : EndIf
  If ch > 512 : ch = 512 : EndIf
  x0 = (W - cw) / 2 : y0 = (H - ch) / 2
  n = cw * ch * NC
  *crop = AllocateMemory(n + 64) : *sortie = AllocateMemory(TailleSortie(n))
  If *crop = 0 Or *sortie = 0
    Travail\resultat = #ErrMemoire
    If *crop : FreeMemory(*crop) : EndIf
    If *sortie : FreeMemory(*sortie) : EndIf
    PostEvent(#Ev_Fini) : ProcedureReturn
  EndIf
  For j = 0 To ch - 1
    CopyMemory(Travail\pixels + ((y0 + j) * W + x0) * NC, *crop + j * cw * NC, cw * NC)
  Next
  nb = 0
  ; cœurs, part du cœur principal, placement (0 non, 1 oui, 2 serré), poids par groupe, 2 fils d'aide, relecture en
  ; même temps, préchargement (bêta 4.4 : 9 essais), grandes pages (bêta 8.6 : 11 essais), préparation d'avance (bêta 8.8 : 13 essais), relecture seule (bêta 8.10 : 16 essais ; bêta 9.1 : 18 essais)
  For i = 0 To 22                        ; (bêta 9.5) 23 essais : les dix derniers sont des relectures seules (rl = 2)
    ly = 0 : a2 = 1 : pp = 0 : pl = 1 : rl = 0 : pf = 1 : gp = 1 : av = 1 : ea = 1 : pd = 1 : dc = 1 : bw = 0 : sm = 0
    Select i                             ; (bêta 8.9) essais refaits : 10 cœurs, 6 cœurs, et deux essais sans les entrées d'avance pour comparer
      Case 0 : t = 1
      Case 1 : t = 8
      Case 2 : t = 10
      Case 3 : t = 12
      Case 4 : t = 14
      Case 5 : t = 14 : pf = 0
      Case 6 : t = 8 : pf = 0
      Case 7 : t = 6
      Case 8 : t = 7 : a2 = 0 : rl = 1
      Case 9 : t = 6 : rl = 1
      Case 10 : t = 14 : gp = 0
      Case 11 : t = 8 : ea = 0
      Case 12 : t = 14 : ea = 0
      Case 13 : t = 14 : rl = 2
      Case 14 : t = 12 : rl = 2
      Case 15 : t = 8 : rl = 2
      Case 16 : t = 14 : rl = 2 : bw = $2A1000000000             ; (bêta 9.6) comme la bêta 9.2 : sans rien de ce que les bêtas 9.3 à 9.6 ont ajouté
      Case 17 : t = 14 : rl = 2 : bw = $280000000000             ; comme la bêta 9.4 : sans la préparation en deux temps ni les aides d'avance
      Case 18 : t = 14 : rl = 2 : bw = $200000000000             ; comme la bêta 9.5 : sans les aides d'avance
      Case 19 : t = 14 : rl = 2 : sm = 1                         ; sans aucune mesure, comme en usage normal
      Case 20 : t = 14 : rl = 2 : sm = 1 : bw = $200000000000    ; sans aucune mesure, comme la bêta 9.5
      Case 21 : t = 14 : rl = 2 : sm = 1 : bw = $280000000000    ; sans aucune mesure, comme la bêta 9.4
      Default : t = 14 : rl = 2 : sm = 1 : bw = $2A1000000000    ; sans aucune mesure, comme la bêta 9.2
    EndSelect
    If t = 1 : pl = 0 : EndIf
    If pl = 2
      ; serré : seulement avec deux processeurs logiques par cœur, et assez de places (sinon l'essai est sauté)
      If Affinite = 0 Or NbSMT < t + 4 : Continue : EndIf
      If CoeurSMT(1) <> CoeurSMT(0) : Continue : EndIf
    ElseIf Affinite = 0 Or (t + 2) * (1 + Bool(rl = 1)) > NbPlaces
      pl = 0                                                       ; sans placement possible : le système choisit
    EndIf
    If t = 1 Or (t + 1) * (1 + Bool(rl = 1)) <= NbLogiques
      cfgT(nb) = t : cfgP(nb) = pp : cfgL(nb) = pl : cfgY(nb) = ly : cfgA(nb) = a2 : cfgR(nb) = rl : cfgF(nb) = pf : cfgG(nb) = gp : cfgV(nb) = av : cfgE(nb) = ea : cfgD(nb) = pd : cfgC(nb) = dc : cfgW(nb) = bw : cfgM(nb) = sm : nb + 1
    EndIf
  Next
  For i = 0 To nb - 1
    If cfgR(i) And *relu = 0 : *relu = AllocateMemory(n + 64) : EndIf
  Next
  Travail\bancNb = nb : Travail\bancH = ch : Travail\resultat = #Bon
  For i = 0 To nb - 1
    Travail\bancEtape = i + 1 : Travail\bancCoeurs = cfgT(i) : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
    If *mes : FillMemory(*mes, 208 * 8, 0) : *MesureCoeurs = *mes : MesureEtendue = 1 : Else : FillMemory(@mesure, SizeOf(ICAppel), 0) : *MesureCoeurs = @mesure : EndIf
    BancPart = cfgP(i) : BancPlace = cfgL(i) : BancLay = cfgY(i) : BancAide2 = cfgA(i) : BancPref = cfgF(i) : BancGrandes = cfgG(i) : BancAvance = cfgV(i) : BancEntrees = cfgE(i) : BancPartDeplacee = cfgD(i) : BancDeuxCas = cfgC(i) : BancB14 = cfgW(i) : BancActif = 1 : gav = GrandesServies
    filR = 0 : relOK(i) = 1
    temps(i) = ElapsedMilliseconds()
    If cfgR(i) = 1 And *relu            ; (bêta 4.3) la relecture en même temps, comme avec «Vérifier»
      FillMemory(@cr, SizeOf(Candidat), 0)
      cr\codeur = #CodeurMaximum : cr\W = cw : cr\H = ch : cr\NC = NC : cr\coeurs = cfgT(i)
      cr\sortie = *sortie : cr\relu = *relu : cr\relecture = #PasFaite
      filR = CreateThread(@FilRelecture(), @cr)
    EndIf
    If filR
      taille = Compresser(#CodeurMaximum, cw, ch, NC, NC, *crop, *sortie, TailleSortie(n), @Travail\lignes, @Travail\arret, @cr\suivi, cfgT(i))
      If taille <= 0 And cr\suivi >= 0 : cr\suivi = #SuiviEchec : EndIf
      WaitThread(filR)
      If cr\relecture <> #Bon Or CompareMemory(*relu, *crop, n) = 0 : relOK(i) = 0 : EndIf
    ElseIf cfgR(i) = 2 And *relu        ; (bêta 8.10) la relecture seule : la compression d'abord (pas comptée), puis la relecture, mesurée
      FillMemory(@cr, SizeOf(Candidat), 0)
      cr\codeur = #CodeurMaximum : cr\W = cw : cr\H = ch : cr\NC = NC : cr\coeurs = cfgT(i)
      cr\sortie = *sortie : cr\relu = *relu : cr\relecture = #PasFaite
      taille = Compresser(#CodeurMaximum, cw, ch, NC, NC, *crop, *sortie, TailleSortie(n), @Travail\lignes, @Travail\arret, @cr\suivi, cfgT(i))
      If taille > 0
        If *mes : FillMemory(*mes, 208 * 8, 0) : EndIf   ; les mesures de la compression effacées : on garde celles de la relecture
        If cfgM(i) = 0 : MesureRelecture = 1 : EndIf   ; (bêta 9.3) essais « sans mesure » : rien n'est demandé au codeur pendant la relecture
        temps(i) = ElapsedMilliseconds()
        FilRelecture(@cr)
        MesureRelecture = 0
        If cr\relecture <> #Bon Or CompareMemory(*relu, *crop, n) = 0 : relOK(i) = 0 : EndIf
      EndIf
    Else
      If cfgR(i) : relOK(i) = 0 : EndIf
      taille = Compresser(#CodeurMaximum, cw, ch, NC, NC, *crop, *sortie, TailleSortie(n), @Travail\lignes, @Travail\arret, 0, cfgT(i))
    EndIf
    temps(i) = ElapsedMilliseconds() - temps(i)
    BancActif = 0 : BancAvance = 1 : BancEntrees = 1 : BancPartDeplacee = 1 : BancDeuxCas = 1 : BancB14 = 0 : MesureRelecture = 0 : *MesureCoeurs = 0 : MesureEtendue = 0
    If taille <= 0
      Travail\resultat = taille : nb = i : Break
    EndIf
    tailles(i) = taille : crc = CalculCRC32(*sortie, taille)
    If i = 0 : crc1 = crc : taille1 = taille : EndIf
    memes(i) = Bool(taille = taille1 And crc = crc1 And relOK(i))
    If *mes
      For j = 0 To 207 : m(i, j) = PeekQ(*mes + j * 8) : Next
      gs(i) = Bool(GrandesServies > gav)   ; (bêta 8.6) cet essai a-t-il eu ses grandes pages ?
    Else
      For j = 0 To 15 : m(i, j) = mesure\b[j] : Next
    EndIf
  Next
  FreeMemory(*crop) : FreeMemory(*sortie)
  If *mes : FreeMemory(*mes) : EndIf
  If *relu : FreeMemory(*relu) : EndIf
  If nb > 0
    best = 0 : bestR = -1                ; «Auto» : parmi les essais sans relecture et sans placement serré ; «Deux» : avec relecture
    For i = 1 To nb - 1
      If memes(i) And cfgR(i) = 0 And cfgL(i) <> 2 And cfgG(i) And cfgV(i) And cfgE(i) And temps(i) < temps(best) : best = i : EndIf   ; (bêta 8.7) les essais sans grandes pages ne servent qu'à comparer ; (bêta 8.8) ceux sans préparation d'avance non plus
      If memes(i) And cfgR(i) = 1 And cfgG(i)
        If bestR < 0 : bestR = i : ElseIf temps(i) < temps(bestR) : bestR = i : EndIf
      EndIf
    Next
    Travail\fichierRapport = GetPathPart(FichierSource) + "Test des cœurs PB-SuperImageCompressor " + FormatDate("%yyyy-%mm-%dd %hh-%ii", Date()) + ".txt"
    f = CreateFile(#PB_Any, Travail\fichierRapport)
    If f
      WriteStringFormat(f, #PB_UTF8)
      WriteStringN(f, #NomLogiciel + " (" + #VersionLogiciel + "): test des cœurs du codeur Maximum", #PB_UTF8)
      WriteStringN(f, "Date: " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()), #PB_UTF8)
      ligne = "Processeur: " + CPUName() + ", processeurs logiques: " + Str(NbLogiques)
      If Affinite <> 0 : ligne + ", placement possible sur " + Str(NbPlaces) + " places" : Else : ligne + ", placement impossible" : EndIf
      WriteStringN(f, ligne, #PB_UTF8)
      WriteStringN(f, "Image: " + GetFilePart(FichierSource) + " (" + Str(W) + " × " + Str(H) + "), morceau de " + Str(cw) + " × " + Str(ch) + " au centre, " + Str(NC) + " couleurs, sans perte, Maximum (réglages fixes, sans la recherche du début)", #PB_UTF8)
      WriteStringN(f, "Part du cœur principal: 5 = il calcule aussi sa part de chaque bit (comme en bêta 4.1); 0 = il fait seulement ce qui ne se partage pas.", #PB_UTF8)
      WriteStringN(f, "Placement: oui = chaque fil sur son propre cœur physique, les plus proches d'abord; non = le système choisit.", #PB_UTF8)
      WriteStringN(f, "Poids par groupe: les données de chaque cœur d'un seul tenant en mémoire. Moindres carrés: 2 = partagés entre deux fils d'aide.", #PB_UTF8)
      WriteStringN(f, "Relecture: oui = la compression et sa relecture en même temps, comme avec «Vérifier», chacune avec ce nombre de cœurs (le temps est celui des deux).", #PB_UTF8)
      WriteStringN(f, "Relecture seule (bêta 8.10): la décompression seule avec ce nombre de cœurs (la compression qui la précède n'est pas comptée; le gain est compté par rapport à la compression à 1 cœur). Dans tous les tableaux, les lignes de ces essais sont les mesures de la décompression. Depuis la bêta 9.2 la décompression ne fait plus ni la part déplacée (bêta 8.10) ni les entrées des deux cas (bêta 9.1): mesurées sans effet. Attention: pendant ce test l'horloge du processeur est lue à chaque étape pour les mesures; en usage normal (bêta 9.2) elle ne l'est plus, les temps réels sont donc un peu meilleurs que ceux du test.", #PB_UTF8)
      WriteStringN(f, "Le pari et l'avance locale (bêta 9.3, décompression): quand les mélangeurs sont d'accord, les autres cœurs partent sur le bit deviné avant qu'il soit décodé (s'il est faux, ils défont et refont: l'image relue est toujours la même); pendant qu'il attend, chaque cœur prépare aussi le bit suivant d'après son propre pari. Le codeur essaie ses réglages pendant la décompression, se chronomètre et garde le plus rapide.", #PB_UTF8)
      WriteStringN(f, "Les aides de préparation (bêta 9.4, décompression, à partir de 12 cœurs): deux cœurs ne partagent plus les bits; dès qu'une couleur est décodée ils font pour la suivante la recherche des places, la 2e vue, les filtres et les moindres carrés, pendant que le cœur principal fait le reste de la préparation. «sans mesure»: la décompression comme en usage normal (rien n'est mesuré: ces essais manquent dans les tableaux de détail); ce sont ces essais-là qui disent le vrai gain.", #PB_UTF8)
      WriteStringN(f, "La préparation en deux temps (bêta 9.5, décompression): pendant que le cœur principal attend les autres au début d'une couleur, il fait les mises à jour de la couleur d'avant, puis d'avance, pour la couleur suivante, tout ce qui ne dépend pas de la couleur en cours (voisins, prédicteurs du plan, ceux du plan de la 2e vue, erreurs moyennes, poids du prédicteur pondéré); après le décodage il ne reste que la part qui dépend de la couleur décodée. ", #PB_UTF8)
      WriteStringN(f, "Les aides d'avance (bêta 9.6, décompression): les deux aides font tout leur travail pendant les bits, avant que le cœur principal en ait besoin. Filtres et moindres carrés: toute la part qui ne dépend pas de la couleur en cours (le cœur principal ajoute les termes de la couleur décodée). Recherche des places: les écarts de toutes les places sans le seul terme encore inconnu (le cœur principal l'ajoute et range les 8 meilleures). Le cœur principal n'attend plus une aide; les aides gardent leur cœur plus longtemps quand elles n'ont rien à faire. «comme la 9.5», «comme la 9.4», «comme la 9.2»: essais de comparaison, les nouveautés d'après coupées.", #PB_UTF8)
      WriteStringN(f, "Préchargement: oui = après chaque étape, chaque cœur précharge ce que l'étape suivante lira; non = sans.", #PB_UTF8)
      WriteStringN(f, "Grandes pages: oui = la mémoire de travail du codeur en pages de 2 Mo de Windows (bêta 8.6); non = pages ordinaires de 4 Ko (essai de comparaison: «Auto» garde les grandes pages); refusé = demandées mais Windows ne les a pas données.", #PB_UTF8)
      WriteStringN(f, "Grandes pages de Windows: " + TexteGrandesPages(), #PB_UTF8)
      WriteStringN(f, "Préparation d'avance (bêta 8.8): oui = à la compression, le dernier cœur de la réserve prépare les couleurs suivantes pendant que les autres codent (il compte dans le nombre de cœurs); non = comme la bêta 8.7 (essai de comparaison: «Auto» garde la préparation d'avance).", #PB_UTF8)
      WriteStringN(f, "Entrées d'avance (bêta 8.9): oui = à chaque bit, les cœurs remettent à après leurs sommes les mises à jour qui ne pressent pas, et à la compression ils préparent tout de suite les entrées du bit suivant; la part des bits du cœur principal passe à un autre cœur; non = comme la bêta 8.8 (essai de comparaison).", #PB_UTF8)
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "essai | cœurs | part du principal | placement | poids par groupe | moindres carrés | relecture | préchargement | grandes pages | préparation d'avance | entrées d'avance | temps | gain | taille | même fichier", #PB_UTF8)
      For i = 0 To nb - 1
        ligne = Str(i + 1) + " | " + Str(cfgT(i)) + " | "
        If cfgT(i) >= 2 : ligne + Str(cfgP(i)) : Else : ligne + "-" : EndIf
        If cfgL(i) = 2 : ligne + " | serré" : ElseIf cfgL(i) : ligne + " | oui" : Else : ligne + " | non" : EndIf
        If cfgT(i) >= 2
          If cfgY(i) : ligne + " | oui" : Else : ligne + " | non" : EndIf
          If cfgA(i) : ligne + " | 2" : Else : ligne + " | 1" : EndIf
        Else
          ligne + " | - | 1"
        EndIf
        If cfgR(i) = 2 And cfgM(i) And cfgW(i) = $2A1000000000 : ligne + " | seule, sans mesure, comme la 9.2" : ElseIf cfgR(i) = 2 And cfgM(i) And cfgW(i) = $280000000000 : ligne + " | seule, sans mesure, comme la 9.4" : ElseIf cfgR(i) = 2 And cfgM(i) And cfgW(i) : ligne + " | seule, sans mesure, comme la 9.5" : ElseIf cfgR(i) = 2 And cfgM(i) : ligne + " | seule, sans mesure" : ElseIf cfgR(i) = 2 And cfgW(i) = $2A1000000000 : ligne + " | seule, comme la 9.2" : ElseIf cfgR(i) = 2 And cfgW(i) = $280000000000 : ligne + " | seule, comme la 9.4" : ElseIf cfgR(i) = 2 And cfgW(i) : ligne + " | seule, comme la 9.5" : ElseIf cfgR(i) = 2 And cfgD(i) = 0 : ligne + " | seule, comme la 8.9" : ElseIf cfgR(i) = 2 And cfgC(i) = 0 : ligne + " | seule, sans les deux cas" : ElseIf cfgR(i) = 2 : ligne + " | seule" : ElseIf cfgR(i) : ligne + " | oui" : Else : ligne + " | non" : EndIf   ; (bêta 8.10)
        If cfgT(i) < 2 : ligne + " | -" : ElseIf cfgF(i) : ligne + " | oui" : Else : ligne + " | non" : EndIf
        If cfgG(i) = 0 : ligne + " | non | " : ElseIf gs(i) : ligne + " | oui | " : Else : ligne + " | refusé | " : EndIf   ; (bêta 8.6)
        If cfgT(i) < 2 : ligne + "- | " : ElseIf cfgV(i) And m(i, 140) : ligne + "oui | " : Else : ligne + "non | " : EndIf   ; (bêta 8.8) ce que le codeur a vraiment fait
        If cfgT(i) < 2 : ligne + "- | " : ElseIf cfgE(i) And m(i, 147) : ligne + "oui | " : Else : ligne + "non | " : EndIf   ; (bêta 8.9)
        ligne + ReplaceString(StrF(temps(i) / 1000.0, 1), ".", ",") + " s | " + ReplaceString(StrF(temps(0) * 1.0 / temps(i), 2), ".", ",") + " | " + Nombre(tailles(i)) + " | "
        If memes(i) : ligne + "oui" : ElseIf cfgR(i) And relOK(i) = 0 : ligne + "NON (relecture)" : Else : ligne + "NON" : EndIf
        WriteStringN(f, ligne, #PB_UTF8)
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Le cœur principal, en part de son temps:", #PB_UTF8)
      WriteStringN(f, "essai | attente des autres | sa part des bits | préparation des couleurs | dont attente des moindres carrés | calcul du bit avant l'envoi | après l'envoi (2e couche, APM) | autre", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0
          ligne = Str(i + 1) + " | " + Pourcent(m(i, 1), m0) + " | " + Pourcent(m(i, 6), m0) + " | " + Pourcent(m(i, 8), m0) + " | " + Pourcent(m(i, 11), m0) + " | " + Pourcent(m(i, 9), m0) + " | " + Pourcent(m(i, 10), m0) + " | " + Pourcent(m0 - m(i, 1) - m(i, 6) - m(i, 8) - m(i, 9) - m(i, 10), m0)
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Les autres fils, en part du temps:", #PB_UTF8)
      WriteStringN(f, "essai | travail moyen des autres cœurs | travail du plus chargé | fil des moindres carrés | 2e fil des moindres carrés | étapes faites seul | étapes | couleurs", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0
          ligne = Str(i + 1) + " | " + Pourcent(m(i, 4) / m(i, 5), m0) + " | " + Pourcent(m(i, 12), m0) + " | " + Pourcent(m(i, 14), m0) + " | " + Pourcent(m(i, 15), m0) + " | " + Pourcent(m(i, 3), m(i, 2)) + " | " + Str(m(i, 2)) + " | " + Str(m(i, 7))
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Bit par bit, en microsecondes par étape (phase partagée: de l'envoi par le cœur principal jusqu'à ce que tous aient fini; le plus lent: le travail du plus lent des autres cœurs; le principal seul: ce qu'il fait seul ensuite, jusqu'à l'envoi suivant):", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0 And m(i, 44) > 0
          WriteStringN(f, "essai " + Str(i + 1) + " | début de couleur | bit 6 | bit 5 | bit 4 | bit 3 | bit 2 | bit 1 | bit 0 | fin de couleur", #PB_UTF8)
          For k = 0 To 2
            Select k
              Case 0 : ligne = "  phase partagée"
              Case 1 : ligne = "  le plus lent"
              Default : ligne = "  le principal seul"
            EndSelect
            For j = 0 To 8
              If m(i, 43 + j) > 0
                Select k
                  Case 0 : v = m(i, 16 + j)
                  Case 1 : v = m(i, 34 + j)
                  Default : v = m(i, 25 + j)
                EndSelect
                ligne + " | " + ReplaceString(StrF(v * 1000.0 * temps(i) / m0 / m(i, 43 + j), 2), ".", ",")
              Else
                ligne + " | -"
              EndIf
            Next
            WriteStringN(f, ligne, #PB_UTF8)
          Next
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      ; (bêta 4.4) l'échange entre cœurs : quand chacun prend l'étape (depuis l'envoi), et quand le principal voit la fin
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Échange entre cœurs, en microsecondes par étape (prise: du moment où le cœur principal envoie l'étape jusqu'à ce qu'un autre cœur la prenne; le dernier: celui qui finit le dernier; retard de fin: de la fin du dernier jusqu'à ce que le principal la voie):", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0 And m(i, 44) > 0
          WriteStringN(f, "essai " + Str(i + 1) + " | début de couleur | bit 6 | bit 5 | bit 4 | bit 3 | bit 2 | bit 1 | bit 0", #PB_UTF8)
          For k = 0 To 3
            Select k
              Case 0 : ligne = "  prise par le dernier"
              Case 1 : ligne = "  retard de fin"
              Case 2 : ligne = "  prise la plus tardive"
              Default : ligne = "  prise moyenne"
            EndSelect
            For j = 0 To 7
              If m(i, 43 + j) > 0
                v = m(i, 52 + 9 * k + j)
                If k = 3 : v = v / m(i, 5) : EndIf
                ligne + " | " + ReplaceString(StrF(v * 1000.0 * temps(i) / m0 / m(i, 43 + j), 2), ".", ",")
              Else
                ligne + " | -"
              EndIf
            Next
            WriteStringN(f, ligne, #PB_UTF8)
          Next
          ne = 0
          For j = 0 To 7 : ne + m(i, 43 + j) : Next
          If ne > 0
            ligne = "  prise moyenne de chaque cœur, dans l'ordre des places:"
            For u = 0 To m(i, 5) - 1
              If u < 16 : ligne + " " + ReplaceString(StrF(m(i, 88 + u) * 1000.0 * temps(i) / m0 / ne, 2), ".", ",") : EndIf
            Next
            WriteStringN(f, ligne, #PB_UTF8)
          EndIf
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      ; (bêta 8.5) trois tableaux de plus : la préparation de chaque couleur, l'attente du cœur principal, le travail des autres cœurs
      WriteStringN(f, "Préparation de chaque couleur par le cœur principal, pendant que les autres cœurs attendent, en microsecondes par couleur:", #PB_UTF8)
      WriteStringN(f, "essai | début du pixel | voisins | prédicteurs du plan | entre couleurs | recherche des places | 2e vue | filtres et moindres carrés | bornage | erreurs moyennes (avec la préparation d'avance: prise de la couleur préparée) | qL et direction | contextes | en-tête pour les autres | rangement | heurts | mises à jour de la couleur | fin du pixel | pixels égaux | total", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0 And m(i, 7) > 0 And m(i, 44) > 0
          ligne = Str(i + 1) : tot = 0
          For j = 0 To 16
            tot + m(i, 104 + j)
            ligne + " | " + ReplaceString(StrF(m(i, 104 + j) * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          Next
          ligne + " | " + ReplaceString(StrF(tot * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Attente du cœur principal pendant que les autres travaillent, en microsecondes par étape:", #PB_UTF8)
      WriteStringN(f, "essai | début de couleur | bit 6 | bit 5 | bit 4 | bit 3 | bit 2 | bit 1 | bit 0", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0 And m(i, 44) > 0
          ligne = Str(i + 1)
          For j = 0 To 7
            If m(i, 43 + j) > 0
              ligne + " | " + ReplaceString(StrF(m(i, 121 + j) * 1000.0 * temps(i) / m0 / m(i, 43 + j), 2), ".", ",")
            Else
              ligne + " | -"
            EndIf
          Next
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Travail des autres cœurs, en microsecondes par couleur (la moyenne des cœurs, puis le plus chargé):", #PB_UTF8)
      WriteStringN(f, "essai | mise à jour des poids | histogrammes et paquets | contextes | entrées des histogrammes | les 17 sommes | total | le plus chargé: mise à jour des poids | histogrammes et paquets | contextes | entrées des histogrammes | les 17 sommes | total", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 5) > 0 And m0 > 0 And m(i, 7) > 0 And m(i, 44) > 0
          ligne = Str(i + 1) : tot = 0
          For j = 0 To 4
            tot + m(i, 130 + j)
            ligne + " | " + ReplaceString(StrF(m(i, 130 + j) * 1000.0 * temps(i) / m0 / m(i, 7) / m(i, 5), 2), ".", ",")
          Next
          ligne + " | " + ReplaceString(StrF(tot * 1000.0 * temps(i) / m0 / m(i, 7) / m(i, 5), 2), ".", ",")
          tot = 0
          For j = 0 To 4
            tot + m(i, 135 + j)
            ligne + " | " + ReplaceString(StrF(m(i, 135 + j) * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          Next
          ligne + " | " + ReplaceString(StrF(tot * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      ; (bêta 8.8) la préparation d'avance : le cœur qui prépare, et l'attente du cœur principal
      WriteStringN(f, "Préparation d'avance (compression), en microsecondes par couleur (travail: ce que le cœur de préparation calcule pour une couleur; attente d'une place: il est en avance et attend que le cœur principal ait pris des couleurs; attente du principal: le cœur principal attend une couleur pas encore prête, doit rester près de 0):", #PB_UTF8)
      WriteStringN(f, "essai | couleurs préparées | travail | dont attente des moindres carrés | attente d'une place | attente du principal", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If m(i, 140) And m0 > 0 And m(i, 7) > 0
          ligne = Str(i + 1) + " | " + Str(m(i, 145))
          For j = 141 To 144
            ligne + " | " + ReplaceString(StrF(m(i, j) * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          Next
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      WriteStringN(f, "Détail du cœur principal (bêta 9.1), en microsecondes par couleur. Après les sommes des autres cœurs, pour les 8 bits de la couleur: 2e couche | APM | décodage (ou codage) et petites mises à jour | erreurs des 17 mélangeurs et envoi de l'étape (décompression seulement). Dans la section «erreurs moyennes» de la préparation: les moyennes | le prédicteur pondéré:", #PB_UTF8)
      WriteStringN(f, "essai | 2e couche | APM | décodage | erreurs et envoi | moyennes | prédicteur pondéré", #PB_UTF8)
      For i = 0 To nb - 1
        m0 = m(i, 0)
        If cfgT(i) >= 2 And m0 > 0 And m(i, 7) > 0
          ligne = Str(i + 1)
          For j = 151 To 155
            ligne + " | " + ReplaceString(StrF(m(i, j) * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          Next
          ligne + " | " + ReplaceString(StrF((m(i, 156) - m(i, 155)) * 1000.0 * temps(i) / m0 / m(i, 7), 2), ".", ",")
          WriteStringN(f, ligne, #PB_UTF8)
        EndIf
      Next
      WriteStringN(f, "", #PB_UTF8)
      texte = "Le plus rapide (gardé pour «Auto»): essai " + Str(best + 1) + " (" + TexteReglage(cfgT(best), cfgP(best), cfgL(best), cfgY(best), cfgA(best), 0, cfgF(best), cfgG(best)) + "), " + ReplaceString(StrF(temps(0) * 1.0 / temps(best), 2), ".", ",") + " fois plus vite qu'avec 1 cœur."
      WriteStringN(f, texte, #PB_UTF8)
      If bestR >= 0
        texte = "Avec la relecture en même temps («Vérifier»), le plus rapide: essai " + Str(bestR + 1) + " (" + TexteReglage(cfgT(bestR), cfgP(bestR), cfgL(bestR), cfgY(bestR), cfgA(bestR), 1, cfgF(bestR), cfgG(bestR)) + "), " + ReplaceString(StrF(temps(bestR) / 1000.0, 1), ".", ",") + " s pour les deux."
        WriteStringN(f, texte, #PB_UTF8)
      EndIf
      For i = 0 To nb - 1               ; (bêta 8.10) les essais de décompression seule
        If cfgR(i) = 2
          ligne = "Décompression seule: essai " + Str(i + 1) + " (" + Str(cfgT(i)) + " cœurs"
          If cfgD(i) = 0 : ligne + ", comme la 8.9" : ElseIf cfgC(i) = 0 : ligne + ", sans les deux cas" : EndIf
          If cfgW(i) = $2A1000000000 : ligne + ", comme la bêta 9.2: sans rien de ce que les bêtas 9.3 à 9.6 ont ajouté" : ElseIf cfgW(i) = $280000000000 : ligne + ", comme la bêta 9.4: sans la préparation en deux temps ni les aides d'avance" : ElseIf cfgW(i) : ligne + ", comme la bêta 9.5: sans les aides d'avance" : EndIf   ; (bêta 9.6)
          If cfgM(i) : ligne + ", sans mesure: comme en usage normal" : EndIf
          ligne + "), " + ReplaceString(StrF(temps(i) / 1000.0, 1), ".", ",") + " s"
          If m(i, 148) And m(i, 7) > 0 And m(i, 5) > 0   ; (bêta 9.1) combien d'étapes de bit, sur 8, ont eu leurs entrées prêtes pour les deux cas
            ligne + ", entrées des deux cas: " + ReplaceString(StrF(m(i, 149) * 1.0 / m(i, 7) / m(i, 5), 1), ".", ",") + " étapes sur 8 par couleur"
            If m(i, 150) : ligne + " (" + Str(m(i, 150)) + " refusées: à me signaler)" : EndIf
          EndIf
          If m(i, 157) And m(i, 7) > 0 And m(i, 5) > 0   ; (bêta 9.3) ce que le pari et l'avance locale ont fait, et ce que le codeur a gardé
            tot = m(i, 160) + m(i, 161) + m(i, 162) + m(i, 163)
            If tot < 1 : tot = 1 : EndIf
            ligne + "; pari: " + ReplaceString(StrF(m(i, 158) * 1.0 / m(i, 7), 1), ".", ",") + " étapes sur 8 par couleur"
            If m(i, 158) > 0 : ligne + " (" + ReplaceString(StrF(m(i, 159) * 100.0 / m(i, 158), 1), ".", ",") + "% perdus)" : EndIf
            ligne + ", en service " + Str(Int((m(i, 161) + m(i, 162) + m(i, 163)) * 100.0 / tot)) + "% du temps"
            If m(i, 164) = 0 : ligne + ", réglage gardé à la fin: sans" : ElseIf m(i, 164) = 1 : ligne + ", réglage gardé à la fin: prudent" : ElseIf m(i, 164) = 2 : ligne + ", réglage gardé à la fin: moyen" : Else : ligne + ", réglage gardé à la fin: hardi" : EndIf
            ligne + "; avance locale: en service " + Str(Int(m(i, 165) * 100.0 / tot)) + "% du temps"
            If m(i, 166) : ligne + ", gardée à la fin" : Else : ligne + ", pas gardée à la fin" : EndIf
            If m(i, 149) > 0 : ligne + ", a servi " + ReplaceString(StrF(m(i, 149) * 1.0 / m(i, 7) / m(i, 5), 1), ".", ",") + " étapes sur 8 par couleur et par cœur" : EndIf
          EndIf
          If m(i, 167) > 0 And m(i, 7) > 0   ; (bêta 9.4) les aides de préparation
            tot = m(i, 160) + m(i, 161) + m(i, 162) + m(i, 163)
            If tot < 1 : tot = 1 : EndIf
            ligne + "; aides de préparation: en service " + Str(Int(m(i, 174) * 100.0 / tot)) + "% du temps"
            If m(i, 175) : ligne + ", gardées à la fin" : Else : ligne + ", pas gardées à la fin" : EndIf
            ligne + ", " + Str(Int(m(i, 170) * 100.0 / m(i, 7))) + "% des couleurs préparées avec elles"
            If m(i, 0) > 0 : ligne + ", le cœur principal les a attendues " + ReplaceString(StrF(m(i, 171) * 1000.0 * temps(i) / m(i, 0) / m(i, 7), 2), ".", ",") + " microseconde par couleur" : EndIf
          EndIf
          If m(i, 167) > 0 And m(i, 0) > 0 And m(i, 7) > 0   ; (bêta 9.5) l'attente des aides, par sorte de travail
            ligne + " (places " + ReplaceString(StrF(m(i, 197) * 1000.0 * temps(i) / m(i, 0) / m(i, 7), 2), ".", ",") + ", 2e vue " + ReplaceString(StrF(m(i, 198) * 1000.0 * temps(i) / m(i, 0) / m(i, 7), 2), ".", ",") + ", filtres et moindres carrés " + ReplaceString(StrF(m(i, 199) * 1000.0 * temps(i) / m(i, 0) / m(i, 7), 2), ".", ",") + ")"
          EndIf
          If m(i, 192) > 0 And m(i, 7) > 0   ; (bêta 9.5) la préparation en deux temps
            ligne + "; préparation en deux temps: " + Str(Int(m(i, 194) * 100.0 / m(i, 7))) + "% des couleurs avec leur part d'avance, " + Str(Int(m(i, 195) * 100.0 / m(i, 7))) + "% avec leurs erreurs moyennes"
            If m(i, 0) > 0 : ligne + ", le cœur principal y passe " + ReplaceString(StrF(m(i, 196) * 1000.0 * temps(i) / m(i, 0) / m(i, 7), 2), ".", ",") + " microseconde par couleur de son attente (mises à jour comprises)" : EndIf
          EndIf
          If m(i, 200) > 0 And m(i, 167) > 0 And m(i, 7) > 0   ; (bêta 9.6) les aides d'avance
            ligne + "; aides d'avance: " + Str(Int(m(i, 201) * 100.0 / m(i, 7))) + "% des couleurs avec leurs filtres faits d'avance, " + Str(Int(m(i, 202) * NC * 100.0 / m(i, 7))) + "% des pixels avec leurs places faites d'avance"
          EndIf
          If memes(i) = 0 : ligne + " (ERREUR: l'image relue n'est pas la bonne)" : EndIf
          WriteStringN(f, ligne, #PB_UTF8)
          If m(i, 0) > 0 And m(i, 7) > 0   ; (bêta 9.4) les temps que le codeur a mesurés lui-même pendant ses essais (tranches de 64 couleurs entrelacées : la comparaison la plus propre)
            ligne = ""
            If m(i, 184) > 0 And m(i, 185) > 0 And m(i, 186) > 0 And m(i, 187) > 0
              ligne + " pari: sans " + ReplaceString(StrF(m(i, 176) * 1000.0 * temps(i) / m(i, 0) / (m(i, 184) * 64.0), 2), ".", ",") + ", prudent " + ReplaceString(StrF(m(i, 177) * 1000.0 * temps(i) / m(i, 0) / (m(i, 185) * 64.0), 2), ".", ",")
              ligne + ", moyen " + ReplaceString(StrF(m(i, 178) * 1000.0 * temps(i) / m(i, 0) / (m(i, 186) * 64.0), 2), ".", ",") + ", hardi " + ReplaceString(StrF(m(i, 179) * 1000.0 * temps(i) / m(i, 0) / (m(i, 187) * 64.0), 2), ".", ",") + ";"
            EndIf
            If m(i, 188) > 0 And m(i, 189) > 0
              ligne + " avance locale: sans " + ReplaceString(StrF(m(i, 180) * 1000.0 * temps(i) / m(i, 0) / (m(i, 188) * 64.0), 2), ".", ",") + ", avec " + ReplaceString(StrF(m(i, 181) * 1000.0 * temps(i) / m(i, 0) / (m(i, 189) * 64.0), 2), ".", ",") + ";"
            EndIf
            If m(i, 190) > 0 And m(i, 191) > 0
              ligne + " aides de préparation: sans " + ReplaceString(StrF(m(i, 182) * 1000.0 * temps(i) / m(i, 0) / (m(i, 190) * 64.0), 2), ".", ",") + ", avec " + ReplaceString(StrF(m(i, 183) * 1000.0 * temps(i) / m(i, 0) / (m(i, 191) * 64.0), 2), ".", ",") + ";"
            EndIf
            If ligne <> "" : WriteStringN(f, "  essai " + Str(i + 1) + ", temps mesurés par le codeur pendant ses essais de réglage, en microsecondes par couleur:" + ligne, #PB_UTF8) : EndIf
          EndIf
        EndIf
      Next
      iA = -1 : iB = -1 : iC = -1 : iD = -1   ; (bêta 9.3 à 9.5) le vrai gain : les essais sans mesure
      For i = 0 To nb - 1
        If cfgR(i) = 2 And cfgM(i) And cfgW(i) = 0 : iA = i : EndIf
        If cfgR(i) = 2 And cfgM(i) And cfgW(i) = $2A1000000000 : iB = i : EndIf
        If cfgR(i) = 2 And cfgM(i) And cfgW(i) = $280000000000 : iC = i : EndIf
        If cfgR(i) = 2 And cfgM(i) And cfgW(i) = $200000000000 : iD = i : EndIf
      Next
      If iA >= 0 And iB >= 0 And iC >= 0 And iD >= 0
        If temps(iA) > 0 And temps(iB) > 0 And temps(iC) > 0 And temps(iD) > 0
          WriteStringN(f, "Décompression comme en usage normal (" + Str(cfgT(iA)) + " cœurs, sans mesure): " + ReplaceString(StrF(temps(iA) / 1000.0, 1), ".", ",") + " s avec tout (bêta 9.8); " + ReplaceString(StrF(temps(iD) / 1000.0, 1), ".", ",") + " s comme la bêta 9.5; " + ReplaceString(StrF(temps(iC) / 1000.0, 1), ".", ",") + " s comme la bêta 9.4; " + ReplaceString(StrF(temps(iB) / 1000.0, 1), ".", ",") + " s comme la bêta 9.2.", #PB_UTF8)
          WriteStringN(f, "Temps gagné par les aides d'avance: " + ReplaceString(StrF((temps(iD) - temps(iA)) * 100.0 / temps(iD), 1), ".", ",") + "%; par la préparation en deux temps: " + ReplaceString(StrF((temps(iC) - temps(iD)) * 100.0 / temps(iC), 1), ".", ",") + "%; par le pari, l'avance locale et les aides (bêtas 9.3 et 9.4): " + ReplaceString(StrF((temps(iB) - temps(iC)) * 100.0 / temps(iB), 1), ".", ",") + "%; en tout: " + ReplaceString(StrF((temps(iB) - temps(iA)) * 100.0 / temps(iB), 1), ".", ",") + "% (un nombre négatif: du temps perdu).", #PB_UTF8)
        EndIf
      EndIf
      CloseFile(f)
    Else
      Travail\fichierRapport = ""
    EndIf
    Travail\bancCoeurs = cfgT(best)
    Travail\bancTexte = TexteReglage(cfgT(best), cfgP(best), cfgL(best), cfgY(best), cfgA(best), 0, cfgF(best), cfgG(best))
    If memes(best) And Travail\resultat = #Bon
      CoeursAuto = cfgT(best)
      If cfgT(best) >= 2 : PartAuto = cfgP(best) : Else : PartAuto = -1 : EndIf
      PlacementAuto = cfgL(best) : LayAuto = cfgY(best) : Aide2Auto = cfgA(best) : PrefAuto = cfgF(best)
      If bestR >= 0 : PrefDeux = cfgF(bestR) : EndIf
      If OuvrirReglages()                 ; (bêta 4.6.1) sans effacer les autres réglages
        PreferenceGroup("Coeurs")
        WritePreferenceInteger("Auto", CoeursAuto)
        WritePreferenceInteger("Part", PartAuto)
        WritePreferenceInteger("Placement", PlacementAuto)
        WritePreferenceInteger("PoidsParGroupe", LayAuto)
        WritePreferenceInteger("DeuxFilsAide", Aide2Auto)
        WritePreferenceInteger("Prechargement", PrefAuto)
        WritePreferenceInteger("PrechargementDeux", PrefDeux)
        ClosePreferences()
      EndIf
    EndIf
    ok = #True
    For i = 0 To nb - 1
      If memes(i) = 0 : ok = #False : EndIf
    Next
    Travail\message = ""
    If ok = #False : Travail\message = "ATTENTION: un fichier différent selon le réglage (à me signaler)." : EndIf
    If Travail\resultat <> #Bon
      If Travail\message <> "" : Travail\message + #LF$ : EndIf
      Travail\message + "Test interrompu (" + TexteErreur(Travail\resultat) + "): seuls les essais finis sont dans le rapport."
    EndIf
    Travail\tailleFichier = temps(best) : Travail\tailleQ = temps(0)
  EndIf
  PostEvent(#Ev_Fini)
EndProcedure

Procedure LancerBanc()
  Protected W, H, n.q, *rgba, i.q, opaque = #True, *p, *q
  If ImageSource = 0
    MessageRequester(#NomLogiciel, "Ouvre d'abord une image (une photo ou un jeu de préférence): le test en compresse un morceau.", #PB_MessageRequester_Info)
    ProcedureReturn
  EndIf
  If MessageRequester(#NomLogiciel, "Le test compresse un morceau de 512 × 512 au centre de l'image avec 9 réglages (1 cœur, puis de 6 à 14 cœurs, dont 3 avec la relecture en même temps comme avec «Vérifier»), et mesure le temps de chaque essai (5 à 7 minutes en tout). Le rapport est écrit dans un fichier texte à côté de l'image. Lancer le test?", #PB_MessageRequester_YesNo) <> #PB_MessageRequester_Yes
    ProcedureReturn
  EndIf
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
  If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
  If opaque
    *p = *rgba : *q = *rgba
    For i = 0 To n - 1
      PokeA(*q, PeekA(*p)) : PokeA(*q + 1, PeekA(*p + 1)) : PokeA(*q + 2, PeekA(*p + 2))
      *p + 4 : *q + 3
    Next
    Travail\NC = 3
  Else
    Travail\NC = 4
  EndIf
  Travail\type = 3 : Travail\W = W : Travail\H = H : Travail\pixels = *rgba : Travail\codeur = #CodeurMaximum
  Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\bancEtape = 0 : Travail\bancNb = 0 : Travail\message = "" : Travail\fichierRapport = "" : Travail\bancTexte = ""
  Travail\debut = ElapsedMilliseconds() : Travail\debutEtape = Travail\debut
  SetGadgetText(#G_Resultat, "")
  Occupe(#True)
  FilTravail = CreateThread(@FilBanc(), 0)
  If FilTravail = 0
    Occupe(#False) : MessageRequester(#NomLogiciel, "Impossible de lancer le travail.", #PB_MessageRequester_Error)
  EndIf
EndProcedure

; ---------------------------------------------------------------- la fenêtre

Procedure.s TexteErreur(code)
  Select code
    Case #ErrCodeur : ProcedureReturn "le codeur a échoué (fichier abîmé, ou pas assez de mémoire de travail)"
    Case #ErrArret : ProcedureReturn "arrêté"
    Case #ErrMemoire : ProcedureReturn "pas assez de mémoire"
    Case #ErrFichier : ProcedureReturn "impossible d'écrire ou de lire le fichier"
    Case #ErrVerif : ProcedureReturn "la vérification a échoué: la relecture ne redonne pas l'image (merci de garder l'image et de le signaler)"
    Case #ErrEmpreinte : ProcedureReturn "l'image refaite n'a pas la bonne empreinte (fichier abîmé ou erreur du décodeur)"
    Case #ErrFormat : ProcedureReturn "ce n'est pas un fichier .pbsic que cette version sait lire"
    Case #ErrCompte : ProcedureReturn "ce fichier du Quatuor a été fait par un programme qui compte autrement les nombres à virgule (sa 4e voix): il ne peut pas être relu ici"
  EndSelect
  ProcedureReturn "erreur " + Str(code)
EndProcedure

; Le réglage «Cœurs» : le nombre de fils voulus pour CHAQUE codeur maximum (Auto : CoeursAuto), limité pour que les
; enMeme codeurs qui tournent en même temps (chacun avec son fil d'aide) ne dépassent pas les processeurs logiques
Procedure CoeursChoisis(enMeme, deuxCompressions = 0)   ; (bêta 8.9) deuxCompressions : les codages en même temps sont deux compressions (pas de relecture)
  Protected t.s = GetGadgetText(#G_Coeurs), n, lim, c
  If enMeme < 1 : enMeme = 1 : EndIf
  UnSeulAide = Bool(enMeme >= 2) : DeuxAides = 0
  If GetGadgetState(#G_Coeurs) <= 0
    n = CoeursAuto
    If enMeme >= 2
      ; (bêta 4.4) plusieurs codeurs maximum en même temps : chacun sa part des cœurs physiques, moins un pour son fil
      ; d'aide (16 cœurs, 2 codeurs : 7 + 1 fil d'aide = 8 places, un bloc de 8 cœurs chacun)
      c = NbCoeursPhysiques
      If c < 2 : c = NbLogiques / 2 : EndIf
      n = c / enMeme - 1
      ; (bêta 8.9) deux compressions à la fois, sans relecture : 6 + 2 fils des moindres carrés. Depuis la préparation
      ; d'avance, un seul fil des moindres carrés (28 µs par couleur à lui seul, 15 à deux) freinait le codage.
      If deuxCompressions And enMeme = 2 And c / enMeme >= 8 : DeuxAides = 1 : n = c / enMeme - 2 : EndIf
      If n > CoeursAuto : n = CoeursAuto : EndIf
    EndIf
  Else
    n = Val(t)
  EndIf
  If n > #CoeursMax : n = #CoeursMax : EndIf
  lim = NbLogiques / enMeme - 1
  If n > lim : n = lim : EndIf
  If n < 1 : n = 1 : EndIf
  ProcedureReturn n
EndProcedure

Procedure.s TexteCoeurs(n)
  If n > 1
    ProcedureReturn Str(n) + " cœurs"
  EndIf
  ProcedureReturn "1 cœur"
EndProcedure

; ---------------------------------------------------------------- (bêta 4.6) mémoire automatique du codeur maximum
; Code mémoire m (0 à #MemMax) : la table des contextes du codeur 13 peut monter à 2^(22 + m) cases de 64 octets
; (m = 0 : 256 Mo ; m = 2 : 1 Go, l'ancienne «grande mémoire»). Elle suit la taille de l'image : environ 1 Go pour
; 2 millions de pixels (le quart de ce que calcule le codeur : au-delà, presque rien de gagné), au plus 4 Go, dans la
; limite de 80 % de la mémoire libre du PC pour enMeme codeurs à la fois.
#MemMax = 7      ; (bêta 4.6.1) jusqu'au niveau 8 (2^29 cases, 32 Go)
#MemListe = 7    ; (bêta 4.6.1) le test des niveaux essaie jusqu'au niveau 8
#MemDecal = -1   ; (bêta 4.6.1) ≈ 4 Ko par pixel. Sacred, Extrême (David) : 1 Go 3 108 086 ; 4 Go 3 107 243 ; 8 Go
                 ; 3 107 192 ; 16 Go 3 107 194 ; un morceau 384 × 384 de photo ne gagne plus rien au-delà de 512 Mo

Procedure.q TailleCodeurMax(W, H, NC, m)
  Protected b.ICAppel
  b\b[2] = W : b\b[3] = H : b\b[4] = NC | (m << 32)
  ProcedureReturn AppelCodeur(#CodeurMaximum, 0, @b)
EndProcedure

Procedure CodeMemoire(W, H, NC, enMeme)
  Protected m, utile, nb, t.q, libre.q, voulu.q = W * H * NC * 8
  nb = 0
  While nb < 40 And (1 << nb) < voulu : nb + 1 : Wend          ; comme iclog2 du codeur
  utile = nb - 22 - #MemDecal
  If utile < 0 : utile = 0 : EndIf
  If utile > #MemMax : utile = #MemMax : EndIf
  If enMeme < 1 : enMeme = 1 : EndIf
  libre = MemoryStatus(#PB_System_FreePhysical)
  For m = utile To 1 Step -1
    t = TailleCodeurMax(W, H, NC, m)
    If t > 0 And t * enMeme <= libre / 2      ; (bêta 4.6.1) la moitié de la mémoire libre
      ProcedureReturn m
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; Combien de codeurs maximum tourneront en même temps avec les choix de la fenêtre (comme dans LancerCompression)
Procedure EnMemeFenetre()
  Protected qualite = Bool((GetGadgetState(#G_PM1) Or GetGadgetState(#G_PM2) Or GetGadgetState(#G_PM4) Or GetGadgetState(#G_PM8) Or GetGadgetState(#G_PM16) Or GetGadgetState(#G_PM32)) And GetGadgetState(#G_Grille) <> 1 And GetGadgetState(#G_Grille) <> 3), verif = GetGadgetState(#G_Verifier), n   ; (bêta 5.4) « Grille: oui » ; (bêta 5.6) « zones » : comme le sans perte (Auto : compté comme ±N)
  n = (1 + Bool(qualite And GetGadgetState(#G_Degrades))) * (1 + Bool(verif))
  If (GetGadgetState(#G_Maximum) Or GetGadgetState(#G_Extreme) Or GetGadgetState(#G_Reseau)) And qualite = 0 : n = 2 * (1 + Bool(verif)) : EndIf   ; (bêta 8.6) le Maximum seul aussi   ; (bêta 7.0) Réseau aussi : les deux sens
  If GetGadgetState(#G_Extreme) And GetGadgetState(#G_Duo) And qualite : n = n * 2 : EndIf   ; (bêta 4.8) ±N en duo
  ProcedureReturn n
EndProcedure

Procedure.s Go(t.q)
  ProcedureReturn ReplaceString(StrD(t / 1073741824.0, 1), ".", ",") + " Go"
EndProcedure

; (bêta 4.6.1) La taille de la table des contextes pour le code m (niveau m + 1), en clair («256 Mo», «4 Go») ; avec
; m = 0, elle suit la taille de l'image (au plus 256 Mo), comme le calcule le codeur.
Procedure.s TexteTable(W, H, NC, m)
  Protected nb, t.q, voulu.q = W * H * NC * 8
  If m > 0
    nb = 22 + m
  Else
    nb = 0
    While nb < 40 And (1 << nb) < voulu : nb + 1 : Wend
    If nb < 14 : nb = 14 : EndIf
    If nb > 22 : nb = 22 : EndIf
  EndIf
  t = 1 << (nb + 6)
  If t >= 1073741824
    ProcedureReturn Str(t / 1073741824) + " Go"
  EndIf
  ProcedureReturn Str(t / 1048576) + " Mo"
EndProcedure

; Code mémoire pour l'image : Auto (selon la taille et la mémoire libre) ou la taille imposée dans la liste.
; Rend -1 si l'utilisateur renonce (taille imposée plus grande que la mémoire libre).
Procedure MemoireChoisie(W, H, NC, enMeme)
  Protected m, t.q, libre.q, choix = GetGadgetState(#G_GrandeMem)
  If choix <= 0 : ProcedureReturn CodeMemoire(W, H, NC, enMeme) : EndIf
  m = choix - 1
  t = TailleCodeurMax(W, H, NC, m) * enMeme : libre = MemoryStatus(#PB_System_FreePhysical)
  If libre > 0 And t > libre
    If Demander("Le niveau " + Str(m + 1) + " demande " + Go(t) + " de mémoire pour compresser (" + TexteTable(W, H, NC, m) + " par codage), plus que la mémoire libre du PC (" + Go(libre) + "). La compression risque d'échouer ou de ralentir beaucoup. Continuer?", #PB_MessageRequester_YesNo, #PB_MessageRequester_No) <> #PB_MessageRequester_Yes
      ProcedureReturn -1
    EndIf
  EndIf
  ProcedureReturn m
EndProcedure

; (bêta 6.7) Ce qui tournera en même temps pendant une compression, et la mémoire que ça prendra : un seul calcul pour la
; fenêtre (MajMemoire) et pour le lancement (LancerCompression), pour qu'ils disent la même chose. enMeme : nos codages
; (avec « Vérifier », leurs relectures en même temps) ; m : leur code mémoire ; duoSP : Extrême + Duo en sans perte (le
; 2e duo, par colonnes, si la mémoire le permet : au même niveau, sinon un de moins ; tout au plus 70 % de la mémoire
; libre) ; claude : « ClaudeImg2 aussi » possible (le Trio : son maître au même niveau que nos codages, ou un de moins,
; et ClaudeImg2 avec ce qui reste ; sinon ClaudeImg2 seul, comme avant la 6.7) ; libre : la mémoire libre du PC.
Structure PlanMem
  tL.q                ; nos codages habituels (enMeme)
  duoColonnes.i       ; 1 : le 2e duo (par colonnes), au code mémoire mC
  mC.i
  tC.q
  trio.i              ; 1 : le Trio (son maître au code mémoire mT)
  mT.i
  tT.q
  claude.i            ; 1 : ClaudeImg2 (dans le Trio, ou seul), avec des tables de 2^tables cases
  tables.i
  tCI2.q
  total.q             ; tout ensemble
  codages.i           ; nos codages en tout (le 2e duo et le maître du Trio compris)
EndStructure

Procedure PlanMemoire(*p.PlanMem, W, H, NC, enMeme, m, duoSP, claude, libre.q)
  Protected k, t.q
  FillMemory(*p, SizeOf(PlanMem), 0)
  If libre <= 0 : libre = 1099511627776 : EndIf   ; mémoire libre inconnue (1 To) : on essaie le meilleur réglage
  *p\tL = TailleCodeurMax(W, H, NC, m) * enMeme
  If claude
    For k = m To 0 Step -1
      If k < m - 1 : Break : EndIf
      t = TailleCodeurMax(W, H, NC, k)
      If t > 0
        *p\tables = TablesClaudeImg2(W, H, libre - *p\tL - t)
        If *p\tables
          *p\trio = 1 : *p\mT = k : *p\tT = t
          Break
        EndIf
      EndIf
    Next
    If *p\trio = 0 : *p\tables = TablesClaudeImg2(W, H, libre - *p\tL) : EndIf
    If *p\tables
      *p\claude = 1 : *p\tCI2 = ClaudeImg2::Memoire(W, H, *p\tables)
    EndIf
  EndIf
  If duoSP
    For k = m To 0 Step -1
      If k < m - 1 : Break : EndIf
      t = TailleCodeurMax(W, H, NC, k) * enMeme
      If t > 0 And *p\tL + t + *p\tT + *p\tCI2 <= libre / 10 * 7
        *p\duoColonnes = 1 : *p\mC = k : *p\tC = t
        Break
      EndIf
    Next
  EndIf
  *p\total = *p\tL + *p\tC + *p\tT + *p\tCI2
  *p\codages = enMeme * (1 + *p\duoColonnes) + *p\trio
EndProcedure

; Le texte à côté de la liste «Mémoire» : ce que prendra le codeur maximum pour l'image ouverte
Procedure MajMemoire()
  Protected W, H, m, n, mAuto, t.q, iv, duo, texte.s, choix = GetGadgetState(#G_GrandeMem), plan.PlanMem, claude, l4.s, btr.AppelTR
  If ImageSource = 0 Or GetGadgetState(#G_Maximum) = 0
    SetGadgetItemText(#G_GrandeMem, 0, "Auto")
    If choix = 0 : SetGadgetState(#G_GrandeMem, 0) : EndIf
    texte = ""
    If ImageSource And (GetGadgetState(#G_TresRapide) Or (GetGadgetState(#G_Rapide) And GetGadgetState(#G_SansPerte))) And SourceJpeg = 0   ; (bêta 8) « Très rapide » : sa mémoire, son temps ; (bêta 8.2) « Rapide » sans perte aussi
      FillMemory(@btr, SizeOf(AppelTR), 0)
      btr\b[2] = ImageWidth(ImageSource) : btr\b[3] = ImageHeight(ImageSource) : btr\b[4] = 3
      t = ImageTR(0, @btr)
      If t > 0
        If GetGadgetState(#G_Rapide)     ; (bêta 8.2)
          texte = "Rapide (sans perte): le codeur «Très rapide» à son niveau 1"
          If VitesseRapide > 0 : texte + "; temps estimé: ≈ " + Duree(Int(VitesseRapide * ImageWidth(ImageSource) * ImageHeight(ImageSource) / 1000.0)) : EndIf
        Else
          texte = "Très rapide (sans perte)"
          If VitesseTR > 0 : texte + "; temps estimé: ≈ " + Duree(Int(VitesseTR * ImageWidth(ImageSource) * ImageHeight(ImageSource) / 1000.0)) : EndIf
        EndIf
        texte + #LF$ + "Mémoire pour compresser: " + Go(t * 2) + " (avec la relecture en même temps)"
        texte + #LF$ + "Mémoire pour décompresser: " + Go(t)
      EndIf
    EndIf
    SetGadgetText(#G_MemInfo, texte)
    ProcedureReturn
  EndIf
  W = ImageWidth(ImageSource) : H = ImageHeight(ImageSource) : n = EnMemeFenetre()
  mAuto = CodeMemoire(W, H, 3, n)
  SetGadgetItemText(#G_GrandeMem, 0, "Auto (" + Str(mAuto + 1) + ": " + TexteTable(W, H, 3, mAuto) + ")")
  If choix <= 0
    m = mAuto : SetGadgetState(#G_GrandeMem, 0)      ; (pour que le texte affiché de l'élément choisi se mette à jour)
  Else
    m = choix - 1
  EndIf
  t = TailleCodeurMax(W, H, 3, m)
  duo = Bool(GetGadgetState(#G_Extreme) And GetGadgetState(#G_Duo))   ; (bêta 4.7) ; (bêta 4.8) aussi en ±N
  ; (bêta 6.7) le même calcul que le lancement : le 2e duo par colonnes et le Trio (ou ClaudeImg2 seul) comptés
  claude = Bool(GetGadgetState(#G_ClaudeImg2) And GetGadgetState(#G_SansPerte) And W <= 65535 And H <= 65535)
  PlanMemoire(@plan, W, H, 3, n, m, Bool(duo And GetGadgetState(#G_SansPerte)), claude, MemoryStatus(#PB_System_FreePhysical))
  texte = "Niveau " + Str(m + 1) + " (table de " + TexteTable(W, H, 3, m) + ")"
  iv = GetGadgetState(#G_Extreme) + 2 * GetGadgetState(#G_Verifier) + 4 * duo + 8 * GetGadgetState(#G_Reseau)   ; (bêta 5.2) 8 à 15 : réseau
  If GetGadgetState(#G_SansPerte) And VitesseUs(iv) > 0
    texte + "; temps estimé: ≈ " + Duree(Int(VitesseUs(iv) * W * H / 1000.0))
    If plan\claude : texte + " (sans ClaudeImg2)" : EndIf
  EndIf
  texte + #LF$ + "Mémoire pour compresser: " + Go(plan\total)
  If plan\codages > 1 : texte + " (" + Str(plan\codages) + " codages" : ElseIf plan\claude : texte + " (1 codage" : EndIf
  If plan\claude : texte + " + ClaudeImg2" : EndIf
  If plan\codages > 1 Or plan\claude : texte + ")" : EndIf
  texte + #LF$ + "Mémoire pour décompresser: " + Go(t * (1 + duo))
  If duo : texte + " (duo: 2 codages)" : EndIf
  If plan\trio : texte + "; Trio: " + Go(plan\tT + plan\tCI2) : EndIf
  If duo And GetGadgetState(#G_SansPerte)   ; (bêta 6.6) le 2e duo
    If plan\duoColonnes And plan\mC < m
      l4 = "duo par colonnes (niveau " + Str(plan\mC + 1) + ")"
    ElseIf plan\duoColonnes
      l4 = "duo par colonnes"
    Else
      l4 = "pas de duo par colonnes (mémoire)"
    EndIf
  EndIf
  If claude
    If l4 <> "" : l4 + ", " : EndIf
    If plan\trio
      l4 + "Trio (notre codeur et ClaudeImg2)"
    ElseIf plan\claude
      l4 + "ClaudeImg2 seul (mémoire: pas de Trio)"
    Else
      l4 + "pas de ClaudeImg2 (mémoire)"
    EndIf
  EndIf
  If duo = 0 And GetGadgetState(#G_SansPerte) And (GetGadgetState(#G_Maximum) Or GetGadgetState(#G_Extreme) Or GetGadgetState(#G_Reseau))   ; (bêta 7.0) les deux sens de lecture
    If l4 <> "" : l4 = "par lignes et par colonnes, " + l4 : Else : l4 = "par lignes et par colonnes" : EndIf
  EndIf
  If l4 <> "" : texte + #LF$ + "En même temps: " + l4 : EndIf
  SetGadgetText(#G_MemInfo, texte)
EndProcedure

; Avant de compresser une image plus grande que 1920 × 1080 : prévenir (rend #True pour continuer)
Procedure AvertirGrandeImage(W, H, NC, *p.PlanMem)   ; (bêta 6.7) *p : ce qui tournera en même temps
  Protected texte.s, fois.d = W * H / 2073600.0, t.q
  If LotMode : ProcedureReturn #True : EndIf   ; (bêta 9.8) la file d'attente : pas de question, on continue
  texte = "Cette image est très grande: " + Str(W) + " × " + Str(H) + " pixels, soit " + ReplaceString(StrD(fois, 1), ".", ",") + " fois une image de 1920 × 1080." + #LF$ + #LF$
  texte + "La compression prendra environ " + ReplaceString(StrD(fois, 1), ".", ",") + " fois le temps d'une image de 1920 × 1080"
  If Travail\codeur = #CodeurMaximum
    t = TailleCodeurMax(W, H, NC, Travail\grand)
    texte + ", et le programme utilisera environ " + Go(*p\total) + " de mémoire"
    If *p\codages > 1 And *p\claude
      texte + " (" + Str(*p\codages) + " codages et ClaudeImg2 à la fois)"
    ElseIf *p\codages > 1
      texte + " (" + Str(*p\codages) + " codages à la fois)"
    ElseIf *p\claude
      texte + " (notre codeur et ClaudeImg2 à la fois)"
    EndIf
    texte + ". Pour relire le fichier, il faudra environ " + Go(t * (1 + Travail\duo)) + " de mémoire"   ; (bêta 4.7) duo : deux codages
  EndIf
  texte + "." + #LF$ + #LF$ + "Continuer?"
  ProcedureReturn Bool(MessageRequester(#NomLogiciel, texte, #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes)
EndProcedure

; ---------------------------------------------------------------- (bêta 4.6.1) test des niveaux du codeur maximum
; L'image ENTIÈRE avec le codeur Maximum (les réglages de l'échantillon, sans Extrême), une fois par niveau : 1, Auto,
; puis 3 à 8, tant que la mémoire libre le permet. Chaque fichier est relu en même temps (comme avec «Vérifier») pour
; vérifier qu'il redonne l'image. Rien n'est enregistré à part le rapport.
Procedure FilMemoire(rien)
  Protected W = Travail\W, H = Travail\H, NC = Travail\NC, n.q, *copie, *sortie, *relu, i, nb, m, f, mAuto, iAuto, iMin
  Protected flags.q, taille.q, t0.q, libre.q, ligne.s, filR, ensemble
  Protected cr.Candidat
  Protected Dim codes(9)
  Protected Dim tailles.q(9)
  Protected Dim temps.q(9)
  Protected Dim besoins.q(9)
  Protected Dim etat(9)          ; 0 = pas fait, 1 = fait et relu juste, 2 = sauté (mémoire libre), 3 = échec du codage, 4 = relu FAUX
  n = W * H * NC
  *copie = AllocateMemory(n + 64) : *sortie = AllocateMemory(TailleSortie(n)) : *relu = AllocateMemory(n + 64)
  If *copie = 0 Or *sortie = 0 Or *relu = 0
    If *copie : FreeMemory(*copie) : EndIf
    If *sortie : FreeMemory(*sortie) : EndIf
    If *relu : FreeMemory(*relu) : EndIf
    Travail\resultat = #ErrMemoire : PostEvent(#Ev_Fini) : ProcedureReturn
  EndIf
  Travail\resultat = #Bon
  ; les réglages : l'échantillon, comme une compression Maximum sans Extrême (le choix ne dépend pas du niveau)
  FillMemory(@CandQ, SizeOf(Candidat), 0)
  CandQ\codeur = #CodeurMaximum : CandQ\W = W : CandQ\H = H : CandQ\NC = NC : CandQ\pixels = Travail\pixels
  CandQ\coeurs = Travail\coeurs : CandQ\etape = 1 : Deux = 0
  flags = ChoisirReglages(@CandQ)
  CandQ\pixels = 0
  If flags < 0
    FreeMemory(*copie) : FreeMemory(*sortie) : FreeMemory(*relu)
    Travail\resultat = flags : PostEvent(#Ev_Fini) : ProcedureReturn
  EndIf
  ; les niveaux : 1, celui d'Auto, puis 3 à 8 (sans doublon), du plus petit au plus grand
  mAuto = CodeMemoire(W, H, NC, 1)
  nb = 0
  For m = 0 To #MemListe
    If m = 0 Or m = mAuto Or m >= 2
      codes(nb) = m : besoins(nb) = TailleCodeurMax(W, H, NC, m) : nb + 1
    EndIf
  Next
  iAuto = -1
  For i = 0 To nb - 1
    If codes(i) = mAuto : iAuto = i : EndIf
  Next
  Travail\bancNb = nb : Travail\bancH = H
  For i = 0 To nb - 1
    If Travail\arret : Break : EndIf
    m = codes(i)
    libre = MemoryStatus(#PB_System_FreePhysical)
    ensemble = Bool(libre <= 0 Or besoins(i) * 2 <= libre / 10 * 8)     ; la relecture en même temps (sinon après)
    If besoins(i) <= 0 Or (libre > 0 And besoins(i) > libre / 10 * 8)
      etat(i) = 2 : Continue
    EndIf
    Travail\bancEtape = i + 1 : Travail\bancTexte = "niveau " + Str(m + 1) + ", " + TexteTable(W, H, NC, m) : Travail\lignes = 0
    Travail\debutEtape = ElapsedMilliseconds()
    CopyMemory(Travail\pixels, *copie, n)
    FillMemory(@cr, SizeOf(Candidat), 0)
    cr\codeur = #CodeurMaximum : cr\W = W : cr\H = H : cr\NC = NC : cr\coeurs = Travail\coeurs : cr\grand = m
    cr\flags = flags                    ; (bêta 6.4) le sens de lecture choisi (bit 39), pour la relecture
    cr\sortie = *sortie : cr\relu = *relu : cr\relecture = #PasFaite
    filR = 0
    If ensemble : filR = CreateThread(@FilRelecture(), @cr) : EndIf
    t0 = ElapsedMilliseconds()
    If filR
      taille = Compresser(#CodeurMaximum, W, H, NC, flags | (m << 32), *copie, *sortie, TailleSortie(n), @Travail\lignes, @Travail\arret, @cr\suivi, Travail\coeurs)
      If taille <= 0 And cr\suivi >= 0 : cr\suivi = #SuiviEchec : EndIf
      WaitThread(filR)
    Else
      taille = Compresser(#CodeurMaximum, W, H, NC, flags | (m << 32), *copie, *sortie, TailleSortie(n), @Travail\lignes, @Travail\arret, 0, Travail\coeurs)
    EndIf
    temps(i) = ElapsedMilliseconds() - t0
    If taille <= 0
      etat(i) = 3
      If taille = #ErrArret Or Travail\arret : Travail\resultat = #ErrArret : Break : EndIf
      Continue
    EndIf
    tailles(i) = taille : cr\taille = taille
    If filR = 0 Or cr\relecture = #ErrMemoire
      RelireApres(@cr)
    EndIf
    If cr\relecture = #Bon And CompareMemory(*relu, Travail\pixels, n)
      etat(i) = 1
    ElseIf cr\relecture = #ErrArret Or Travail\arret
      etat(i) = 3 : Travail\resultat = #ErrArret : Break
    Else
      etat(i) = 4
    EndIf
  Next
  FreeMemory(*copie) : FreeMemory(*sortie) : FreeMemory(*relu)
  ; le plus petit fichier relu juste
  iMin = -1
  For i = 0 To nb - 1
    If etat(i) = 1 And (iMin < 0 Or tailles(i) < tailles(iMin)) : iMin = i : EndIf
  Next
  Travail\fichierRapport = GetPathPart(FichierSource) + "Test des niveaux PB-SuperImageCompressor " + FormatDate("%yyyy-%mm-%dd %hh-%ii", Date()) + ".txt"
  f = CreateFile(#PB_Any, Travail\fichierRapport)
  If f
    WriteStringFormat(f, #PB_UTF8)
    WriteStringN(f, #NomLogiciel + " (" + #VersionLogiciel + "): test des niveaux du codeur Maximum", #PB_UTF8)
    WriteStringN(f, "Date: " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()), #PB_UTF8)
    WriteStringN(f, "Processeur: " + CPUName() + ", cœurs pour chaque codage: " + Str(Travail\coeurs), #PB_UTF8)
    WriteStringN(f, "Mémoire du PC: " + Go(MemoryStatus(#PB_System_TotalPhysical)) + ", dont " + Go(Travail\tailleQ) + " libres au début du test", #PB_UTF8)
    WriteStringN(f, "Image: " + GetFilePart(FichierSource) + " (" + Str(W) + " × " + Str(H) + "), " + Str(NC) + " couleurs, sans perte, Maximum sans Extrême, réglages choisis sur l'échantillon (" + Hex(flags >> 22 & $FFFF) + ")", #PB_UTF8)
    WriteStringN(f, "Auto choisirait: niveau " + Str(mAuto + 1) + " (" + TexteTable(W, H, NC, mAuto) + ").", #PB_UTF8)
    WriteStringN(f, "Chaque fichier est relu en même temps que sa compression (comme avec «Vérifier»): le temps est celui des deux.", #PB_UTF8)
    WriteStringN(f, "", #PB_UTF8)
    WriteStringN(f, "niveau | mémoire d'un codage (compresser ou décompresser) | taille | contre Auto | temps | relu juste", #PB_UTF8)
    For i = 0 To nb - 1
      ligne = "niveau " + Str(codes(i) + 1) + " (" + TexteTable(W, H, NC, codes(i)) + ")"
      If i = iAuto : ligne + ", Auto" : EndIf
      ligne + " | " + Go(besoins(i)) + " | "
      Select etat(i)
        Case 0
          ligne + "- | - | - | pas fait (arrêté)"
        Case 2
          ligne + "- | - | - | sauté: pas assez de mémoire libre"
        Case 3
          ligne + "- | - | " + Duree(temps(i)) + " | échec de la compression"
        Default
          ligne + Nombre(tailles(i)) + " | "
          If iAuto >= 0 And etat(iAuto) = 1 And i <> iAuto
            ligne + ReplaceString(StrF(100.0 * (tailles(i) - tailles(iAuto)) / tailles(iAuto), 3), ".", ",") + "% (" + Nombre(tailles(i) - tailles(iAuto)) + " octets)"
          Else
            ligne + "-"
          EndIf
          ligne + " | " + Duree(temps(i)) + " | "
          If etat(i) = 1 : ligne + "oui" : Else : ligne + "NON (à me signaler)" : EndIf
      EndSelect
      WriteStringN(f, ligne, #PB_UTF8)
    Next
    WriteStringN(f, "", #PB_UTF8)
    If iMin >= 0
      ligne = "Le plus petit fichier: niveau " + Str(codes(iMin) + 1) + " (" + TexteTable(W, H, NC, codes(iMin)) + "), " + Nombre(tailles(iMin)) + " octets"
      If iAuto >= 0 And etat(iAuto) = 1 And iMin <> iAuto
        ligne + ", " + ReplaceString(StrF(100.0 * (tailles(iMin) - tailles(iAuto)) / tailles(iAuto), 3), ".", ",") + "% contre Auto"
      EndIf
      ligne + "."
      WriteStringN(f, ligne, #PB_UTF8)
      Travail\message = ligne
    EndIf
    For i = 0 To nb - 1
      If etat(i) = 4
        WriteStringN(f, "ATTENTION: le fichier du niveau " + Str(codes(i) + 1) + " ne redonne pas l'image: à me signaler; n'utilise pas ce niveau.", #PB_UTF8)
        Travail\message + #LF$ + "ATTENTION: le fichier du niveau " + Str(codes(i) + 1) + " ne redonne pas l'image (à me signaler)."
      EndIf
    Next
    CloseFile(f)
  Else
    Travail\fichierRapport = ""
  EndIf
  If Travail\resultat = #ErrArret
    Travail\message + #LF$ + "Test arrêté: seuls les essais finis sont dans le rapport."
  EndIf
  PostEvent(#Ev_Fini)
EndProcedure

Procedure LancerTestMemoire()
  Protected W, H, n.q, *rgba, i.q, opaque = #True, *p, *q, libre.q, texte.s
  If ImageSource = 0
    MessageRequester(#NomLogiciel, "Ouvre d'abord une image: le test la compresse entière, plusieurs fois.", #PB_MessageRequester_Info)
    ProcedureReturn
  EndIf
  libre = MemoryStatus(#PB_System_FreePhysical)
  texte = "Le test compresse l'image entière avec le codeur Maximum (sans Extrême), une fois par niveau: 1 (256 Mo), le niveau d'Auto, puis 3 (1 Go) à 8 (32 Go), tant que la mémoire libre du PC le permet (" + Go(libre) + " libres maintenant). "
  texte + "Chaque fichier est relu en même temps pour vérifier qu'il redonne l'image. Le rapport (taille et temps de chaque niveau) est écrit dans un fichier texte à côté de l'image; rien d'autre n'est enregistré." + #LF$ + #LF$
  texte + "C'est long: environ 7 fois le temps d'une compression Maximum de cette image. Ne lance rien de lourd pendant le test (les temps seraient faussés). Lancer le test?"
  If MessageRequester(#NomLogiciel, texte, #PB_MessageRequester_YesNo) <> #PB_MessageRequester_Yes
    ProcedureReturn
  EndIf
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
  If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
  If opaque
    *p = *rgba : *q = *rgba
    For i = 0 To n - 1
      PokeA(*q, PeekA(*p)) : PokeA(*q + 1, PeekA(*p + 1)) : PokeA(*q + 2, PeekA(*p + 2))
      *p + 4 : *q + 3
    Next
    Travail\NC = 3
  Else
    Travail\NC = 4
  EndIf
  Travail\type = 4 : Travail\W = W : Travail\H = H : Travail\pixels = *rgba : Travail\codeur = #CodeurMaximum
  Travail\coeurs = CoeursChoisis(2)            ; la compression et sa relecture en même temps
  Travail\tailleQ = libre
  Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\bancEtape = 0 : Travail\bancNb = 0 : Travail\message = "" : Travail\fichierRapport = "" : Travail\bancTexte = ""
  Travail\debut = ElapsedMilliseconds() : Travail\debutEtape = Travail\debut
  FillMemory(@CandQ, SizeOf(Candidat), 0) : FillMemory(@CandL, SizeOf(Candidat), 0) : Deux = 0
  FillMemory(@CandQE, SizeOf(Candidat), 0) : FillMemory(@CandLE, SizeOf(Candidat), 0)   ; (bêta 4.8)
  SetGadgetText(#G_Resultat, "")
  Occupe(#True)
  FilTravail = CreateThread(@FilMemoire(), 0)
  If FilTravail = 0
    Occupe(#False) : MessageRequester(#NomLogiciel, "Impossible de lancer le travail.", #PB_MessageRequester_Error)
  EndIf
EndProcedure

Procedure MajChoix()
  Protected pm = Bool(GetGadgetState(#G_PM1) Or GetGadgetState(#G_PM2) Or GetGadgetState(#G_PM4) Or GetGadgetState(#G_PM8) Or GetGadgetState(#G_PM16) Or GetGadgetState(#G_PM32))
  If pm And GetGadgetState(#G_TresRapide) : SetGadgetState(#G_Rapide, 1) : EndIf   ; (bêta 8) « Très rapide » : sans perte seulement
  DisableGadget(#G_TresRapide, pm)
  DisableGadget(#G_Verifier, Bool(GetGadgetState(#G_TresRapide) Or (GetGadgetState(#G_Rapide) And pm = 0)))   ; (bêta 8.2) aussi « Rapide » sans perte :                        ; il relit toujours pendant la compression
  DisableGadget(#G_Degrades, Bool(pm = 0 Or GetGadgetState(#G_Grille) = 1 Or GetGadgetState(#G_Grille) = 3))   ; (bêta 5.4) pas avec « Grille: oui » ; (bêta 5.6) ni « zones »
  DisableGadget(#G_Grille, Bool(pm = 0))   ; (bêta 5.4)
  DisableGadget(#G_GrandeMem, Bool(GetGadgetState(#G_Maximum) = 0))
  DisableGadget(#G_Extreme, Bool(GetGadgetState(#G_Maximum) = 0))
  DisableGadget(#G_Reseau, Bool(GetGadgetState(#G_Maximum) = 0))   ; (bêta 5.2)
  DisableGadget(#G_Duo, Bool(GetGadgetState(#G_Maximum) = 0 Or GetGadgetState(#G_Extreme) = 0))   ; (bêta 4.7) ; (bêta 4.8) aussi en ±N
  DisableGadget(#G_ClaudeImg2, Bool(GetGadgetState(#G_Maximum) = 0 Or GetGadgetState(#G_SansPerte) = 0))
  DisableGadget(#G_Quatuor, Bool(GetGadgetState(#G_Maximum) = 0 Or GetGadgetState(#G_SansPerte) = 0 Or GetGadgetState(#G_ClaudeImg2) = 0))   ; (bêta 10.1)   ; (bêta 6.4)
  DisableGadget(#G_QualiteJPEG, Bool(GetGadgetState(#G_Format) <> 2))
  MajMemoire()
EndProcedure

; ---------------------------------------------------------------- (bêta 5.2) l'aperçu et la fenêtre

; La couleur de l'avancement choisie dans une liste (-1 : «Aucune») ; (bêta 6.9.1) autre : l'«autre couleur» de cette
; liste (par lignes ou par colonnes)
Procedure CouleurDuChoix(i, autre)
  Select i
    Case 0 : ProcedureReturn RGB(255, 0, 0)       ; rouge
    Case 1 : ProcedureReturn RGB(57, 255, 20)     ; vert fluo
    Case 2 : ProcedureReturn RGB(0, 90, 255)      ; bleu
    Case 3 : ProcedureReturn RGB(255, 230, 0)     ; jaune
    Case 4 : ProcedureReturn RGB(255, 0, 255)     ; magenta
    Case 5 : ProcedureReturn RGB(255, 255, 255)   ; blanc
    Case 6 : ProcedureReturn autre                ; l'autre couleur choisie
  EndSelect
  ProcedureReturn -1
EndProcedure

; «, avec le réseau» pour les textes du résultat (le réseau ne sert qu'aux images sans transparence)
Procedure.s TexteReseau()
  If Travail\reseau And Travail\NC = 3 : ProcedureReturn ", avec le réseau" : EndIf
  ProcedureReturn ""
EndProcedure

; Dessine l'aperçu (au centre) et, pendant une compression, la partie déjà codée en couleur semi-transparente ; (bêta
; 6.9.1) par lignes une bande horizontale (depuis le haut), par colonnes une bande verticale (depuis la gauche, ou depuis
; la droite en quart de tour), chacune avec sa couleur ; là où elles se croisent, les deux couleurs se mélangent
Procedure DessinerApercu()
  Protected li, hi, x0, y0, hb, c
  If IsGadget(#G_Apercu) = 0 : ProcedureReturn : EndIf
  If GadgetWidth(#G_Apercu) < 2 Or GadgetHeight(#G_Apercu) < 2 : ProcedureReturn : EndIf
  If StartDrawing(CanvasOutput(#G_Apercu))
    Box(0, 0, OutputWidth(), OutputHeight(), RGB(236, 236, 236))
    If ImageApercu And IsImage(ImageApercu)
      li = ImageWidth(ImageApercu) : hi = ImageHeight(ImageApercu)
      x0 = (OutputWidth() - li) / 2 : y0 = (OutputHeight() - hi) / 2
      DrawingMode(#PB_2DDrawing_AlphaBlend)
      DrawImage(ImageID(ImageApercu), x0, y0)
      c = CouleurAvancement
      If ApercuLignes > 0 And ApercuH > 0 And c >= 0
        hb = hi * ApercuLignes / ApercuH
        If hb > hi : hb = hi : EndIf
        If hb > 0 : Box(x0, y0, li, hb, RGBA(Red(c), Green(c), Blue(c), 115)) : EndIf
      EndIf
      c = CouleurAvancementCol             ; (bêta 6.9.1) la lecture par colonnes
      If ApercuCol > 0 And ApercuW > 0 And c >= 0
        hb = li * ApercuCol / ApercuW
        If hb > li : hb = li : EndIf
        If hb > 0 And ApercuColDroite
          Box(x0 + li - hb, y0, hb, hi, RGBA(Red(c), Green(c), Blue(c), 115))
        ElseIf hb > 0
          Box(x0, y0, hb, hi, RGBA(Red(c), Green(c), Blue(c), 115))
        EndIf
      EndIf
    EndIf
    StopDrawing()
  EndIf
EndProcedure

; Refait l'image de l'aperçu à la taille de la fenêtre (proportions gardées ; une petite image est agrandie, pixels nets)
Procedure MajImageApercu()
  Protected lc, hc, li, hi, la, ha
  If ImageApercu : FreeImage(ImageApercu) : ImageApercu = 0 : EndIf
  If ImageSource And IsImage(ImageSource) And IsGadget(#G_Apercu)
    lc = GadgetWidth(#G_Apercu) - 6 : hc = GadgetHeight(#G_Apercu) - 6
    li = ImageWidth(ImageSource) : hi = ImageHeight(ImageSource)
    If lc > 0 And hc > 0 And li > 0 And hi > 0
      If li * hc > hi * lc
        la = lc : ha = hi * lc / li
      Else
        ha = hc : la = li * hc / hi
      EndIf
      If la < 1 : la = 1 : EndIf
      If ha < 1 : ha = 1 : EndIf
      ImageApercu = CopyImage(ImageSource, #PB_Any)
      If ImageApercu
        If la < li
          ResizeImage(ImageApercu, la, ha, #PB_Image_Smooth)
        ElseIf la > li
          ResizeImage(ImageApercu, la, ha, #PB_Image_Raw)
        EndIf
      EndIf
    EndIf
  EndIf
  DessinerApercu()
EndProcedure

; (bêta 6.9.1) Le sens où avance notre codeur pour un candidat : 0 par lignes (de haut en bas) ; lu par colonnes, 1 de
; gauche à droite (l'image transposée) ou 2 de droite à gauche (l'image tournée d'un quart de tour à gauche)
Procedure SensCandidat(*c.Candidat)
  If *c\codeur <> #CodeurMaximum Or (*c\flags & #BitColonnes) = 0 : ProcedureReturn 0 : EndIf
  If *c\flags & #BitQuartDeTour : ProcedureReturn 2 : EndIf
  ProcedureReturn 1
EndProcedure

; (bêta 6.9.1) Les « lignes » que notre codeur parcourt pour un candidat : lu par colonnes, il avance colonne par colonne
; (autant que la largeur de l'image), sinon ligne par ligne (la hauteur). Avant, la hauteur partout : par colonnes,
; l'avancement, le temps restant, la taille estimée et le taux de compression étaient faux dès que l'image n'était pas
; carrée (plus large que haute : 100 % trop tôt et une taille trop petite)
Procedure.q LignesCandidat(*c.Candidat)
  If SensCandidat(*c) : ProcedureReturn *c\W : EndIf
  ProcedureReturn *c\H
EndProcedure

; (bêta 6.9.1) Ajoute un candidat en cours (sa compression, avec sa relecture si «Vérifier» ; ou sa relecture après) à
; l'avancement montré sur l'aperçu : pour chaque sens de lecture, le moins avancé des candidats qui lisent dans ce sens
Procedure ApercuAjouter(*c.Candidat, *lig.Quad, *totLig.Quad, *col.Quad, *totCol.Quad, *droite.Integer)
  Protected l.q, t.q, s
  If *c\etape = 2
    l = *c\lignes
    If *c\verifier And *c\relecture = #PasFaite And *c\lignesRelues < l : l = *c\lignesRelues : EndIf
  ElseIf *c\etape = 3
    l = *c\lignesRelues
  Else
    ProcedureReturn
  EndIf
  t = LignesCandidat(*c) : s = SensCandidat(*c)
  If t <= 0 : ProcedureReturn : EndIf
  If s = 0
    If *totLig\q = 0 Or l * (*totLig\q) < (*lig\q) * t
      *lig\q = l : *totLig\q = t
    EndIf
  ElseIf *totCol\q = 0 Or l * (*totCol\q) < (*col\q) * t
    *col\q = l : *totCol\q = t : *droite\i = Bool(s = 2)
  EndIf
EndProcedure

; La partie de l'image déjà traitée par la compression, colorée sur l'aperçu : la compression (et sa relecture avec
; «Vérifier»), le plus lent des codages s'il y en a plusieurs ; en ±N avec l'effort Maximum, d'abord le choix des
; couleurs par le codeur rapide, puis la compression ; rien pendant l'échantillon. (bêta 6.9.1) Lu par colonnes, notre
; codeur avance colonne par colonne : une bande verticale, à part, avec sa couleur ; quand les deux sens se font en même
; temps (Extrême, ou les deux duos), les deux bandes
Procedure MajApercuAvancement()
  Protected lig.q, totLig.q, col.q, totCol.q, droite, tl.q
  If FilTravail And Travail\type = 7   ; (bêta 8.1) « Très rapide » : le moins avancé de la compression et de sa relecture
    lig = Travail\lignes : totLig = Travail\H
    If Travail\trApres = 0 And Travail\trLignesV < lig : lig = Travail\trLignesV : EndIf
    If Travail\trApres : lig = Travail\trLignesV : EndIf
  EndIf
  If FilTravail And Travail\type = 1
    If Travail\etape = 5
      lig = Travail\lignes : totLig = Travail\H
    Else
      ApercuAjouter(@CandQ, @lig, @totLig, @col, @totCol, @droite)
      If Deux : ApercuAjouter(@CandL, @lig, @totLig, @col, @totCol, @droite) : EndIf
      If Travail\duoColonnes And Travail\duo And Travail\qualite = 0   ; le 2e duo, par colonnes (bêta 6.6)
        ApercuAjouter(@CandQE, @lig, @totLig, @col, @totCol, @droite)
        ApercuAjouter(@CandLE, @lig, @totLig, @col, @totCol, @droite)
      EndIf
      If Travail\claude And Travail\trio And CI2\H > 0   ; (bêta 8.5) le Trio aussi : son maître avance par lignes (avant : rien sur l'aperçu quand il tournait seul)
        tl = -1
        If CI2\etape = 2 : tl = CandT\lignes : ElseIf CI2\etape = 3 : tl = CandT\lignesRelues : EndIf
        If tl >= 0 And (totLig = 0 Or tl * totLig < lig * CI2\H)
          lig = tl : totLig = CI2\H
        EndIf
      EndIf
    EndIf
  EndIf
  If totLig < 1 : totLig = 1 : lig = 0 : EndIf
  If totCol < 1 : totCol = 1 : col = 0 : EndIf
  If lig <> ApercuLignes Or totLig <> ApercuH Or col <> ApercuCol Or totCol <> ApercuW Or droite <> ApercuColDroite
    ApercuLignes = lig : ApercuH = totLig : ApercuCol = col : ApercuW = totCol : ApercuColDroite = droite
    DessinerApercu()
  EndIf
EndProcedure

; La liste «Avancement par lignes» (ou (bêta 6.9.1) «par colonnes» si colonnes = 1) a changé («Autre couleur…» : le
; choix des couleurs de Windows) ; les deux choix sont retenus dans le .ini
Procedure ChangerCouleur(colonnes)
  Protected i, c
  If colonnes
    i = GetGadgetState(#G_CouleurCol)
    If i < 0 : ProcedureReturn : EndIf
    If i = 6
      c = ColorRequester(CouleurAutreCol)
      If c <> -1 : CouleurAutreCol = c : EndIf
    EndIf
    ChoixCouleurCol = i : CouleurAvancementCol = CouleurDuChoix(i, CouleurAutreCol)
  Else
    i = GetGadgetState(#G_Couleur)
    If i < 0 : ProcedureReturn : EndIf
    If i = 6
      c = ColorRequester(CouleurAutre)
      If c <> -1 : CouleurAutre = c : EndIf
    EndIf
    ChoixCouleur = i : CouleurAvancement = CouleurDuChoix(i, CouleurAutre)
  EndIf
  If OuvrirReglages()
    PreferenceGroup("Affichage")
    WritePreferenceInteger("Avancement", ChoixCouleur)
    WritePreferenceInteger("AutreCouleur", CouleurAutre)
    WritePreferenceInteger("AvancementColonnes", ChoixCouleurCol)   ; (bêta 6.9.1)
    WritePreferenceInteger("AutreCouleurColonnes", CouleurAutreCol)
    ClosePreferences()
  EndIf
  DessinerApercu()
EndProcedure

; Retient la taille de la fenêtre (ou qu'elle était agrandie) pour la prochaine fois
Procedure SauverFenetre()
  If OuvrirReglages()
    PreferenceGroup("Fenetre")
    If GetWindowState(#Fen) = #PB_Window_Maximize
      WritePreferenceInteger("Grande", 1)
    ElseIf GetWindowState(#Fen) = #PB_Window_Normal
      WritePreferenceInteger("Grande", 0)
      WritePreferenceInteger("Largeur", WindowWidth(#Fen)) : WritePreferenceInteger("Hauteur", WindowHeight(#Fen))
    EndIf
    ClosePreferences()
  EndIf
EndProcedure

; La place de chaque élément selon la taille de la fenêtre : l'aperçu à gauche prend toute la place libre, les réglages
; en colonne à droite (470 de large), l'avancement et le résultat en bas sur toute la largeur
Procedure Disposer()
  Protected lf = WindowWidth(#Fen), hf = WindowHeight(#Fen), xd, yb, la, ha
  If lf < #LargeurMin : lf = #LargeurMin : EndIf
  If hf < #HauteurMin : hf = #HauteurMin : EndIf
  xd = lf - 480 : yb = hf - 160
  ResizeGadget(#G_Ouvrir, 10, 10, 200, 28)
  ResizeGadget(#G_Glisser, 220, 16, 300, 20)
  ResizeGadget(#G_TestMemoire, lf - 404, 10, 176, 28)
  ResizeGadget(#G_TestCoeurs, lf - 220, 10, 210, 28)
  la = xd - 20 : ha = yb - 92
  ResizeGadget(#G_Apercu, 10, 46, la, ha)
  ResizeGadget(#G_Infos, 10, 50 + ha, la, 36)
  ResizeGadget(#G_MemInfo, xd, 46, 470, 68)
  ResizeGadget(#G_CadreComp, xd, 118, 470, 340)   ; (bêta 6.2) 280 avant ; (bêta 6.4) 314 avant
  ResizeGadget(#G_TexteQualite, xd + 12, 142, 66, 20)
  ResizeGadget(#G_SansPerte, xd + 80, 140, 100, 22)
  ResizeGadget(#G_PM1, xd + 186, 140, 50, 22)
  ResizeGadget(#G_PM2, xd + 240, 140, 50, 22)
  ResizeGadget(#G_PM4, xd + 294, 140, 50, 22)
  ResizeGadget(#G_PM8, xd + 186, 166, 50, 22)   ; (bêta 5.9)
  ResizeGadget(#G_PM16, xd + 240, 166, 50, 22)   ; (bêta 6.2) sous ±2
  ResizeGadget(#G_PM32, xd + 294, 166, 50, 22)   ; (bêta 6.2) sous ±4 (avant : 6 points trop à droite)
  ResizeGadget(#G_Grille, xd + 350, 139, 112, 24)   ; (bêta 5.4) ; (bêta 5.5) une liste
  ResizeGadget(#G_Degrades, xd + 80, 192, 380, 22)
  ResizeGadget(#G_TexteEffort, xd + 12, 222, 66, 20)
  ResizeGadget(#G_TresRapide, xd + 80, 220, 86, 22)    ; (bêta 8) trois efforts sur la ligne
  ResizeGadget(#G_Rapide, xd + 168, 220, 136, 22)
  ResizeGadget(#G_Maximum, xd + 306, 220, 158, 22)
  ResizeGadget(#G_MemTexte, xd + 80, 249, 64, 20)
  ResizeGadget(#G_GrandeMem, xd + 146, 245, 160, 24)
  ResizeGadget(#G_Extreme, xd + 80, 274, 224, 22)
  ResizeGadget(#G_Duo, xd + 308, 274, 156, 22)
  ResizeGadget(#G_Reseau, xd + 80, 300, 380, 22)
  ResizeGadget(#G_Verifier, xd + 80, 326, 380, 22)
  ResizeGadget(#G_ClaudeImg2, xd + 80, 352, 262, 22)
  ResizeGadget(#G_Quatuor, xd + 346, 352, 118, 22)   ; (bêta 10.1)   ; (bêta 6.4) tout ce qui suit descend de 26 points
  ResizeGadget(#G_Compresser, xd + 12, 384, 200, 30)
  ResizeGadget(#G_TexteCoeurs, xd + 226, 391, 120, 20)
  ResizeGadget(#G_Coeurs, xd + 348, 386, 110, 26)
  ResizeGadget(#G_Prevu, xd + 12, 420, 200, 28)   ; (bêta 6.2)
  ResizeGadget(#G_Recherche, xd + 226, 420, 232, 28)   ; (bêta 6.9)
  ResizeGadget(#G_CadreDecomp, xd, 466, 470, 144)
  ResizeGadget(#G_OuvrirPbsic, xd + 12, 488, 216, 28)
  ResizeGadget(#G_Decompresser, xd + 242, 488, 216, 28)
  ResizeGadget(#G_InfosPbsic, xd + 12, 522, 446, 48)
  ResizeGadget(#G_TexteFormat, xd + 12, 578, 56, 20)
  ResizeGadget(#G_Format, xd + 70, 574, 90, 26)
  ResizeGadget(#G_TexteQualiteJPEG, xd + 176, 578, 160, 20)
  ResizeGadget(#G_QualiteJPEG, xd + 338, 574, 60, 26)
  ResizeGadget(#G_Barre, 10, yb + 3, lf - 620, 22)   ; (bêta 6.9.1) lf - 432 avant : la couleur par colonnes en plus
  ResizeGadget(#G_TexteCouleur, lf - 600, yb + 6, 140, 20)
  ResizeGadget(#G_Couleur, lf - 456, yb + 1, 120, 26)
  ResizeGadget(#G_TexteCouleurCol, lf - 332, yb + 6, 80, 20)   ; (bêta 6.9.1)
  ResizeGadget(#G_CouleurCol, lf - 248, yb + 1, 120, 26)
  ResizeGadget(#G_Arreter, lf - 120, yb, 110, 28)
  ResizeGadget(#G_Etat, 10, yb + 36, lf - 20, 40)
  ResizeGadget(#G_Resultat, 10, yb + 80, lf - 20, 72)
  DessinerApercu()            ; tout de suite à la nouvelle place ; l'image est refaite à la bonne taille ensuite
  ApercuARefaire = #True
EndProcedure

Procedure Occupe(etat)
  DisableGadget(#G_Ouvrir, etat) : DisableGadget(#G_Compresser, Bool(etat Or ImageSource = 0))
  DisableGadget(#G_OuvrirPbsic, etat) : DisableGadget(#G_Decompresser, Bool(etat Or FichierPbsic = ""))
  DisableGadget(#G_Coeurs, etat) : DisableGadget(#G_TestCoeurs, etat) : DisableGadget(#G_TestMemoire, etat)
  DisableGadget(#G_Arreter, Bool(etat = 0))
  DisableGadget(#G_Prevu, Bool(etat Or ImageSource = 0 Or SourceJpeg))   ; (bêta 6.2)
  DisableGadget(#G_Recherche, Bool(etat Or ImageSource = 0))   ; (bêta 6.9)
  If etat = 0 : SetGadgetState(#G_Barre, 0) : ApercuLignes = 0 : ApercuCol = 0 : DessinerApercu() : EndIf   ; (bêta 5.2) la couleur de l'avancement s'efface
EndProcedure

Procedure OuvrirImage(fichier.s)
  Protected img, W, H, la, ha
  img = LoadImage(#PB_Any, fichier)
  If img = 0
    Demander("Impossible d'ouvrir cette image: " + fichier, #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  If ImageSource : FreeImage(ImageSource) : EndIf
  ImageSource = img : FichierSource = fichier : TailleSource = FileSize(fichier)
  SourceJpeg = EstFichierJpeg(fichier)   ; (bêta 5.3)
  W = ImageWidth(img) : H = ImageHeight(img)
  ApercuLignes = 0 : ApercuCol = 0
  MajImageApercu()   ; (bêta 5.2) l'aperçu à la taille de la fenêtre
  SetGadgetText(#G_Infos, GetFilePart(fichier) + #LF$ + Str(W) + " × " + Str(H) + " pixels, " + Nombre(TailleSource) + " octets")
  MajMemoire()   ; (bêta 4.6)
  SetGadgetText(#G_Resultat, "")
  If SourceJpeg   ; (bêta 5.3)
    SetGadgetText(#G_Resultat, "Fichier JPEG: il sera rangé tel quel, sans perte, par JpegCM3 (la décompression rendra le .jpg exact). Avec Maximum et Extrême cochés: par JpegCM4, environ 3 à 9% plus petit et environ 10 à 16 fois plus lent. Les autres réglages ne s'y appliquent pas.")
  EndIf
  Occupe(#False)
EndProcedure

Procedure OuvrirPbsic(fichier.s)
  Protected f, *tete, texte.s, codeur, qualite, NC, W, H, f0, f1, f2, opt, b.ICAppel, t.q, memoire.s, sup.s, reseau, *debut, nDebut, plansJ
  f = ReadFile(#PB_Any, fichier)
  If f = 0
    Demander("Impossible d'ouvrir ce fichier: " + fichier, #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  *tete = AllocateMemory(#TailleTete)
  If Lof(f) < #TailleTete Or ReadData(f, *tete, #TailleTete) <> #TailleTete Or PeekS(*tete, 5, #PB_Ascii) <> "PBSIC" Or PeekA(*tete + 5) < 1 Or PeekA(*tete + 5) > #VersionFormat
    CloseFile(f) : FreeMemory(*tete)
    Demander("Ce n'est pas un fichier .pbsic que cette version sait lire.", #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  If Lof(f) >= #TailleTete + 2 : f0 = ReadAsciiCharacter(f) : f1 = ReadAsciiCharacter(f) : EndIf   ; (bêta 4.5) les 2 premiers octets du flux
  If Lof(f) >= #TailleTete + 3 : f2 = ReadAsciiCharacter(f) : EndIf   ; (bêta 5.2) l'octet d'options des flux 12 et 13
  *debut = AllocateMemory(64)                   ; (bêta 6.4) le début du flux (l'en-tête de ClaudeImg2 : 29 octets)
  If *debut
    FileSeek(f, #TailleTete) : nDebut = ReadData(f, *debut, 40)   ; (bêta 6.7) 40 : le Trio (son en-tête, puis celui de ClaudeImg2)
  EndIf
  CloseFile(f)
  codeur = PeekA(*tete + 6) : qualite = PeekA(*tete + 7) : NC = PeekA(*tete + 9) : W = PeekL(*tete + 10) : H = PeekL(*tete + 14)
  If (qualite & $C0) = $40 : plansJ = 1 : qualite = 0 : EndIf   ; (bêta 10.0) image sortie d'un JPEG (sans perte)
  opt = PeekA(*tete + 8)                 ; (bêta 4.6.1) l'octet des options : le niveau (code mémoire) du codeur maximum
  FreeMemory(*tete)
  If codeur = #CodeurMaximum             ; (bêta 4.6.1) la mémoire que demandera la décompression, comme Decompresser()
    b\b[2] = W : b\b[3] = H : b\b[4] = NC | ((opt & 1) << 29) | (((opt >> 2) & 7) << 32)
    t = AppelCodeur(#CodeurMaximum, 0, @b)
    If EstDuo(f0) : t = t * 2 : EndIf    ; (bêta 4.7) flux duo : deux codages pour le relire ; (bêta 5.0) versions 5, 7 et 11
    If t > 0 : memoire = "; mémoire pour décompresser: " + Go(t) : EndIf
  EndIf
  If codeur = #CodeurClaudeImg2 And *debut   ; (bêta 6.4) ClaudeImg2 : la mémoire que demandera la relecture
    t = ClaudeImg2::MemoireDuFlux(*debut, nDebut)
    If t > 0 : memoire = "; mémoire pour décompresser: " + Go(t) : EndIf
  EndIf
  If codeur = #CodeurTrio And *debut And nDebut > #QuatuorTete   ; (bêta 6.7) le Trio : notre codeur et ClaudeImg2 ; (bêta 10.1) ou le Quatuor
    t = ClaudeImg2::MemoireDuFlux(*debut + TeteTrio(*debut), nDebut - TeteTrio(*debut))
    If t > 0 : memoire = "; mémoire pour décompresser: " + Go(t + TailleCodeurMax(W, H, 3, (opt >> 2) & 7)) : EndIf
  EndIf
  If codeur = #CodeurMaximum And (f0 & 15) >= 12 And (f2 & 4)   ; (bêta 6.4) c64 : l'image lue par colonnes (3e ligne : elle tient)
    memoire + "; lu par colonnes"
  EndIf
  If codeur = #CodeurMaximum And (f0 & 15) >= 12 And (f2 & 16)  ; (bêta 6.5) c66 : la 2e vue
    memoire + "; avec la 2e vue"
  EndIf
  If codeur = #CodeurMaximum And (f0 & 15) >= 12 And (f2 & 32)  ; (bêta 7.0) c67 : les longues répétitions
    memoire + "; avec les longues répétitions"
  EndIf
  If codeur = #CodeurMaximum And (f0 & 15) >= 12 And (f2 & 64)  ; (bêta 7.2) c68 : l'a priori prudent
    memoire + "; avec l'a priori prudent"
  EndIf
  If codeur = #CodeurMaximum And f0 = #MarqueOrigine            ; (bêta 9.9) image Photo CD
    memoire + "; plans d'origine d'une image Photo CD"
  EndIf
  If plansJ                                                     ; (bêta 10.0)
    memoire + "; plans d'origine d'une image sortie d'un JPEG"
  EndIf
  FichierPbsic = fichier
  If codeur = #CodeurJpeg Or codeur = #CodeurJpeg3 Or codeur = #CodeurJpeg4   ; (bêta 5.3) ; (bêta 6.0) JpegCM3 ; (6.1) JpegCM4
    texte = "fichier JPEG rangé tel quel, sans perte, par " + NomJpeg(codeur) + " (la décompression rend le .jpg exact)"
  ElseIf qualite = 0
    texte = "sans perte"
  ElseIf qualite & $80 And (opt >> 5) & 7 ; (bêta 5.8) « Grille: zones », numéros rangés
    texte = "grille par zones (écart au plus ±" + Str(ZonesN((opt >> 5) & 7)) + "), couleurs rangées en numéros (÷" + Str(qualite & $7F) + ")"
  ElseIf qualite & $80                   ; (bêta 5.4)
    texte = "grille de " + Str(qualite & $7F) + " (écart au plus ±" + Str((qualite & $7F) / 2) + ")"
  ElseIf qualite = 3
    texte = "ancien essai «divisé par 3»"
  Else
    texte = "quasi sans perte ±" + Str(qualite)
  EndIf
  If codeur = #CodeurMaximum
    texte + ", effort maximum"
    If EstDuo(f0)                                  ; (bêta 4.7) ; (bêta 5.0) versions 5, 7 et 11 ; (bêta 5.2) et 13 ; (bêta 5.7) et 15
      sup = "Extrême, duo"
    ElseIf (f0 & 15) >= 3 And (f1 & 32)
      sup = "Extrême"
    EndIf
    ; (bêta 5.2) le réseau : flux 12 et 13, bit 0 de l'octet d'options ; flux 10 et 11 (bêtas 5.0 et 5.1), avec Extrême
    reseau = Bool(((f0 & 15) >= 12 And (f2 & 1)) Or ((f0 & 15) >= 10 And (f0 & 15) <= 11 And (f1 & 32) And NC = 3))
    If reseau
      If sup <> "" : sup + ", " : EndIf
      sup + "réseau"
    EndIf
    If sup <> "" : texte + " (" + sup + ")" : EndIf
  ElseIf codeur = #CodeurTresRapide      ; (bêta 8)
    If (f1 & 16) And (f1 & 8)            ; (bêta 8.2) ses fichiers « Rapide » : en taux maxi
      texte + ", rapide (niveau 1 du codeur «Très rapide», taux maxi: décompression sur un cœur)"
    ElseIf f1 & 16                       ; (bêta 8.3)
      texte + ", rapide (niveau 1 du codeur «Très rapide», mode 3 cœurs)"
    ElseIf f1 & 8
      texte + ", très rapide (mode taux maxi: décompression sur un cœur)"
    Else
      texte + ", très rapide (mode 3 cœurs)"
    EndIf
  ElseIf codeur = #CodeurRapide          ; (bêta 5.3) pas pour un JPEG
    texte + ", effort rapide"
  ElseIf codeur = #CodeurTrio            ; (bêta 6.7)
    If *debut And nDebut > 0 And PeekA(*debut) = 2   ; (bêta 10.1)
      texte + ", effort maximum, Quatuor (le Trio et une 4e voix)"
    Else
      texte + ", effort maximum, Trio (notre codeur et ClaudeImg2 mêlés)"
    EndIf
  ElseIf codeur = #CodeurClaudeImg2 And *debut   ; (bêta 6.4) (court : la ligne tient dans la case)
    texte + ", ClaudeImg2 (" + ClaudeImg2::TexteReglages(*debut, nDebut, 1) + ")"
  EndIf
  If *debut : FreeMemory(*debut) : EndIf
  SetGadgetText(#G_InfosPbsic, GetFilePart(fichier) + #LF$ + Str(W) + " × " + Str(H) + " pixels, " + texte + #LF$ + Nombre(FileSize(fichier)) + " octets" + memoire)
  Occupe(#False)
EndProcedure

; ---------------------------------------------------------------- (bêta 5.3) les fichiers JPEG, par JpegCM2
; JpegCM2 (du Compresseur PB v12.7) range le fichier .jpg lui-même : ses coefficients, recodés par mélange de contextes ;
; la relecture refait le .jpg exact, octet pour octet. *b : 8 nombres .q (mémoire de travail, sa taille, entrée, sa
; taille, sortie, taille maximale de la sortie, adresse du compteur de blocs faits, adresse de la demande d'arrêt).
; op 0 : mémoire pour compresser (-1 : il ne lit pas ce JPEG) ; op 4 : blocs du fichier ; op 1 : compresse (taille du
; flux ; -1 : échec ou pas plus court ; -2 : arrêté) ; op 3 : mémoire pour relire ; op 5 : blocs du flux ; op 2 : relit
; (taille du fichier refait ; 0 : flux abîmé ; -1 : mémoire ou sortie trop petite ; -2 : arrêté).

; (bêta 6.0) JpegCM3 pour le codeur 21, JpegCM2 pour le codeur 20 (les fichiers JPEG des bêtas 5.3 à 5.9)
Procedure.q AppelJpeg(codeur, op, *b)
  If codeur = #CodeurJpeg4
    ProcedureReturn JpegCM4(op, *b)
  EndIf
  If codeur = #CodeurJpeg3
    ProcedureReturn JpegCM3(op, *b)
  EndIf
  ProcedureReturn JpegCM2(op, *b)
EndProcedure

; Le nom du recompresseur d'un codeur JPEG (pour les textes)
Procedure.s NomJpeg(codeur)
  If codeur = #CodeurJpeg4 : ProcedureReturn "JpegCM4" : EndIf
  If codeur = #CodeurJpeg3 : ProcedureReturn "JpegCM3" : EndIf
  ProcedureReturn "JpegCM2"
EndProcedure

; 1 si le fichier commence comme un JPEG (FF D8 FF)
Procedure EstFichierJpeg(fichier.s)
  Protected f, a, b, c, r = #False
  f = ReadFile(#PB_Any, fichier)
  If f
    If Lof(f) >= 4
      a = ReadAsciiCharacter(f) : b = ReadAsciiCharacter(f) : c = ReadAsciiCharacter(f)
      r = Bool(a = $FF And b = $D8 And c = $FF)
    EndIf
    CloseFile(f)
  EndIf
  ProcedureReturn r
EndProcedure

; Le codeur d'un .pbsic (son octet 6), 0 s'il ne se lit pas
Procedure CodeurDuPbsic(fichier.s)
  Protected f, c = 0
  f = ReadFile(#PB_Any, fichier)
  If f
    If Lof(f) >= #TailleTete
      FileSeek(f, 6) : c = ReadAsciiCharacter(f)
    EndIf
    CloseFile(f)
  EndIf
  ProcedureReturn c
EndProcedure

; Le fil de la compression d'un JPEG : JpegCM3 (bêta 6.0 ; JpegCM2 avant), puis la relecture (toujours), puis le .pbsic
Procedure FilCompressionJpeg(rien)
  Protected Dim b.q(7)
  Protected Dim b2.q(7)
  Protected mem.q, n.q, mem2.q, r.q, *trav, *sortie, *trav2, *relu, f, *tete, *taille
  Travail\resultat = #Bon : Travail\message = ""
  Travail\etape = 2 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
  b(2) = Travail\jpeg : b(3) = Travail\tailleJpeg
  mem = AppelJpeg(Travail\codeur, 0, @b(0))
  Travail\nbBlocs = AppelJpeg(Travail\codeur, 4, @b(0))
  If mem < 1
    Travail\resultat = #ErrCodeur : Travail\message = NomJpeg(Travail\codeur) + " ne sait pas lire ce fichier JPEG"
  Else
    *trav = AllocateMemory(mem + 64, #PB_Memory_NoClear)
    *sortie = AllocateMemory(Travail\tailleJpeg + 64, #PB_Memory_NoClear)
    If *trav = 0 Or *sortie = 0
      Travail\resultat = #ErrMemoire
    Else
      b(0) = *trav : b(1) = mem + 64 : b(4) = *sortie : b(5) = Travail\tailleJpeg - 1
      b(6) = @Travail\lignes : b(7) = @Travail\arret
      n = AppelJpeg(Travail\codeur, 1, @b(0))
      If n = -2
        Travail\resultat = #ErrArret
      ElseIf n <= 0
        Travail\resultat = #ErrCodeur : Travail\message = NomJpeg(Travail\codeur) + " n'a pas su ranger ce fichier JPEG plus court que lui"
      EndIf
    EndIf
    If *trav : FreeMemory(*trav) : *trav = 0 : EndIf
  EndIf
  ; la relecture, toujours : le .jpg refait doit être identique au fichier, octet pour octet
  If Travail\resultat = #Bon
    Travail\etape = 3 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
    b2(2) = *sortie : b2(3) = n
    mem2 = AppelJpeg(Travail\codeur, 3, @b2(0))
    If mem2 > 0 : *trav2 = AllocateMemory(mem2 + 64, #PB_Memory_NoClear) : EndIf
    *relu = AllocateMemory(Travail\tailleJpeg + 64, #PB_Memory_NoClear)
    If mem2 < 1 Or *trav2 = 0 Or *relu = 0
      Travail\resultat = #ErrMemoire
    Else
      b2(0) = *trav2 : b2(1) = mem2 + 64 : b2(4) = *relu : b2(5) = Travail\tailleJpeg + 64
      b2(6) = @Travail\lignes : b2(7) = @Travail\arret
      r = AppelJpeg(Travail\codeur, 2, @b2(0))
      If r = -2
        Travail\resultat = #ErrArret
      ElseIf r <> Travail\tailleJpeg
        Travail\resultat = #ErrVerif
      ElseIf CompareMemory(*relu, Travail\jpeg, Travail\tailleJpeg) = 0
        Travail\resultat = #ErrVerif
      EndIf
    EndIf
    If *trav2 : FreeMemory(*trav2) : EndIf
    If *relu : FreeMemory(*relu) : EndIf
  EndIf
  If Travail\resultat = #Bon
    *tete = AllocateMemory(#TailleTete)
    *taille = AllocateMemory(8)
    PokeS(*tete, "PBSIC", 5, #PB_Ascii | #PB_String_NoZero)
    PokeA(*tete + 5, #VersionFormat1) : PokeA(*tete + 6, Travail\codeur) : PokeA(*tete + 7, 0)   ; (bêta 6.4.1) la version 1 (la 6.4 écrivait la 2 par erreur)
    PokeA(*tete + 8, 0) : PokeA(*tete + 9, 3)
    PokeL(*tete + 10, Travail\W) : PokeL(*tete + 14, Travail\H)
    PokeL(*tete + 18, CalculCRC32(Travail\jpeg, Travail\tailleJpeg)) : PokeL(*tete + 22, 8 + n)
    PokeQ(*taille, Travail\tailleJpeg)
    f = CreateFile(#PB_Any, Travail\fichierSortie)
    If f
      If WriteData(f, *tete, #TailleTete) <> #TailleTete Or WriteData(f, *taille, 8) <> 8 Or WriteData(f, *sortie, n) <> n
        Travail\resultat = #ErrFichier
      EndIf
      CloseFile(f)
      Travail\tailleFichier = #TailleTete + 8 + n
    Else
      Travail\resultat = #ErrFichier
    EndIf
    FreeMemory(*tete) : FreeMemory(*taille)
  EndIf
  If *sortie : FreeMemory(*sortie) : EndIf
  PostEvent(#Ev_Fini)
EndProcedure

; Le fil de la décompression d'un JPEG : JpegCM3 (codeur 21) ou JpegCM2 (codeur 20) refait le .jpg, son empreinte est contrôlée, il est enregistré tel quel
Procedure FilDecompressionJpeg(rien)
  Protected Dim b.q(7)
  Protected mem.q, r.q, *trav, taille.q, f
  Travail\resultat = #Bon
  Travail\etape = 4 : Travail\lignes = 0 : Travail\debutEtape = ElapsedMilliseconds()
  taille = 0
  If Travail\tailleFlux > 8 : taille = PeekQ(Travail\flux) : EndIf
  If taille <= 0 Or taille > (1 << 40)
    Travail\resultat = #ErrFormat
  Else
    b(2) = Travail\flux + 8 : b(3) = Travail\tailleFlux - 8
    mem = AppelJpeg(Travail\codeur, 3, @b(0))
    Travail\nbBlocs = AppelJpeg(Travail\codeur, 5, @b(0))
    If Travail\jpeg : FreeMemory(Travail\jpeg) : Travail\jpeg = 0 : EndIf
    If mem > 0 : *trav = AllocateMemory(mem + 64, #PB_Memory_NoClear) : EndIf
    Travail\jpeg = AllocateMemory(taille + 64, #PB_Memory_NoClear)
    If mem < 1
      Travail\resultat = #ErrFormat
    ElseIf *trav = 0 Or Travail\jpeg = 0
      Travail\resultat = #ErrMemoire
    Else
      b(0) = *trav : b(1) = mem + 64 : b(4) = Travail\jpeg : b(5) = taille + 64
      b(6) = @Travail\lignes : b(7) = @Travail\arret
      r = AppelJpeg(Travail\codeur, 2, @b(0))
      If r = -2
        Travail\resultat = #ErrArret
      ElseIf r <> taille
        Travail\resultat = #ErrCodeur
      ElseIf CalculCRC32(Travail\jpeg, taille) <> Travail\crcAttendu
        Travail\resultat = #ErrEmpreinte
      Else
        Travail\tailleJpeg = taille
        f = CreateFile(#PB_Any, Travail\fichierSortie)
        If f
          If WriteData(f, Travail\jpeg, taille) <> taille : Travail\resultat = #ErrFichier : EndIf
          CloseFile(f)
        Else
          Travail\resultat = #ErrFichier
        EndIf
      EndIf
    EndIf
    If *trav : FreeMemory(*trav) : EndIf
  EndIf
  PostEvent(#Ev_Fini)
EndProcedure

; Lance la compression d'un fichier JPEG par JpegCM3 (bêta 6.0) ; #False s'il ne sait pas le lire (alors : ses pixels)
Procedure LancerCompressionJpeg(fichier.s)
  Protected f, taille.q, *octets
  Protected Dim b.q(7)
  f = ReadFile(#PB_Any, FichierSource)
  If f = 0 : ProcedureReturn #False : EndIf
  taille = Lof(f)
  *octets = AllocateMemory(taille + 64)
  If *octets = 0 Or ReadData(f, *octets, taille) <> taille
    CloseFile(f)
    If *octets : FreeMemory(*octets) : EndIf
    ProcedureReturn #False
  EndIf
  CloseFile(f)
  b(2) = *octets : b(3) = taille
  If JpegCM3(0, @b(0)) < 1             ; il ne le lit pas : ses pixels, comme avant
    FreeMemory(*octets)
    ProcedureReturn #False
  EndIf
  If Travail\jpeg : FreeMemory(Travail\jpeg) : EndIf
  Travail\jpeg = *octets : Travail\tailleJpeg = taille
  Travail\type = 5 : Travail\fichierSortie = fichier
  Travail\W = ImageWidth(ImageSource) : Travail\H = ImageHeight(ImageSource) : Travail\NC = 3
  Travail\codeur = #CodeurJpeg3 : Travail\qualite = 0 : Travail\nbBlocs = 0
  If GetGadgetState(#G_Maximum) And GetGadgetState(#G_Extreme) : Travail\codeur = #CodeurJpeg4 : EndIf   ; (bêta 6.1) le mode JPEG maximum
  Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\debut = ElapsedMilliseconds()
  SetGadgetText(#G_Resultat, "")
  Occupe(#True)
  FilTravail = CreateThread(@FilCompressionJpeg(), 0)
  If FilTravail = 0
    Occupe(#False) : Demander("Impossible de lancer le travail.", #PB_MessageRequester_Error, 0)
  EndIf
  ProcedureReturn #True
EndProcedure

Procedure LancerCompression()
  Protected fichier.s, W, H, n.q, *rgba, i.q, opaque = #True, *p, *q, enMeme, libre.q, enMemeT, claudeVoulu, plan.PlanMem, enMemeM
  If ImageSource = 0 : ProcedureReturn : EndIf
  If LotMode   ; (bêta 9.8) la file d'attente : le nom est déjà choisi, aucune question
    fichier = LotSortie
  Else
    fichier = SaveFileRequester("Enregistrer le fichier compressé", GetPathPart(FichierSource) + GetFilePart(FichierSource, #PB_FileSystem_NoExtension) + ".pbsic", "Image compressée (*.pbsic)|*.pbsic", 0)
    If fichier = "" : ProcedureReturn : EndIf
    If LCase(GetExtensionPart(fichier)) <> "pbsic" : fichier + ".pbsic" : EndIf
    If FileSize(fichier) >= 0
      If Demander("Ce fichier existe déjà. Le remplacer?" + #LF$ + fichier, #PB_MessageRequester_YesNo, #PB_MessageRequester_No) <> #PB_MessageRequester_Yes
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  Travail\jfif = 0                      ; (bêta 10.0) remis à zéro pour toutes les compressions
  If SourceJpeg                        ; (bêta 5.3) un fichier JPEG : rangé tel quel par JpegCM2
    If LancerCompressionJpeg(fichier) : ProcedureReturn : EndIf
  EndIf
  W = ImageWidth(ImageSource) : H = ImageHeight(ImageSource) : n = W * H
  *rgba = AllocateMemory(n * 4 + 64)
  If *rgba = 0 Or LirePixels(ImageSource, *rgba) = #False
    Demander("Impossible de lire les pixels de cette image.", #PB_MessageRequester_Error, 0)
    If *rgba : FreeMemory(*rgba) : EndIf
    ProcedureReturn
  EndIf
  For i = 0 To n - 1
    If PeekA(*rgba + i * 4 + 3) <> 255 : opaque = #False : Break : EndIf
  Next
  If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
  If opaque                                    ; pas de transparence : 3 canaux (RGB)
    *p = *rgba : *q = *rgba
    For i = 0 To n - 1
      PokeA(*q, PeekA(*p)) : PokeA(*q + 1, PeekA(*p + 1)) : PokeA(*q + 2, PeekA(*p + 2))
      *p + 4 : *q + 3
    Next
    Travail\NC = 3
  Else
    Travail\NC = 4
  EndIf
  Travail\type = 1 : Travail\fichierSortie = fichier : Travail\W = W : Travail\H = H : Travail\pixels = *rgba
  If GetGadgetState(#G_PM1) : Travail\qualite = 1
  ElseIf GetGadgetState(#G_PM2) : Travail\qualite = 2
  ElseIf GetGadgetState(#G_PM4) : Travail\qualite = 4
  ElseIf GetGadgetState(#G_PM8) : Travail\qualite = 8     ; (bêta 5.9)
  ElseIf GetGadgetState(#G_PM16) : Travail\qualite = 16
  ElseIf GetGadgetState(#G_PM32) : Travail\qualite = 32
  Else : Travail\qualite = 0
  EndIf
  If Travail\qualite > 0 : Travail\degrades = GetGadgetState(#G_Degrades) : Else : Travail\degrades = 0 : EndIf
  If Travail\qualite = 0 And (GetGadgetState(#G_TresRapide) Or GetGadgetState(#G_Rapide))   ; (bêta 8) « Très rapide » : le codeur ImageTR, sans perte ; (bêta 8.2) « Rapide » sans perte : le même, niveau 1
    Travail\type = 7 : Travail\codeur = #CodeurTresRapide
    Travail\trNiveau = Bool(GetGadgetState(#G_Rapide))
    Travail\trCoeurs = NbLogiques
    If GetGadgetState(#G_Coeurs) > 0 : Travail\trCoeurs = Val(GetGadgetText(#G_Coeurs)) : EndIf
    If Travail\trCoeurs < 1 : Travail\trCoeurs = 1 : EndIf
    Travail\arret = 0 : Travail\lignes = 0 : Travail\trLignesV = 0 : Travail\etape = 0 : Travail\debut = ElapsedMilliseconds()
    SetGadgetText(#G_Resultat, "")
    Occupe(#True)
    FilTravail = CreateThread(@FilCompressionTR(), 0)
    If FilTravail = 0
      Occupe(#False) : Demander("Impossible de lancer le travail.", #PB_MessageRequester_Error, 0)
    EndIf
    ProcedureReturn
  EndIf
  Travail\grille = 0                   ; (bêta 5.4) « Grille » : la grille de pas 2N + 1, puis l'image des numéros, sans perte
  Travail\grilleAuto = 0 : Travail\partLisse = -1
  Travail\zones = 0                     ; (bêta 5.6) « Grille: zones » : le délavé par zones, puis l'image refaite sans perte
  If Travail\qualite > 0 And GetGadgetState(#G_Grille) = 3
    If ZonesDelaver(Travail\pixels, W, H, Travail\NC, Travail\qualite, @Travail\zonesParts)
      Travail\zones = Travail\qualite : Travail\qualite = 0 : Travail\degrades = 0
      If Travail\zones <> 2               ; (bêta 5.8) ±1 et ±4 : couleurs multiples de 3 : on range leurs numéros (÷ 3)
        Travail\grille = 3
        GrilleVersNumeros(Travail\pixels, n * Travail\NC, Travail\NC, 3)
      EndIf
    EndIf
  EndIf
  If Travail\qualite > 0 And (GetGadgetState(#G_Grille) = 1 Or GetGadgetState(#G_Grille) = 2)
    If GetGadgetState(#G_Grille) = 2     ; (bêta 5.5) « Auto » : la grille seulement si l'image a peu de zones lisses
      Travail\grilleAuto = 1
      Travail\partLisse = PartLisse(Travail\pixels, W, H, Travail\NC)
    EndIf
    If Travail\grilleAuto = 0 Or Travail\partLisse < #SeuilLisse
      Travail\grille = 2 * Travail\qualite + 1 : Travail\qualite = 0 : Travail\degrades = 0
      GrilleVersNumeros(Travail\pixels, n * Travail\NC, Travail\NC, Travail\grille)
    EndIf
  EndIf
  If GetGadgetState(#G_Maximum)
    Travail\codeur = #CodeurMaximum : Travail\grand = 0 : Travail\extreme = GetGadgetState(#G_Extreme)
  Else
    Travail\codeur = #CodeurRapide : Travail\grand = 0 : Travail\extreme = 0
  EndIf
  Travail\duo = Bool(Travail\extreme And Travail\codeur = #CodeurMaximum And GetGadgetState(#G_Duo))   ; (bêta 4.7) ; (bêta 4.8) aussi en ±N
  Travail\reseau = Bool(Travail\codeur = #CodeurMaximum And GetGadgetState(#G_Reseau))                   ; (bêta 5.2)
  Travail\verifier = GetGadgetState(#G_Verifier)
  ; (bêta 9.9) image sortie d'un Photo CD Kodak : ses trois plans d'origine seront rangés à la place du rouge, vert, bleu
  ; (AppelOrigine). Le Duo, le Trio et ClaudeImg2 rangent le rouge, vert, bleu : pas pour ces images.
  Travail\origine = 0
  If Travail\codeur = #CodeurMaximum And Travail\qualite = 0 And Travail\grille = 0 And Travail\zones = 0 And Travail\NC = 3
    Travail\origine = EstOrigine(Travail\pixels, W, H)
    If Travail\origine : Travail\duo = 0 : EndIf
  EndIf
  ; (bêta 10.0) image sortie d'un JPEG : ses plans Y, Cb, Cr prennent la place des pixels, maintenant, avant tout le reste
  ; (les essais, la mémoire des réglages, le Duo, le Trio et ClaudeImg2 travaillent sur les plans)
  If Travail\codeur = #CodeurMaximum And Travail\qualite = 0 And Travail\grille = 0 And Travail\zones = 0 And Travail\NC = 3 And Travail\origine = 0
    PlansJpeg(Travail\pixels, W, H)
  EndIf
  ; codeurs maximum en même temps : la compression, sa relecture («Vérifier»), le sans perte («Dégradés préservés»)
  enMeme = (1 + Bool(Travail\qualite > 0 And Travail\degrades)) * (1 + Bool(Travail\verifier))
  If Travail\codeur = #CodeurMaximum And Travail\qualite = 0 : enMeme = 2 * (1 + Bool(Travail\verifier)) : EndIf   ; (bêta 8.6) le Maximum seul aussi   ; (bêta 4.5) deux réglages en même temps ; (bêta 7.0) Réseau aussi
  If Travail\duo And Travail\qualite > 0 : enMeme = enMeme * 2 : EndIf   ; (bêta 4.8) ±N en duo : chaque codage avec son esclave
  If Travail\codeur = #CodeurMaximum   ; (bêta 4.6) mémoire : Auto ou imposée
    Travail\grand = MemoireChoisie(W, H, Travail\NC, enMeme)
    If Travail\grand < 0 : FreeMemory(Travail\pixels) : Travail\pixels = 0 : ProcedureReturn : EndIf
    If OuvrirReglages()                  ; (bêta 4.6.1) le niveau choisi est retenu
      PreferenceGroup("Niveau") : WritePreferenceInteger("Choix", GetGadgetState(#G_GrandeMem))
      ClosePreferences()
    EndIf
  EndIf
  ; (bêta 6.4) « ClaudeImg2 aussi » : sans perte, image sans transparence, effort Maximum. (bêta 6.7) Le Trio (notre
  ; codeur et ClaudeImg2 mêlés), ou ClaudeImg2 seul si la mémoire ne permet pas le Trio. (bêta 6.6) Extrême + Duo en sans
  ; perte : un 2e duo, l'image lue par colonnes, en même temps, si la mémoire le permet. (bêta 6.7) Le même calcul que la
  ; fenêtre (PlanMemoire) : ClaudeImg2 (ou le Trio) d'abord, puis le 2e duo avec ce qui reste.
  Travail\claude = 0 : Travail\trio = 0 : claudeVoulu = 0 : Travail\quatuor = 0
  If GetGadgetState(#G_ClaudeImg2) And Travail\codeur = #CodeurMaximum And Travail\qualite = 0 And Travail\grille = 0 And Travail\zones = 0 And Travail\origine = 0   ; (bêta 9.9) pas pour une image Photo CD
    If Travail\NC <> 3
      Demander("ClaudeImg2 ne range que les images sans transparence: il ne sera pas essayé pour celle-ci.", #PB_MessageRequester_Info, 0)
    ElseIf W > 65535 Or H > 65535
      Demander("ClaudeImg2 ne range que les images de 65535 pixels de côté au plus: il ne sera pas essayé pour celle-ci.", #PB_MessageRequester_Info, 0)
    Else
      claudeVoulu = 1
    EndIf
  EndIf
  ; (bêta 6.8) la mémoire des réglages : cette image, déjà compressée avec les mêmes options ? Alors seul le gagnant est
  ; refait, avec les réglages retenus (pas d'essais), au même niveau de mémoire (le niveau se choisit comme avant)
  Travail\memCle = "" : Travail\memGagnant = "" : Travail\memR = 0 : Travail\memSecond = 0 : Travail\memTaille = 0 : Travail\memTemps = 0
  Travail\memRtrouve = 0 : Travail\memRetenu = ""
  If Travail\codeur = #CodeurMaximum     ; (bêta 6.9) aussi les ±N, la grille et les zones
    Travail\memCle = CleMemoire(Travail\pixels, W, H, Travail\NC, claudeVoulu | (Bool(claudeVoulu And GetGadgetState(#G_Quatuor)) << 1))   ; (bêta 10.1) bit 1 : le Quatuor
    If FindMapElement(MemReglages(), Travail\memCle)
      If MemReglages()\gagnant <> "T" Or claudeVoulu
        Travail\memGagnant = MemReglages()\gagnant : Travail\memR = MemReglages()\r : Travail\memSecond = MemReglages()\second
        Travail\memTaille = MemReglages()\taille : Travail\memTemps = MemReglages()\temps
      EndIf
    EndIf
  EndIf
  libre = MemoryStatus(#PB_System_FreePhysical)
  If libre <= 0 : libre = 1099511627776 : EndIf   ; mémoire libre inconnue (1 To) : on essaie le meilleur réglage
  If Travail\memGagnant = "T"                     ; (bêta 6.8) seul le Trio (sa vérification se fait après)
    PlanMemoire(@plan, W, H, Travail\NC, 0, Travail\grand, 0, 1, libre)
    If plan\trio = 0 : Travail\memGagnant = "" : EndIf   ; il ne tient plus dans la mémoire libre : tout refaire
  ElseIf Travail\memGagnant <> ""                 ; (bêta 6.8) seul le gagnant
    enMemeM = enMeme
    If Travail\memGagnant = "EL" Or Travail\memGagnant = "EC" Or Travail\memGagnant = "S" : enMemeM = 1 + Bool(Travail\verifier) : EndIf
    If Travail\memGagnant = "Q" Or Travail\memGagnant = "L" : enMemeM = (1 + Bool(Travail\verifier)) * (1 + Travail\duo) : EndIf   ; (bêta 6.9) ±N : un seul codage (en duo : avec son esclave)
    PlanMemoire(@plan, W, H, Travail\NC, enMemeM, Travail\grand, 0, 0, libre)
  EndIf
  If Travail\memGagnant = ""
    PlanMemoire(@plan, W, H, Travail\NC, enMeme, Travail\grand, Bool(Travail\duo And Travail\qualite = 0 And Travail\codeur = #CodeurMaximum), claudeVoulu, libre)
    If claudeVoulu And plan\claude = 0
      Demander("Pas assez de mémoire libre pour ClaudeImg2 en plus de notre codeur (il lui faut au moins " + Go(ClaudeImg2::Memoire(W, H, 25)) + "): il ne sera pas essayé.", #PB_MessageRequester_Info, 0)
    EndIf
  EndIf
  If plan\claude
    Travail\claude = 1 : Travail\trio = plan\trio : Travail\grandTrio = plan\mT
    Travail\quatuor = Bool(Travail\trio And GetGadgetState(#G_Quatuor))   ; (bêta 10.1) le Quatuor
    CI2\W = W : CI2\H = H : CI2\tables = plan\tables : CI2\essais = 0 : CI2\lignes = 0 : CI2\octets = 0 : CI2\taille = 0 : CI2\etape = 0 : CI2\temps = 0
    CI2\debutCodage = 0 : CI2\debutVerif = 0 : CI2\filsCodage = 0 : CI2\tailleTrio = 0
    CI2\pixels = 0 : CI2\sortie = 0 : CI2\enTete = 0
    CI2\fils = ((libre - plan\tL - plan\tC) / 10 * 9) / 734003200   ; (bêta 6.6) ClaudeImg2 seul : ses essais en même temps (environ 700 Mo chacun)
    If CI2\fils > NbLogiques : CI2\fils = NbLogiques : EndIf
    If CI2\fils > 13 : CI2\fils = 13 : EndIf
    If CI2\fils < 1 : CI2\fils = 1 : EndIf
  EndIf
  Travail\duoColonnes = plan\duoColonnes : Travail\grandColonnes = Travail\grand : Travail\duoColonnesPas = 0
  If plan\duoColonnes : Travail\grandColonnes = plan\mC : EndIf
  If Travail\duo And Travail\qualite = 0 And Travail\codeur = #CodeurMaximum And plan\duoColonnes = 0 And Travail\memGagnant = "" : Travail\duoColonnesPas = 1 : EndIf
  enMemeT = plan\codages
  If n > 1920 * 1080 And AvertirGrandeImage(W, H, Travail\NC, @plan) = #False   ; (bêta 4.6) très grande image : prévenir ; (bêta 6.7) tout ce qui tourne
    FreeMemory(Travail\pixels) : Travail\pixels = 0
    ProcedureReturn
  EndIf
  Travail\coeursSeul = CoeursChoisis(2)   ; (bêta 6.7) la vérification du Trio (notre codeur et ClaudeImg2 seuls)
  Travail\coeurs = CoeursChoisis(enMemeT, Bool(Travail\verifier = 0 And enMemeT = 2))   ; (bêta 8.9) deux compressions : 6 cœurs + 2 fils des moindres carrés chacune ; (bêta 6.6) enMemeT : avec le 2e duo, 4 codages en même temps (8 avec «Vérifier») ; (bêta 6.7) et le maître du Trio
  Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\essaisFaits = 0 : Travail\nbEssais = 0
  Travail\debut = ElapsedMilliseconds() : Travail\tempsEssais = 0
  FillMemory(@CandQ, SizeOf(Candidat), 0) : FillMemory(@CandL, SizeOf(Candidat), 0) : Deux = 0
  FillMemory(@CandQE, SizeOf(Candidat), 0) : FillMemory(@CandLE, SizeOf(Candidat), 0)   ; (bêta 4.8)
  FillMemory(@CandT, SizeOf(Candidat), 0)   ; (bêta 6.7)
  SetGadgetText(#G_Resultat, "")
  Occupe(#True)
  FilTravail = CreateThread(@FilCompression(), 0)
  If FilTravail = 0
    Occupe(#False) : Demander("Impossible de lancer le travail.", #PB_MessageRequester_Error, 0)
  EndIf
EndProcedure

Procedure LancerDecompression()
  Protected f, *tete, ext.s, fichier.s, defaut.s, motif.s, t.q, libre.q
  If FichierPbsic = "" : ProcedureReturn : EndIf
  If CodeurDuPbsic(FichierPbsic) = #CodeurJpeg Or CodeurDuPbsic(FichierPbsic) = #CodeurJpeg3 Or CodeurDuPbsic(FichierPbsic) = #CodeurJpeg4   ; (bêta 5.3) ; (6.0) un JPEG rangé : il revient en .jpg, exact
    ext = "jpg" : motif = "Image JPEG (*.jpg)|*.jpg;*.jpeg"
  Else
    Select GetGadgetState(#G_Format)
      Case 1 : ext = "bmp" : motif = "Image BMP (*.bmp)|*.bmp"
      Case 2 : ext = "jpg" : motif = "Image JPEG (*.jpg)|*.jpg;*.jpeg"
      Default : ext = "png" : motif = "Image PNG (*.png)|*.png"
    EndSelect
  EndIf
  ; «_refaite» : pour ne pas proposer d'écraser l'image d'origine, qui porte souvent le même nom
  defaut = GetPathPart(FichierPbsic) + GetFilePart(FichierPbsic, #PB_FileSystem_NoExtension) + "_refaite." + ext
  If LotMode   ; (bêta 9.8) la file d'attente : le nom est déjà choisi, aucune question
    fichier = LotSortie
  Else
    fichier = SaveFileRequester("Enregistrer l'image refaite", defaut, motif, 0)
    If fichier = "" : ProcedureReturn : EndIf
    If GetExtensionPart(fichier) = "" : fichier + "." + ext : EndIf
    If FileSize(fichier) >= 0
      If Demander("Ce fichier existe déjà. Le remplacer?" + #LF$ + fichier, #PB_MessageRequester_YesNo, #PB_MessageRequester_No) <> #PB_MessageRequester_Yes
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  f = ReadFile(#PB_Any, FichierPbsic)
  If f = 0 : Demander(TexteErreur(#ErrFichier), #PB_MessageRequester_Error, 0) : ProcedureReturn : EndIf
  *tete = AllocateMemory(#TailleTete)
  If ReadData(f, *tete, #TailleTete) <> #TailleTete Or PeekS(*tete, 5, #PB_Ascii) <> "PBSIC" Or PeekA(*tete + 5) < 1 Or PeekA(*tete + 5) > #VersionFormat
    CloseFile(f) : FreeMemory(*tete)
    Demander(TexteErreur(#ErrFormat), #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  Travail\codeur = PeekA(*tete + 6) : Travail\qualite = PeekA(*tete + 7) : Travail\grand = PeekA(*tete + 8)
  Travail\grille = 0
  If Travail\qualite & $80 : Travail\grille = Travail\qualite & $7F : Travail\qualite = 0 : EndIf   ; (bêta 5.4) « Grille »
  Travail\jfif = 0                    ; (bêta 10.0) image sortie d'un JPEG : octet 7 = $40 + variante
  If (Travail\qualite & $C0) = $40 : Travail\jfif = (Travail\qualite & $3F) + 1 : Travail\qualite = 0 : EndIf
  Travail\NC = PeekA(*tete + 9) : Travail\W = PeekL(*tete + 10) : Travail\H = PeekL(*tete + 14)
  Travail\crcAttendu = PeekL(*tete + 18) : Travail\tailleFlux = PeekL(*tete + 22) & $FFFFFFFF
  FreeMemory(*tete)
  If (Travail\codeur <> #CodeurRapide And Travail\codeur <> #CodeurMaximum And Travail\codeur <> #CodeurJpeg And Travail\codeur <> #CodeurJpeg3 And Travail\codeur <> #CodeurJpeg4 And Travail\codeur <> #CodeurClaudeImg2 And Travail\codeur <> #CodeurTrio And Travail\codeur <> #CodeurTresRapide) Or (Travail\NC <> 3 And Travail\NC <> 4) Or ((Travail\codeur = #CodeurClaudeImg2 Or Travail\codeur = #CodeurTrio) And Travail\NC <> 3) Or Travail\W <= 0 Or Travail\H <= 0 Or Travail\tailleFlux <= 0 Or Lof(f) < #TailleTete + Travail\tailleFlux
    CloseFile(f)
    Demander(TexteErreur(#ErrFormat) + " (fichier coupé ou abîmé)", #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  If Travail\flux : FreeMemory(Travail\flux) : Travail\flux = 0 : EndIf
  If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
  Travail\flux = AllocateMemory(Travail\tailleFlux + 64)
  If Travail\flux = 0 Or ReadData(f, Travail\flux, Travail\tailleFlux) <> Travail\tailleFlux
    CloseFile(f) : Demander(TexteErreur(#ErrFichier), #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  If Travail\jfifExc : FreeMemory(Travail\jfifExc) : Travail\jfifExc = 0 : EndIf
  If Travail\jfif                      ; (bêta 10.0) la fin du fichier : les exceptions
    Travail\jfifN = ReadLong(f) & $FFFFFFFF : Travail\jfifTaille = ReadLong(f) & $FFFFFFFF
    If Travail\jfifTaille >= 4 And Travail\jfifTaille <= Lof(f) - Loc(f) : Travail\jfifExc = AllocateMemory(Travail\jfifTaille + 64) : EndIf
    If Travail\jfifExc = 0 Or ReadData(f, Travail\jfifExc, Travail\jfifTaille) <> Travail\jfifTaille
      CloseFile(f) : Demander(TexteErreur(#ErrFormat) + " (fichier coupé ou abîmé)", #PB_MessageRequester_Error, 0)
      ProcedureReturn
    EndIf
  EndIf
  CloseFile(f)
  ; (bêta 6.9.1) les « lignes » que parcourt la relecture : un flux de notre codeur lu par colonnes (versions 12 et plus,
  ; octet des options : bit 2) avance colonne par colonne (autant que la largeur de l'image)
  Travail\lignesFlux = Travail\H
  If Travail\codeur = #CodeurMaximum And Travail\tailleFlux >= 3
    If (PeekA(Travail\flux) & 15) >= 12 And (PeekA(Travail\flux + 2) & 4) <> 0 : Travail\lignesFlux = Travail\W : EndIf
  EndIf
  If Travail\codeur = #CodeurTrio           ; (bêta 6.7) le Trio : notre codeur et ClaudeImg2, la mémoire des deux
    t = 0
    If Travail\tailleFlux >= #QuatuorTete + 33 : t = ClaudeImg2::MemoireDuFlux(Travail\flux + TeteTrio(Travail\flux), Travail\tailleFlux - TeteTrio(Travail\flux)) : EndIf   ; (bêta 10.1) TeteTrio
    If t > 0 : t = t + TailleCodeurMax(Travail\W, Travail\H, 3, (Travail\grand >> 2) & 7) : EndIf
    libre = MemoryStatus(#PB_System_FreePhysical)
    If t > 0 And libre > 0 And t > libre
      If Demander("Ce fichier du Trio demande " + Go(t) + " de mémoire pour être relu (notre codeur et ClaudeImg2), plus que la mémoire libre du PC (" + Go(libre) + "). La relecture risque d'échouer ou d'être très lente. Continuer?", #PB_MessageRequester_YesNo, #PB_MessageRequester_No) <> #PB_MessageRequester_Yes
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  If Travail\codeur = #CodeurClaudeImg2      ; (bêta 6.4) ClaudeImg2 demande la même mémoire qu'à la compression
    t = ClaudeImg2::MemoireDuFlux(Travail\flux, Travail\tailleFlux) : libre = MemoryStatus(#PB_System_FreePhysical)
    If t > 0 And libre > 0 And t > libre
      If Demander("Ce fichier de ClaudeImg2 demande " + Go(t) + " de mémoire pour être relu, plus que la mémoire libre du PC (" + Go(libre) + "). La relecture risque d'échouer ou d'être très lente. Continuer?", #PB_MessageRequester_YesNo, #PB_MessageRequester_No) <> #PB_MessageRequester_Yes
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  If Travail\codeur = #CodeurJpeg Or Travail\codeur = #CodeurJpeg3 Or Travail\codeur = #CodeurJpeg4   ; (bêta 5.3) un fichier JPEG : JpegCM2, (6.0) JpegCM3 ou (6.1) JpegCM4 le refait
    Travail\type = 6 : Travail\fichierSortie = fichier
    Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\nbBlocs = 0 : Travail\debut = ElapsedMilliseconds()
    SetGadgetText(#G_Resultat, "")
    Occupe(#True)
    FilTravail = CreateThread(@FilDecompressionJpeg(), 0)
    If FilTravail = 0
      Occupe(#False) : Demander("Impossible de lancer le travail.", #PB_MessageRequester_Error, 0)
    EndIf
    ProcedureReturn
  EndIf
  Travail\trCoeurs = NbLogiques        ; (bêta 8) « Très rapide » : le réglage « Cœurs », ou tous
  If GetGadgetState(#G_Coeurs) > 0 : Travail\trCoeurs = Val(GetGadgetText(#G_Coeurs)) : EndIf
  If Travail\trCoeurs < 1 : Travail\trCoeurs = 1 : EndIf
  Travail\type = 2 : Travail\fichierSortie = fichier
  If Travail\codeur = #CodeurMaximum And (PeekA(Travail\flux) & 15) > #VersionFluxMax   ; (bêta 4.9) fichier d'une version plus récente
    Demander("Ce fichier a été fait par une version plus récente du programme: cette version ne sait pas le relire.", #PB_MessageRequester_Error, 0)
    ProcedureReturn
  EndIf
  Travail\duo = Bool(Travail\codeur = #CodeurMaximum And EstDuo(PeekA(Travail\flux)))   ; (bêta 4.7) flux duo ; (bêta 5.0) versions 5, 7 et 11
  Travail\trio = Bool(Travail\codeur = #CodeurTrio)   ; (bêta 6.7) notre codeur et ClaudeImg2 ensemble
  Travail\coeurs = CoeursChoisis(1 + Travail\duo + Travail\trio)
  Travail\arret = 0 : Travail\lignes = 0 : Travail\etape = 0 : Travail\debut = ElapsedMilliseconds()
  SetGadgetText(#G_Resultat, "")
  Travail\trNiveau = 0                 ; (bêta 8.2) un fichier du codeur « Très rapide » : son niveau (pour le texte du résultat)
  If Travail\codeur = #CodeurTresRapide And Travail\tailleFlux >= 2 : Travail\trNiveau = (PeekA(Travail\flux + 1) >> 4) & 1 : EndIf
  Occupe(#True)
  FilTravail = CreateThread(@FilDecompression(), 0)
  If FilTravail = 0
    Occupe(#False) : Demander("Impossible de lancer le travail.", #PB_MessageRequester_Error, 0)
  EndIf
EndProcedure

; (bêta 6.4) La part faite par ClaudeImg2, de 0 à 1 : ses 12 essais comptent pour 5 %, puis sa compression ; pendant la
; vérification de son fichier, la part relue
; ---------------------------------------------------------------- (bêta 9.8) la file d'attente
; Plusieurs images choisies ensemble : « Compresser… » appelle LotLancer(1) au lieu de LancerCompression. Plusieurs fichiers
; .pbsic : « Décompresser… » appelle LotLancer(2). Chaque fichier passe par le chemin habituel (OuvrirImage puis
; LancerCompression, ou OuvrirPbsic puis LancerDecompression) : mêmes réglages, mêmes contrôles qu'à la main. À la fin de
; chaque travail (#Ev_Fini, après TravailFini), LotApres note le résultat et LotSuivant lance le fichier suivant.

; le fichier à écrire pour ce fichier d'entrée, dans le dossier choisi (sans regarder s'il existe déjà)
Procedure.s LotNomSortie(source.s, mode)
  Protected ext.s = "pbsic", c
  If mode = 2
    c = CodeurDuPbsic(source)
    If c = #CodeurJpeg Or c = #CodeurJpeg3 Or c = #CodeurJpeg4   ; un JPEG rangé tel quel revient en .jpg
      ext = "jpg"
    Else
      Select GetGadgetState(#G_Format)
        Case 1 : ext = "bmp"
        Case 2 : ext = "jpg"
        Default : ext = "png"
      EndSelect
    EndIf
  EndIf
  ProcedureReturn LotDossier + GetFilePart(source, #PB_FileSystem_NoExtension) + "." + ext
EndProcedure

; un nom libre : « nom (2).ext », « nom (3).ext »… (ni sur le disque, ni déjà écrit par cette file)
Procedure.s LotLibre(chemin.s)
  Protected k = 2, base.s, ext.s, libre.s = chemin
  base = GetPathPart(chemin) + GetFilePart(chemin, #PB_FileSystem_NoExtension)
  ext = "." + GetExtensionPart(chemin)
  While FileSize(libre) >= 0 Or FindMapElement(LotNoms(), LCase(libre)) <> 0
    libre = base + " (" + Str(k) + ")" + ext
    k + 1
  Wend
  ProcedureReturn libre
EndProcedure

Procedure LotLigne(texte.s)              ; une ligne de plus dans le rapport
  LotRapport + texte + #CRLF$
EndProcedure

; la file est finie (ou arrêtée) : le résumé dans la fenêtre, le rapport dans le dossier
Procedure LotFin(arrete)
  Protected texte.s, f, rapport.s, pas = LotTotal - LotBons
  If arrete
    ForEach Lot()
      LotLigne("-  " + GetFilePart(Lot()) + ": pas commencé (file arrêtée)")
      LotEchecs + GetFilePart(Lot()) + ", "
    Next
    texte = "File d'attente arrêtée: "
  Else
    texte = "File d'attente finie: "
  EndIf
  If LotMode = 1
    texte + Str(LotBons) + " sur " + Str(LotTotal) + " images compressées en " + Duree(ElapsedMilliseconds() - LotDebut) + "."
    If LotOctetsAvant > 0 And LotBons > 0
      texte + " En tout: " + Nombre(LotOctetsAvant) + " octets -> " + Nombre(LotOctetsApres) + " octets (" + ReplaceString(StrD(100.0 * LotOctetsApres / LotOctetsAvant, 1), ".", ",") + "% de la taille des fichiers d'origine)."
    EndIf
  Else
    texte + Str(LotBons) + " sur " + Str(LotTotal) + " fichiers décompressés en " + Duree(ElapsedMilliseconds() - LotDebut) + "."
  EndIf
  If pas > 0
    If Right(LotEchecs, 2) = ", " : LotEchecs = Left(LotEchecs, Len(LotEchecs) - 2) : EndIf
    texte + #LF$ + "Pas faits (" + Str(pas) + "): " + Left(LotEchecs, 200)
    If Len(LotEchecs) > 200 : texte + "…" : EndIf
  EndIf
  rapport = LotDossier + "File d'attente PB-SuperImageCompressor " + FormatDate("%yyyy-%mm-%dd %hh-%ii-%ss", Date()) + ".txt"
  f = CreateFile(#PB_Any, rapport)
  If f
    WriteStringFormat(f, #PB_UTF8)
    WriteString(f, LotEntete + LotRapport + #CRLF$ + ReplaceString(texte, #LF$, #CRLF$) + #CRLF$, #PB_UTF8)
    CloseFile(f)
    texte + #LF$ + "Rapport (le détail de chaque fichier): " + rapport
  Else
    texte + #LF$ + "Dossier: " + LotDossier + " (le rapport n'a pas pu y être écrit)"
  EndIf
  SetGadgetText(#G_Resultat, texte)
  If arrete
    SetGadgetText(#G_Etat, "File d'attente arrêtée.")
  Else
    SetGadgetText(#G_Etat, "Terminé.")
  EndIf
  SetWindowTitle(#Fen, #NomLogiciel + " (" + #VersionLogiciel + ")")
  If LotMode = 1
    ClearList(ChoixImages())
  Else
    ClearList(ChoixPbsic())
  EndIf
  ClearList(Lot()) : ClearMap(LotNoms())
  LotMode = 0 : LotNote = "" : LotRapport = "" : LotEchecs = ""
EndProcedure

; lance le fichier suivant de la file ; un fichier qui ne peut pas être lancé est noté, et on passe au suivant
Procedure LotSuivant()
  Protected source.s, avant, ancien.s, ouvert
  While FirstElement(Lot())
    source = Lot()
    DeleteElement(Lot())
    LotNumero + 1 : LotSource = source : LotNote = "" : LotDebutFichier = ElapsedMilliseconds() : ouvert = #False
    LotSortie = LotNomSortie(source, LotMode)
    If FindMapElement(LotNoms(), LCase(LotSortie)) <> 0 Or (LotRemplace = 0 And FileSize(LotSortie) >= 0)
      If LotMode = 2                     ; une image refaite : « nom_refaite », comme à la main (l'image d'origine porte souvent ce nom)
        LotSortie = GetPathPart(LotSortie) + GetFilePart(LotSortie, #PB_FileSystem_NoExtension) + "_refaite." + GetExtensionPart(LotSortie)
      EndIf
      LotSortie = LotLibre(LotSortie)
    EndIf
    LotNoms(LCase(LotSortie)) = 1
    SetWindowTitle(#Fen, #NomLogiciel + " (" + #VersionLogiciel + ") - file d'attente: " + Str(LotNumero) + " sur " + Str(LotTotal))
    If LotMode = 1
      avant = ImageSource
      OuvrirImage(source)
      If ImageSource <> avant            ; l'image est ouverte (sinon l'ancienne reste : ne pas la recompresser)
        ouvert = #True
        SetGadgetText(#G_Infos, "[" + Str(LotNumero) + " sur " + Str(LotTotal) + "] " + GetGadgetText(#G_Infos))
        LancerCompression()
      EndIf
    Else
      ancien = FichierPbsic : FichierPbsic = ""
      OuvrirPbsic(source)
      If FichierPbsic <> ""
        ouvert = #True
        SetGadgetText(#G_InfosPbsic, "[" + Str(LotNumero) + " sur " + Str(LotTotal) + "] " + GetGadgetText(#G_InfosPbsic))
        LancerDecompression()
      Else
        FichierPbsic = ancien
      EndIf
    EndIf
    If FilTravail                        ; le travail est lancé : la suite à sa fin (LotApres)
      ProcedureReturn
    EndIf
    If LotNote = ""
      If ouvert
        LotNote = "le travail n'a pas pu être lancé."
      Else
        LotNote = "le fichier n'a pas pu être ouvert."
      EndIf
    EndIf
    LotEchecs + GetFilePart(source) + ", "
    LotLigne(Str(LotNumero) + ". " + GetFilePart(source) + ": PAS FAIT. " + LotNote)
  Wend
  LotFin(#False)
EndProcedure

; un travail de la file vient de finir (TravailFini a écrit son résultat dans la fenêtre) : le noter, puis la suite
Procedure LotApres()
  Protected etat.s = GetGadgetText(#G_Etat), avant.q, apres.q, passe.q = ElapsedMilliseconds() - LotDebutFichier
  If etat = "Terminé."
    LotBons + 1
    avant = FileSize(LotSource) : apres = FileSize(LotSortie)
    If avant > 0 And apres > 0 : LotOctetsAvant + avant : LotOctetsApres + apres : EndIf
    LotLigne(Str(LotNumero) + ". " + GetFilePart(LotSource) + " -> " + GetFilePart(LotSortie) + " (" + Duree(passe) + ")")
    LotLigne("   " + ReplaceString(GetGadgetText(#G_Resultat), #LF$, #CRLF$ + "   "))
  Else
    LotEchecs + GetFilePart(LotSource) + ", "
    LotLigne(Str(LotNumero) + ". " + GetFilePart(LotSource) + ": PAS FAIT. " + etat)
  EndIf
  If LotNote <> "" : LotLigne("   Note: " + LotNote) : EndIf
  If Travail\arret                       ; « Arrêter » : toute la file s'arrête
    LotFin(#True)
  Else
    LotSuivant()
  EndIf
EndProcedure

; « Compresser… » (mode 1) ou « Décompresser… » (mode 2) avec plusieurs fichiers choisis
Procedure LotLancer(mode)
  Protected dossier.s, n, deja, r, premier.s, texte.s, coches.s
  If FilTravail Or LotMode : ProcedureReturn : EndIf
  ClearList(Lot()) : ClearMap(LotNoms())
  If mode = 1
    ForEach ChoixImages()
      AddElement(Lot()) : Lot() = ChoixImages()
    Next
  Else
    ForEach ChoixPbsic()
      AddElement(Lot()) : Lot() = ChoixPbsic()
    Next
  EndIf
  n = ListSize(Lot())
  If n < 2 : ClearList(Lot()) : ProcedureReturn : EndIf
  FirstElement(Lot()) : premier = Lot()
  If mode = 1
    dossier = PathRequester(Str(n) + " images à compresser: choisis le dossier où ranger les fichiers .pbsic", GetPathPart(premier))
  Else
    dossier = PathRequester(Str(n) + " fichiers à décompresser: choisis le dossier où ranger les images refaites", GetPathPart(premier))
  EndIf
  If dossier = "" : ClearList(Lot()) : ProcedureReturn : EndIf
  If Right(dossier, 1) <> "\" And Right(dossier, 1) <> "/" : dossier + "\" : EndIf
  LotDossier = dossier
  ForEach Lot()
    If FileSize(LotNomSortie(Lot(), mode)) >= 0 : deja + 1 : EndIf
  Next
  LotRemplace = 0
  If deja
    texte = Str(deja) + " fichier(s) de même nom existent déjà dans ce dossier. Les garder?" + #LF$ + #LF$
    If mode = 1
      texte + "Oui: ils sont gardés; les nouveaux fichiers s'appelleront «nom (2).pbsic»." + #LF$ + "Non: ils sont remplacés."
    Else
      texte + "Oui: ils sont gardés; les images refaites s'appelleront «nom_refaite»." + #LF$ + "Non: ils sont remplacés (attention: ce sont peut-être tes images d'origine)."
    EndIf
    texte + #LF$ + "Annuler: rien n'est fait."
    r = MessageRequester(#NomLogiciel, texte, #PB_MessageRequester_YesNoCancel)   ; (« Oui », le bouton par défaut, ne détruit rien)
    If r = #PB_MessageRequester_Cancel : ClearList(Lot()) : ProcedureReturn : EndIf
    If r = #PB_MessageRequester_No : LotRemplace = 1 : EndIf
  EndIf
  LotEntete = #NomLogiciel + " (" + #VersionLogiciel + "): file d'attente, "
  If mode = 1
    LotEntete + "compression de " + Str(n) + " images" + #CRLF$ + "Réglages au départ: effort "
    If GetGadgetState(#G_TresRapide)
      LotEntete + "Très rapide"
    ElseIf GetGadgetState(#G_Rapide)
      LotEntete + "Rapide"
    Else
      LotEntete + "Maximum"
    EndIf
    If GetGadgetState(#G_SansPerte)
      LotEntete + ", sans perte"
    Else
      LotEntete + ", avec pertes (±N)"
    EndIf
    If GetGadgetState(#G_Extreme) : coches + " Extrême" : EndIf      ; (cochées, même si l'effort choisi ne s'en sert pas :
    If GetGadgetState(#G_Duo) : coches + " Duo" : EndIf              ;  le détail juste est sous chaque fichier du rapport)
    If GetGadgetState(#G_Reseau) : coches + " Réseau" : EndIf
    If GetGadgetState(#G_ClaudeImg2) : coches + " ClaudeImg2" : EndIf
    If GetGadgetState(#G_ClaudeImg2) And GetGadgetState(#G_Quatuor) : coches + " 4e voix" : EndIf   ; (bêta 10.1)
    If GetGadgetState(#G_Verifier) : coches + " Vérifier" : EndIf
    If coches = "" : coches = " aucune" : EndIf
    LotEntete + "; cases cochées:" + coches
  Else
    LotEntete + "décompression de " + Str(n) + " fichiers"
  EndIf
  LotEntete + #CRLF$ + "Date: " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()) + #CRLF$ + "Dossier: " + dossier + #CRLF$ + #CRLF$
  LotMode = mode : LotTotal = n : LotNumero = 0 : LotBons = 0 : LotOctetsAvant = 0 : LotOctetsApres = 0
  LotRapport = "" : LotEchecs = "" : LotNote = "" : LotDebut = ElapsedMilliseconds()
  LotSuivant()
EndProcedure

; dit, sous l'avancement, ce que feront « Compresser… » et « Décompresser… » quand plusieurs fichiers sont choisis
Procedure ChoixTexte()
  Protected texte.s, nI = ListSize(ChoixImages()), nP = ListSize(ChoixPbsic())
  If nI > 1
    texte = Str(nI) + " images choisies (une seule est affichée). «Compresser…» les compressera l'une après l'autre avec les réglages affichés: il demandera seulement le dossier où ranger les fichiers .pbsic."
  EndIf
  If nP > 1
    If texte <> "" : texte + #LF$ : EndIf
    texte + Str(nP) + " fichiers .pbsic choisis (un seul est affiché). «Décompresser…» les décompressera l'un après l'autre: il demandera seulement le dossier où ranger les images."
  EndIf
  If texte <> "" : SetGadgetText(#G_Resultat, texte) : EndIf
EndProcedure

; ouvre, pour l'affichage, le premier fichier de la liste qui veut bien s'ouvrir (mode 1 : les images ; 2 : les .pbsic)
Procedure ChoixOuvrir(mode)
  Protected avant, ancien.s
  If mode = 1
    ForEach ChoixImages()
      avant = ImageSource
      OuvrirImage(ChoixImages())
      If ImageSource <> avant : Break : EndIf
    Next
  Else
    ForEach ChoixPbsic()
      ancien = FichierPbsic : FichierPbsic = ""
      OuvrirPbsic(ChoixPbsic())
      If FichierPbsic <> "" : Break : EndIf
      FichierPbsic = ancien
    Next
  EndIf
EndProcedure

Procedure.d PartClaudeImg2()
  Protected f.d
  If CI2\H <= 0 : ProcedureReturn 0 : EndIf
  If CI2\etape = 3
    f = CI2\lignes * 1.0 / CI2\H
  ElseIf CI2\etape = 4
    f = 1
  Else
    f = 0.05 * CI2\essais / 12 + 0.95 * CI2\lignes / CI2\H
  EndIf
  If f > 1 : f = 1 : EndIf
  ProcedureReturn f
EndProcedure

; Part faite d'un candidat, de 0 à 1 (le choix des réglages du codeur maximum compte pour 15%) ; (bêta 6.9.1) sur ses
; lignes à lui (lu par colonnes : autant que la largeur de l'image)
Procedure.d PartFaite(*c.Candidat)
  Protected f.d, l.q, t.q = LignesCandidat(*c)
  If t <= 0 : ProcedureReturn 0 : EndIf
  Select *c\etape
    Case 1
      If *c\nbEssais > 0 : f = 0.15 * (*c\essaisFaits) / (*c\nbEssais) : EndIf
    Case 2
      l = *c\lignes
      If *c\verifier And *c\relecture = #PasFaite And *c\lignesRelues < l : l = *c\lignesRelues : EndIf
      f = l * 1.0 / t
      If *c\codeur = #CodeurMaximum : f = 0.15 + 0.85 * f : EndIf
    Case 3
      f = (*c\lignesRelues) * 1.0 / t
  EndSelect
  If f > 1 : f = 1 : EndIf
  ProcedureReturn f
EndProcedure

; Le texte de l'avancement d'un candidat (f : sa part faite, de 0 à 1)
Procedure.s TexteEtape(*c.Candidat, f.d)
  Select *c\etape
    Case 1
      ProcedureReturn "Recherche de la meilleure méthode de compression: " + Str(*c\essaisFaits) + " sur " + Str(*c\nbEssais)
    Case 2
      If *c\verifier And *c\relecture = #PasFaite
        ProcedureReturn "Compression et vérification: " + Str(Int(f * 100)) + "%"
      EndIf
      ProcedureReturn "Compression: " + Str(Int(f * 100)) + "%"
    Case 3
      ProcedureReturn "Vérification: " + Str(Int(f * 100)) + "%"
  EndSelect
  ProcedureReturn "Préparation"
EndProcedure

; (bêta 4.6.1) La taille estimée du fichier à la fin d'un candidat (ce que le codeur a déjà écrit, rapporté à la part de
; l'image déjà codée, plus l'en-tête), ou 0 tant qu'il n'y a pas assez de lignes codées pour l'estimer ; (bêta 6.9.1)
; sur ses lignes à lui (lu par colonnes : la largeur ; avant, la hauteur : une taille fausse par colonnes)
Procedure.q TailleEstimee(*c.Candidat)
  Protected t.q = LignesCandidat(*c)
  If *c\etape <> 2 Or t <= 0 Or *c\lignes < 1 Or *c\lignes < t / 50 Or *c\suivi <= 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn (*c\suivi) * t / (*c\lignes) + #TailleTete
EndProcedure

; (bêta 4.6.1, demande de David) «Taux de compression actuel: 46,1825% | Taille actuelle: 3 108 214 / 5 774 076 octets» :
; la taille estimée à la fin contre celle du fichier d'origine, et ce qu'elle fait gagner (taille d'origine − taille
; estimée = ce qui est gagné) ; mis à jour à chaque passage de la minuterie
Procedure.s LigneEstimation(debut.s, e.q)
  Protected texte.s = debut
  If TailleSource > 0
    texte + "Taux de compression actuel: " + ReplaceString(StrF(100.0 * (TailleSource - e) / TailleSource, 4), ".", ",") + "% | Taille actuelle: " + Nombre(e) + " / " + Nombre(TailleSource) + " octets"
  Else
    texte + "Taille actuelle: " + Nombre(e) + " octets"
  EndIf
  ProcedureReturn texte
EndProcedure

; (bêta 6.4.1) « (transposée) » ou « (en quart de tour) » : la façon de lire par colonnes du 2e codage d'Extrême
Procedure.s TexteQuart()
  If Travail\duoColonnes                ; (bêta 6.6) le 2e duo
    If CandQE\flags & #BitQuartDeTour : ProcedureReturn " (en quart de tour)" : EndIf
    ProcedureReturn " (transposée)"
  EndIf
  If CandL\flags & #BitQuartDeTour : ProcedureReturn " (en quart de tour)" : EndIf
  ProcedureReturn " (transposée)"
EndProcedure

; (bêta 7.0) « Extrême: » ou « Réseau: » : ce qui a fait coder l'image dans les deux sens de lecture
Procedure.s TexteDeuxSens()
  If Travail\extreme : ProcedureReturn "Extrême: " : EndIf
  If Travail\reseau : ProcedureReturn "Réseau: " : EndIf
  ProcedureReturn "Maximum: "      ; (bêta 8.6) le Maximum seul aussi
EndProcedure

; (bêta 6.4) « Par lignes: » ou « Par colonnes: » selon les réglages d'un candidat (les deux codages d'Extrême)
Procedure.s TexteSens(flags.q)
  If flags & #BitColonnes : ProcedureReturn "Par colonnes: " : EndIf
  ProcedureReturn "Par lignes: "
EndProcedure

; (bêta 6.7) La ligne d'un des deux duos (Extrême + Duo, sans perte) : sa taille estimée, ou sa taille s'il a fini
Procedure.s LigneDuo(debut.s, *c.Candidat)
  Protected e.q = TailleEstimee(*c)
  If e > 0 : ProcedureReturn LigneEstimation(debut, e) : EndIf
  If *c\taille > 0 : ProcedureReturn debut + "fini, " + Nombre(#TailleTete + *c\taille) + " octets" : EndIf
  ProcedureReturn ""
EndProcedure

Procedure.s TexteEstimation()
  Protected e1.q = TailleEstimee(@CandQ), e2.q, e3.q, texte.s, fini.q, ligne.s
  If Travail\duoColonnes And Travail\duo And Travail\qualite = 0   ; (bêta 6.7) les deux duos, chacun sa ligne
    texte = LigneDuo("Duo par lignes: ", @CandQ)
    ligne = LigneDuo("Duo par colonnes: ", @CandQE)
    If ligne <> ""
      If texte <> "" : texte + #LF$ : EndIf
      texte + ligne
    EndIf
  ElseIf Deux And (Travail\duo = 0 Or Travail\qualite > 0) And Travail\memGagnant <> "L"   ; (bêta 4.7) duo : l'esclave n'écrit rien ; (bêta 4.8) en ±N, CandL est le sans perte
    ; (bêta 7.1) deux codages qui écrivent (les deux sens de lecture, ou le ±N et le sans perte) : chacun sa ligne, aussi
    ; quand l'un a fini et que l'autre continue (avant : plus aucune ligne dès que le premier avait fini, signalé par David)
    If Travail\extremeDeux
      texte = LigneDuo(TexteSens(CandQ\flags), @CandQ) : ligne = LigneDuo(TexteSens(CandL\flags), @CandL)
    Else
      texte = LigneDuo("±" + Str(Travail\qualite) + ": ", @CandQ) : ligne = LigneDuo("Sans perte: ", @CandL)
    EndIf
    If ligne <> ""
      If texte <> "" : texte + #LF$ : EndIf
      texte + ligne
    EndIf
  ElseIf e1 > 0
    If Travail\extremeDeux
      texte = LigneEstimation(TexteSens(CandQ\flags), e1)   ; (bêta 6.4) les deux sens de lecture
    Else
      texte = LigneEstimation("", e1)
    EndIf
  ElseIf Travail\memGagnant = "L"           ; (bêta 6.9) seul le sans perte (le gagnant retenu)
    e2 = TailleEstimee(@CandL)
    If e2 > 0 : texte = LigneEstimation("Sans perte: ", e2) : EndIf
  ElseIf Travail\claude And CandQ\taille > 0    ; (bêta 6.4) notre codeur a fini, ClaudeImg2 continue
    fini = CandQ\taille
    If Travail\extremeDeux And Travail\duo = 0 And CandL\taille > 0 And CandL\taille < fini : fini = CandL\taille : EndIf   ; (bêta 6.5.1) pas en Duo : l'esclave n'écrit presque rien
    If Travail\duoColonnes And CandQE\taille > 0 And CandQE\taille < fini : fini = CandQE\taille : EndIf   ; (bêta 6.7) le duo par colonnes
    texte = "Notre codage habituel a fini: " + Nombre(#TailleTete + fini) + " octets"
  EndIf
  If Travail\trio And CI2\etape = 2         ; (bêta 6.7) le Trio : la taille estimée du flux de son maître, plus les en-têtes
    e3 = TailleEstimee(@CandT)
    If e3 > 0
      If texte <> "" : texte + #LF$ : EndIf
      texte + LigneEstimation("Trio: ", e3 + #TrioTete + 53 + 10 * CI2\trioProfil)   ; (bêta 7.1) 33 avant : ses réglages fins
    EndIf
  EndIf
  If Travail\claude And Travail\trio = 0 And CI2\etape = 1 And CI2\essais >= 12 And CI2\lignes > 0 And CI2\lignes >= CI2\H / 50   ; (bêta 6.4)
    e3 = CI2\octets * CI2\H / CI2\lignes + #TailleTete
    If texte <> "" : texte + #LF$ : EndIf
    texte + LigneEstimation("ClaudeImg2: ", e3)
  EndIf
  ProcedureReturn texte
EndProcedure

Procedure MajAvancement()
  Protected texte.s, fait.d, f2.d, passe.q, reste.s, deuxEtapes, f3.d, fN.d, rN.q, rC.q
  If FilTravail = 0 : ProcedureReturn : EndIf
  passe = ElapsedMilliseconds() - Travail\debut
  If Travail\type = 7                   ; (bêta 8) « Très rapide » : la compression et sa relecture en même temps
    If Travail\H > 0 : fait = (Travail\lignes + Travail\trLignesV) * 0.5 / Travail\H : EndIf
    If fait > 1 : fait = 1 : EndIf
    texte = "Compression très rapide: " + Str(Int(fait * 100)) + "%"
    If Travail\trNiveau : texte = "Compression rapide: " + Str(Int(fait * 100)) + "%" : EndIf   ; (bêta 8.2)
    If fait > 0.02 And fait < 1
      reste = ", reste environ " + Duree((ElapsedMilliseconds() - Travail\debutEtape) * (1 - fait) / fait)
    EndIf
    SetGadgetText(#G_Etat, texte + reste + " (temps passé: " + Duree(passe) + ")")
    SetGadgetState(#G_Barre, Int(fait * 1000))
    MajApercuAvancement()                ; (bêta 8.1) la couleur d'avancement
    ProcedureReturn
  EndIf
  If Travail\type = 5 Or Travail\type = 6   ; (bêta 5.3) un fichier JPEG par JpegCM2 : l'avancement en blocs
    If Travail\nbBlocs > 0 : fait = Travail\lignes * 1.0 / Travail\nbBlocs : EndIf
    If fait > 1 : fait = 1 : EndIf
    If Travail\type = 6
      texte = "Décompression du JPEG (" + NomJpeg(Travail\codeur) + "): "
    ElseIf Travail\etape = 3
      texte = "Vérification du JPEG (" + NomJpeg(Travail\codeur) + "): "
    Else
      texte = "Compression du JPEG (" + NomJpeg(Travail\codeur) + "): "
    EndIf
    texte + Str(Int(fait * 100)) + "%"
    If fait > 0.02 And fait < 1
      reste = ", reste environ " + Duree((ElapsedMilliseconds() - Travail\debutEtape) * (1 - fait) / fait)
    EndIf
    SetGadgetText(#G_Etat, texte + reste + " (temps passé: " + Duree(passe) + ")")
    SetGadgetState(#G_Barre, Int(fait * 1000))
    ProcedureReturn
  EndIf
  ; ±N avec l'effort Maximum : deux étapes (le codeur rapide choisit les couleurs, puis le codeur maximum les range)
  deuxEtapes = Bool(Travail\type = 1 And Travail\qualite > 0 And Travail\codeur = #CodeurMaximum)
  If Travail\type = 3
    If Travail\bancNb > 0 And Travail\bancH > 0
      fait = (Travail\bancEtape - 1 + Travail\lignes * 1.0 / Travail\bancH) / Travail\bancNb
    EndIf
    If fait < 0 : fait = 0 : EndIf
    If fait > 1 : fait = 1 : EndIf
    SetGadgetText(#G_Etat, "Test des cœurs: essai " + Str(Travail\bancEtape) + " sur " + Str(Travail\bancNb) + " (" + TexteCoeurs(Travail\bancCoeurs) + ") (temps passé: " + Duree(passe) + ")")
    SetGadgetState(#G_Barre, Int(fait * 1000))
    ProcedureReturn
  EndIf
  If Travail\type = 4                  ; (bêta 4.6.1) test des niveaux
    If Travail\bancEtape = 0
      texte = "Test des niveaux: recherche des réglages sur l'échantillon (" + Str(CandQ\essaisFaits) + " sur 17)"
    Else
      If Travail\bancNb > 0 And Travail\bancH > 0
        fait = (Travail\bancEtape - 1 + Travail\lignes * 1.0 / Travail\bancH) / Travail\bancNb
      EndIf
      texte = "Test des niveaux: essai " + Str(Travail\bancEtape) + " sur " + Str(Travail\bancNb) + " (" + Travail\bancTexte + ")"
    EndIf
    If fait < 0 : fait = 0 : EndIf
    If fait > 1 : fait = 1 : EndIf
    SetGadgetText(#G_Etat, texte + " (temps passé: " + Duree(passe) + ")")
    SetGadgetState(#G_Barre, Int(fait * 1000))
    ProcedureReturn
  EndIf
  If Travail\type = 2 Or Travail\etape = 5
    If Travail\type = 2 And Travail\lignesFlux > 0   ; (bêta 6.9.1) un flux lu par colonnes : ses « lignes » sont les colonnes
      fait = Travail\lignes * 1.0 / Travail\lignesFlux
    ElseIf Travail\H > 0
      fait = Travail\lignes * 1.0 / Travail\H
    EndIf
    If fait > 1 : fait = 1 : EndIf
    If Travail\type = 2
      texte = "Décompression: " + Str(Int(fait * 100)) + "%"
    Else
      texte = "Étape 1 sur 2: choix des couleurs ±" + Str(Travail\qualite) + " (codeur rapide): " + Str(Int(fait * 100)) + "%"
    EndIf
  Else
    fait = PartFaite(@CandQ)
    texte = TexteEtape(@CandQ, fait)
    If deuxEtapes : texte = "Étape 2 sur 2: " + texte : EndIf
    If Deux
      f2 = PartFaite(@CandL)
      If Travail\duo And Travail\qualite = 0   ; (bêta 4.7) les deux codages du duo avancent ensemble
        If CandQ\etape >= 2 : texte + " (duo)" : EndIf
        If Travail\duoColonnes And CandQE\etape >= 2   ; (bêta 6.6) le 2e duo, par colonnes
          f2 = PartFaite(@CandQE)
          texte + "; le duo par colonnes en même temps: " + Str(Int(f2 * 100)) + "%"
        EndIf
      ElseIf Travail\extremeDeux
        texte + "; l'autre sens de lecture en même temps: " + Str(Int(f2 * 100)) + "%"   ; (bêta 6.4)
      Else
        If Travail\duo And CandQ\etape >= 2 : texte + " (duo)" : EndIf   ; (bêta 4.8) ±N en duo
        texte + "; sans perte en même temps: " + Str(Int(f2 * 100)) + "%"
      EndIf
      If f2 < fait : fait = f2 : EndIf
    ElseIf Travail\duo And CandQ\etape >= 2
      texte + " (duo)"                     ; (bêta 4.8) ±N en duo, sans le sans perte en même temps
    EndIf
    If Travail\type = 1 And Travail\memGagnant = "T"   ; (bêta 6.8) seul le Trio (gagnant retenu)
      fN = 1
      f3 = PartTrio()
      If CI2\etape = 3
        texte = "Vérification du fichier du Trio: " + Str(Int(f3 * 100)) + "%"
      Else
        texte = "Trio seul (le gagnant retenu pour cette image): " + Str(Int(f3 * 100)) + "%"
      EndIf
      fait = f3
    ElseIf Travail\type = 1 And Travail\memGagnant = "L"   ; (bêta 6.9) seul le sans perte (le gagnant retenu)
      fait = PartFaite(@CandL)
      texte = "Sans perte seul (le gagnant retenu pour cette image): " + Str(Int(fait * 100)) + "%"
    ElseIf Travail\type = 1 And Travail\trio     ; (bêta 6.7) le Trio en même temps (puis la vérification de son fichier)
      fN = fait
      f3 = PartTrio()
      If CI2\etape = 3
        texte = "Vérification du fichier du Trio (plus petit que notre codage habituel): " + Str(Int(f3 * 100)) + "%"
        fait = f3
      Else
        If CI2\etape = 4 And CI2\tailleTrio < 0
          texte + "; Trio: pas fait"
        ElseIf CI2\etape = 4
          texte + "; Trio: fini"
        ElseIf CI2\etape = 0
          texte + "; Trio: attend nos réglages"
        Else
          texte + "; Trio: " + Str(Int(f3 * 100)) + "%"
        EndIf
        If f3 < fait : fait = f3 : EndIf
      EndIf
    ElseIf Travail\type = 1 And Travail\claude   ; (bêta 6.4) ClaudeImg2 en même temps (puis la vérification de son fichier)
      fN = fait                            ; (bêta 6.6) la part de notre codeur seul (pour son temps restant)
      f3 = PartClaudeImg2()
      If CI2\etape = 3
        texte = "Vérification du fichier de ClaudeImg2 (plus petit que le nôtre): " + Str(Int(f3 * 100)) + "%"
        fait = f3
      Else
        If CI2\etape = 4
          texte + "; ClaudeImg2: fini"
        ElseIf CI2\essais < 12
          texte + "; ClaudeImg2: essais " + Str(CI2\essais) + " sur 12"
        Else
          texte + "; ClaudeImg2: " + Str(Int(f3 * 100)) + "%"
        EndIf
        If f3 < fait : fait = f3 : EndIf
      EndIf
    EndIf
    If Travail\type = 1 : SetGadgetText(#G_Resultat, TexteEstimation()) : EndIf   ; (bêta 4.6.1)
  EndIf
  If Travail\type = 1 And Travail\claude And Travail\etape <> 5
    ; (bêta 6.6) le plus long des deux, chacun compté depuis son propre départ (avant : ClaudeImg2 depuis le nôtre)
    If Travail\trio : rC = ResteTrio() : Else : rC = ResteClaudeImg2() : EndIf   ; (bêta 6.7)
    rN = -1
    If CI2\etape = 3
      rN = 0
    ElseIf fN >= 1
      rN = 0
    ElseIf fN > 0.02
      rN = (ElapsedMilliseconds() - Travail\debutEtape) * (1 - fN) / fN
    EndIf
    If rN >= 0 And rC >= 0
      If rC > rN : rN = rC : EndIf
      If rN > 0 : reste = ", reste environ " + Duree(rN) : EndIf
    ElseIf rN > 0 And CI2\etape = 1 And CI2\debutCodage = 0 And Travail\trio = 0
      reste = ", reste environ " + Duree(rN) + " (sans ClaudeImg2)"
    ElseIf rN > 0 And Travail\trio And rC < 0   ; (bêta 6.7) le Trio : pas encore d'estimation
      reste = ", reste environ " + Duree(rN) + " (sans le Trio)"
    EndIf
  ElseIf fait > 0.02 And fait < 1 And Travail\etape <> 5
    reste = ", reste environ " + Duree((ElapsedMilliseconds() - Travail\debutEtape) * (1 - fait) / fait)
  EndIf
  SetGadgetText(#G_Etat, texte + reste + " (temps passé: " + Duree(passe) + ")")
  SetGadgetState(#G_Barre, Int(fait * 1000))
  MajApercuAvancement()   ; (bêta 5.2)
EndProcedure

Procedure TravailFini()
  Protected img, ok, plugin, profondeur, qualiteJ, texte.s, passe.q = ElapsedMilliseconds() - Travail\debut, iv
  If FilTravail : WaitThread(FilTravail) : FilTravail = 0 : EndIf
  If Travail\type = 7                   ; (bêta 8) « Très rapide »
    If Travail\resultat = #Bon
      texte = "Compressé: " + Nombre(Travail\tailleFichier) + " octets"
      If TailleSource > 0
        texte + " (" + StrF(100.0 * (Travail\tailleFichier - TailleSource) / TailleSource, 1) + "% contre le fichier d'origine)"
      EndIf
      If Travail\trNiveau                ; (bêta 8.2)
        texte + " en " + Duree(passe) + " (rapide, sur " + Str(Travail\trFilsC) + " fil(s))"
      Else
        texte + " en " + Duree(passe) + " (très rapide, sur " + Str(Travail\trFilsC) + " fil(s))"
      EndIf
      If Travail\trApres
        texte + ", relu ensuite et vérifié."
      Else
        texte + ", relu en même temps et vérifié."
      EndIf
      If Travail\trNiveau And Travail\trPlein   ; (bêta 8.3) « Rapide » dans ses deux modes
        texte + #LF$ + "Niveau «Rapide», mode «taux maxi» (image assez petite ou assez facile): le plus petit, décompression sur un seul cœur."
      ElseIf Travail\trNiveau
        texte + #LF$ + "Niveau «Rapide», mode «3 cœurs»: décompression sur 3 cœurs."
      ElseIf Travail\trPlein
        texte + #LF$ + "Mode «taux maxi», choisi pour cette image: le plus petit, décompression sur un seul cœur."
      Else
        texte + #LF$ + "Mode «3 cœurs»: décompression sur 3 cœurs."
      EndIf
      SetGadgetText(#G_Resultat, texte)
      SetGadgetText(#G_Etat, "Terminé.")
      If Travail\W > 0 And Travail\H > 0     ; la vitesse, pour le temps estimé de la prochaine fois
        If Travail\trNiveau              ; (bêta 8.2) chaque niveau sa vitesse
          VitesseRapide = passe * 1000.0 / (Travail\W * Travail\H)
        Else
          VitesseTR = passe * 1000.0 / (Travail\W * Travail\H)
        EndIf
        If OuvrirReglages()
          PreferenceGroup("Vitesse")
          If Travail\trNiveau
            WritePreferenceDouble("RapideNiveau1b", VitesseRapide)   ; (bêta 8.3) nouveau nom : la vitesse de la 8.2 ne vaut plus
          Else
            WritePreferenceDouble("TresRapide", VitesseTR)
          EndIf
          ClosePreferences()
        EndIf
        MajMemoire()
      EndIf
    Else
      texte = "Compression non faite: " + TexteErreur(Travail\resultat)
      If Travail\resultat <> #ErrFichier : DeleteFile(Travail\fichierSortie) : EndIf
      SetGadgetText(#G_Etat, texte)
    EndIf
    If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
    Occupe(#False)
    ProcedureReturn
  EndIf
  If Travail\type = 5 Or Travail\type = 6   ; (bêta 5.3) un fichier JPEG par JpegCM2
    If Travail\resultat = #Bon
      If Travail\type = 5
        texte = "Compressé: " + Nombre(Travail\tailleFichier) + " octets"
        If Travail\tailleJpeg > 0
          texte + " (" + ReplaceString(StrF(100.0 * (Travail\tailleFichier - Travail\tailleJpeg) / Travail\tailleJpeg, 1), ".", ",") + "% contre le fichier .jpg)"
        EndIf
        texte + " en " + Duree(passe) + ", relu et vérifié."
        texte + #LF$ + "Fichier JPEG rangé tel quel, sans perte, par " + NomJpeg(Travail\codeur) + ": la décompression rendra le .jpg exact, octet pour octet."
      Else
        texte = "Fichier JPEG refait, identique à l'original (empreinte juste), enregistré en " + Duree(passe) + ": " + GetFilePart(Travail\fichierSortie)
      EndIf
      SetGadgetText(#G_Resultat, texte)
      SetGadgetText(#G_Etat, "Terminé.")
    Else
      If Travail\type = 5
        texte = "Compression non faite: " + TexteErreur(Travail\resultat)
        DeleteFile(Travail\fichierSortie)
      Else
        texte = "Décompression non faite: " + TexteErreur(Travail\resultat)
      EndIf
      If Travail\message <> "" : texte + " (" + Travail\message + ")" : EndIf
      SetGadgetText(#G_Etat, texte)
    EndIf
    If Travail\jpeg : FreeMemory(Travail\jpeg) : Travail\jpeg = 0 : EndIf
    If Travail\flux : FreeMemory(Travail\flux) : Travail\flux = 0 : EndIf
    Occupe(#False)
    ProcedureReturn
  EndIf
  If Travail\type = 3
    If Travail\fichierRapport <> ""
      texte = "Test fini en " + Duree(passe) + ". Le plus rapide: " + Travail\bancTexte + " (" + ReplaceString(StrF(Travail\tailleQ / 1000.0, 1), ".", ",") + " s avec 1 cœur, " + ReplaceString(StrF(Travail\tailleFichier / 1000.0, 1), ".", ",") + " s ainsi), gardé pour «Auto»." + #LF$ + "Rapport: " + Travail\fichierRapport
      If Travail\message <> "" : texte + #LF$ + Travail\message : EndIf
      SetGadgetText(#G_Resultat, texte)
      SetGadgetItemText(#G_Coeurs, 0, "Auto (" + Str(CoeursAuto) + ")")
      SetGadgetText(#G_Etat, "Terminé.")
    Else
      SetGadgetText(#G_Etat, "Test des cœurs non fait: " + TexteErreur(Travail\resultat))
    EndIf
    If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
    Occupe(#False)
    ProcedureReturn
  EndIf
  If Travail\type = 4                  ; (bêta 4.6.1) test des niveaux
    If Travail\fichierRapport <> ""
      texte = "Test des niveaux fini en " + Duree(passe) + "."
      If Travail\message <> "" : texte + " " + Travail\message : EndIf
      texte + #LF$ + "Rapport: " + Travail\fichierRapport
      SetGadgetText(#G_Resultat, texte)
      SetGadgetText(#G_Etat, "Terminé.")
    Else
      SetGadgetText(#G_Etat, "Test des niveaux non fait: " + TexteErreur(Travail\resultat))
    EndIf
    If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
    Occupe(#False)
    ProcedureReturn
  EndIf
  If Travail\type = 1
    If Travail\resultat = #Bon
      texte = "Compressé: " + Nombre(Travail\tailleFichier) + " octets"
      If TailleSource > 0
        texte + " (" + StrF(100.0 * (Travail\tailleFichier - TailleSource) / TailleSource, 1) + "% contre le fichier d'origine)"
      EndIf
      texte + " en " + Duree(passe)
      If Travail\tempsEssais >= 1000 : texte + ", dont " + Duree(Travail\tempsEssais) + " d'essais sur l'échantillon" : EndIf   ; (bêta 8.8)
      If Travail\trioGarde                 ; (bêta 6.7)
        texte + " (Trio: notre codeur maximum" + TexteReseau() + " sur " + TexteCoeurs(Travail\coeurs) + " et ClaudeImg2 sur " + TexteCoeurs(CI2\filsCodage) + ", mêlés bit par bit)"
      ElseIf Travail\claudeGarde           ; (bêta 6.4)
        texte + " (ClaudeImg2, le codeur de «l'autre Claude», sur " + TexteCoeurs(CI2\filsCodage) + ")"   ; (bêta 6.6) sa version C
      ElseIf Travail\codeur = #CodeurMaximum
        If Travail\duo                     ; (bêta 4.7)
          texte + " (codeur maximum, Extrême en duo" + TexteReseau() + ", sur " + TexteCoeurs(Travail\coeurs) + " pour chaque codage)"
        ElseIf Travail\extreme
          texte + " (codeur maximum, Extrême" + TexteReseau() + ", sur " + TexteCoeurs(Travail\coeurs) + ")"
        Else
          texte + " (codeur maximum" + TexteReseau() + ", sur " + TexteCoeurs(Travail\coeurs) + ")"
        EndIf
      EndIf
      If Travail\verifier : texte + ", relu et vérifié" : EndIf
      texte = ReplaceString(texte, ".", ",")
      If Travail\grille And Travail\zones = 0   ; (bêta 5.4) ; (bêta 5.8) pas avec « zones » (le texte des zones suit)
        texte + #LF$ + "Grille: un niveau tous les " + Str(Travail\grille) + " (écart au plus ±" + Str(Travail\grille / 2) + " par couleur); la décompression remonte les couleurs."
      EndIf
      If Travail\grilleAuto               ; (bêta 5.5)
        If Travail\grille
          texte + #LF$ + "Grille Auto: grille choisie (zones lisses: " + StrF(Travail\partLisse * 100, 0) + "% de l'image, moins de " + StrF(#SeuilLisse * 100, 0) + "%)."
        Else
          texte + #LF$ + "Grille Auto: ±" + Str(Travail\qualite) + " habituel gardé (zones lisses: " + StrF(Travail\partLisse * 100, 0) + "% de l'image; la grille y ferait des marches)."
        EndIf
      EndIf
      If Travail\zones                    ; (bêta 5.6)
        texte + #LF$ + "Grille par zones (écart au plus ±" + Str(Travail\zones) + "): " + TexteZones() + ". Rangé sans perte: la décompression n'a rien à remonter."
        If Travail\grille : texte + " Couleurs rangées en numéros (÷3)." : EndIf   ; (bêta 5.8)
      EndIf
      If Travail\extremeDeux And Travail\tailleAutre > 0 And Travail\claudeGarde = 0 And Travail\trioGarde = 0   ; (bêta 6.4) les deux sens de lecture
        If Travail\colonnes
          texte + #LF$ + TexteDeuxSens() + "l'image a été codée en même temps par lignes et par colonnes" + TexteQuart() + "; par colonnes est plus petit, gardé (par lignes: " + Nombre(#TailleTete + Travail\tailleAutre) + " octets)."
        Else
          texte + #LF$ + TexteDeuxSens() + "l'image a été codée en même temps par lignes et par colonnes" + TexteQuart() + "; par lignes est plus petit, gardé (par colonnes: " + Nombre(#TailleTete + Travail\tailleAutre) + " octets)."
        EndIf
      ElseIf Travail\colonnes And Travail\claudeGarde = 0 And Travail\trioGarde = 0
        texte + #LF$ + "L'image a été lue par colonnes."
      EndIf
      If Travail\trioGarde                 ; (bêta 6.7)
        texte + #LF$ + "Trio: notre codeur (le maître de son duo) et ClaudeImg2 (à la place de notre esclave) ont codé l'image ensemble; notre codeur mêle leurs prévisions bit par bit et écrit seul le fichier. Pour le relire, il faut les deux (leur mémoire, à peu près le temps de la compression)."
      ElseIf Travail\duo And Travail\claudeGarde = 0 And Travail\duoColonnes And Travail\tailleAutre > 0   ; (bêta 6.6) deux duos
        texte + #LF$ + "Duo: dans chaque sens de lecture, l'image a été codée deux fois en même temps (avec Extrême, et sans Extrême en apprenant plus lentement), et les deux prévisions mêlées bit par bit (4 codages en tout). Pour la relire, il faut les deux codages (deux fois la mémoire)."
      ElseIf Travail\duo And Travail\claudeGarde = 0   ; (bêta 4.7) ; (bêta 6.4) pas si le fichier de ClaudeImg2 est gardé
        texte + #LF$ + "Duo: l'image a été codée deux fois en même temps (avec Extrême, et sans Extrême en apprenant plus lentement), et les deux prévisions mêlées bit par bit. Pour la relire, il faut les deux codages (deux fois la mémoire)."
        If Travail\duoColonnesPas : texte + #LF$ + "Pas assez de mémoire libre pour un 2e duo par colonnes en même temps: seulement par lignes." : EndIf   ; (bêta 6.6)
      EndIf
      If Travail\gardeSansPerte And Travail\memGagnant = "L"   ; (bêta 6.9)
        texte + #LF$ + "Sans perte gardé: c'est le gagnant retenu pour cette image (la fois d'avant, il était plus petit que ±" + Str(Travail\qualite) + " avec dégradés préservés)."
      ElseIf Travail\gardeSansPerte
        texte + #LF$ + "Sans perte gardé: plus petit que ±" + Str(Travail\qualite) + " avec dégradés préservés (" + Nombre(#TailleTete + Travail\tailleQ) + " octets)."
      EndIf
      If Travail\message <> "" : texte + #LF$ + Travail\message : EndIf
      If Travail\claudeMessage <> "" : texte + #LF$ + Travail\claudeMessage : EndIf   ; (bêta 6.4)
      If Travail\memGagnant = "Q" And Travail\degrades = 0   ; (bêta 6.9) ±N sans « Dégradés préservés » : pas de course, seulement les essais
        texte + #LF$ + "Mémoire des réglages: image déjà compressée avec les mêmes options; refaite avec les réglages retenus, sans les essais (la fois d'avant: " + Nombre(Travail\memTaille) + " octets en " + Duree(Travail\memTemps) + ")."
      ElseIf Travail\memGagnant <> ""          ; (bêta 6.8) la mémoire des réglages
        texte + #LF$ + "Mémoire des réglages: image déjà compressée avec les mêmes options; seul le gagnant (" + NomGagnant(Travail\memGagnant) + ") a été refait, sans les essais (la fois d'avant: " + Nombre(Travail\memTaille) + " octets en " + Duree(Travail\memTemps) + ")."
      ElseIf Travail\memRetenu = "Q" And Travail\degrades = 0   ; (bêta 6.9)
        texte + #LF$ + "Mémoire des réglages: les réglages sont retenus pour cette image; la prochaine fois, avec les mêmes options, pas d'essais."
      ElseIf Travail\memRetenu <> ""
        texte + #LF$ + "Mémoire des réglages: le gagnant (" + NomGagnant(Travail\memRetenu) + ") est retenu pour cette image; la prochaine fois, avec les mêmes options, il sera refait seul."
      EndIf
      SetGadgetText(#G_Resultat, texte)
      SetGadgetText(#G_Etat, "Terminé.")
      If Travail\codeur = #CodeurMaximum And Travail\qualite = 0 And Travail\W > 0 And Travail\H > 0 And Travail\claude = 0 And Travail\memGagnant = ""   ; (bêta 6.4) pas avec ClaudeImg2 ; (bêta 6.8) ni quand seul le gagnant a été refait   ; (bêta 4.6.1) pour le temps estimé
        iv = Travail\extreme + 2 * Travail\verifier + 4 * Travail\duo + 8 * Travail\reseau   ; (bêta 4.7) 5 et 7 : duo ; (bêta 5.2) 8 à 15 : réseau
        VitesseUs(iv) = passe * 1000.0 / (Travail\W * Travail\H)
        If OuvrirReglages()
          PreferenceGroup("Vitesse")
          WritePreferenceDouble("V" + Str(iv), VitesseUs(iv))   ; (bêta 5.2) une valeur par combinaison
          ClosePreferences()
        EndIf
        MajMemoire()
      EndIf
    Else
      SetGadgetText(#G_Etat, "Compression non faite: " + TexteErreur(Travail\resultat))
      DeleteFile(Travail\fichierSortie)
    EndIf
    If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
  Else
    If Travail\resultat = #Bon
      img = CreerImage(Travail\W, Travail\H, Travail\NC, Travail\pixels)
      If img
        Select GetGadgetState(#G_Format)
          Case 1 : plugin = #PB_ImagePlugin_BMP : qualiteJ = 0
          Case 2 : plugin = #PB_ImagePlugin_JPEG : qualiteJ = GetGadgetState(#G_QualiteJPEG)
          Default : plugin = #PB_ImagePlugin_PNG : qualiteJ = 0
        EndSelect
        If Travail\NC = 4 And plugin <> #PB_ImagePlugin_JPEG : profondeur = 32 : Else : profondeur = 24 : EndIf
        ok = SaveImage(img, Travail\fichierSortie, plugin, qualiteJ, profondeur)
        FreeImage(img)
      EndIf
      If ok
        texte = "Image refaite et vérifiée (empreinte juste), enregistrée en " + Duree(passe)
        If Travail\codeur = #CodeurMaximum And Travail\duo   ; (bêta 4.7)
          texte + " (codeur maximum, duo: 2 codages sur " + TexteCoeurs(Travail\coeurs) + " chacun)"
        ElseIf Travail\codeur = #CodeurMaximum
          texte + " (codeur maximum sur " + TexteCoeurs(Travail\coeurs) + ")"
        ElseIf Travail\codeur = #CodeurClaudeImg2   ; (bêta 6.4)
          texte + " (ClaudeImg2, le codeur de «l'autre Claude», sur " + TexteCoeurs(CI2\filsRelu) + ")"   ; (bêta 6.6) sa version C
        ElseIf Travail\codeur = #CodeurTresRapide   ; (bêta 8)
          If Travail\trNiveau : texte + " (rapide)" : Else : texte + " (très rapide)" : EndIf   ; (bêta 8.2)
        ElseIf Travail\codeur = #CodeurTrio And RelQuatuor   ; (bêta 10.4) qui a attendu qui
          texte + " (Quatuor: notre codeur sur " + TexteCoeurs(Travail\coeurs) + ", ClaudeImg2 sur " + TexteCoeurs(CI2\filsRelu) + RelCI2GPTexte + TexteAttenteCI2(RelAttenteCI2)
          If RelVoixFils > 0 : texte + " et la 4e voix sur " + TexteCoeurs(RelVoixFils) + " (elle a attendu notre codeur " + Str(RelVoixAttente / 10) + "% du temps)" : EndIf
          texte + ", ensemble)"
        ElseIf Travail\codeur = #CodeurTrio  ; (bêta 6.7)
          texte + " (Trio: notre codeur sur " + TexteCoeurs(Travail\coeurs) + " et ClaudeImg2 sur " + TexteCoeurs(CI2\filsRelu) + RelCI2GPTexte + TexteAttenteCI2(RelAttenteCI2) + ", ensemble)"
        EndIf
        texte + ": " + GetFilePart(Travail\fichierSortie)
        If Travail\NC = 4 And plugin = #PB_ImagePlugin_JPEG : texte + " (JPEG: la transparence est perdue)" : EndIf
        If Travail\codeur = #CodeurTrio And RelAttentesTexte <> "" : texte + "." + RelAttentesTexte : EndIf   ; (bêta 10.6)
        SetGadgetText(#G_Resultat, texte)
        SetGadgetText(#G_Etat, "Terminé.")
      Else
        SetGadgetText(#G_Etat, "Image refaite, mais impossible de l'enregistrer: " + Travail\fichierSortie)
      EndIf
    Else
      SetGadgetText(#G_Etat, "Décompression non faite: " + TexteErreur(Travail\resultat))
    EndIf
    If Travail\pixels : FreeMemory(Travail\pixels) : Travail\pixels = 0 : EndIf
    If Travail\flux : FreeMemory(Travail\flux) : Travail\flux = 0 : EndIf
  EndIf
  Occupe(#False)
EndProcedure

; (bêta 6.3) Les info-bulles de Windows : sur plusieurs lignes (440 points de large au plus, les #LF$ coupent aussi) et
; affichées 32 secondes (le plus long que Windows permette ; environ 5 secondes avant). À appeler après les
; GadgetToolTip d'une fenêtre : règle toutes les info-bulles de ce fil (fenêtre principale et prévisualisation).
CompilerIf #PB_Compiler_OS = #PB_OS_Windows
  Procedure ReglerUneBulle(hwnd, lparam)
    Protected nom.s = Space(64)
    GetClassName_(hwnd, @nom, 63)
    If LCase(nom) = "tooltips_class32"
      SendMessage_(hwnd, #TTM_SETMAXTIPWIDTH, 0, 440)
      SendMessage_(hwnd, #TTM_SETDELAYTIME, #TTDT_AUTOPOP, 32000)
      SendMessage_(hwnd, #TTM_SETDELAYTIME, #TTDT_INITIAL, 500)
    EndIf
    ProcedureReturn #True
  EndProcedure
CompilerEndIf

Procedure ReglerBulles()
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    EnumThreadWindows_(GetCurrentThreadId_(), @ReglerUneBulle(), 0)
  CompilerEndIf
EndProcedure

XIncludeFile "Previsualisation.pbi"   ; (bêta 6.2) la fenêtre « Prévisualisation »
XIncludeFile "Recherche.pbi"          ; (bêta 6.9) la fenêtre « Recherche »

Procedure OuvrirFenetre()
  Protected larg = FenLargeur, haut = FenHauteur
  If ExamineDesktops()                     ; (bêta 5.2) pas plus grande que l'écran
    If larg > DesktopWidth(0) - 40 : larg = DesktopWidth(0) - 40 : EndIf
    If haut > DesktopHeight(0) - 80 : haut = DesktopHeight(0) - 80 : EndIf
  EndIf
  If larg < #LargeurMin : larg = #LargeurMin : EndIf
  If haut < #HauteurMin : haut = #HauteurMin : EndIf
  If OpenWindow(#Fen, 0, 0, larg, haut, #NomLogiciel + " (" + #VersionLogiciel + ")", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible) = 0
    End
  EndIf
  WindowBounds(#Fen, #LargeurMin, #HauteurMin, #PB_Ignore, #PB_Ignore)
  ; (bêta 5.2) les éléments sont créés ici, puis placés par Disposer() selon la taille de la fenêtre
  ButtonGadget(#G_Ouvrir, 0, 0, 10, 10, "Ouvrir une image…")
  TextGadget(#G_Glisser, 0, 0, 10, 10, "ou glisser une ou plusieurs images ici")
  ButtonGadget(#G_TestMemoire, 0, 0, 10, 10, "Tester les niveaux…")   ; (bêta 4.6.1)
  GadgetToolTip(#G_TestMemoire, "Compresse toute l'image ouverte avec l'effort Maximum, une fois par niveau de mémoire (1, Auto, puis 3 à 8 selon la mémoire libre)." + #LF$ + "Chaque fichier est relu en même temps, pour vérifier." + #LF$ + "Écrit un rapport (tailles, temps) à côté de l'image. Rien d'autre n'est enregistré.")
  ButtonGadget(#G_TestCoeurs, 0, 0, 10, 10, "Tester les cœurs…")
  GadgetToolTip(#G_TestCoeurs, "Compresse un morceau de l'image ouverte avec plusieurs nombres de cœurs (1, puis de 6 à 14), dont 3 essais avec la relecture en même temps." + #LF$ + "Mesure les temps et écrit un rapport à côté de l'image." + #LF$ + "Le plus rapide est gardé pour «Auto» dans la liste des cœurs.")
  CanvasGadget(#G_Apercu, 0, 0, 10, 10, #PB_Canvas_Border)   ; (bêta 5.2) l'aperçu suit la taille de la fenêtre
  GadgetToolTip(#G_Apercu, "L'image ouverte." + #LF$ + "Pendant la compression, la partie déjà codée se colore, de haut en bas (la couleur se choisit en bas, à côté de «Arrêter»).")
  TextGadget(#G_Infos, 0, 0, 10, 10, "Aucune image ouverte.")
  TextGadget(#G_MemInfo, 0, 0, 10, 10, "")   ; (bêta 4.6.1) niveau, mémoire pour compresser et décompresser, temps estimé

  FrameGadget(#G_CadreComp, 0, 0, 10, 10, "Compression")
  TextGadget(#G_TexteQualite, 0, 0, 10, 10, "Qualité:")
  OptionGadget(#G_SansPerte, 0, 0, 10, 10, "Sans perte")
  GadgetToolTip(#G_SansPerte, "L'image est gardée exactement, pixel pour pixel.")   ; (bêta 6.3)
  OptionGadget(#G_PM1, 0, 0, 10, 10, "±1")
  OptionGadget(#G_PM2, 0, 0, 10, 10, "±2")
  OptionGadget(#G_PM4, 0, 0, 10, 10, "±4")
  OptionGadget(#G_PM8, 0, 0, 10, 10, "±8")      ; (bêta 5.9)
  OptionGadget(#G_PM16, 0, 0, 10, 10, "±16")
  OptionGadget(#G_PM32, 0, 0, 10, 10, "±32")
  GadgetToolTip(#G_PM1, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».") : GadgetToolTip(#G_PM2, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».") : GadgetToolTip(#G_PM4, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».")   ; (bêta 6.3)
  GadgetToolTip(#G_PM8, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».") : GadgetToolTip(#G_PM16, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».") : GadgetToolTip(#G_PM32, "Avec pertes: chaque couleur de chaque pixel peut changer d'au plus N (le nombre choisi)." + #LF$ + "Plus N est grand, plus le fichier est petit, et plus l'image change." + #LF$ + "Pour voir le résultat avant de compresser: «Prévisualiser…».")
  CheckBoxGadget(#G_Degrades, 0, 0, 10, 10, "Dégradés préservés (pas de marches, fichier plus gros)")
  GadgetToolTip(#G_Degrades, "Avec le ±N habituel (Grille: non ou Auto): évite les marches dans les dégradés lisses (ciel, ombres), mais le fichier est plus gros." + #LF$ + "Le sans perte est fait en même temps, et gardé à la place s'il est plus petit.")
  ComboBoxGadget(#G_Grille, 0, 0, 10, 10)   ; (bêta 5.4) case, (bêta 5.5) liste
  AddGadgetItem(#G_Grille, -1, "Grille: non") : AddGadgetItem(#G_Grille, -1, "Grille: oui") : AddGadgetItem(#G_Grille, -1, "Grille: Auto")
  AddGadgetItem(#G_Grille, -1, "Grille: zones")   ; (bêta 5.6)
  SetGadgetState(#G_Grille, 2)
  GadgetToolTip(#G_Grille, "Comment les couleurs sont changées avec ±1 à ±32:" + #LF$ + "• Non: le ±N habituel (le codeur choisit la valeur la moins chère)." + #LF$ + "• Oui: chaque couleur va au niveau le plus proche d'une grille régulière (un niveau tous les 3, 5, 9, 17, 33 ou 65). Plus petit sur les images chargées (jeux, photos), mais des marches dans les dégradés lisses." + #LF$ + "• Auto: la grille seulement si l'image a moins de 40% de zones lisses, sinon le ±N habituel." + #LF$ + "• Zones: plus fort là où la texture le cache (herbe, feuillage, pierres), presque rien dans les zones calmes (ciel, dégradés, aplats, peau)." + #LF$ + "L'image obtenue est ensuite rangée sans perte.")
  TextGadget(#G_TexteEffort, 0, 0, 10, 10, "Effort:")
  OptionGadget(#G_TresRapide, 0, 0, 10, 10, "Très rapide")   ; (bêta 8)
  GadgetToolTip(#G_TresRapide, "Sans perte seulement: le codeur «Très rapide»." + #LF$ + "Plus petit et plus rapide que «Rapide», en compression et en décompression; moins petit que «Maximum»." + #LF$ + "Le fichier est toujours relu et vérifié pendant la compression.")
  OptionGadget(#G_Rapide, 0, 0, 10, 10, "Rapide")
  GadgetToolTip(#G_Rapide, "Sans perte: le codeur «Très rapide» à son niveau 1, avec 16 mélangeurs et les prédicteurs du codeur maximum. Plus petit que «Très rapide», environ 2 fois son temps; un cœur par couleur pour compresser, un par couleur pour relire (image petite ou facile: mode «taux maxi», plus petit, relu sur un seul cœur)." + #LF$ + "Avec ±1 à ±32: le codeur rapide v12.8, comme avant.")   ; (bêta 6.3)
  OptionGadget(#G_Maximum, 0, 0, 10, 10, "Maximum (plus petit, lent)")
  GadgetToolTip(#G_Maximum, "Le codeur le plus fort: fichier plus petit, mais bien plus lent (en compression et en décompression)." + #LF$ + "Niveau, Extrême, Duo et Réseau ne servent qu'avec lui.")   ; (bêta 6.3)
  TextGadget(#G_MemTexte, 0, 0, 10, 10, "Niveau:")   ; (bêta 4.6.1) Auto, ou 1 (256 Mo) à 8 (32 Go)
  ComboBoxGadget(#G_GrandeMem, 0, 0, 10, 10)
  AddGadgetItem(#G_GrandeMem, -1, "Auto") : AddGadgetItem(#G_GrandeMem, -1, "1 (256 Mo)") : AddGadgetItem(#G_GrandeMem, -1, "2 (512 Mo)")
  AddGadgetItem(#G_GrandeMem, -1, "3 (1 Go)") : AddGadgetItem(#G_GrandeMem, -1, "4 (2 Go)") : AddGadgetItem(#G_GrandeMem, -1, "5 (4 Go)")
  AddGadgetItem(#G_GrandeMem, -1, "6 (8 Go)") : AddGadgetItem(#G_GrandeMem, -1, "7 (16 Go)") : AddGadgetItem(#G_GrandeMem, -1, "8 (32 Go)")
  GadgetToolTip(#G_GrandeMem, "La taille de la mémoire où le codeur Maximum range ce qu'il apprend." + #LF$ + "Plus le niveau est haut, plus le fichier est petit (ou pareil) et plus c'est lent. La décompression demande la même mémoire." + #LF$ + "Auto: environ 4 Ko par pixel, sans dépasser la moitié de la mémoire libre.")
  CheckBoxGadget(#G_Extreme, 0, 0, 10, 10, "Extrême (plus petit, plus lent)")
  GadgetToolTip(#G_Extreme, "Plus de calculs pour prévoir les couleurs: fichier plus petit, compression plus lente (décompression un peu plus lente)." + #LF$ + "En sans perte, l'image est codée deux fois en même temps, en la lisant par lignes et par colonnes, et le plus petit est gardé." + #LF$ + "Pour un fichier JPEG (avec Maximum): rangé par JpegCM4, plus petit et bien plus lent.")
  CheckBoxGadget(#G_Duo, 0, 0, 10, 10, "Duo (encore plus petit)")   ; (bêta 4.7)
  GadgetToolTip(#G_Duo, "Avec Extrême: l'image est codée deux fois en même temps (avec Extrême, et sans Extrême en apprenant plus lentement); à chaque pixel, le codeur mêle les deux avis. Fichier encore un peu plus petit." + #LF$ + "La décompression refait les deux codages: deux fois plus de mémoire et de calcul (sur deux fois plus de cœurs: à peu près le même temps)." + #LF$ + "Fichier lisible par la bêta 5.2 et les suivantes (avec Réseau: aussi par les 5.0 et 5.1).")
  CheckBoxGadget(#G_Reseau, 0, 0, 10, 10, "Réseau de neurones (le plus petit, le plus lent)")   ; (bêta 5.2)
  GadgetToolTip(#G_Reseau, "Un petit réseau de neurones apprend pendant le codage et aide à prévoir chaque pixel (rien de lui n'est rangé: il réapprend pendant la relecture)." + #LF$ + "Fichier un peu plus petit (souvent 0,3 à 0,5%), mais compression ET décompression nettement plus lentes." + #LF$ + "Seulement pour les images sans transparence." + #LF$ + "En sans perte, comme avec Extrême: l'image est codée deux fois en même temps, par lignes et par colonnes, et le plus petit est gardé (deux fois la mémoire, indiquée au-dessus).")
  CheckBoxGadget(#G_Verifier, 0, 0, 10, 10, "Vérifier (relit le fichier pendant la compression)")
  GadgetToolTip(#G_Verifier, "Pendant la compression, le fichier est relu en même temps et comparé à l'image: tu es sûr qu'il redonnera exactement le résultat attendu." + #LF$ + "Demande plus de mémoire et de cœurs.")   ; (bêta 6.3)
  CheckBoxGadget(#G_ClaudeImg2, 0, 0, 10, 10, "ClaudeImg2 aussi (Trio, lent)")   ; (bêta 6.4) ; (bêta 6.7) le Trio
  GadgetToolTip(#G_ClaudeImg2, "Sans perte, avec Maximum: le Trio. Notre codeur et celui de «l'autre Claude» (ClaudeImg2) codent l'image ensemble, bit par bit: notre codeur mêle leurs deux prévisions et écrit seul le fichier. Ça se fait en même temps que notre codage habituel, et le plus petit fichier est gardé: jamais plus gros que sans la case." + #LF$ + "Lent: le Trio avance au pas du plus lent des deux (ClaudeImg2 prend jusqu'à 8 cœurs). Avec «Vérifier», le fichier du Trio est relu avant d'être gardé (à peu près le même temps)." + #LF$ + "Mémoire: un codage de plus de notre codeur, et jusqu'à 4,6 Go pour ClaudeImg2 (moins s'il n'y a pas la place). Si la mémoire ne permet pas le Trio, ClaudeImg2 code l'image seul, comme avant. Seulement pour les images sans transparence." + #LF$ + "Pour décompresser un fichier du Trio: notre codeur et ClaudeImg2 ensemble (la mémoire des deux), à peu près le temps de la compression.")   ; (bêta 6.7)
  CheckBoxGadget(#G_Quatuor, 0, 0, 10, 10, "4e voix")   ; (bêta 10.1) le Quatuor
  GadgetToolTip(#G_Quatuor, "Avec «ClaudeImg2 aussi»: le Quatuor. Une 4e voix (le codeur d'essai de la plante, qui devine chaque couleur par des moindres carrés refaits à chaque pixel) donne aussi son avis sur chaque bit, et un nouvel étage final mêle les quatre avis. Fichier encore un peu plus petit (de −0,13 à −0,82% sur 3 images essayées); plus lent que le Trio, surtout à la relecture (la voix se partage entre plusieurs cœurs)." + #LF$ + "Calcul en nombres à virgule: le fichier garde l'empreinte de la façon de compter, un programme qui compte autrement le refuse au lieu de sortir une image fausse.")
  ButtonGadget(#G_Compresser, 0, 0, 10, 10, "Compresser…")
  GadgetToolTip(#G_Compresser, "Compresse l'image ouverte avec les réglages choisis et enregistre un fichier .pbsic (le programme demande où)." + #LF$ + "Plusieurs images choisies ensemble: elles sont compressées l'une après l'autre (le programme demande seulement le dossier).")   ; (bêta 6.3)
  TextGadget(#G_TexteCoeurs, 0, 0, 10, 10, "Cœurs (Maximum):")
  ComboBoxGadget(#G_Coeurs, 0, 0, 10, 10)
  ButtonGadget(#G_Prevu, 0, 0, 10, 10, "Prévisualiser…")   ; (bêta 6.2)
  GadgetToolTip(#G_Prevu, "Avant de compresser: montre le résultat du réglage choisi, calculé sur toute l'image." + #LF$ + "Tu traces des zones et tu les vois côte à côte avec l'original (zoom x1 à x8), avec une loupe qui suit la souris." + #LF$ + "Donne aussi la taille exacte du fichier avec l'effort Rapide. Rien n'est enregistré.")
  ButtonGadget(#G_Recherche, 0, 0, 10, 10, "Recherche…")   ; (bêta 6.9)
  GadgetToolTip(#G_Recherche, "Pour étudier l'image (rien n'est compressé): compte combien de suites de pixels reviennent dans l'image ouverte, de 1 pixel à des suites de plus en plus longues." + #LF$ + "L'image est lue dans ses 8 positions, chacune comme un seul ruban: de gauche à droite et de haut en bas, une suite peut passer d'une ligne à la suivante." + #LF$ + "Le rapport est montré dans une fenêtre et enregistré dans un fichier texte à côté de l'image (son nom suivi de «_recherche.txt»).")
  AddGadgetItem(#G_Coeurs, -1, "Auto (" + Str(CoeursAuto) + ")")
  AddGadgetItem(#G_Coeurs, -1, "1") : AddGadgetItem(#G_Coeurs, -1, "2") : AddGadgetItem(#G_Coeurs, -1, "4")
  AddGadgetItem(#G_Coeurs, -1, "6") : AddGadgetItem(#G_Coeurs, -1, "8") : AddGadgetItem(#G_Coeurs, -1, "12")
  AddGadgetItem(#G_Coeurs, -1, "16")
  GadgetToolTip(#G_Coeurs, "Le nombre de cœurs du processeur pour chaque codeur Maximum (compression et décompression)." + #LF$ + "Le fichier est exactement le même quel que soit ce nombre: seule la vitesse change." + #LF$ + "Avec «Vérifier», deux codeurs tournent en même temps, chacun avec ce nombre.")

  FrameGadget(#G_CadreDecomp, 0, 0, 10, 10, "Décompression")
  ButtonGadget(#G_OuvrirPbsic, 0, 0, 10, 10, "Ouvrir un fichier .pbsic…")
  GadgetToolTip(#G_OuvrirPbsic, "Choisit un ou plusieurs fichiers .pbsic à décompresser (tu peux aussi les glisser sur la fenêtre).")   ; (bêta 6.3)
  ButtonGadget(#G_Decompresser, 0, 0, 10, 10, "Décompresser…")
  GadgetToolTip(#G_Decompresser, "Refait l'image à partir du fichier .pbsic ouvert et l'enregistre dans le format choisi." + #LF$ + "Un fichier JPEG rangé tel quel revient toujours en .jpg exact, octet pour octet." + #LF$ + "Plusieurs fichiers choisis ensemble: ils sont décompressés l'un après l'autre (le programme demande seulement le dossier).")   ; (bêta 6.3)
  TextGadget(#G_InfosPbsic, 0, 0, 10, 10, "Aucun fichier .pbsic ouvert.")
  TextGadget(#G_TexteFormat, 0, 0, 10, 10, "Format:")
  ComboBoxGadget(#G_Format, 0, 0, 10, 10)
  AddGadgetItem(#G_Format, -1, "PNG") : AddGadgetItem(#G_Format, -1, "BMP") : AddGadgetItem(#G_Format, -1, "JPEG")
  GadgetToolTip(#G_Format, "Le format de l'image refaite: PNG et BMP gardent tout; JPEG perd un peu (voir la qualité JPEG).")   ; (bêta 6.3)
  TextGadget(#G_TexteQualiteJPEG, 0, 0, 10, 10, "Qualité JPEG (0 à 10):")
  SpinGadget(#G_QualiteJPEG, 0, 0, 10, 10, 0, 10, #PB_Spin_Numeric)
  GadgetToolTip(#G_QualiteJPEG, "Seulement si le format est JPEG: 10 = la meilleure qualité, 0 = le plus petit fichier.")   ; (bêta 6.3)

  ProgressBarGadget(#G_Barre, 0, 0, 10, 10, 0, 1000)
  TextGadget(#G_TexteCouleur, 0, 0, 10, 10, "Avancement par lignes:", #PB_Text_Right)   ; (bêta 5.2) ; (bêta 6.9.1) « Couleur de l'avancement » avant
  ComboBoxGadget(#G_Couleur, 0, 0, 10, 10)
  AddGadgetItem(#G_Couleur, -1, "Rouge") : AddGadgetItem(#G_Couleur, -1, "Vert fluo") : AddGadgetItem(#G_Couleur, -1, "Bleu")
  AddGadgetItem(#G_Couleur, -1, "Jaune") : AddGadgetItem(#G_Couleur, -1, "Magenta") : AddGadgetItem(#G_Couleur, -1, "Blanc")
  AddGadgetItem(#G_Couleur, -1, "Autre couleur…") : AddGadgetItem(#G_Couleur, -1, "Aucune")
  GadgetToolTip(#G_Couleur, "Pendant la compression, la partie déjà codée de l'image se colore sur l'aperçu; elle s'efface à la fin." + #LF$ + "Par lignes: une bande qui descend depuis le haut de l'image." + #LF$ + "«Autre couleur…»: le choix des couleurs de Windows. «Aucune»: rien n'est coloré.")
  TextGadget(#G_TexteCouleurCol, 0, 0, 10, 10, "par colonnes:", #PB_Text_Right)   ; (bêta 6.9.1)
  ComboBoxGadget(#G_CouleurCol, 0, 0, 10, 10)
  AddGadgetItem(#G_CouleurCol, -1, "Rouge") : AddGadgetItem(#G_CouleurCol, -1, "Vert fluo") : AddGadgetItem(#G_CouleurCol, -1, "Bleu")
  AddGadgetItem(#G_CouleurCol, -1, "Jaune") : AddGadgetItem(#G_CouleurCol, -1, "Magenta") : AddGadgetItem(#G_CouleurCol, -1, "Blanc")
  AddGadgetItem(#G_CouleurCol, -1, "Autre couleur…") : AddGadgetItem(#G_CouleurCol, -1, "Aucune")
  GadgetToolTip(#G_CouleurCol, "Quand notre codeur lit l'image par colonnes, la partie déjà codée se colore en bande verticale: de gauche à droite (image transposée) ou de droite à gauche (image tournée d'un quart de tour)." + #LF$ + "Si les deux sens se font en même temps, les deux bandes se voient; là où elles se croisent, les deux couleurs se mélangent." + #LF$ + "«Autre couleur…»: le choix des couleurs de Windows. «Aucune»: rien n'est coloré.")
  ButtonGadget(#G_Arreter, 0, 0, 10, 10, "Arrêter")
  GadgetToolTip(#G_Arreter, "Arrête le travail en cours.")   ; (bêta 6.3)
  TextGadget(#G_Etat, 0, 0, 10, 10, "Prêt.")             ; (bêta 4.3) deux lignes : le texte long n'est plus coupé
  TextGadget(#G_Resultat, 0, 0, 10, 10, "")

  SetGadgetState(#G_SansPerte, 1) : SetGadgetState(#G_Maximum, 1) : SetGadgetState(#G_Verifier, 1)
  SetGadgetState(#G_Format, 0) : SetGadgetState(#G_QualiteJPEG, 9) : SetGadgetState(#G_Coeurs, 0) : SetGadgetState(#G_GrandeMem, NiveauLu)
  SetGadgetState(#G_Couleur, ChoixCouleur) : SetGadgetState(#G_CouleurCol, ChoixCouleurCol)   ; (bêta 6.9.1)
  Disposer()
  BindEvent(#PB_Event_SizeWindow, @Disposer(), #Fen)
  MajChoix()
  Occupe(#False)
  EnableWindowDrop(#Fen, #PB_Drop_Files, #PB_Drag_Copy)
  EnableGadgetDrop(#G_Apercu, #PB_Drop_Files, #PB_Drag_Copy)   ; (bêta 5.2) glisser aussi sur l'aperçu
  AddWindowTimer(#Fen, #Minuterie, 300)
  ReglerBulles()                       ; (bêta 6.3) info-bulles sur plusieurs lignes, affichées longtemps
  If FenGrande : SetWindowState(#Fen, #PB_Window_Maximize) : EndIf
  HideWindow(#Fen, #False)
EndProcedure

; ---------------------------------------------------------------- départ

InitCRC()
Verrou = CreateMutex()
VerrouPlaces = CreateMutex()
PreparerPlacement()
EmpreinteQuatuor() : EmpreinteQuatuor(1)   ; (bêta 10.1) une fois, avant tout travail ; (bêta 10.9) les deux façons, (la voix ne tourne qu'une fois à la fois)
NbFils = CountCPUs(#PB_System_ProcessCPUs)
If NbFils < 1 : NbFils = 1 : EndIf
NbLogiques = NbFils
CoeursAuto = NbLogiques / 4            ; le quart des processeurs logiques : la moitié des vrais cœurs, pour deux codeurs
If CoeursAuto < 1 : CoeursAuto = 1 : EndIf
If CoeursAuto > 8 : CoeursAuto = 8 : EndIf
FichierIni = GetHomeDirectory() + "PB-SuperImageCompressor.ini"
FichierMemoire = GetHomeDirectory() + "PB-SuperImageCompressor_memoire.txt"   ; (bêta 6.8) la mémoire des réglages
ChargerMemoire()
Define coeursLus, iVit
If OpenPreferences(FichierIni)               ; le nombre de cœurs trouvé par le test, s'il a été fait
  PreferenceGroup("Coeurs")
  coeursLus = ReadPreferenceInteger("Auto", 0)
  If coeursLus >= 1 And coeursLus <= #CoeursMax : CoeursAuto = coeursLus : EndIf
  PartAuto = ReadPreferenceInteger("Part", -1)              ; (bêta 4.2) la part du cœur principal et le placement
  If PartAuto < -1 Or PartAuto > 8 : PartAuto = -1 : EndIf
  PlacementAuto = Bool(ReadPreferenceInteger("Placement", 0) = 1)
  LayAuto = Bool(ReadPreferenceInteger("PoidsParGroupe", 0) = 1)          ; (bêta 4.3)
  Aide2Auto = Bool(ReadPreferenceInteger("DeuxFilsAide", 1) = 1)
  PrefAuto = Bool(ReadPreferenceInteger("Prechargement", 1) = 1)           ; (bêta 4.4)
  PrefDeux = Bool(ReadPreferenceInteger("PrechargementDeux", 1) = 1)
  PreferenceGroup("Niveau")                                                ; (bêta 4.6.1)
  NiveauLu = ReadPreferenceInteger("Choix", 0)
  If NiveauLu < 0 Or NiveauLu > 8 : NiveauLu = 0 : EndIf
  PreferenceGroup("Vitesse")
  ; (bêta 5.2) une valeur par combinaison («V0» à «V15») ; en attendant, les anciennes : Maximum, et l'Extrême des 5.0
  ; et 5.1 (qui avait le réseau) pour Extrême + Réseau
  For iVit = 0 To 15 : VitesseUs(iVit) = ReadPreferenceDouble("V" + Str(iVit), 0) : Next
  VitesseTR = ReadPreferenceDouble("TresRapide", 0)   ; (bêta 8)
  VitesseRapide = ReadPreferenceDouble("RapideNiveau1b", 0)   ; (bêta 8.2) ; (bêta 8.3) nouveau nom
  If VitesseUs(0) = 0 : VitesseUs(0) = ReadPreferenceDouble("Normal", 0) : EndIf
  If VitesseUs(2) = 0 : VitesseUs(2) = ReadPreferenceDouble("Verifier", 0) : EndIf
  If VitesseUs(9) = 0 : VitesseUs(9) = ReadPreferenceDouble("Extreme", 0) : EndIf
  If VitesseUs(11) = 0 : VitesseUs(11) = ReadPreferenceDouble("ExtremeVerifier", 0) : EndIf
  If VitesseUs(13) = 0 : VitesseUs(13) = ReadPreferenceDouble("Duo", 0) : EndIf
  If VitesseUs(15) = 0 : VitesseUs(15) = ReadPreferenceDouble("DuoVerifier", 0) : EndIf
  PreferenceGroup("Affichage")                                             ; (bêta 5.2)
  ChoixCouleur = ReadPreferenceInteger("Avancement", 0)
  If ChoixCouleur < 0 Or ChoixCouleur > 7 : ChoixCouleur = 0 : EndIf
  CouleurAutre = ReadPreferenceInteger("AutreCouleur", CouleurAutre)
  ChoixCouleurCol = 2 : If ChoixCouleur = 2 : ChoixCouleurCol = 0 : EndIf   ; (bêta 6.9.1) au départ : bleu (rouge si les lignes sont en bleu)
  ChoixCouleurCol = ReadPreferenceInteger("AvancementColonnes", ChoixCouleurCol)
  If ChoixCouleurCol < 0 Or ChoixCouleurCol > 7 : ChoixCouleurCol = 2 : EndIf
  CouleurAutreCol = ReadPreferenceInteger("AutreCouleurColonnes", CouleurAutreCol)
  PreferenceGroup("Fenetre")
  FenLargeur = ReadPreferenceInteger("Largeur", FenLargeur) : FenHauteur = ReadPreferenceInteger("Hauteur", FenHauteur)
  FenGrande = Bool(ReadPreferenceInteger("Grande", 0) = 1)
  ClosePreferences()
EndIf
If NbFils > 16 : NbFils = 16 : EndIf
CouleurAvancement = CouleurDuChoix(ChoixCouleur, CouleurAutre)   ; (bêta 5.2)
CouleurAvancementCol = CouleurDuChoix(ChoixCouleurCol, CouleurAutreCol)   ; (bêta 6.9.1)
OuvrirFenetre()

Define ev, fichier.s, liste.s, iDepot, nImg, nPb   ; (bêta 9.8) iDepot, nImg, nPb : les fichiers glissés
Repeat
  ev = WaitWindowEvent()
  Select ev
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #G_Ouvrir
          fichier = OpenFileRequester("Ouvrir une ou plusieurs images", "", "Images|*.png;*.bmp;*.jpg;*.jpeg;*.tif;*.tiff;*.tga;*.gif|Tous les fichiers|*.*", 0, #PB_Requester_MultiSelection)   ; (bêta 9.8) plusieurs : la file d'attente
          If fichier <> ""
            ClearList(ChoixImages())
            While fichier <> ""
              AddElement(ChoixImages()) : ChoixImages() = fichier
              fichier = NextSelectedFileName()
            Wend
            SortList(ChoixImages(), #PB_Sort_Ascending | #PB_Sort_NoCase)   ; par nom : l'ordre rendu par Windows dépend du dernier fichier cliqué
            ChoixOuvrir(1) : ChoixTexte()
          EndIf
        Case #G_SansPerte, #G_PM1, #G_PM2, #G_PM4, #G_PM8, #G_PM16, #G_PM32, #G_Rapide, #G_Maximum, #G_Format, #G_Extreme, #G_Duo, #G_Verifier, #G_Degrades, #G_GrandeMem, #G_Reseau, #G_Grille, #G_ClaudeImg2, #G_Quatuor, #G_TresRapide   ; (bêta 6.7) la case de ClaudeImg2 change la mémoire affichée
          MajChoix()
        Case #G_Couleur                    ; (bêta 5.2)
          If EventType() = #PB_EventType_Change : ChangerCouleur(0) : EndIf
        Case #G_CouleurCol                 ; (bêta 6.9.1)
          If EventType() = #PB_EventType_Change : ChangerCouleur(1) : EndIf
        Case #G_Compresser
          If ListSize(ChoixImages()) > 1     ; (bêta 9.8) plusieurs images choisies : la file d'attente
            LotLancer(1)
          Else
            LancerCompression()
          EndIf
        Case #G_Prevu                      ; (bêta 6.2)
          OuvrirPrevu()
        Case #GP_TexteEcart To #GP_Fermer  ; (bêta 6.2) les éléments de la prévisualisation
          PrevuEvenement(EventGadget(), EventType())
        Case #G_Recherche                  ; (bêta 6.9)
          OuvrirRecherche()
        Case #GR_Arreter, #GR_Fermer       ; (bêta 6.9) les boutons de la Recherche
          RechEvenement(EventGadget())
        Case #G_TestCoeurs
          LancerBanc()
        Case #G_TestMemoire
          LancerTestMemoire()
        Case #G_OuvrirPbsic
          fichier = OpenFileRequester("Ouvrir un ou plusieurs fichiers compressés", "", "Image compressée (*.pbsic)|*.pbsic|Tous les fichiers|*.*", 0, #PB_Requester_MultiSelection)   ; (bêta 9.8)
          If fichier <> ""
            ClearList(ChoixPbsic())
            While fichier <> ""
              AddElement(ChoixPbsic()) : ChoixPbsic() = fichier
              fichier = NextSelectedFileName()
            Wend
            SortList(ChoixPbsic(), #PB_Sort_Ascending | #PB_Sort_NoCase)
            ChoixOuvrir(2) : ChoixTexte()
          EndIf
        Case #G_Decompresser
          If ListSize(ChoixPbsic()) > 1      ; (bêta 9.8) plusieurs fichiers choisis : la file d'attente
            LotLancer(2)
          Else
            LancerDecompression()
          EndIf
        Case #G_Arreter
          Travail\arret = 1
          SetGadgetText(#G_Etat, "Arrêt demandé…")
      EndSelect
    Case #PB_Event_WindowDrop, #PB_Event_GadgetDrop   ; (bêta 5.2) aussi sur l'aperçu
      liste = EventDropFiles()
      If FilTravail = 0 And liste <> ""    ; (bêta 9.8) plusieurs fichiers glissés : les .pbsic d'un côté, les images de l'autre
        nImg = 0 : nPb = 0
        For iDepot = 1 To CountString(liste, #LF$) + 1
          fichier = StringField(liste, iDepot, #LF$)
          If fichier <> "" And FileSize(fichier) >= 0     ; (un dossier a la taille -2 : il n'est pas pris)
            If LCase(GetExtensionPart(fichier)) = "pbsic"
              If nPb = 0 : ClearList(ChoixPbsic()) : EndIf
              AddElement(ChoixPbsic()) : ChoixPbsic() = fichier : nPb + 1
            Else
              If nImg = 0 : ClearList(ChoixImages()) : EndIf
              AddElement(ChoixImages()) : ChoixImages() = fichier : nImg + 1
            EndIf
          EndIf
        Next
        If nPb : SortList(ChoixPbsic(), #PB_Sort_Ascending | #PB_Sort_NoCase) : ChoixOuvrir(2) : EndIf
        If nImg : SortList(ChoixImages(), #PB_Sort_Ascending | #PB_Sort_NoCase) : ChoixOuvrir(1) : EndIf
        If nPb Or nImg : ChoixTexte() : EndIf
      EndIf
    Case #PB_Event_Timer
      If EventTimer() = #Minuterie
        MajAvancement()
        If PrevuOuverte : PrevuMajAvancement() : EndIf   ; (bêta 6.2)
        If RechOuverte : RechMajAvancement() : EndIf     ; (bêta 6.9)
        If ApercuARefaire : ApercuARefaire = #False : MajImageApercu() : EndIf   ; (bêta 5.2) après un changement de taille
      EndIf
    Case #Ev_PrevuFini                     ; (bêta 6.2)
      PrevuFini(EventData(), EventType())
    Case #Ev_RechFini                      ; (bêta 6.9)
      RechFiniCalcul(EventData())
    Case #Ev_Fini
      TravailFini()
      If LotMode : LotApres() : EndIf      ; (bêta 9.8) la file d'attente : noter ce fichier, lancer le suivant
    Case #PB_Event_CloseWindow
      If EventWindow() = #FenPrevu         ; (bêta 6.2) la prévisualisation se ferme seule
        FermerPrevu()
        Continue
      EndIf
      If EventWindow() = #FenRech          ; (bêta 6.9) la Recherche se ferme seule
        FermerRecherche()
        Continue
      EndIf
      SauverFenetre()                      ; (bêta 5.2)
      If FilTravail
        If MessageRequester(#NomLogiciel, "Un travail est en cours. Arrêter et quitter?", #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
          Travail\arret = 1
          WaitThread(FilTravail)
          Break
        EndIf
      Else
        Break
      EndIf
  EndSelect
ForEver
End
; IDE Options = PureBasic 6.41 (Windows - x64)
; Folding = -------------------------------
; Optimizer
; EnableThread
; EnableXP
; Executable = PB-SuperImageCompressor beta 10.9.1.exe
; DisableDebugger
; Compiler = PureBasic 6.41 - C Backend (Windows - x64)
; EnableCompileCount = 4
; EnableBuildCount = 3
; EnableExeConstant