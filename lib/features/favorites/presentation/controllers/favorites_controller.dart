import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/places/data/datasources/places_remote_datasource.dart';

final favoritesControllerProvider =
    AsyncNotifierProvider<FavoritesController, Set<String>>(
      FavoritesController.new,
    );

/// Favoris hybrides :
/// - Stockage local instantané (`SharedPreferencesAsync`) pour le mode invité et offline.
/// - Synchronisation automatique + fusion vers Firestore `users/{uid}/favorites` dès que connecté Google.
class FavoritesController extends AsyncNotifier<Set<String>> {
  static const String _prefsKey = 'benin_tour_favorite_ids_v2';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<Set<String>> build() async {
    final session = ref.watch(authControllerProvider);
    final localList = await _prefs.getStringList(_prefsKey) ?? <String>[];
    final localSet = localList.toSet();

    if (session case AuthAuthenticated(:final authUser)) {
      return _mergeWithFirestore(authUser.uid, localSet);
    }
    return localSet;
  }

  Future<Set<String>> _mergeWithFirestore(
    String uid,
    Set<String> localSet,
  ) async {
    try {
      final firestore = ref.read(firebaseFirestoreProvider);
      final col = firestore.collection('users').doc(uid).collection('favorites');
      final snap = await col.get().timeout(const Duration(seconds: 6));
      final remoteSet = snap.docs.map((d) => d.id).toSet();
      final merged = <String>{...localSet, ...remoteSet};

      // Pousse les favoris locaux manquants dans Firestore (fusion Invité -> Google)
      final missingRemote = localSet.difference(remoteSet);
      if (missingRemote.isNotEmpty) {
        final batch = firestore.batch();
        for (final id in missingRemote) {
          batch.set(col.doc(id), <String, dynamic>{
            'placeId': id,
            'savedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
      await _prefs.setStringList(_prefsKey, merged.toList());
      return merged;
    } catch (error) {
      developer.log(
        'Sync Firestore favoris ignorée (mode hors-ligne): $error',
        name: 'FavoritesController',
      );
      return localSet;
    }
  }

  Future<bool> toggleFavorite(String placeId) async {
    final current = Set<String>.from(state.asData?.value ?? <String>{});
    final added = !current.contains(placeId);
    if (added) {
      current.add(placeId);
    } else {
      current.remove(placeId);
    }

    state = AsyncData<Set<String>>(current);
    await _prefs.setStringList(_prefsKey, current.toList());

    final session = ref.read(authControllerProvider);
    if (session case AuthAuthenticated(:final authUser)) {
      try {
        final docRef = ref
            .read(firebaseFirestoreProvider)
            .collection('users')
            .doc(authUser.uid)
            .collection('favorites')
            .doc(placeId);
        if (added) {
          await docRef.set(<String, dynamic>{
            'placeId': placeId,
            'savedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await docRef.delete();
        }
      } catch (error) {
        developer.log(
          'Écriture Firestore favori différée: $error',
          name: 'FavoritesController',
        );
      }
    }
    return added;
  }
}
