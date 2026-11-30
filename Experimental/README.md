# PB-SuperImageCompressor Expérimental (bêta 10.9.1)

L'atelier du projet : c'est là que les nouvelles idées sont essayées, parfois pour gagner quelques dixièmes de pour cent sur la taille des fichiers.

**Pour un usage normal, prends plutôt le programme du dossier [`PB-SuperImageCompressor/`](../PB-SuperImageCompressor/)** : plus rapide, plus léger, et son format est stable.

## À savoir avant de t'en servir

- **C'est expérimental.** Le format des fichiers change souvent d'une bêta à l'autre. Une bêta relit les fichiers des bêtas plus anciennes, mais une bêta plus ancienne refuse ceux des plus récentes. Garde toujours tes images d'origine.
- **C'est lent** aux efforts les plus forts (Maximum, Extrême, Duo, Trio, Quatuor) : de quelques minutes à plus d'une heure par image, selon l'image et le PC.
- **C'est gourmand en mémoire** : de 256 Mo à 32 Go pour le codeur Maximum, selon le niveau choisi (en « Auto », environ 4 Ko par pixel), et beaucoup plus quand plusieurs codeurs travaillent ensemble.
- **Grandes pages de mémoire** : avec le droit Windows « Verrouiller les pages en mémoire » et le programme lancé en administrateur, il va plus vite. Sans ce droit, il marche quand même.
- **Le Quatuor** (case « 4e voix ») calcule avec des nombres à virgule. Un fichier du Quatuor ne se relit donc **probablement qu'avec le même programme, sur le même PC**. Un programme qui compte autrement refuse le fichier au lieu de sortir une image fausse.
- Windows 64 bits seulement.

## Ce qu'il sait faire

- **Plusieurs efforts** : « Très rapide » et « Rapide » (le même codeur que le programme principal), et surtout « Maximum » : mélange de contextes, prédicteurs par moindres carrés partagés entre plusieurs cœurs, motifs répétés retrouvés n'importe où dans l'image (même tournés ou retournés), « 2e vue », réseau de neurones qui apprend pendant le codage (« Réseau »). « Extrême » et « Duo » font plusieurs codages en même temps et mêlent leurs avis.
- **ClaudeImg2, le Trio et le Quatuor** : plusieurs codeurs différents donnent leur avis sur chaque bit, et un étage final apprend qui croire.
- **Les fichiers JPEG** : le fichier `.jpg` lui-même est rangé sans perte, environ 20 à 30 % plus petit, et rendu à l'octet près.
- **Presque sans perte** : ±1 à ±32, « Grille », « Grille : zones », « Dégradés préservés ».
- **Les plans d'origine** : les images sorties d'un Photo CD Kodak, et les images enregistrées à partir d'un JPEG, sont reconnues et rangées sous leur forme d'origine, ce qui donne des fichiers plus petits.
- « Vérifier » (le fichier est relu avant d'être gardé), file d'attente de plusieurs fichiers, « Prévisualiser... », « Recherche... », « Tester les cœurs... », « Tester les niveaux... », et une mémoire des réglages gagnants.
- Les images refaites s'enregistrent en PNG, BMP ou JPEG.

## Télécharger

Dans la page [**Releases**](https://github.com/DieppedalleDavid/Compresseur-image-PB/releases) du dépôt, en pré-version : `PB-SuperImageCompressor_Experimental_beta_10.9.1.exe`. Windows 64 bits. Le programme n'est pas signé : Windows SmartScreen ou un antivirus peuvent afficher un avertissement.

## Compiler soi-même

Les 13 fichiers de ce dossier doivent rester ensemble : `PB-SuperImageCompressor.pb` inclut les 12 fichiers `.pbi`.

PureBasic 6.41 ou plus récent, Windows x64, compilateur **C**, **« Optimiser le code généré »** et **« Créer un exécutable threadsafe »** cochés. Les options de compilation sont aussi enregistrées à la fin de `PB-SuperImageCompressor.pb`.

## Historique

L'histoire complète de toutes les bêtas, et le détail du format des fichiers, sont dans l'en-tête de `PB-SuperImageCompressor.pb`.

## Licence et remerciements

Voir le [README principal](../README.md) : GNU GPL version 3 ou ultérieure, et la liste des travaux sur lesquels ce programme s'appuie.
