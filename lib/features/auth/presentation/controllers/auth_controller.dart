import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

enum AuthStatus { unknown, guest, authenticated }

@immutable
class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final User? user;
  final bool isLoading;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(ref);
  },
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState()) {
    _init();
  }

  final Ref _ref;

  FirebaseAuth get _auth => _ref.read(firebaseAuthProvider);

  void _init() {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: currentUser,
      );
    } else {
      state = state.copyWith(status: AuthStatus.guest);
    }
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(status: AuthStatus.guest, user: null);
  }

  Future<void> signInWithGoogle() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      developer.log('Attempting Google sign-in...', name: 'AuthController');
      final googleUser = await GoogleSignIn(scopes: <String>['email']).signIn();
      developer.log('Google user: $googleUser', name: 'AuthController');
      if (googleUser == null) {
        developer.log(
          'Google sign-in cancelled by user',
          name: 'AuthController',
        );
        state = state.copyWith(isLoading: false);
        return;
      }
      final googleAuth = await googleUser.authentication;
      developer.log(
        'Google auth: accessToken=${googleAuth.accessToken != null}, idToken=${googleAuth.idToken != null}',
        name: 'AuthController',
      );
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      developer.log(
        'Signing in with Firebase credential...',
        name: 'AuthController',
      );
      final userCred = await _auth.signInWithCredential(credential);
      developer.log(
        'Firebase sign-in successful: uid=${userCred.user?.uid}',
        name: 'AuthController',
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: userCred.user,
        isLoading: false,
      );
    } on FirebaseAuthException catch (error) {
      developer.log(
        'FirebaseAuthException: ${error.code} - ${error.message}',
        name: 'AuthController',
        error: error,
      );
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    } catch (error) {
      developer.log(
        'Unexpected error during Google sign-in',
        name: 'AuthController',
        error: error,
      );
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> signInWithFacebook() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      final result = await FacebookAuth.instance.login();
      if (result.status != LoginStatus.success || result.accessToken == null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      final credential = FacebookAuthProvider.credential(
        result.accessToken!.tokenString,
      );
      final userCred = await _auth.signInWithCredential(credential);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: userCred.user,
        isLoading: false,
      );
    } on FirebaseAuthException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
    state = state.copyWith(status: AuthStatus.guest, user: null);
  }
}
