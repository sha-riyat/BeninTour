# Benin Tour

Application Flutter (Android & iOS) destinée à explorer les lieux emblématiques du Bénin avec une interface vitrée inspirée des maquettes fournies. L’app consomme les données depuis Firebase (Firestore + Auth) et retombe automatiquement sur le JSON local si le réseau est indisponible.

## Prérequis

- Flutter 3.19+ avec le SDK Dart 3.9
- Compte Firebase avec un projet configuré (Firestore, Auth, Storage et fournisseurs Google/Facebook activés)
- CLI FlutterFire (`dart pub global activate flutterfire_cli`)

## Configuration Firebase

1. **Générer les fichiers de configuration**

	```bash
	flutterfire configure \
	  --project=<votre-projet> \
	  --platforms=android,ios
	```

	Cette commande régénère `lib/firebase_options.dart` avec vos identifiants et crée les fichiers `google-services.json`, `GoogleService-Info.plist`, etc.

2. **Activer les fournisseurs d’authentification** dans la console Firebase (Google et Facebook) et ajouter les identifiants OAuth correspondants.

3. **Créer la collection Firestore** `places` avec le schéma suivant :

	| Champ             | Type         | Requis | Description                              |
	| ---------------- | ------------ | ------ | ---------------------------------------- |
	| `name`           | string       | ✔️     | Nom du lieu                              |
	| `region`         | string       | ✔️     | Région ou département                    |
	| `description`    | string       | ✔️     | Description longue                        |
	| `activities`     | string       |        | Activités proposées                      |
	| `accessibility`  | string       |        | Informations pratiques                    |
	| `city`           | string       |        | Ville                                    |
	| `shortDescription` | string     |        | Résumé court (auto-généré sinon)         |
	| `category`       | string       |        | Catégorie (Musée, Monument, …)           |
	| `images`         | array<string>|        | URLs d’illustrations                      |
	| `latitude`       | double       |        | Coordonnée facultative                    |
	| `longitude`      | double       |        | Coordonnée facultative                    |

	Vous pouvez importer le fichier `assets/data/benin_tourism_data.json` dans Firestore (un script d’import simple suffit) : ce même fichier sert de repli offline.

## Démarrage

Ensuite, installez les dépendances et lancez l’app sur un device ou émulateur Android/iOS :

```bash
flutter pub get
flutter run -d android   # ou flutter run -d ios
```

Sur mobile, assurez-vous d’avoir les fichiers `google-services.json`/`GoogleService-Info.plist` placés dans les dossiers platformes (Android `app/`, iOS `Runner/`).

## Architecture

- **Riverpod** gère les états (authentification, explore, favoris, etc.).
- **Firestore** fournit les lieux en temps réel (`PlacesRemoteDataSource`).
- **JSON local** (`assets/data/benin_tourism_data.json`) sert de fallback quand Firestore n’est pas disponible.
- **Firebase Auth** offre les connexions Google/Facebook et un mode invité.

## Tests

```bash
flutter test
```

Les tests actuels couvrent la configuration de base. Ajoutez vos propres tests widget/intégration à mesure que vous étendez l’app.
