import 'package:dio/dio.dart';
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
      '/auth/register',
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
    final generation = _tokens.generation;
    final response = await _api.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    final body = response.data;

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid login response');
    }

    final accessToken = body['access'];
    final refreshToken = body['refresh'];

    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException('Missing access or refresh token');
    }

    final saved = await _tokens.saveLoginIfCurrent(
      generation: generation,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    if (!saved) throw StateError('Authentication session changed');
  }

  Future<void> logout(SessionTokens tokens) async {
    final access = tokens.access;
    if (access == null || access.isEmpty) return;

    // Revoke only the captured old credentials. Never use the shared
    // interceptor, which may already belong to a different account.
    final dio = createDio();
    try {
      await dio.post<dynamic>(
        '/auth/logout',
        data: {'refresh': ?tokens.refresh},
        options: Options(headers: {'Authorization': 'Bearer $access'}),
      );
    } finally {
      dio.close();
    }
  }

  Future<int> requestVerificationOtp({required String email}) async {
    final response = await _api.post(
      '/auth/otp/request',
      data: {'email': email},
    );

    final body = response.data;

    if (body is Map<String, dynamic>) {
      final resendAfter = body['resend_after'];

      if (resendAfter is num) {
        return resendAfter.toInt();
      }
    }

    return 60;
  }

  Future<void> verifyOtp({required String email, required String code}) async {
    await _api.post('/auth/otp/verify', data: {'email': email, 'code': code});
  }

  Future<int> requestPasswordReset({required String email}) async {
    final response = await _api.post(
      '/auth/password/reset/request',
      data: {'email': email},
    );

    final body = response.data;

    if (body is Map<String, dynamic>) {
      final resendAfter = body['resend_after'];

      if (resendAfter is int && resendAfter >= 0) {
        return resendAfter;
      }
    }

    return 60;
  }

  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _api.post(
      '/auth/password/reset/confirm',
      data: {'email': email, 'code': code, 'new_password': newPassword},
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.read(apiClientProvider),
    tokenStorage: ref.read(tokenStorageProvider),
  );
});
