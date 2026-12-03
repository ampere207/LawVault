import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState {
  const AuthState._(this.status, {this.user, this.accessToken});

  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.signedOut() : this._(AuthStatus.signedOut);
  const AuthState.signedIn(AuthUser user, String accessToken)
    : this._(AuthStatus.signedIn, user: user, accessToken: accessToken);

  final AuthStatus status;
  final AuthUser? user;

  /// In memory only; never written to storage.
  final String? accessToken;

  bool hasRole(Role role) => user?.roles.contains(role) ?? false;
}

/// Owns the session: restores it from the stored refresh token, runs the sign-in steps, rotates tokens and
/// signs out. Nothing is shown as signed in until the server has confirmed it.
class AuthController extends Notifier<AuthState> {
  Completer<bool>? _refreshing;

  AuthRepository get _repo => ref.read(authRepositoryProvider);
  RefreshTokenStore get _store => ref.read(refreshTokenStoreProvider);

  @override
  AuthState build() {
    ref.read(sessionHooksProvider)
      ..accessToken = (() => state.accessToken)
      ..refresh = refresh;
    return const AuthState.unknown();
  }

  /// Called once at launch (splash).
  Future<AuthStatus> restore() async {
    if (state.status != AuthStatus.unknown) return state.status;
    final token = await _store.read();
    if (token == null) {
      state = const AuthState.signedOut();
    } else {
      await refresh();
    }
    return state.status;
  }

  /// Single-flight token rotation: parallel 401s share one refresh (a reused refresh token revokes the
  /// session server-side).
  Future<bool> refresh() {
    final running = _refreshing;
    if (running != null) return running.future;
    final c = _refreshing = Completer<bool>();
    unawaited(() async {
      try {
        final token = await _store.read();
        if (token == null) throw const AuthFailure('NO_SESSION', '');
        await _accept(await _repo.refresh(token));
        c.complete(true);
      } on Object catch (e) {
        // Keep the stored token if we only lost the network: the session may still be valid.
        if (AuthFailure.from(e).code != 'OFFLINE') await _store.clear();
        state = const AuthState.signedOut();
        c.complete(false);
      } finally {
        _refreshing = null;
      }
    }());
    return c.future;
  }

  Future<LoginResponse> login(String username, String password) =>
      _repo.login(username, password);

  Future<MfaEnrollResponse> enroll(String mfaToken) => _repo.enroll(mfaToken);

  Future<void> verify(String mfaToken, String code) async {
    await _accept(await _repo.verify(mfaToken, code));
  }

  /// Always forgets the session locally. Returns false when the server could not confirm the revocation.
  Future<bool> signOut() async {
    var confirmed = true;
    try {
      await _repo.logout();
    } on Object {
      confirmed = false;
    }
    await _store.clear();
    state = const AuthState.signedOut();
    return confirmed;
  }

  Future<void> _accept(TokenResponse t) async {
    final refreshToken = t.refreshToken;
    if (refreshToken == null) {
      throw const AuthFailure(
        'NO_REFRESH_TOKEN',
        'The server did not return a mobile session. Update the app and try again.',
      );
    }
    await _store.write(refreshToken);
    state = AuthState.signedIn(t.user, t.accessToken);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
