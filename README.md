# Atlas du Maroc

Atelier de web mapping en Flutter. Les boutons 1 à 5 ouvrent chaque exercice indépendamment. Le viseur rétablit le cadrage initial. Les tuiles proviennent d’[OpenStreetMap](https://www.openstreetmap.org/copyright).

| Exercice | Manipulation et résultat attendu |
| --- | --- |
| 1. Carte simple | Déplacer et zoomer sur Casablanca, centrée à 33,5731 / −7,5898 au zoom 13. |
| 2. Marqueur | Déplacer la carte et vérifier que le repère rouge reste attaché à la même position. |
| 3. Trois villes | Comparer Casa en rouge, Rabat en bleu et Marrakech en vert. Le cadrage est calculé à partir des trois points. |
| 4. Interaction | Toucher le repère de Casablanca puis celui de Rabat. Un message indique la ville choisie. |
| 5. Repère personnalisé | Observer la bulle blanche, l’icône et la flèche sur la mosquée Hassan II à Casablanca. |

## Lancer

Avec Flutter 3.50 et Dart 3.14, depuis la racine du projet, exécuter les commandes suivantes.

```sh
flutter pub get
flutter run -d chrome
```

Pour un téléphone ou un émulateur, choisir la cible avec `flutter devices` puis `flutter run -d ID`. La connexion Internet est nécessaire pour afficher le fond de carte. La permission Android est déclarée dans le manifeste principal. Aucune clé ni permission de localisation n’est nécessaire.

## Structure et vérification

Dans [lib/main.dart](lib/main.dart), l’énumération `Exercise` décrit les cinq cas. `MapExercise` superpose les marqueurs à la couche de tuiles. Avec flutter_map 8, les paramètres s’appellent `initialCenter`, `initialZoom` et `Marker.child`. L’exercice 5 utilise les coordonnées de la mosquée pour placer la bulle sur le monument.

```sh
flutter analyze
flutter test
flutter build web
```

Le [test de navigation](test/widget_test.dart) parcourt les cinq cartes au format téléphone, vérifie les noms, les quantités de marqueurs, le message au toucher et le retour au départ. Les tuiles distantes sont désactivées pendant ce test.

## Références

Énoncé de l’atelier FlutterG2 de Pr. Hanae Sbai, [flutter_map](https://pub.dev/packages/flutter_map), [latlong2](https://pub.dev/packages/latlong2), [url_launcher](https://pub.dev/packages/url_launcher). Assistance de Codex pour l’implémentation, les tests et la documentation.
