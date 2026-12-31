import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/api_client.dart';
import 'package:reelvani_mobile/core/error_mapper.dart';
import 'package:reelvani_mobile/core/force_update.dart';
import 'package:reelvani_mobile/main.dart';

class _Fake426Adapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final payload = jsonEncode({
      'code': 'app_update_required',
      'message': 'Please update from Google Play.',
      'update_url': 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
      'request_id': 'req-426-test',
    });
    return ResponseBody.fromString(
      payload,
      426,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeStorage extends FlutterSecureStorage {
  const _FakeStorage();

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return null;
  }
}

void main() {
  test('isVersionBelowMinimum compares semantic versions accurately', () {
    expect(isVersionBelowMinimum('0.9.0', '1.0.0'), isTrue);
    expect(isVersionBelowMinimum('1.0.0', '1.0.0'), isFalse);
    expect(isVersionBelowMinimum('1.2.0', '1.1.9'), isFalse);
  });

  test('426 response maps to updateRequired and triggers onForceUpdate callback', () async {
    String? seenUrl;
    String? seenMsg;
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      appVersion: '0.1.0',
      localeCode: 'en',
      secureStorage: const _FakeStorage(),
      httpClientAdapter: _Fake426Adapter(),
      onForceUpdate: (url, msg) {
        seenUrl = url;
        seenMsg = msg;
      },
    );

    await expectLater(
      client.get<Map<String, dynamic>>('/v1/app/config'),
      throwsA(isA<MappedApiError>().having((e) => e.kind, 'kind', AppErrorKind.updateRequired)),
    );
    expect(seenUrl, contains('com.gajera.reelvani'));
    expect(seenMsg, isNotNull);
  });

  testWidgets('ForceUpdateNotifier renders blocking ForceUpdateScreen with Play button', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(forceUpdateProvider.notifier).requireUpdate(
          updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
          message: 'Please update from Google Play.',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ReelVaniApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Please update ReelVani'), findsOneWidget);
    expect(find.text('Update on Google Play'), findsOneWidget);
  });
}
