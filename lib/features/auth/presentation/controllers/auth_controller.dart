import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/entities/auth_session.dart';

final authControllerProvider = NotifierProvider<AuthController, AuthSession>(
  AuthController.new,
);

/// Contrôleur d'authentification Riverpod 3 (Notifier pur, sans StateNotifier).
class AuthController extends Notifier<AuthSession> {
  static const String _guestPrefKey = 'benin_tour_guest_mode_v2';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  StreamSubscription<AuthUser?>? _authSub;

  @override
  AuthSession build() {
    final repo = ref.read(authRepositoryProvider);

    ref.onDispose(() {
      _authSub?.cancel();
    });

    _authSub = repo.watchAuthUser().listen((user) {
      if (!ref.mounted) return;
      if (user != null) {
        state = AuthAuthenticated(user);
      } else if (state is AuthAuthenticated) {
        state = const AuthUnauthenticated();
      }
    });

    final current = repo.currentUser;
    if (current != null) {
      return AuthAuthenticated(current);
    }

    _restoreGuestPreference();
    return const AuthUnknown();
  }

  Future<void> _restoreGuestPreference() async {
    final isGuest = await _prefs.getBool(_guestPrefKey) ?? false;
    if (!ref.mounted) return;
    if (state is AuthUnknown) {
      state = isGuest ? const AuthGuest() : const AuthUnauthenticated();
    }
  }

  Future<void> continueAsGuest() async {
    await _prefs.setBool(_guestPrefKey, true);
    state = const AuthGuest();
  }

  Future<void> signInWithGoogle() async {
    final previous = state;
    state = switch (previous) {
      AuthGuest() => const AuthGuest(isLoading: true),
      _ => const AuthUnauthenticated(isLoading: true),
    };

    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!ref.mounted) return;

      if (user == null) {
        // Annulé par l'utilisateur
        state = switch (previous) {
          AuthGuest() => const AuthGuest(),
          _ => const AuthUnauthenticated(),
        };
        return;
      }

      await _prefs.setBool(_guestPrefKey, false);
      state = AuthAuthenticated(user);
    } on FirebaseAuthException catch (error) {
      developer.log(
        'FirebaseAuthException: ${error.code}',
        name: 'AuthController',
        error: error,
      );
      final msg = error.message ?? 'Connexion Google impossible (${error.code}).';
      state = switch (previous) {
        AuthGuest() => AuthGuest(errorMessage: msg),
        _ => AuthUnauthenticated(errorMessage: msg),
      };
    } catch (error) {
      developer.log(
        'Erreur Google Sign-In',
        name: 'AuthController',
        error: error,
      );
      const msg =
          'Impossible de finaliser la connexion Google. Réessaie ou explore sans compte.';
      state = switch (previous) {
        AuthGuest() => const AuthGuest(errorMessage: msg),
        _ => const AuthUnauthenticated(errorMessage: msg),
      };
    }
  }

  Future<void> signOut() async {
    await _prefs.setBool(_guestPrefKey, false);
    await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;
    state = const AuthUnauthenticated();
  }
}
