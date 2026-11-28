import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._dio,
    this._tokens,
    this._onSessionExpired, {
    Dio? refreshDio,
  }) : _refreshDio =
           refreshDio ??
           Dio(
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

  final _refreshes = <int, Future<String>>{};

  static const _retryKey = 'auth_retried';
  static const _generationKey = 'session_generation';

  bool _isAuthEndpoint(String path) => path.startsWith('/auth/');

  DioException _obsolete(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: 'Authentication session changed',
  );

  bool _requestIsCurrent(RequestOptions request) {
    final generation = request.extra[_generationKey];
    return generation is! int || _tokens.isCurrent(generation);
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

    final generation = options.extra.putIfAbsent(
      _generationKey,
      () => _tokens.generation,
    ) as int;

    if (!_tokens.isCurrent(generation)) {
      return handler.reject(_obsolete(options));
    }

    try {
      final token = await _tokens.getAccessToken();
      if (!_tokens.isCurrent(generation)) {
        return handler.reject(_obsolete(options));
      }

      options.headers.remove('Authorization');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (_) {
      // Do not send an authenticated request with uncertain credentials.
      handler.reject(_obsolete(options));
    }
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (!_requestIsCurrent(response.requestOptions)) {
      return handler.reject(_obsolete(response.requestOptions));
    }
    handler.next(response);
  }

  Future<String> _performRefresh(int generation) async {
    final refreshToken = await _tokens.getRefreshToken();
    if (!_tokens.isCurrent(generation)) throw const _SessionChanged();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const _MissingRefreshToken();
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

    final saved = await _tokens.rotateIfCurrent(
      generation: generation,
      accessToken: accessToken,
      refreshToken: newRefreshToken,
    );
    if (!saved || !_tokens.isCurrent(generation)) {
      throw const _SessionChanged();
    }
    return accessToken;
  }

  Future<String> _refreshOnce(int generation) async {
    if (!_tokens.isCurrent(generation)) throw const _SessionChanged();
    final existing = _refreshes[generation];
    if (existing != null) return existing;

    final future = _performRefresh(generation);
    _refreshes[generation] = future;
    try {
      return await future;
    } finally {
      if (identical(_refreshes[generation], future)) {
        _refreshes.remove(generation);
      }
    }
  }

  Future<String> _getUpdatedToken(
    RequestOptions failedRequest,
    int generation,
  ) async {
    final currentToken = await _tokens.getAccessToken();
    if (!_tokens.isCurrent(generation)) throw const _SessionChanged();

    // A different token is usable only inside the original session.
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        failedRequest.headers['Authorization'] != 'Bearer $currentToken') {
      return currentToken;
    }
    return _refreshOnce(generation);
  }

  Future<void> _expireSession(int generation) async {
    if (!_tokens.isCurrent(generation)) return;
    final clearing = _tokens.clearTokens();
    final endedGeneration = _tokens.generation;
    try {
      await clearing;
    } catch (_) {
      // Still close the in-memory session if secure storage fails.
    } finally {
      if (_tokens.isCurrent(endedGeneration)) _onSessionExpired();
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final generation = request.extra[_generationKey];

    if (!_requestIsCurrent(request)) {
      return handler.next(_obsolete(request));
    }
    if (err.response?.statusCode != 401 ||
        request.extra[_retryKey] == true ||
        generation is! int ||
        request.headers['Authorization'] == null ||
        _isAuthEndpoint(request.path)) {
      return handler.next(err);
    }

    try {
      final updatedToken = await _getUpdatedToken(request, generation);
      if (!_tokens.isCurrent(generation)) {
        return handler.next(_obsolete(request));
      }

      final retryOptions = request.copyWith(
        headers: {...request.headers, 'Authorization': 'Bearer $updatedToken'},
        extra: {...request.extra, _retryKey: true},
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      if (!_tokens.isCurrent(generation)) {
        return handler.next(_obsolete(request));
      }
      handler.resolve(response);
    } on _SessionChanged {
      handler.next(_obsolete(request));
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 ||
          (status == 403 &&
              error.requestOptions.path == '/auth/token/refresh')) {
        await _expireSession(generation);
      }
      handler.next(err);
    } on _MissingRefreshToken {
      await _expireSession(generation);
      handler.next(err);
    } catch (_) {
      // Temporary network/storage or malformed response: do not retry again.
      handler.next(err);
    }
  }

  void dispose() {
    _refreshDio.close(force: true);
  }
}

class _SessionChanged implements Exception {
  const _SessionChanged();
}

class _MissingRefreshToken implements Exception {
  const _MissingRefreshToken();
}
