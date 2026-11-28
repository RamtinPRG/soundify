import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';
import 'biometric_service.dart';

enum SessionStatus { loading, locked, authenticated, unauthenticated }

class SessionController extends ChangeNotifier {
  SessionController(this._storage, this._biometrics);

  final TokenStorage _storage;
  final BiometricService _biometrics;

  SessionStatus _status = SessionStatus.loading;
  bool _biometricsEnabled = false;

  SessionStatus get status => _status;
  bool get biometricsEnabled => _biometricsEnabled;

  void _updateStatus(SessionStatus status) {
    if (_status == status) return;

    _status = status;
    notifyListeners();
  }

  Future<void> restore() async {
    try {
      final token = await _storage.getAccessToken();

      final hasToken = token != null && token.isNotEmpty;

      final biometricEnabled = hasToken
          ? await _storage.isBiometricEnabled()
          : false;

      if (_status != SessionStatus.loading) return;

      _biometricsEnabled = biometricEnabled;

      if (!hasToken) {
        _updateStatus(SessionStatus.unauthenticated);
      } else if (biometricEnabled) {
        _updateStatus(SessionStatus.locked);
      } else {
        _updateStatus(SessionStatus.authenticated);
      }
    } catch (_) {
      if (_status == SessionStatus.loading) {
        _updateStatus(SessionStatus.unauthenticated);
      }
    }
  }

  Future<void> signedIn() async {
    final generation = _storage.generation;
    final token = await _storage.getAccessToken();
    final biometricEnabled = await _storage.isBiometricEnabled();
    if (!_storage.isCurrent(generation) || token == null || token.isEmpty) {
      return;
    }
    _biometricsEnabled = biometricEnabled;
    _updateStatus(SessionStatus.authenticated);
  }

  Future<bool> enableBiometrics() async {
    if (_status != SessionStatus.authenticated) {
      return false;
    }

    if (!await _biometrics.canUseBiometrics()) {
      return false;
    }

    final authenticated = await _biometrics.authenticate();

    if (!authenticated || _status != SessionStatus.authenticated) {
      return false;
    }

    await _storage.setBiometricEnabled(true);

    _biometricsEnabled = true;
    notifyListeners();

    return true;
  }

  Future<void> disableBiometrics() async {
    await _storage.setBiometricEnabled(false);

    _biometricsEnabled = false;
    notifyListeners();
  }

  Future<bool> unlockWithBiometrics() async {
    if (_status != SessionStatus.locked) {
      return false;
    }

    final authenticated = await _biometrics.authenticate();

    if (!authenticated || _status != SessionStatus.locked) {
      return false;
    }

    _updateStatus(SessionStatus.authenticated);
    return true;
  }

  Future<SessionTokens> logout() async {
    final clearing = _storage.endSession();
    final generation = _storage.generation;
    try {
      return await clearing;
    } finally {
      if (_storage.isCurrent(generation)) sessionExpired();
    }
  }

  void sessionExpired() {
    _biometricsEnabled = false;
    _updateStatus(SessionStatus.unauthenticated);
  }

  Future<void> usePasswordInstead() async {
    final clearing = _storage.clearSessionTokens();
    final generation = _storage.generation;
    try {
      await clearing;
    } finally {
      if (_storage.isCurrent(generation)) {
        // Preserve the biometric preference.
        _updateStatus(SessionStatus.unauthenticated);
      }
    }
  }
}

final sessionControllerProvider = Provider<SessionController>((ref) {
  final controller = SessionController(
    ref.read(tokenStorageProvider),
    ref.read(biometricServiceProvider),
  );

  unawaited(controller.restore());

  ref.onDispose(controller.dispose);

  return controller;
});
