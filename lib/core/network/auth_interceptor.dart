import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._tokens, this._onSessionExpired)
    : _refreshDio = Dio(
        BaseOptions(
          baseUrl: 'https://soundify.easyfound.ir/api/v1',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          contentType: Headers.jsonContentType,
        ),
      );

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokens;
  final void Function() _onSessionExpired;

  Future<String>? _refreshFuture;

  static const _retryKey = 'auth_retried';

  bool _isAuthEndpoint(String path) {
    return path.startsWith('/auth/') && path != '/auth/logout';
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthEndpoint(options.path)) {
      options.headers.remove('Authorization');
      return handler.next(options);
    }

    try {
      final token = await _tokens.getAccessToken();

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (_) {
      handler.next(options);
    }
  }

  Future<String> _performRefresh() async {
    final refreshToken = await _tokens.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError('No refresh token available');
    }

    final response = await _refreshDio.post<dynamic>(
      '/auth/token/refresh',
      data: {'refresh': refreshToken},
    );

    final body = response.data;

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid refresh response');
    }

    final accessToken = body['access'];
    final newRefreshToken = body['refresh'];

    if (accessToken is! String ||
        accessToken.isEmpty ||
        newRefreshToken is! String ||
        newRefreshToken.isEmpty) {
      throw const FormatException('Invalid token pair');
    }

    await _tokens.saveTokens(
      accessToken: accessToken,
      refreshToken: newRefreshToken,
    );

    return accessToken;
  }

  Future<String> _refreshOnce() async {
    final existing = _refreshFuture;

    if (existing != null) {
      return existing;
    }

    final future = _performRefresh();
    _refreshFuture = future;

    try {
      return await future;
    } finally {
      if (identical(_refreshFuture, future)) {
        _refreshFuture = null;
      }
    }
  }

  Future<String> _getUpdatedToken(RequestOptions failedRequest) async {
    final currentToken = await _tokens.getAccessToken();

    // Another request may already have refreshed it.
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        failedRequest.headers['Authorization'] != 'Bearer $currentToken') {
      return currentToken;
    }

    return _refreshOnce();
  }

  Future<void> _expireSession() async {
    try {
      await _tokens.clearTokens();
    } finally {
      _onSessionExpired();
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;

    if (err.response?.statusCode != 401 ||
        request.extra[_retryKey] == true ||
        _isAuthEndpoint(request.path)) {
      return handler.next(err);
    }

    String updatedToken;

    try {
      updatedToken = await _getUpdatedToken(request);
    } on DioException catch (refreshError) {
      final status = refreshError.response?.statusCode;

      if (status == 401 || status == 403) {
        await _expireSession();
      }

      // Network failures should not delete user credentials.
      return handler.next(err);
    } on StateError {
      await _expireSession();
      return handler.next(err);
    } catch (_) {
      // Unknown refresh response: preserve credentials
      // until the server contract is verified.
      return handler.next(err);
    }

    try {
      final retryOptions = request.copyWith(
        headers: {...request.headers, 'Authorization': 'Bearer $updatedToken'},
        extra: {...request.extra, _retryKey: true},
      );

      final response = await _dio.fetch<dynamic>(retryOptions);

      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _expireSession();
      }

      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  void dispose() {
    _refreshDio.close();
  }
}
