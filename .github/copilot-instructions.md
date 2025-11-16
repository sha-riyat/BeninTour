# Instructions Copilot pour `benin_tour`

## Vue d’ensemble du projet
- Application Flutter mobile (Android/iOS) pour explorer des lieux touristiques du Bénin.
- `lib/main.dart` initialise Firebase via `Firebase.initializeApp` avec `lib/firebase_options.dart` généré par FlutterFire.
- `lib/app.dart` expose `BeninTourApp`, un `MaterialApp.router` basé sur `go_router` et `flutter_riverpod`.
- L’architecture est découpée en :
  - `lib/core/` : configuration, routing, services, thème, widgets génériques.
  - `lib/features/` : dossiers par fonctionnalité (`auth`, `explore`, `favorites`, `map`, `place_detail`, `profile`).

## Navigation et structure d’écrans
- Le routeur principal est défini dans `lib/core/routing/app_router.dart` avec `go_router`.
- Utilise un `StatefulShellRoute.indexedStack` pour la navigation à onglets (Explore / Map / Favorites / Profile) via `HomeShellPage`.
- Les chemins utiles :
  - `/welcome` → `WelcomePage` (auth/onboarding).
  - `/explore`, `/map`, `/favorites`, `/profile` → pages de l’onglet principal.
  - `/place/:id` (`Routes.placeDetail`) → `PlaceDetailPage`.
- Quand tu ajoutes un nouvel écran, ajoute une route dans `Routes` + la `GoRoute` correspondante.

## Données, Firestore et fallback JSON
- Les lieux (`Place`) viennent de deux data sources :
  - `PlacesRemoteDataSource` (`lib/features/explore/data/datasources/places_remote_data_source.dart`) → lit la collection Firestore `places` via `FirebaseFirestore`.
  - `PlacesLocalDataSource` (`lib/features/explore/data/datasources/places_local_data_source.dart`) → lit le JSON `assets/data/benin_tourism_data.json` (fallback offline).
- Les deux sources enrichissent les données via `enrichPlace` (`lib/features/explore/data/mappers/place_enricher.dart`, à réutiliser pour tout nouveau flux de lieux).
- Le modèle de domaine `Place` (`lib/features/explore/domain/entities/place.dart`) est un type `freezed` + `json_serializable`.
  - Si tu ajoutes des champs : mets-les dans `Place`, mets des valeurs par défaut pertinentes, puis exécute `flutter pub run build_runner build --delete-conflicting-outputs`.

## State management et providers
- Le projet utilise `flutter_riverpod`/`hooks_riverpod`.
- Les services/datasources sont exposés comme `Provider` (ex : `firebaseFirestoreProvider`, `placesRemoteDataSourceProvider`).
- Pour consommer les données dans l’UI :
  - Crée un `Notifier`/`AsyncNotifier` ou un `StateNotifierProvider` au niveau feature.
  - Injecte les data sources via `ref.read(...)` plutôt que d’instancier directement.
- Exemple : pour introduire un nouveau repository, expose-le d’abord via un `Provider` dans `lib/features/<feature>/data` ou `domain`.

## Conventions par feature
- Chaque feature suit une structure typique :
  - `data/` (datasources, mappers, modèles DTO).
  - `domain/` (entities, éventuellement use cases).
  - `presentation/` (pages, widgets, providers de vue).
- Quand tu ajoutes une fonctionnalité, calque-toi sur `lib/features/explore/` pour la séparation data/domain/presentation et la nomenclature des fichiers.

## Thème, UI et composants communs
- Le thème global est dans `lib/core/theme/app_theme.dart` (couleurs, typographies Google Fonts, etc.).
- Les widgets partagés (barre d’onglets, cartes de lieux, layouts vitrés, etc.) résident dans `lib/core/widgets/`.
- Respecte les styles existants (bordures, arrondis, ombres) en réutilisant les composants existants plutôt qu’en recréant des widgets ad hoc.

## Workflows de développement
- Installation & run :
  - `flutter pub get`
  - `flutter run`
- Tests :
  - `flutter test` (les tests se trouvent dans `test/`).
- Génération de code (modèles Freezed/JSON) :
  - `flutter pub run build_runner build --delete-conflicting-outputs`.
- Firebase :
  - Utilise `flutterfire configure` pour régénérer `firebase_options.dart` si la config change.

## Intégrations externes
- Firebase : `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_analytics`.
- Auth : `google_sign_in`, `flutter_facebook_auth` avec flux d’auth géré côté feature `auth`.
- Carte : `flutter_map` + `latlong2` dans la feature `map`.
- Média : `video_player` pour les vidéos, `cached_network_image` pour les images.

## Attentes pour les agents IA
- Toujours suivre la structure par feature existante et l’injection via `Provider`.
- Ne pas modifier `lib/firebase_options.dart` à la main (fichier généré).
- Quand tu introduis de nouveaux modèles de données, utilise `freezed` + `json_serializable` comme pour `Place`.
- Préserver la compatibilité offline : toute nouvelle source de lieux doit gérer un fallback local ou ne pas casser `PlacesLocalDataSource`.
