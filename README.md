# Benin Tour (v2 — Android)

[![GitHub](https://img.shields.io/badge/GitHub-sha--riyat%2FBeninTour-C45A36?logo=github)](https://github.com/sha-riyat/BeninTour)
[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-173B2E?logo=flutter)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Platform-Android-C98F1E?logo=android)](https://developer.android.com)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-1D5C63?logo=firebase)](https://firebase.google.com)

**Benin Tour v2** est une application Android moderne dédiée à la découverte culturelle, cartographique et ludique des **101 sites touristiques emblématiques des 12 départements du Bénin** : palais royaux d'Abomey, musées (MIV, Honmè, Fondation Zinsou, MIME), sites UNESCO (Pendjari, Parc du W, Koutammakou / Tata Somba), lagunes (Ganvié, Lac Ahémé, Bouche du Roy), cascades et plages.

---

## Nouveautés de la v2

- **Direction Artistique « Papier Lin, Terre d'Abomey & Or Royal »** (hors Material générique) :
  - Mode Clair *Papier Lin* (`#F5F0E6`) & Mode Sombre *Nuit d'Obsidienne* (`#12110F`)
  - Typographie éditoriale (`Playfair Display` + `Plus Jakarta Sans` + `Space Grotesk`)
  - Pilule de navigation flottante en verre obsidienne (`FloatingGlassDock`) + motifs géométriques inspirés d'Abomey
- **Dataset complet & vérifié (`assets/data/benin_places_v2.json`)** :
  - **101 sites** couvrant **100 % des 12 départements** (dont Couffo, Alibori et Donga)
  - **101 coordonnées GPS uniques** vérifiées (fin des 25 doublons empilés de la v1)
  - **183 photographies Wikimedia Commons** authentiques (licences libres CC avec attributions)
- **Fun, Culture & Rétention (« Passeport du Bénin »)** :
  - **12 Timbres postaux dentelés** à débloquer en validant tes visites (`+25 XP`)
  - **5 Rangs d'explorateur** (*Curieux → Voyageur → Éclaireur → Griot Conteur → Ambassadeur du Bénin*) & série de jours
  - **5 Quêtes culturelles** (*Trésors UNESCO*, *Pistes du Vodun*, *Mémoire des Royaumes*, *Expédition Grand Nord*, *Plages & Lagunes*)
  - **Roulette 3D « Surprends-moi »** & **Quiz Culturel « Connais-tu le Bénin ? »** (`+15 XP`)
  - **À découvrir à proximité** (distances Haversine) + carnet de notes personnel
- **Architecture Android 2026 propre** :
  - **Google Sign-In 7.2 + Mode Invité** (Facebook Auth supprimé)
  - **Riverpod 3** (`Notifier` / `AsyncNotifier`), **GoRouter 18**, **FlutterMap 8**, **CachedNetworkImageProvider 4**
  - **Offline-First** (affichage instantané des 101 sites + fusion silencieuse Firestore + sync favoris/passeport)
  - Android Edge-to-Edge, Predictive Back, `INTERNET` + `<queries>` pour Google Maps / liens externes

---

## Démarrage rapide (Android)

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

### Peupler Firestore (optionnel, l'app fonctionne déjà 100 % hors-ligne)

```bash
cd firebase/seed
npm install firebase-admin
GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node seed_places.mjs
```

### Déployer les règles Firestore

Les règles sécurisées sont versionnées dans `firebase/firestore.rules` (lecture publique des lieux, lecture/écriture strictement isolée par `uid` pour `users/{userId}/**`).

---

## Crédits

- **Juvenal le Guide** — Guide touristique & contributeur principal (`@juvenal_le_guide`)
- **Elie Hounsou** — Contributeur de contenus touristiques
- **Shariyat Ganse** — Conception & développement (`sewaganse@gmail.com`)
- **Wikimedia Commons & OpenStreetMap** — Photographies libres de droits & données cartographiques
