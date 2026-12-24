import 'dart:convert';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/places/data/datasources/places_remote_datasource.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import '../../domain/entities/passport_models.dart';

@immutable
class PassportState {
  const PassportState({
    this.visitedIds = const <String>{},
    this.bonusXp = 0,
    this.quizCorrectCount = 0,
    this.streakDays = 1,
    this.notes = const <String, String>{},
  });

  final Set<String> visitedIds;
  final int bonusXp;
  final int quizCorrectCount;
  final int streakDays;
  final Map<String, String> notes;

  int get totalXp => (visitedIds.length * 25) + bonusXp;
  ExplorerRank get rank => ExplorerRank.forXp(totalXp);

  Set<BeninDepartment> unlockedDepartments(List<Place> allPlaces) {
    final result = <BeninDepartment>{};
    for (final p in allPlaces) {
      if (visitedIds.contains(p.id)) {
        result.add(p.department);
      }
    }
    return result;
  }

  PassportState copyWith({
    Set<String>? visitedIds,
    int? bonusXp,
    int? quizCorrectCount,
    int? streakDays,
    Map<String, String>? notes,
  }) {
    return PassportState(
      visitedIds: visitedIds ?? this.visitedIds,
      bonusXp: bonusXp ?? this.bonusXp,
      quizCorrectCount: quizCorrectCount ?? this.quizCorrectCount,
      streakDays: streakDays ?? this.streakDays,
      notes: notes ?? this.notes,
    );
  }
}

final passportControllerProvider =
    AsyncNotifierProvider<PassportController, PassportState>(
      PassportController.new,
    );

/// Gère le Passeport du Bénin (lieux visités, 12 tampons départements, XP, quiz,
/// série de jours et notes personnelles) en local + sync Firestore si connecté Google.
class PassportController extends AsyncNotifier<PassportState> {
  static const String _visitedKey = 'benin_tour_visited_ids_v2';
  static const String _bonusXpKey = 'benin_tour_bonus_xp_v2';
  static const String _quizCountKey = 'benin_tour_quiz_correct_v2';
  static const String _streakKey = 'benin_tour_streak_days_v2';
  static const String _lastDayKey = 'benin_tour_last_active_day_v2';
  static const String _notesKey = 'benin_tour_personal_notes_v2';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<PassportState> build() async {
    final session = ref.watch(authControllerProvider);

    final visited = (await _prefs.getStringList(_visitedKey) ?? <String>[]).toSet();
    final bonusXp = await _prefs.getInt(_bonusXpKey) ?? 0;
    final quizCorrect = await _prefs.getInt(_quizCountKey) ?? 0;
    final streak = await _updateStreak();

    Map<String, String> notes = <String, String>{};
    final rawNotes = await _prefs.getString(_notesKey);
    if (rawNotes != null && rawNotes.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawNotes) as Map<String, dynamic>;
        notes = decoded.map((k, v) => MapEntry<String, String>(k, v.toString()));
      } catch (_) {}
    }

    var localState = PassportState(
      visitedIds: visited,
      bonusXp: bonusXp,
      quizCorrectCount: quizCorrect,
      streakDays: streak,
      notes: notes,
    );

    if (session case AuthAuthenticated(:final authUser)) {
      localState = await _syncWithFirestore(authUser.uid, localState);
    }

    return localState;
  }

  Future<int> _updateStreak() async {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final lastDay = await _prefs.getString(_lastDayKey);
    var streak = await _prefs.getInt(_streakKey) ?? 1;

    if (lastDay == null) {
      await _prefs.setString(_lastDayKey, today);
      await _prefs.setInt(_streakKey, 1);
      return 1;
    }
    if (lastDay == today) return streak;

    final yesterdayDate = now.subtract(const Duration(days: 1));
    final yesterday =
        '${yesterdayDate.year}-${yesterdayDate.month}-${yesterdayDate.day}';
    streak = lastDay == yesterday ? streak + 1 : 1;
    await _prefs.setString(_lastDayKey, today);
    await _prefs.setInt(_streakKey, streak);
    return streak;
  }

  Future<PassportState> _syncWithFirestore(
    String uid,
    PassportState local,
  ) async {
    try {
      final docRef = ref
          .read(firebaseFirestoreProvider)
          .collection('users')
          .doc(uid)
          .collection('profile')
          .doc('passport');
      final snap = await docRef.get().timeout(const Duration(seconds: 6));
      if (!snap.exists || snap.data() == null) {
        await _persistRemote(uid, local);
        return local;
      }
      final data = snap.data()!;
      final remoteVisited = (data['visitedIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toSet() ??
          <String>{};
      final remoteBonus = (data['bonusXp'] as num?)?.toInt() ?? 0;
      final remoteQuiz = (data['quizCorrectCount'] as num?)?.toInt() ?? 0;

      final merged = local.copyWith(
        visitedIds: <String>{...local.visitedIds, ...remoteVisited},
        bonusXp: local.bonusXp > remoteBonus ? local.bonusXp : remoteBonus,
        quizCorrectCount: local.quizCorrectCount > remoteQuiz
            ? local.quizCorrectCount
            : remoteQuiz,
      );
      await _persistLocal(merged);
      await _persistRemote(uid, merged);
      return merged;
    } catch (error) {
      developer.log(
        'Sync passeport ignorée (hors-ligne): $error',
        name: 'PassportController',
      );
      return local;
    }
  }

  Future<void> _persistLocal(PassportState next) async {
    await _prefs.setStringList(_visitedKey, next.visitedIds.toList());
    await _prefs.setInt(_bonusXpKey, next.bonusXp);
    await _prefs.setInt(_quizCountKey, next.quizCorrectCount);
    await _prefs.setString(_notesKey, jsonEncode(next.notes));
  }

  Future<void> _persistRemote(String uid, PassportState next) async {
    try {
      await ref
          .read(firebaseFirestoreProvider)
          .collection('users')
          .doc(uid)
          .collection('profile')
          .doc('passport')
          .set(<String, dynamic>{
            'visitedIds': next.visitedIds.toList(),
            'bonusXp': next.bonusXp,
            'quizCorrectCount': next.quizCorrectCount,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Marque un lieu comme visité (check-in Passeport). Retourne `true` si ajouté.
  Future<bool> toggleVisited(String placeId) async {
    final current = state.asData?.value ?? const PassportState();
    final updated = Set<String>.from(current.visitedIds);
    final added = !updated.contains(placeId);
    if (added) {
      updated.add(placeId);
    } else {
      updated.remove(placeId);
    }

    final next = current.copyWith(visitedIds: updated);
    state = AsyncData<PassportState>(next);
    await _persistLocal(next);

    final session = ref.read(authControllerProvider);
    if (session case AuthAuthenticated(:final authUser)) {
      await _persistRemote(authUser.uid, next);
    }
    return added;
  }

  /// Récompense une bonne réponse au Quiz culturel (+15 XP).
  Future<void> recordQuizSuccess() async {
    final current = state.asData?.value ?? const PassportState();
    final next = current.copyWith(
      bonusXp: current.bonusXp + 15,
      quizCorrectCount: current.quizCorrectCount + 1,
    );
    state = AsyncData<PassportState>(next);
    await _persistLocal(next);

    final session = ref.read(authControllerProvider);
    if (session case AuthAuthenticated(:final authUser)) {
      await _persistRemote(authUser.uid, next);
    }
  }

  /// Sauvegarde une note personnelle de carnet sur un lieu.
  Future<void> saveNote(String placeId, String note) async {
    final current = state.asData?.value ?? const PassportState();
    final updated = Map<String, String>.from(current.notes);
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      updated.remove(placeId);
    } else {
      updated[placeId] = trimmed;
    }
    final next = current.copyWith(notes: updated);
    state = AsyncData<PassportState>(next);
    await _persistLocal(next);
  }
}
