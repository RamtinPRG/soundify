import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef SessionTokens = ({String? access, String? refresh});

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _biometricKey = 'biometric_enabled';

  // Changes only at account/session boundaries, not during token rotation.
  int _generation = 0;
  bool _sessionEnded = false;
  int get generation => _generation;
  bool isCurrent(int generation) => generation == _generation;

  // Serialize credential reads and writes so clearing and rotation cannot
  // interleave. A failed operation must not poison the queue.
  Future<void> _tail = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<bool> isBiometricEnabled() => _serialize(() async {
    return await _storage.read(key: _biometricKey) == 'true';
  });

  Future<void> setBiometricEnabled(bool enabled) {
    final generation = _generation;
    return _serialize(() async {
      if (!isCurrent(generation)) return;
      await _storage.write(key: _biometricKey, value: enabled.toString());
    });
  }

  Future<void> _writePair(String accessToken, String refreshToken) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final generation = ++_generation;
    _sessionEnded = true;
    await _serialize(() async {
      if (!isCurrent(generation)) return;
      await _writePair(accessToken, refreshToken);
      if (isCurrent(generation)) _sessionEnded = false;
    });
  }

  // New login results must not overwrite a newer login/logout boundary.
  Future<bool> saveLoginIfCurrent({
    required int generation,
    required String accessToken,
    required String refreshToken,
  }) async {
    if (!isCurrent(generation)) return false;
    await saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    return isCurrent(generation + 1);
  }

  Future<bool> rotateIfCurrent({
    required int generation,
    required String accessToken,
    required String refreshToken,
  }) => _serialize(() async {
    if (!isCurrent(generation) || _sessionEnded) return false;
    await _writePair(accessToken, refreshToken);
    return isCurrent(generation);
  });

  Future<String?> getAccessToken() => _serialize(
    () async =>
        _sessionEnded ? null : await _storage.read(key: _accessTokenKey),
  );

  Future<String?> getRefreshToken() => _serialize(
    () async =>
        _sessionEnded ? null : await _storage.read(key: _refreshTokenKey),
  );

  // Invalidate synchronously, before any awaited storage operation.
  // Return the old pair only for best-effort server revocation.
  Future<SessionTokens> endSession({bool preserveBiometrics = false}) {
    ++_generation;
    _sessionEnded = true;
    return _serialize(() async {
      try {
        return (
          access: await _storage.read(key: _accessTokenKey),
          refresh: await _storage.read(key: _refreshTokenKey),
        );
      } finally {
        try {
          await _storage.delete(key: _accessTokenKey);
        } finally {
          try {
            await _storage.delete(key: _refreshTokenKey);
          } finally {
            if (!preserveBiometrics) {
              await _storage.delete(key: _biometricKey);
            }
          }
        }
      }
    });
  }

  Future<void> clearSessionTokens() async {
    await endSession(preserveBiometrics: true);
  }

  Future<void> clearTokens() async {
    await endSession();
  }

  Future<void> saveAccessToken(String accessToken) {
    final generation = _generation;
    return _serialize(() async {
      if (!isCurrent(generation)) return;
      await _storage.write(key: _accessTokenKey, value: accessToken);
    });
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});
