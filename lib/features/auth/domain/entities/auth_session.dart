import 'package:flutter/foundation.dart';

@immutable
class AuthUser {
  const AuthUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  String get firstName {
    final name = displayName?.trim();
    if (name == null || name.isEmpty) return 'Explorateur';
    return name.split(' ').first;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthUser &&
          other.uid == uid &&
          other.displayName == displayName &&
          other.email == email &&
          other.photoUrl == photoUrl);

  @override
  int get hashCode => Object.hash(uid, displayName, email, photoUrl);
}

/// Machine à états exhaustive de session (Dart 3 sealed class).
/// Corrige définitivement le blocage du mode invité et les états fantômes.
@immutable
sealed class AuthSession {
  const AuthSession({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;

  bool get canEnterApp => this is AuthGuest || this is AuthAuthenticated;

  AuthUser? get user => switch (this) {
    AuthAuthenticated(:final authUser) => authUser,
    _ => null,
  };
}

final class AuthUnknown extends AuthSession {
  const AuthUnknown() : super();
}

final class AuthUnauthenticated extends AuthSession {
  const AuthUnauthenticated({super.isLoading, super.errorMessage});
}

final class AuthGuest extends AuthSession {
  const AuthGuest({super.isLoading, super.errorMessage});
}

final class AuthAuthenticated extends AuthSession {
  const AuthAuthenticated(
    this.authUser, {
    super.isLoading,
    super.errorMessage,
  });

  final AuthUser authUser;
}
