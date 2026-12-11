import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Authenticated cloud user summary decoupled from provider-specific SDK types.
class CloudUser {
  const CloudUser({required this.id, required this.email});

  final String id;
  final String email;
}

class CloudAuthFailure implements Exception {
  const CloudAuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class CloudAuthService {
  CloudUser? get currentUser;
  Stream<CloudUser?> get onAuthStateChange;
  Future<CloudUser> signInWithPassword({
    required String email,
    required String password,
  });
  Future<({CloudUser? user, bool emailConfirmationRequired})> signUp({
    required String email,
    required String password,
  });
  Future<void> signOut();
}

/// Live Supabase Auth wrapper (`supabase_flutter`).
class SupabaseCloudAuthService implements CloudAuthService {
  SupabaseCloudAuthService(this._client);

  final SupabaseClient _client;

  CloudUser? _mapUser(User? user) {
    if (user == null) return null;
    return CloudUser(id: user.id, email: user.email ?? '');
  }

  @override
  CloudUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<CloudUser?> get onAuthStateChange =>
      _client.auth.onAuthStateChange.map((ev) => _mapUser(ev.session?.user));

  @override
  Future<CloudUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(res.user);
      if (mapped == null) {
        throw const CloudAuthFailure('Não foi possível autenticar sua conta.');
      }
      return mapped;
    } on AuthException catch (e) {
      throw CloudAuthFailure(_translateAuthError(e.message));
    }
  }

  @override
  Future<({CloudUser? user, bool emailConfirmationRequired})> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(res.user);
      return (user: mapped, emailConfirmationRequired: res.session == null);
    } on AuthException catch (e) {
      throw CloudAuthFailure(_translateAuthError(e.message));
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  static String _translateAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'E-mail ou senha inválidos.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Confirme seu e-mail antes de entrar.';
    }
    if (lower.contains('already registered') ||
        lower.contains('already exists')) {
      return 'Este e-mail já está cadastrado.';
    }
    if (lower.contains('password')) {
      return 'A senha deve atender aos requisitos mínimos de segurança.';
    }
    return raw;
  }
}

/// Offline fallback used when Supabase isn't initialized (e.g., offline startup or unit tests).
class OfflineCloudAuthService implements CloudAuthService {
  @override
  CloudUser? get currentUser => null;

  @override
  Stream<CloudUser?> get onAuthStateChange => const Stream.empty();

  @override
  Future<CloudUser> signInWithPassword({
    required String email,
    required String password,
  }) {
    throw const CloudAuthFailure(
      'Conexão com o Supabase indisponível neste ambiente.',
    );
  }

  @override
  Future<({CloudUser? user, bool emailConfirmationRequired})> signUp({
    required String email,
    required String password,
  }) {
    throw const CloudAuthFailure(
      'Conexão com o Supabase indisponível neste ambiente.',
    );
  }

  @override
  Future<void> signOut() async {}
}
