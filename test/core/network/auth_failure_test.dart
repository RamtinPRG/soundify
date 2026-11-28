import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/auth_interceptor.dart';
import 'package:soundify/core/storage/token_storage.dart';

// Exercise Dio's real interceptor pipeline without contacting the backend.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final FutureOr<ResponseBody> Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => respond(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, [Object? body]) => ResponseBody.fromString(
  jsonEncode(body ?? <String, dynamic>{}),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage tokens;
  late Dio dio;
  late Dio refreshDio;
  late int expirationCount;
  late int refreshCount;
  late int requestCount;
  late FutureOr<ResponseBody> Function(RequestOptions) refreshResponse;
  late FutureOr<ResponseBody> Function(RequestOptions) apiResponse;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tokens = TokenStorage();
    await tokens.saveTokens(accessToken: 'access-a', refreshToken: 'refresh-a');
    await tokens.setBiometricEnabled(true);
    expirationCount = 0;
    refreshCount = 0;
    requestCount = 0;

    refreshResponse = (_) =>
        _json(200, {'access': 'rotated-a', 'refresh': 'rotated-refresh-a'});
    apiResponse = (_) => _json(401);

    dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    refreshDio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    dio.httpClientAdapter = _FakeAdapter((options) {
      requestCount++;
      return apiResponse(options);
    });
    refreshDio.httpClientAdapter = _FakeAdapter((options) {
      refreshCount++;
      return refreshResponse(options);
    });

    final auth = AuthInterceptor(
      dio,
      tokens,
      () => expirationCount++,
      refreshDio: refreshDio,
    );
    dio.interceptors.add(auth);
    addTearDown(() {
      auth.dispose();
      dio.close(force: true);
    });
  });

  for (final status in [401, 403]) {
    test('refresh HTTP $status clears the current session once', () async {
      refreshResponse = (_) => _json(status);
      await expectLater(
        dio.get<dynamic>('/users/me'),
        throwsA(isA<DioException>()),
      );
      expect(refreshCount, 1);
      expect(requestCount, 1);
      expect(expirationCount, 1);
      expect(await tokens.getAccessToken(), isNull);
      expect(await tokens.getRefreshToken(), isNull);
      expect(await tokens.isBiometricEnabled(), isFalse);
    });
  }

  test('temporary refresh timeout preserves credentials', () async {
    refreshResponse = (options) => throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionTimeout,
    );
    await expectLater(
      dio.get<dynamic>('/users/me'),
      throwsA(isA<DioException>()),
    );
    expect(refreshCount, 1);
    expect(requestCount, 1);
    expect(expirationCount, 0);
    expect(await tokens.getAccessToken(), 'access-a');
    expect(await tokens.getRefreshToken(), 'refresh-a');
    expect(await tokens.isBiometricEnabled(), isTrue);
  });

  test('malformed refresh response does not replace the token pair', () async {
    refreshResponse = (_) => _json(200, {'access': 'incomplete'});
    await expectLater(
      dio.get<dynamic>('/users/me'),
      throwsA(isA<DioException>()),
    );
    expect(refreshCount, 1);
    expect(requestCount, 1);
    expect(expirationCount, 0);
    expect(await tokens.getAccessToken(), 'access-a');
    expect(await tokens.getRefreshToken(), 'refresh-a');
  });

  test('a second 401 after refresh ends the session without looping', () async {
    final headers = <Object?>[];
    apiResponse = (options) {
      headers.add(options.headers['Authorization']);
      return _json(401);
    };
    await expectLater(
      dio.get<dynamic>('/users/me'),
      throwsA(isA<DioException>()),
    );
    expect(headers, ['Bearer access-a', 'Bearer rotated-a']);
    expect(refreshCount, 1);
    expect(requestCount, 2);
    expect(expirationCount, 1);
    expect(await tokens.getAccessToken(), isNull);
    expect(await tokens.getRefreshToken(), isNull);
  });

  test('login 401 does not attach credentials or refresh', () async {
    apiResponse = (options) {
      expect(options.headers['Authorization'], isNull);
      return _json(401);
    };
    await expectLater(
      dio.post<dynamic>('/auth/login'),
      throwsA(isA<DioException>()),
    );
    expect(refreshCount, 0);
    expect(requestCount, 1);
    expect(expirationCount, 0);
    expect(await tokens.getAccessToken(), 'access-a');
  });

  test('anonymous 401 does not initiate a refresh', () async {
    await tokens.clearTokens();
    await expectLater(
      dio.get<dynamic>('/tracks'),
      throwsA(isA<DioException>()),
    );
    expect(refreshCount, 0);
    expect(requestCount, 1);
    expect(expirationCount, 0);
  });

  for (final status in [200, 401]) {
    test(
      'late HTTP $status from account A is discarded after switching',
      () async {
        final started = Completer<void>();
        final release = Completer<void>();
        addTearDown(() {
          if (!release.isCompleted) release.complete();
        });
        apiResponse = (options) async {
          expect(options.headers['Authorization'], 'Bearer access-a');
          started.complete();
          await release.future;
          return _json(status, {'account': 'a'});
        };
        final pending = dio.get<dynamic>('/users/me');
        final assertion = expectLater(
          pending,
          throwsA(
            isA<DioException>().having(
              (error) => error.type,
              'type',
              DioExceptionType.cancel,
            ),
          ),
        );
        await started.future;
        await tokens.clearTokens();
        await tokens.saveTokens(
          accessToken: 'access-b',
          refreshToken: 'refresh-b',
        );
        release.complete();
        await assertion;
        expect(refreshCount, 0);
        expect(requestCount, 1);
        expect(expirationCount, 0);
        expect(await tokens.getAccessToken(), 'access-b');
        expect(await tokens.getRefreshToken(), 'refresh-b');
      },
    );
  }
}
