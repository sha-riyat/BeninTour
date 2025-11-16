import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../lib/firebase_options.dart';

Future<void> main() async {
  // Initialiser Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestore = FirebaseFirestore.instance;

  // Charger le JSON local avec les coordonnées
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
    final latitude = map['latitude'];
    final longitude = map['longitude'];

    if (id == null || latitude == null || longitude == null) {
      skipped++;
      continue;
    }

    try {
      // On suppose que l'ID du document Firestore est le même que le champ "id" du JSON
      final docRef = firestore.collection('places').doc(id);

      // Si tu utilises un champ "id" à l'intérieur du document et un autre ID de doc,
      // remplace la ligne ci-dessus par une requête where('id', isEqualTo: id).

      await docRef.update(<String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
      });
      updated++;
      stdout.writeln('Mise à jour OK pour $id ($latitude, $longitude)');
    } catch (e) {
      skipped++;
      stderr.writeln('Échec de mise à jour pour $id: $e');
    }
  }

  stdout.writeln('Terminé. $updated documents mis à jour, $skipped ignorés.');
}
