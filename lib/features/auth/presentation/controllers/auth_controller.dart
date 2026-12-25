import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/entities/auth_session.dart';

/// Indique si l'utilisateur a franchi l'écran vidéo d'ouverture durant cette session.
/// Démarre toujours à `false` à chaque lancement à froid pour profiter de la vidéo complète.
final openingDismissedProvider =
    NotifierProvider<OpeningDismissedNotifier, bool>(
      OpeningDismissedNotifier.new,
    );

class OpeningDismissedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;

  void reset() => state = false;
}

final authControllerProvider = NotifierProvider<AuthController, AuthSession>(
  AuthController.new,
);

/// Contrôleur d'authentification Riverpod 3 (Notifier pur).
/// Ne mémorise plus le skip automatique du mode invité afin que l'écran vidéo
/// d'ouverture soit toujours mis en valeur à l'ouverture de l'application.
class AuthController extends Notifier<AuthSession> {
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

    return const AuthUnauthenticated();
  }

  /// Entrée libre depuis l'écran vidéo (ou entrée directe si déjà connecté Google).
  void enterAppFreely() {
    if (state is! AuthAuthenticated) {
      state = const AuthGuest();
    }
    ref.read(openingDismissedProvider.notifier).dismiss();
  }

  Future<void> continueAsGuest() async {
    enterAppFreely();
  }

  /// Retourne `true` si la connexion Google a abouti et qu'on peut quitter la vidéo.
  Future<bool> signInWithGoogle() async {
    final previous = state;
    state = switch (previous) {
      AuthAuthenticated() => previous,
      AuthGuest() => const AuthGuest(isLoading: true),
      _ => const AuthUnauthenticated(isLoading: true),
    };

    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!ref.mounted) return false;

      if (user == null) {
        state = switch (previous) {
          AuthAuthenticated() => previous,
          AuthGuest() => const AuthGuest(),
          _ => const AuthUnauthenticated(),
        };
        return false;
      }

      state = AuthAuthenticated(user);
      ref.read(openingDismissedProvider.notifier).dismiss();
      return true;
    } on FirebaseAuthException catch (error) {
      developer.log(
        'FirebaseAuthException: ${error.code}',
        name: 'AuthController',
        error: error,
      );
      final msg =
          error.message ?? 'Connexion Google impossible (${error.code}).';
      state = switch (previous) {
        AuthGuest() => AuthGuest(errorMessage: msg),
        _ => AuthUnauthenticated(errorMessage: msg),
      };
      return false;
    } catch (error) {
      developer.log(
        'Erreur Google Sign-In',
        name: 'AuthController',
        error: error,
      );
      const msg =
          'Impossible de finaliser la connexion Google. Utilise « Entrer » en haut à droite pour continuer.';
      state = switch (previous) {
        AuthGuest() => const AuthGuest(errorMessage: msg),
        _ => const AuthUnauthenticated(errorMessage: msg),
      };
      return false;
    }
  }

  Future<void> signOut() async {
    ref.read(openingDismissedProvider.notifier).reset();
    await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;
    state = const AuthUnauthenticated();
  }
}
