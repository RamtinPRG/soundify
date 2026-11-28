import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/auth_interceptor.dart';
import 'package:soundify/core/storage/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage tokens;
  late Dio dio;
  late Dio refreshDio;
  late Completer<void> refreshStarted;
  late Completer<void> releaseRefresh;
  late int refreshCount;
  late int expirationCount;
  late int retryCount;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tokens = TokenStorage();
    await tokens.saveTokens(accessToken: 'access-a', refreshToken: 'refresh-a');
    dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    refreshDio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    refreshStarted = Completer<void>();
    releaseRefresh = Completer<void>();
    refreshCount = 0;
    expirationCount = 0;
    retryCount = 0;

    refreshDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          refreshCount++;
          if (!refreshStarted.isCompleted) refreshStarted.complete();
          await releaseRefresh.future;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {'access': 'rotated-a', 'refresh': 'rotated-refresh-a'},
            ),
          );
        },
      ),
    );

    final auth = AuthInterceptor(
      dio,
      tokens,
      () => expirationCount++,
      refreshDio: refreshDio,
    );
    dio.interceptors.add(auth);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.headers['Authorization'] == 'Bearer access-a') {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 401,
                ),
                type: DioExceptionType.badResponse,
              ),
              true,
            );
          } else {
            retryCount++;
            handler.resolve(
              Response<dynamic>(requestOptions: options, statusCode: 200),
            );
          }
        },
      ),
    );
    addTearDown(() {
      if (!releaseRefresh.isCompleted) releaseRefresh.complete();
      auth.dispose();
      dio.close(force: true);
    });
  });

  test('concurrent 401 responses share one token rotation', () async {
    final first = dio.get<dynamic>('/users/me');
    final second = dio.get<dynamic>('/favorites');
    await refreshStarted.future;
    releaseRefresh.complete();
    await Future.wait([first, second]);
    expect(refreshCount, 1);
    expect(retryCount, 2);
    expect(await tokens.getAccessToken(), 'rotated-a');
    expect(await tokens.getRefreshToken(), 'rotated-refresh-a');
    expect(expirationCount, 0);
  });

  test('logout discards an outstanding refresh response', () async {
    final pending = dio.get<dynamic>('/users/me');
    final assertion = expectLater(pending, throwsA(isA<DioException>()));
    await refreshStarted.future;
    await tokens.clearTokens();
    releaseRefresh.complete();
    await assertion;
    expect(await tokens.getAccessToken(), isNull);
    expect(await tokens.getRefreshToken(), isNull);
    expect(retryCount, 0);
    expect(expirationCount, 0);
  });

  test('old refresh cannot replace credentials of a new account', () async {
    final pending = dio.get<dynamic>('/users/me');
    final assertion = expectLater(pending, throwsA(isA<DioException>()));
    await refreshStarted.future;
    await tokens.clearTokens();
    await tokens.saveTokens(accessToken: 'access-b', refreshToken: 'refresh-b');
    releaseRefresh.complete();
    await assertion;
    expect(await tokens.getAccessToken(), 'access-b');
    expect(await tokens.getRefreshToken(), 'refresh-b');
    expect(retryCount, 0);
    expect(expirationCount, 0);
  });

  test('a stale login result is not persisted', () async {
    final originalGeneration = tokens.generation;
    await tokens.clearTokens();
    final accepted = await tokens.saveLoginIfCurrent(
      generation: originalGeneration,
      accessToken: 'late-access',
      refreshToken: 'late-refresh',
    );
    expect(accepted, isFalse);
    expect(await tokens.getAccessToken(), isNull);
  });

  test('queued rotation and logout cannot leave credentials behind', () async {
    final generation = tokens.generation;
    final rotation = tokens.rotateIfCurrent(
      generation: generation,
      accessToken: 'rotated-a',
      refreshToken: 'rotated-refresh-a',
    );
    final clearing = tokens.clearTokens();
    expect(await rotation, isFalse);
    await clearing;
    expect(await tokens.getAccessToken(), isNull);
    expect(await tokens.getRefreshToken(), isNull);
  });
}
