# Benin Tour 🌍

[![GitHub](https://img.shields.io/badge/GitHub-sha--riyat%2FBeninTour-blue?logo=github)](https://github.com/sha-riyat/BeninTour)
[![Flutter](https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange?logo=firebase)](https://firebase.google.com)

**Benin Tour** est une application mobile Flutter (Android & iOS) permettant de découvrir les sites touristiques emblématiques du Bénin : monuments historiques, musées, sites naturels, plages, lieux spirituels, marchés et expériences culturelles immersives.

L'application combine une interface moderne avec navigation par onglets, une carte interactive OpenStreetMap, l'authentification Firebase (Google, Facebook, mode invité), et un système de données hybride (Firebase Firestore + JSON local en fallback offline).

---

## 📋 Table des matières

- [Fonctionnalités principales](#-fonctionnalités-principales)
- [Prérequis](#-prérequis)
- [Installation et configuration](#-installation-et-configuration)
  - [1. Cloner le projet](#1-cloner-le-projet)
  - [2. Installer Flutter](#2-installer-flutter)
  - [3. Installer les dépendances](#3-installer-les-dépendances)
  - [4. Configuration Firebase](#4-configuration-firebase)
  - [5. Configuration Android](#5-configuration-android)
  - [6. Configuration iOS](#6-configuration-ios)
  - [7. Générer les fichiers de code](#7-générer-les-fichiers-de-code)
  - [8. Importer les données dans Firestore](#8-importer-les-données-dans-firestore)
- [Lancement de l'application](#-lancement-de-lapplication)
- [Structure du projet](#-structure-du-projet)
- [Architecture technique](#-architecture-technique)
- [Données et modèles](#-données-et-modèles)
- [Scripts utilitaires](#-scripts-utilitaires)
- [Tests](#-tests)
- [Build de production](#-build-de-production)
- [Dépannage](#-dépannage)
- [Contribution](#-contribution)
- [Crédits](#-crédits)

---

## ✨ Fonctionnalités principales

### 🔐 Authentification
- **Connexion Google** : authentification via Google Sign-In
- **Connexion Facebook** : authentification via Facebook Login
- **Mode invité** : accès en lecture seule sans compte

### 🗺️ Navigation par onglets
- **Explorer** : découverte des lieux avec filtres par catégorie
- **Carte** : visualisation interactive sur OpenStreetMap avec pins personnalisés par catégorie
- **Favoris** : sauvegarde des lieux préférés
- **Profil** : gestion du compte, paramètres, informations légales, crédits

### 📍 Découverte des lieux
- Liste des sites touristiques avec images
- Filtrage par catégorie (Monument, Musée, Site naturel, Plage, Culture, Patrimoine, etc.)
- Détails complets : description, région, activités, accessibilité
- Géolocalisation précise (latitude/longitude)
- Galerie d'images et vidéos

### 🌐 Données hybrides
- **Firestore** comme source principale (temps réel)
- **JSON local** comme fallback automatique (mode offline)

### 🎨 Interface moderne
- Design épuré avec Material Design
- Navigation fluide avec `go_router`
- Thème personnalisé avec Google Fonts
- Icônes de l'app personnalisées pour Android et iOS

---

## 🛠️ Prérequis

Avant de commencer, assurez-vous d'avoir installé :

### Logiciels requis

| Outil | Version minimale | Description |
|-------|------------------|-------------|
| **Flutter SDK** | 3.19.0+ | Framework de développement |
| **Dart SDK** | 3.9.2+ | Inclus avec Flutter |
| **Android Studio** | 2023+ | Pour le développement Android |
| **Xcode** | 14+ | Pour le développement iOS (macOS uniquement) |
| **Git** | 2.0+ | Gestion de version |
| **Firebase CLI** | Dernière | Pour la configuration Firebase |
| **FlutterFire CLI** | Dernière | Pour générer les fichiers de config Firebase |

### Comptes en ligne requis

- **Compte Firebase** (gratuit) : [console.firebase.google.com](https://console.firebase.google.com)
- **Compte Google Cloud** (gratuit) : pour l'authentification Google
- **Compte Facebook Developers** (gratuit) : pour l'authentification Facebook (optionnel)

### Plateformes de développement

- **Pour Android** : Windows, macOS ou Linux + Android Studio
- **Pour iOS** : macOS uniquement + Xcode

---

## 🚀 Installation et configuration

### 1. Cloner le projet

```bash
git clone https://github.com/sha-riyat/BeninTour.git
cd BeninTour/benin_tour
```

Si vous partez du code source sans Git, décompressez simplement l'archive et naviguez dans le dossier `benin_tour`.

### 2. Installer Flutter

Si Flutter n'est pas encore installé sur votre machine :

#### Sur macOS/Linux :
```bash
# Télécharger Flutter
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Vérifier l'installation
flutter doctor
```

#### Sur Windows :
1. Téléchargez le SDK Flutter depuis [flutter.dev](https://flutter.dev/docs/get-started/install/windows)
2. Extrayez l'archive dans `C:\src\flutter`
3. Ajoutez `C:\src\flutter\bin` au PATH
4. Exécutez `flutter doctor` dans PowerShell/CMD

#### Vérification :
```bash
flutter doctor -v
```

Résolvez tous les problèmes signalés (licences Android, Xcode, etc.).

### 3. Installer les dépendances

Depuis la racine du projet :

```bash
flutter pub get
```

Cette commande télécharge toutes les dépendances listées dans `pubspec.yaml` :
- `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_analytics`
- `google_sign_in`, `flutter_facebook_auth`
- `flutter_riverpod`, `hooks_riverpod`
- `go_router`
- `flutter_map`, `latlong2`
- `freezed`, `json_serializable`
- `url_launcher`, `cached_network_image`, `video_player`
- etc.

### 4. Configuration Firebase

#### 4.1. Créer un projet Firebase

1. Allez sur [console.firebase.google.com](https://console.firebase.google.com)
2. Cliquez sur **"Ajouter un projet"**
3. Nommez votre projet (ex: `benin-tour`)
4. Activez Google Analytics (optionnel mais recommandé)
5. Créez le projet

#### 4.2. Activer les services Firebase

Dans la console Firebase de votre projet :

**Authentication** :
1. Allez dans **Authentication** → **Sign-in method**
2. Activez **Google** :
   - Cochez "Activer"
   - Configurez l'email de support
   - Sauvegardez
3. Activez **Facebook** (optionnel) :
   - Obtenez l'App ID et App Secret depuis [developers.facebook.com](https://developers.facebook.com)
   - Collez-les dans Firebase
   - Ajoutez l'URL de redirection OAuth dans votre app Facebook
4. Activez **Anonymous** si vous voulez le mode invité

**Firestore Database** :
1. Allez dans **Firestore Database**
2. Cliquez sur **"Créer une base de données"**
3. Choisissez le mode **Test** pour commencer (règles ouvertes temporairement)
4. Sélectionnez une région (ex: `europe-west1`)
5. Créez la base

**Storage** (optionnel, pour héberger images/vidéos) :
1. Allez dans **Storage**
2. Activez le service
3. Utilisez les règles par défaut

**Analytics** (optionnel) :
- Déjà activé si vous l'avez choisi à la création

#### 4.3. Installer Firebase CLI et FlutterFire CLI

```bash
# Installer Firebase CLI (nécessite Node.js)
npm install -g firebase-tools

# Se connecter à Firebase
firebase login

# Installer FlutterFire CLI
dart pub global activate flutterfire_cli
```

Ajoutez `~/.pub-cache/bin` (macOS/Linux) ou `%USERPROFILE%\AppData\Local\Pub\Cache\bin` (Windows) à votre PATH si ce n'est pas déjà fait.

#### 4.4. Configurer FlutterFire

Depuis la racine du projet `benin_tour/` :

```bash
flutterfire configure --project=<votre-id-projet-firebase>
```

Sélectionnez les plateformes :
- `android`
- `ios`
- `web` (optionnel)

Cette commande :
- Génère `lib/firebase_options.dart` avec vos clés API
- Crée/met à jour `android/app/google-services.json`
- Crée/met à jour `ios/Runner/GoogleService-Info.plist`
- Configure automatiquement les plugins Firebase

**Important** : Ne commitez JAMAIS les fichiers contenant vos clés API privées dans un dépôt public. Ajoutez-les à `.gitignore` si nécessaire.

#### 4.5. Configurer les règles Firestore (sécurité)

Dans la console Firebase → **Firestore Database** → **Règles**, remplacez par :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Collection places : lecture publique, écriture authentifiée
    match /places/{placeId} {
      allow read: if true;  // Tout le monde peut lire
      allow write: if request.auth != null;  // Seuls les utilisateurs connectés peuvent écrire
    }
    
    // Collection favorites : lecture/écriture uniquement pour l'utilisateur propriétaire
    match /users/{userId}/favorites/{favoriteId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

Publiez les règles.

### 5. Configuration Android

#### 5.1. Package name

Le package name par défaut est `com.benintour.app` (défini dans `android/app/build.gradle.kts`).

Si vous voulez le changer :
1. Ouvrez `android/app/build.gradle.kts`
2. Modifiez `applicationId = "com.benintour.app"` par votre propre package
3. Renommez les dossiers dans `android/app/src/main/kotlin/` en conséquence
4. Mettez à jour `MainActivity.kt` avec le nouveau package

#### 5.2. Google Sign-In sur Android

Le fichier `google-services.json` généré par FlutterFire contient déjà le client OAuth.

Pour vérifier :
1. Allez dans [console.cloud.google.com](https://console.cloud.google.com)
2. Sélectionnez votre projet Firebase
3. **APIs & Services** → **Credentials**
4. Vérifiez qu'un "OAuth 2.0 Client ID" de type Android existe
5. Le SHA-1 de votre keystore de debug doit être ajouté :

```bash
# Obtenir le SHA-1 de debug
cd android
./gradlew signingReport
```

Copiez le SHA-1 affiché sous `Variant: debug` et ajoutez-le dans Firebase :
- Console Firebase → **Project Settings** → **Your apps** → Android app → **Add fingerprint**

#### 5.3. Facebook Login sur Android (optionnel)

1. Créez une app sur [developers.facebook.com](https://developers.facebook.com)
2. Notez l'**App ID**
3. Ajoutez-le dans `android/app/src/main/res/values/strings.xml` :

```xml
<resources>
    <string name="app_name">Benin Tour</string>
    <string name="facebook_app_id">VOTRE_APP_ID</string>
    <string name="fb_login_protocol_scheme">fbVOTRE_APP_ID</string>
</resources>
```

4. Mettez à jour `android/app/src/main/AndroidManifest.xml` (ajoutez dans `<application>`) :

```xml
<meta-data
    android:name="com.facebook.sdk.ApplicationId"
    android:value="@string/facebook_app_id"/>
```

5. Dans Facebook Developers, ajoutez le hash key :

```bash
keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64
```

Mot de passe par défaut : `android`

### 6. Configuration iOS

#### 6.1. Bundle Identifier

Le bundle ID par défaut est `com.example.beninTour`.

Pour le modifier :
1. Ouvrez `ios/Runner.xcworkspace` dans Xcode
2. Sélectionnez le projet **Runner** dans le navigateur
3. Sous **General** → **Identity**, changez le **Bundle Identifier**
4. Sauvegardez

#### 6.2. Google Sign-In sur iOS

Le fichier `GoogleService-Info.plist` est déjà configuré par FlutterFire.

Ajoutez l'URL scheme dans `ios/Runner/Info.plist` :

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <!-- Remplacez par votre REVERSED_CLIENT_ID depuis GoogleService-Info.plist -->
            <string>com.googleusercontent.apps.VOTRE-CLIENT-ID</string>
        </array>
    </dict>
</array>
```

Trouvez `REVERSED_CLIENT_ID` dans `ios/Runner/GoogleService-Info.plist`.

#### 6.3. Facebook Login sur iOS (optionnel)

Suivez la documentation de `flutter_facebook_auth` pour ajouter l'App ID et les URL schemes dans `Info.plist`.

#### 6.4. Permissions iOS

Dans `ios/Runner/Info.plist`, ajoutez les permissions nécessaires :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>L'application utilise votre localisation pour vous montrer les lieux proches.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>L'application a besoin d'accéder à vos photos pour partager des lieux.</string>
```

### 7. Générer les fichiers de code

Le projet utilise `freezed` et `json_serializable` pour générer du code Dart :

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Cette commande génère :
- `*.freezed.dart` : classes immutables avec `copyWith`, `toString`, `==`, etc.
- `*.g.dart` : sérialisation JSON

**Note** : Si vous modifiez un fichier avec `@freezed` ou `@JsonSerializable`, relancez cette commande.

### 8. Importer les données dans Firestore

Le projet contient des données de lieux touristiques dans `assets/data/benin_tourism_data_with_coords.json`.

#### Option A : Import manuel via console Firebase

1. Allez dans **Firestore Database** → **Data**
2. Créez une collection `places`
3. Ajoutez manuellement quelques documents (ou importez via un script)

#### Option B : Utiliser les scripts de migration

Le projet fournit deux scripts dans `tool/` :

**1. Mettre à jour les coordonnées** :
```bash
flutter run -t tool/update_places_coords.dart
```

Ce script lit `benin_tourism_data_with_coords.json` et met à jour les champs `latitude` et `longitude` dans Firestore pour chaque lieu.

**2. Mettre à jour les catégories** :
```bash
flutter run -t tool/update_places_categories.dart
```

Ce script met à jour le champ `category` de chaque lieu dans Firestore à partir du JSON.

**Important** : Ces scripts nécessitent que :
- Firebase soit configuré
- Vous ayez déjà créé la collection `places` avec au moins un document par lieu (avec le même `id` que dans le JSON)

#### Option C : Script d'import complet (à créer)

Créez un fichier `tool/import_all_places.dart` :

```dart
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import '../lib/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final file = File('assets/data/benin_tourism_data_with_coords.json');
  final jsonString = await file.readAsString();
  final List<dynamic> data = json.decode(jsonString);

  final firestore = FirebaseFirestore.instance;
  final batch = firestore.batch();

  for (var item in data) {
    final docRef = firestore.collection('places').doc(item['id']);
    batch.set(docRef, item, SetOptions(merge: true));
  }

  await batch.commit();
  print('✅ ${data.length} lieux importés dans Firestore !');
  exit(0);
}
```

Puis lancez :
```bash
flutter run -t tool/import_all_places.dart
```

---

## 🎯 Lancement de l'application

### Sur émulateur/simulateur

#### Android :
```bash
# Lister les émulateurs disponibles
flutter emulators

# Lancer un émulateur
flutter emulators --launch <emulator_id>

# Lancer l'app
flutter run
```

#### iOS (macOS uniquement) :
```bash
# Lister les simulateurs
xcrun simctl list devices

# Lancer un simulateur
open -a Simulator

# Lancer l'app
flutter run
```

### Sur appareil physique

#### Android :
1. Activez le **mode développeur** sur votre téléphone Android
2. Activez le **débogage USB**
3. Connectez le téléphone via USB
4. Exécutez :

```bash
flutter devices  # Vérifier que l'appareil est détecté
flutter run
```

#### iOS :
1. Connectez votre iPhone/iPad via USB
2. Ouvrez Xcode et configurez le signing (Team, provisioning profile)
3. Exécutez :

```bash
flutter run
```

### Mode release (performance optimale)

```bash
flutter run --release
```

### Hot reload pendant le développement

Pendant que l'app tourne :
- Tapez `r` dans le terminal pour hot reload
- Tapez `R` pour hot restart
- Tapez `q` pour quitter

---

## 📁 Structure du projet

```
benin_tour/
├── android/                    # Configuration et code natif Android
│   ├── app/
│   │   ├── build.gradle.kts   # Configuration Gradle
│   │   ├── google-services.json  # Config Firebase Android
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── kotlin/         # Code Kotlin (MainActivity)
│   └── build.gradle.kts
├── ios/                        # Configuration et code natif iOS
│   ├── Runner/
│   │   ├── Info.plist         # Config iOS
│   │   ├── GoogleService-Info.plist  # Config Firebase iOS
│   │   └── AppDelegate.swift
│   └── Runner.xcworkspace
├── assets/                     # Ressources statiques
│   ├── data/
│   │   ├── benin_tourism_data.json  # Données de lieux (legacy)
│   │   └── benin_tourism_data_with_coords.json  # Avec lat/long
│   ├── icons/
│   │   └── app_icon.png       # Icône de l'app
│   ├── images/                # Images locales
│   └── video/                 # Vidéos locales
├── lib/                        # Code source Dart
│   ├── main.dart              # Point d'entrée de l'app
│   ├── app.dart               # Widget racine avec router
│   ├── firebase_options.dart  # Config Firebase (généré)
│   ├── core/                  # Code partagé
│   │   ├── config/
│   │   │   └── app_config.dart  # Constantes globales
│   │   ├── routing/
│   │   │   └── app_router.dart  # Configuration GoRouter
│   │   ├── theme/
│   │   │   └── app_theme.dart  # Thème Material
│   │   ├── utils/
│   │   │   └── geo_utils.dart  # Utilitaires géolocalisation
│   │   └── widgets/
│   │       └── home_shell_page.dart  # Navigation à onglets
│   └── features/              # Fonctionnalités organisées par feature
│       ├── auth/              # Authentification
│       │   ├── data/
│       │   │   └── providers/auth_providers.dart
│       │   └── presentation/
│       │       ├── controllers/auth_controller.dart
│       │       └── pages/welcome_page.dart
│       ├── explore/           # Exploration des lieux
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   └── repositories/
│       │   ├── domain/
│       │   │   ├── entities/place.dart
│       │   │   └── repositories/places_repository.dart
│       │   └── presentation/
│       │       ├── controllers/explore_controller.dart
│       │       ├── pages/explore_page.dart
│       │       └── widgets/
│       ├── map/               # Carte interactive
│       │   └── presentation/
│       │       └── pages/map_page.dart
│       ├── favorites/         # Gestion des favoris
│       │   └── presentation/
│       │       ├── controllers/favorites_controller.dart
│       │       └── pages/favorites_page.dart
│       ├── profile/           # Profil utilisateur
│       │   └── presentation/
│       │       └── pages/
│       │           ├── profile_page.dart
│       │           └── about_page.dart
│       └── place_detail/      # Détails d'un lieu
│           └── presentation/
│               └── pages/place_detail_page.dart
├── tool/                       # Scripts utilitaires
│   ├── update_places_coords.dart
│   └── update_places_categories.dart
├── test/                       # Tests unitaires et widgets
│   └── widget_test.dart
├── pubspec.yaml               # Dépendances et assets
└── README.md                  # Cette documentation
```

---

## 🏗️ Architecture technique

### Pattern architectural

Le projet suit une **architecture en couches** inspirée de **Clean Architecture** et **Feature-First** :

```
Presentation (UI)  →  Domain (Logique métier)  →  Data (Sources de données)
```

### Couches par feature

Chaque feature (explore, auth, etc.) est divisée en :

1. **Presentation** : UI (pages, widgets) + Controllers (StateNotifiers Riverpod)
2. **Domain** : Entités métier + Interfaces de repositories
3. **Data** : Implémentations de repositories + Data sources (Firestore, JSON)

### Technologies clés

| Techno | Usage |
|--------|-------|
| **Flutter** | Framework UI multiplateforme |
| **Dart** | Langage de programmation |
| **Riverpod** | Gestion d'état (state management) |
| **go_router** | Routing et navigation déclarative |
| **Firebase Auth** | Authentification (Google, Facebook, Anonymous) |
| **Cloud Firestore** | Base de données NoSQL temps réel |
| **Firebase Storage** | Stockage d'images/vidéos |
| **Firebase Analytics** | Analytique d'usage |
| **flutter_map** | Carte interactive avec OpenStreetMap |
| **freezed** | Classes immutables et unions |
| **json_serializable** | Sérialisation/désérialisation JSON |
| **cached_network_image** | Cache d'images réseau |
| **google_fonts** | Polices Google |
| **url_launcher** | Ouverture de liens externes |

### Flux de données

#### Exploration des lieux

```
ExplorePage (UI)
    ↓ lit
ExploreController (Riverpod StateNotifier)
    ↓ utilise
PlacesRepository (interface domain)
    ↓ implémenté par
PlacesRepositoryImpl (data layer)
    ↓ interroge
PlacesRemoteDataSource (Firestore) OU PlacesLocalDataSource (JSON)
```

#### Authentification

```
WelcomePage / ProfilePage
    ↓ appelle
AuthController
    ↓ utilise
FirebaseAuth.instance
    ↓ retourne
AuthState (status, user, loading, error)
```

#### Navigation

```
GoRouter (app_router.dart)
    ↓ observe
AuthController.stream
    ↓ redirige automatiquement
- Si non authentifié → /welcome
- Si authentifié → /explore (par défaut)
```

---

## 📊 Données et modèles

### Entité Place

Fichier : `lib/features/explore/domain/entities/place.dart`

```dart
@freezed
class Place with _$Place {
  const factory Place({
    required String id,
    required String name,
    required String region,
    required String description,
    String? category,
    String? city,
    String? activities,
    String? accessibility,
    String? shortDescription,
    List<String>? images,
    String? imageUrl,
    String? thumbnailUrl,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}
```

### Catégories de lieux

Définies dans `lib/core/config/app_config.dart` :

- `Tous` (filtre spécial)
- `Monument`
- `Musée`
- `Site naturel`
- `Culture`
- `Patrimoine`
- `Autre`

Extensions possibles : Plage, Parc/Zoo, Marché/Artisanat, Spirituel (visibles dans le JSON).

### Structure JSON des données

Fichier : `assets/data/benin_tourism_data_with_coords.json`

```json
[
  {
    "id": "ganvie_village_lacustre",
    "name": "Ganvié - Village lacustre",
    "region": "Atlantique",
    "city": "Sô-Ava",
    "description": "Découvrez Ganvié, la 'Venise de l'Afrique'...",
    "category": "Site naturel",
    "latitude": 6.4449,
    "longitude": 2.4183,
    "images": [...],
    "activities": "...",
    "accessibility": "..."
  },
  ...
]
```

### Firestore : collection `places`

Chaque document dans Firestore doit avoir le même schéma que l'entité `Place`.

Exemple de document :
```
places/
  ganvie_village_lacustre/
    - id: "ganvie_village_lacustre"
    - name: "Ganvié - Village lacustre"
    - region: "Atlantique"
    - category: "Site naturel"
    - latitude: 6.4449
    - longitude: 2.4183
    - description: "..."
    - images: [...]
    - createdAt: Timestamp
    - updatedAt: Timestamp
```

---

## 🔧 Scripts utilitaires

### 1. Mettre à jour les coordonnées

Fichier : `tool/update_places_coords.dart`

**Usage** :
```bash
flutter run -t tool/update_places_coords.dart
```

**Ce qu'il fait** :
- Lit `assets/data/benin_tourism_data_with_coords.json`
- Pour chaque lieu avec un `id`, `latitude` et `longitude`
- Met à jour le document Firestore `places/{id}` avec les coordonnées

**Prérequis** :
- Collection `places` existante dans Firestore
- Chaque lieu doit avoir un document avec l'`id` correspondant

### 2. Mettre à jour les catégories

Fichier : `tool/update_places_categories.dart`

**Usage** :
```bash
flutter run -t tool/update_places_categories.dart
```

**Ce qu'il fait** :
- Lit `assets/data/benin_tourism_data_with_coords.json`
- Pour chaque lieu avec un `id` et une `category`
- Met à jour le champ `category` dans Firestore

**Cas d'usage** : synchroniser les catégories après modification du JSON.

---

## 🧪 Tests

### Lancer tous les tests

```bash
flutter test
```

### Lancer un test spécifique

```bash
flutter test test/widget_test.dart
```

### Tests actuels

Le projet contient un test de base dans `test/widget_test.dart` vérifiant que l'app démarre correctement.

### Ajouter des tests

Créez des fichiers dans `test/` suivant la structure :

```
test/
  features/
    auth/
      auth_controller_test.dart
    explore/
      explore_controller_test.dart
  widgets/
    place_card_test.dart
```

Utilisez `flutter_test` et `mockito` pour mocker les dépendances (Firestore, Auth, etc.).

---

## 📦 Build de production

### Android APK

```bash
flutter build apk --release
```

Le fichier APK sera dans :  
`build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (pour Google Play)

```bash
flutter build appbundle --release
```

Le fichier AAB sera dans :  
`build/app/outputs/bundle/release/app-release.aab`

**Note** : Pour signer l'APK/AAB en production, configurez un keystore dans `android/key.properties` et mettez à jour `android/app/build.gradle.kts`.

### iOS IPA

```bash
flutter build ios --release
```

Ensuite, ouvrez `ios/Runner.xcworkspace` dans Xcode, archivez et exportez l'IPA pour distribution (App Store ou Ad Hoc).

**Note** : Vous devez avoir un Apple Developer Account et des certificats de signing configurés.

---

## 🐛 Dépannage

### Problème : "No Firebase App has been created"

**Solution** :
- Vérifiez que `Firebase.initializeApp()` est appelé dans `main.dart` avant `runApp()`
- Vérifiez que `firebase_options.dart` existe et contient vos clés

### Problème : "PlatformException(sign_in_failed)"

**Solution** :
- **Android** : vérifiez que le SHA-1 de votre keystore est ajouté dans Firebase
- **iOS** : vérifiez que le `REVERSED_CLIENT_ID` est dans `Info.plist`
- Vérifiez que Google Sign-In est activé dans Firebase Console

### Problème : Images ne s'affichent pas

**Solution** :
- Vérifiez que les URLs dans Firestore/JSON sont accessibles
- Vérifiez votre connexion internet
- Vérifiez les permissions réseau dans `AndroidManifest.xml` :
  ```xml
  <uses-permission android:name="android.permission.INTERNET"/>
  ```

### Problème : Carte ne s'affiche pas

**Solution** :
- Vérifiez que `flutter_map` est bien installé
- Vérifiez que les coordonnées (`latitude`, `longitude`) sont présentes dans les données
- Consultez les logs pour les erreurs de tuiles OpenStreetMap

### Problème : Build Gradle échoue

**Solution** :
- Nettoyez le build :
  ```bash
  cd android
  ./gradlew clean
  cd ..
  flutter clean
  flutter pub get
  flutter build apk
  ```

### Problème : "Execution failed for task ':app:processDebugGoogleServices'"

**Solution** :
- Vérifiez que `google-services.json` est dans `android/app/`
- Vérifiez que le package name dans `google-services.json` correspond à celui dans `build.gradle.kts`

### Problème : Code généré manquant (*.freezed.dart, *.g.dart)

**Solution** :
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. **Forkez** le projet
2. Créez une **branche** pour votre fonctionnalité :
   ```bash
   git checkout -b feature/ma-nouvelle-fonctionnalite
   ```
3. **Committez** vos changements :
   ```bash
   git commit -m "feat: ajouter fonctionnalité X"
   ```
4. **Pushez** vers votre fork :
   ```bash
   git push origin feature/ma-nouvelle-fonctionnalite
   ```
5. Ouvrez une **Pull Request**

### Conventions de commit

Utilisez les préfixes suivants :
- `feat:` nouvelle fonctionnalité
- `fix:` correction de bug
- `docs:` documentation
- `style:` formatage, sans changement de logique
- `refactor:` refactoring du code
- `test:` ajout de tests
- `chore:` tâches diverses (dépendances, config, etc.)

---

## 👥 Crédits

### Contenus

- **Juvenal le Guide** : guide touristique, contributeur principal de contenus  
  TikTok : [@juvenal_le_guide](https://www.tiktok.com/@juvenal_le_guide)
- **Elie Hounsou** : contributeur de contenus touristiques

### Développement

- **Shariyat Ganse** : développement et conception de l'application

### Contact

Pour toute question, suggestion ou collaboration :  
**Email** : sewaganse@gmail.com

---

## 🎓 Ressources utiles

- [Documentation Flutter](https://flutter.dev/docs)
- [Documentation Firebase](https://firebase.google.com/docs)
- [Riverpod](https://riverpod.dev)
- [go_router](https://pub.dev/packages/go_router)
- [flutter_map](https://pub.dev/packages/flutter_map)
- [freezed](https://pub.dev/packages/freezed)

---

**Benin Tour** - Découvrez le Bénin autrement 🇧🇯
