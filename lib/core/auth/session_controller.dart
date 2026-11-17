import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';

enum SessionStatus { loading, authenticated, unauthenticated }

class SessionController extends ChangeNotifier {
  SessionController(this._storage);

  final TokenStorage _storage;

  SessionStatus _status = SessionStatus.loading;

  SessionStatus get status => _status;

  void _updateStatus(SessionStatus status) {
    if (_status == status) return;

    _status = status;
    notifyListeners();
  }

  Future<void> restore() async {
    try {
      final accessToken = await _storage.getAccessToken();

      // Do not overwrite a newer login/logout state.
      if (_status != SessionStatus.loading) return;

      _updateStatus(
        accessToken != null && accessToken.isNotEmpty
            ? SessionStatus.authenticated
            : SessionStatus.unauthenticated,
      );
    } catch (_) {
      if (_status == SessionStatus.loading) {
        _updateStatus(SessionStatus.unauthenticated);
      }
    }
  }

  void signedIn() {
    _updateStatus(SessionStatus.authenticated);
  }

  Future<void> logout() async {
    await _storage.clearTokens();
    _updateStatus(SessionStatus.unauthenticated);
  }

  void sessionExpired() {
    _updateStatus(SessionStatus.unauthenticated);
  }
}

final sessionControllerProvider = Provider<SessionController>((ref) {
  final controller = SessionController(ref.read(tokenStorageProvider));

  unawaited(controller.restore());

  ref.onDispose(controller.dispose);

  return controller;
});
