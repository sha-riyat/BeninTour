import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../lib/firebase_options.dart';

/// Script de migration pour mettre à jour le champ `category` des documents
/// Firestore de la collection `places` à partir du JSON local
/// `assets/data/benin_tourism_data_with_coords.json`.
///
/// Usage (depuis la racine du projet) :
///   flutter run -t tool/update_places_categories.dart
Future<void> main() async {
  // Initialiser Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestore = FirebaseFirestore.instance;

  // Charger le JSON local
  final file = File('assets/data/benin_tourism_data_with_coords.json');
  if (!await file.exists()) {
    stderr.writeln(
      'Fichier JSON non trouvé: assets/data/benin_tourism_data_with_coords.json',
    );
    exit(1);
  }

  final raw = await file.readAsString();
  final List<dynamic> data = jsonDecode(raw) as List<dynamic>;

  var updated = 0;
  var skipped = 0;

  for (final dynamic item in data) {
    final map = Map<String, dynamic>.from(item as Map<String, dynamic>);
    final id = map['id'] as String?;
    final category = map['category'];

    if (id == null ||
        category == null ||
        (category is String && category.trim().isEmpty)) {
      skipped++;
      continue;
    }

    try {
      // On suppose que l'ID du document Firestore est le même que le champ "id" du JSON
      final docRef = firestore.collection('places').doc(id);

      await docRef.update(<String, dynamic>{'category': category});
      updated++;
      stdout.writeln('Mise à jour catégorie OK pour $id ($category)');
    } catch (e) {
      skipped++;
      stderr.writeln('Échec de mise à jour pour $id: $e');
    }
  }

  stdout.writeln(
    'Terminé. $updated documents mis à jour, $skipped ignorés (id/category manquants ou erreurs).',
  );
}
