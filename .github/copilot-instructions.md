# Instructions Copilot — `benin_tour` (Android v2)

## Vue d'ensemble
- Application **Android** Flutter 3.50 / Dart 3.14 pour découvrir les **101 sites touristiques** des **12 départements du Bénin**, avec identité éditoriale *« Papier Lin, Terre d'Abomey & Or Royal »* (Light + Dark) et gamification culturelle (**Passeport du Bénin**).
- Focus **Android uniquement** (`applicationId` et `namespace` unifiés sur `com.benintour.app`, Edge-to-Edge, Predictive Back).
- **Authentification** : **Google Sign-In v7.2** (`GoogleSignIn.instance.initialize()` + `authenticate()`) + **Mode Invité** 100 % fonctionnel. **Facebook Auth a été supprimé.**

## Architecture (`lib/`)
- `lib/core/` : `config/app_constants.dart`, `theme/` (`AppPalette` Light/Dark, `AppTheme`, `ThemeModeController`), `routing/` (`GoRouter 18` singleton avec `ref.listen`), `utils/` (`StringNormalizer`, `GeoDistance`), `widgets/` (`AppNetworkImage` basé sur `CachedNetworkImageProvider` v4, `FloatingGlassDock`, `BeninGeometricPatternPainter`, `HomeShellPage`).
- `lib/features/` :
  - `auth/` : `AuthSession` (`sealed class`), `FirebaseAuthRepository`, `AuthController` (Riverpod 3 `Notifier`), `WelcomePage`.
  - `places/` : `Place`, `PlaceCategory`, `BeninDepartment`, `PlacesRepositoryImpl` (Offline-First : JSON `assets/data/benin_places_v2.json` instantané + fusion Firestore en arrière-plan), `ExplorePage`, `PlaceDetailPage`, `EditorialPlaceCard`, `SurpriseMeDialog`.
  - `map/` : `MapPage` (`flutter_map 8` + tuiles CARTO Voyager/Dark Matter + `userAgentPackageName` + carrousel synchronisé).
  - `favorites/` : `FavoritesController` (`SharedPreferencesAsync` + sync/fusion Firestore `users/{uid}/favorites`).
  - `passport/` : `PassportController`, `DepartmentStampCard` (12 timbres postaux dentelés), `BeninQuizDialog`, `PassportPage` (rangs, XP, série, 5 quêtes).
  - `profile/` : `AboutPage`, `LegalPage`.

## Règles projet
- Utiliser **Riverpod 3** (`Notifier` / `AsyncNotifier`) — jamais `StateNotifier` ni `flutter_hooks`.
- Ne jamais recréer `GoRouter` via `ref.watch(authControllerProvider)` — utiliser `ref.listen` + `refreshListenable`.
- Toujours utiliser `AppNetworkImage` (compatible `cached_network_image 4.x`) avec `AppConstants.imageHeaders`.
- Ne jamais modifier `lib/firebase_options.dart` manuellement.
- Pour peupler Firestore : `firebase/seed/seed_places.mjs` (Firebase Admin SDK).
