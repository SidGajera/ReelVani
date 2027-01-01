import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/api_client.dart';
import 'package:reelvani_mobile/core/error_mapper.dart';
import 'package:reelvani_mobile/core/token_store.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _DynamicAdapter implements HttpClientAdapter {
  _DynamicAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  test('10 parallel 401 responses trigger EXACTLY 1 refresh and all 10 succeed', () async {
    final mem = _MemStore();
    final store = TokenStore(mem);
    await store.saveTokens(accessToken: 'expired-access', refreshToken: 'valid-refresh');

    var refreshCount = 0;
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      appVersion: '0.1.0',
      localeCode: 'en',
      tokenStore: store,
      maxGetRetries: 0,
      refreshTokensFn: (rt) async {
        refreshCount++;
        expect(rt, 'valid-refresh');
        await Future<void>.delayed(const Duration(milliseconds: 40));
        return (accessToken: 'fresh-access', refreshToken: 'fresh-refresh');
      },
      httpClientAdapter: _DynamicAdapter((opts) async {
        final auth = opts.headers['Authorization'] as String?;
        if (auth == 'Bearer fresh-access') {
          return ResponseBody.fromString(
            jsonEncode({'ok': true}),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'code': 'token_expired', 'message': 'Expired'}),
          401,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }),
    );

    final results = await Future.wait(
      List.generate(10, (i) => client.get<Map<String, dynamic>>('/v1/projects?i=$i')),
    );

    expect(refreshCount, 1);
    expect(results.length, 10);
    for (final r in results) {
      expect(r.statusCode, 200);
    }
    expect(await store.readAccessToken(), 'fresh-access');
    expect(await store.readRefreshToken(), 'fresh-refresh');
  });

  test('session_revoked 401 clears tokens, notifies expired, and triggers 0 refreshes', () async {
    final mem = _MemStore();
    final store = TokenStore(mem);
    await store.saveTokens(accessToken: 'revoked-access', refreshToken: 'revoked-refresh');

    var refreshCount = 0;
    var expiredCalled = 0;
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      appVersion: '0.1.0',
      localeCode: 'en',
      tokenStore: store,
      maxGetRetries: 0,
      refreshTokensFn: (_) async {
        refreshCount++;
        return (accessToken: 'never', refreshToken: 'never');
      },
      onSessionExpired: () => expiredCalled++,
      httpClientAdapter: _DynamicAdapter((_) async {
        return ResponseBody.fromString(
          jsonEncode({'code': 'session_revoked', 'message': 'Revoked'}),
          401,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }),
    );

    await expectLater(
      client.get<Map<String, dynamic>>('/v1/me'),
      throwsA(isA<MappedApiError>().having((e) => e.kind, 'kind', AppErrorKind.sessionRevoked)),
    );

    expect(refreshCount, 0);
    expect(expiredCalled, 1);
    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
  });

  test('device_id UUID is created once and persisted across calls', () async {
    final store = TokenStore(_MemStore());
    final first = await store.getOrCreateDeviceId();
    final second = await store.getOrCreateDeviceId();
    expect(first, isNotEmpty);
    expect(second, first);
  });
}
