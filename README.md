# Compresseur d'image PB : PB-SuperImageCompressor

Compresseur d'images **sans perte**, écrit en PureBasic (les codeurs sont en C, à l'intérieur des fichiers PureBasic). Il range une image dans un fichier `.pbsic` et la refait ensuite **à l'identique, pixel par pixel**.

Projet de David. Le code a été écrit par Claude (Anthropic), pour David.

## Deux programmes

| | **PB-SuperImageCompressor** | **PB-SuperImageCompressor Expérimental** |
|---|---|---|
| Dossier | [`PB-SuperImageCompressor/`](PB-SuperImageCompressor/) | [`Experimental/`](Experimental/) |
| Version | 5.4 bêta | bêta 10.9.1 |
| Pour qui | **Tout le monde : c'est le programme à utiliser.** | Ceux qui cherchent les fichiers les plus petits possibles et acceptent d'attendre. |
| Vitesse | Quelques secondes par image (environ 12 s en « Rapide » pour une capture de jeu de 1273 x 1018, sur le PC de David) | De quelques minutes à plus d'une heure par image aux efforts les plus forts |
| Mémoire | Environ 1 Go pour compresser et 0,4 Go pour décompresser une capture de 1273 x 1018 | Plusieurs Go |
| Format des fichiers | Stable | Peut changer d'une bêta à l'autre |

## PB-SuperImageCompressor (le programme)

### Ce qu'il fait

- **Compresse** les images PNG, JPEG, BMP, GIF, TGA et TIFF, chacune dans un fichier `.pbsic` à côté d'elle. Chaque fichier est décompressé pendant la compression et comparé à l'image : il n'est écrit que si tout est identique.
- **Décompresse** les fichiers `.pbsic` en PNG, après avoir contrôlé leur empreinte (CRC32).
- **Une liste de fichiers** : on ajoute des fichiers ou on glisse des fichiers et des dossiers (sous-dossiers compris). Plusieurs fichiers sont traités en même temps, chacun par une copie invisible du programme en priorité basse. Un fichier n'est lancé que s'il reste assez de mémoire libre.
- **Deux niveaux** : « Rapide », et « Moyen » (environ 2,5 % plus petit, environ deux fois plus long).
- **« Inclure un aperçu »** (facultatif) : une petite image d'environ 3 Ko ajoutée au fichier, montrée dès son ouverture.
- **« Lier les .pbsic à ce programme »** : un double-clic sur un `.pbsic` l'ouvre dans le programme, et l'Explorateur de Windows montre leurs miniatures (avec `PBSIC_Miniatures.dll`). Pour ton compte Windows seulement, sans droits d'administrateur. « Les délier » défait tout.

Un fichier JPEG a déjà perdu des détails : compresser ses pixels sans perte donne normalement un fichier **plus gros** que le JPEG. (L'Expérimental, lui, sait ranger le fichier `.jpg` lui-même, sans perte, en plus petit.)

### Télécharger

Dans la page [**Releases**](https://github.com/DieppedalleDavid/Compresseur-image-PB/releases) du dépôt : `PB-SuperImageCompressor_5.4.zip`, qui contient `PB-SuperImageCompressor.exe` et `PBSIC_Miniatures.dll`. Les deux fichiers doivent rester dans le même dossier. Windows 64 bits seulement.

Les programmes ne sont pas signés : Windows SmartScreen ou un antivirus peuvent afficher un avertissement au premier lancement.

### Compiler soi-même

PureBasic 6.41 ou plus récent, Windows x64. Dans **Compilateur > Options du compilateur** :

- compilateur **C** (pas l'assembleur) ;
- **« Optimiser le code généré »** coché ;
- **« Créer un exécutable threadsafe »** coché ;
- sans le débogueur, pour la vraie vitesse.

Puis **Compilateur > Créer un exécutable**, toujours sous le nom `PB-SuperImageCompressor.exe` : le lien des `.pbsic` avec Windows en dépend.

La DLL des miniatures : `PBSIC_Miniatures.pb`, avec les mêmes options et le format d'exécutable **« Shared DLL »**, compilée en `PBSIC_Miniatures.dll` à côté du programme. Avant de remplacer la DLL, clique sur « Les délier » : Windows la garde ouverte tant qu'elle sert.

## PB-SuperImageCompressor Expérimental

C'est l'atelier du projet : là où les nouvelles idées sont essayées, parfois pour gagner quelques dixièmes de pour cent. Codeur « Maximum » avec réseau de neurones, motifs répétés retrouvés même tournés ou retournés, plusieurs codeurs qui mêlent leurs avis (Duo, Trio, Quatuor), recompression sans perte des fichiers JPEG, modes presque sans perte (±N, Grille)...

Il est lent, gourmand en mémoire, et son format change d'une bêta à l'autre. **Lis [son README](Experimental/README.md) avant de t'en servir.**

## Les fichiers .pbsic

Les deux programmes écrivent le même en-tête de 26 octets, qui commence par `PBSIC`. Son 7e octet dit quel codeur a fait le fichier :

| Numéro | Codeur | Écrit par |
|---|---|---|
| **40** | Rapide V4 (ImageTR) : « Rapide » et « Moyen » du programme, « Très rapide » et « Rapide » de l'Expérimental | Les deux (le programme depuis la 5.4) |
| 12 | Programme 4.0 à 5.3 : le même Rapide V4. Expérimental : son codeur rapide ImageCM12 (son flux commence par 1 ou 2, celui du Rapide V4 par 5 ou 6) | Les deux, avec un sens différent |
| 13 | Maximum | L'Expérimental |
| 20, 21, 22 | Fichier JPEG rangé tel quel (JpegCM2, JpegCM3, JpegCM4) | L'Expérimental |
| 30 | ClaudeImg2 | L'Expérimental |
| 31 | Trio et Quatuor | L'Expérimental |

Le programme relit les fichiers du codeur 40 (et ses anciens fichiers du codeur 12). L'Expérimental relit tout ce qu'il écrit, ainsi que les fichiers du programme 5.4 (ou plus récent) faits sans aperçu.

## Remerciements et travaux de référence

Ce projet s'appuie sur le travail de beaucoup d'autres. Voici ce qui a été repris, ou dont l'idée a été reprise :

- **PAQ et lpaq1**, de Matt Mahoney ([mattmahoney.net/dc](http://mattmahoney.net/dc/)) : le principe de tout le projet (plusieurs modèles donnent leur avis sur chaque bit, des mélangeurs apprennent à qui faire confiance, des tables de correction, un codeur arithmétique).
- **paq8px**, projet lancé par Jan Ondrus, avec de nombreux contributeurs ([github.com/hxim/paq8px](https://github.com/hxim/paq8px)), sous GPL v2 ou ultérieure : la mémoire des cases sous forme d'« états », la chaîne des corrections (APM), la liaison directe du mélangeur, et de nombreux prédicteurs d'image (dont les 122 prédicteurs de paq8px repris dans ClaudeImg2, et ses groupes A et B).
- **Lepton**, de Dropbox ([github.com/dropbox/lepton](https://github.com/dropbox/lepton)), sous licence Apache 2.0 : deviner les coefficients du bord d'un bloc et sa moyenne par la continuité avec les blocs voisins (les aperçus du programme, les codeurs JPEG de l'Expérimental).
- **packJPG**, de Matthias Stirner ([github.com/packjpg](https://github.com/packjpg)) : la recompression sans perte des fichiers JPEG.
- **CALIC**, de Xiaolin Wu et Nasir Memon : le prédicteur GAP.
- **LOCO-I / JPEG-LS** (Hewlett-Packard) : le prédicteur MED.
- **PNG** : le prédicteur de Paeth (Alan W. Paeth).
- **JPEG / JFIF** : les blocs 8 x 8 et leur transformée (DCT), l'ordre en zigzag, les tables de quantification de base, la conversion des couleurs (aperçus, plans d'origine).
- **AV1 et VVC** : des idées de prédiction à l'intérieur de l'image (JpegCM4).
- **Kodak Photo CD** : la façon dont ces images ont été fabriquées (plans d'origine).
- Le **CRC32** de zlib, des constantes de mélange de **xxHash** (Yann Collet), le filtre de **Lanczos**, les prédicteurs adaptatifs **NLMS** et les **moindres carrés**.
- Pour mesurer et comparer : **SSIMULACRA 2**, **JPEG XL**, **AVIF**, **paq8px**, et les images de test **Kodak**.

Le code a été écrit par **Claude (Anthropic)** pour David, au fil de nombreuses conversations. ClaudeImg2 est le codeur de « l'autre Claude », écrit dans une autre conversation. JpegCM2 vient du [Compresseur de Code PB](https://github.com/DieppedalleDavid/Compresseur-de-Code-PB) de David.

## Licence

Copyright (C) 2026 Dieppedalle David.

Ce programme est un logiciel libre : tu peux le redistribuer et le modifier selon les termes de la **GNU General Public License, version 3 ou (à ton choix) toute version ultérieure**, publiée par la Free Software Foundation. Il est distribué dans l'espoir qu'il sera utile, mais **sans aucune garantie**. Voir le fichier [LICENSE](LICENSE).

Il contient du code et des idées tirés de paq8px (GPL v2 ou ultérieure) et d'autres travaux cités plus haut.
