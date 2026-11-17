import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_provider.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _api = apiClient,
       _tokens = tokenStorage;

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<void> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) async {
    await _api.post(
      '/auth/register/',
      data: {
        'email': email,
        'username': username,
        'password': password,
        if (displayName != null && displayName.isNotEmpty)
          'display_name': displayName,
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    final response = await _api.post(
      '/auth/login/',
      data: {'email': email, 'password': password},
    );

    final body = response.data;

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object from login.');
    }

    final accessToken = body['access_token'];
    final refreshToken = body['refresh_token'];

    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException('Expected access_token and refresh_token.');
    }

    await _tokens.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.read(apiClientProvider),
    tokenStorage: ref.read(tokenStorageProvider),
  );
});
