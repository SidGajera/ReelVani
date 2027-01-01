import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_service.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FnAdapter implements HttpClientAdapter {
  _FnAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options, Stream<Uint8List>? body) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options, requestStream);

  @override
  void close({bool force = false}) {}
}

void main() {
  test('UploadService resumes from last good part after simulated app kill', () async {
    final store = _MemStore();
    final payload = Uint8List.fromList(List.generate(26, (i) => i + 1));

    var createCalls = 0;
    Map<String, dynamic>? completedPayload;
    final uploadedParts = <int>[];
    var failPart2 = true;

    AssetsApi makeApi() {
      final apiDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..httpClientAdapter = _FnAdapter((opts, _) async {
          if (opts.path == '/v1/assets/uploads' && opts.method == 'POST') {
            createCalls++;
            return ResponseBody.fromString(
              jsonEncode({
                'asset_id': 'asset-123',
                'upload_id': 'up-xyz',
                'storage_key': 'biz-1/asset-123/original',
                'part_size_bytes': 10,
                'expires_in_seconds': 900,
                'parts': [
                  {'part_number': 1, 'url': 'https://storage.example.com/part/1'},
                  {'part_number': 2, 'url': 'https://storage.example.com/part/2'},
                  {'part_number': 3, 'url': 'https://storage.example.com/part/3'},
                ],
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          }
          if (opts.path == '/v1/assets/uploads/asset-123/complete' && opts.method == 'POST') {
            completedPayload = opts.data is String
                ? jsonDecode(opts.data as String) as Map<String, dynamic>
                : (opts.data as Map<String, dynamic>);
            return ResponseBody.fromString(
              jsonEncode({
                'asset_id': 'asset-123',
                'status': 'uploading',
                'verification_queued': true,
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          }
          return ResponseBody.fromString('not found', 404);
        });
      return AssetsApi(apiDio, standardSerializers);
    }

    Dio makeStorageDio() {
      return Dio()
        ..httpClientAdapter = _FnAdapter((opts, _) async {
          // Ensure Authorization header is NEVER leaked to presigned storage URLs.
          expect(opts.headers['Authorization'], isNull);
          final partNum = int.parse(opts.uri.pathSegments.last);
          uploadedParts.add(partNum);
          if (partNum == 2 && failPart2) {
            return ResponseBody.fromString('temporary failure', 500);
          }
          return ResponseBody.fromString(
            '',
            200,
            headers: {
              'etag': ['"etag-$partNum"'],
            },
          );
        });
    }

    // Attempt 1: uploads part 1, fails on part 2 across retries.
    final svc1 = UploadService(
      assetsApi: makeApi(),
      stateStore: store,
      storageDio: makeStorageDio(),
      maxPartRetries: 1,
      baseBackoff: const Duration(milliseconds: 5),
      defaultPartSizeBytes: 10,
    );

    await expectLater(
      svc1.uploadBytes(
        uploadKey: 'video_1',
        bytes: payload,
        mime: 'video/mp4',
        kind: UploadCreateBodyKindEnum.sourceVideo,
        businessId: 'biz-1',
        partSizeBytes: 10,
      ),
      throwsA(isA<DioException>()),
    );
    svc1.dispose();

    // Checkpoint must exist with part 1 finished.
    final cp = await UploadService(assetsApi: makeApi(), stateStore: store)
        .loadCheckpoint('video_1');
    expect(cp, isNotNull);
    expect(cp!.completedParts.map((p) => p.partNumber).toList(), [1]);
    expect(createCalls, 1);

    // Simulate killed app + restart with a brand-new UploadService instance.
    uploadedParts.clear();
    failPart2 = false;
    final progressEvents = <UploadProgress>[];
    final svc2 = UploadService(
      assetsApi: makeApi(),
      stateStore: store,
      storageDio: makeStorageDio(),
      maxPartRetries: 1,
      baseBackoff: const Duration(milliseconds: 5),
      defaultPartSizeBytes: 10,
    );
    final sub = svc2.progressStream.listen(progressEvents.add);

    final result = await svc2.uploadBytes(
      uploadKey: 'video_1',
      bytes: payload,
      mime: 'video/mp4',
      kind: UploadCreateBodyKindEnum.sourceVideo,
      businessId: 'biz-1',
      partSizeBytes: 10,
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    // Crucial resume assertions:
    // - Did NOT create a new upload session (createCalls still 1).
    // - Did NOT re-upload part 1! Only uploaded parts 2 and 3.
    expect(createCalls, 1);
    expect(uploadedParts, [2, 3]);
    expect(result.assetId, 'asset-123');
    expect(result.bytes, 26);
    expect(result.verificationQueued, isTrue);

    // Complete payload includes all 3 parts and ETags.
    expect(completedPayload, isNotNull);
    final sentParts = (completedPayload!['parts'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(sentParts.length, 3);
    expect(sentParts[0]['part_number'], 1);
    expect(sentParts[0]['etag'], '"etag-1"');
    expect(sentParts[2]['part_number'], 3);
    expect(sentParts[2]['etag'], '"etag-3"');

    // Checkpoint is cleared after successful completion.
    expect(await svc2.loadCheckpoint('video_1'), isNull);
    expect(progressEvents.last.status, UploadStatus.completed);
    expect(progressEvents.last.fraction, 1.0);
    svc2.dispose();
  });

  test('UploadService cancel stops upload and throws UploadCancelledException', () async {
    final store = _MemStore();
    final payload = Uint8List.fromList(List.filled(20, 7));

    final apiDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = _FnAdapter((opts, _) async {
        return ResponseBody.fromString(
          jsonEncode({
            'asset_id': 'asset-cancel',
            'upload_id': 'up-c',
            'storage_key': 'biz-1/asset-cancel/original',
            'part_size_bytes': 10,
            'expires_in_seconds': 900,
            'parts': [
              {'part_number': 1, 'url': 'https://storage.example.com/part/1'},
              {'part_number': 2, 'url': 'https://storage.example.com/part/2'},
            ],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });

    late UploadService svc;
    final storageDio = Dio()
      ..httpClientAdapter = _FnAdapter((opts, _) async {
        svc.cancel('cancel_key');
        return ResponseBody.fromString(
          '',
          200,
          headers: {
            'etag': ['"e1"'],
          },
        );
      });

    svc = UploadService(
      assetsApi: AssetsApi(apiDio, standardSerializers),
      stateStore: store,
      storageDio: storageDio,
      defaultPartSizeBytes: 10,
    );

    await expectLater(
      svc.uploadBytes(
        uploadKey: 'cancel_key',
        bytes: payload,
        mime: 'video/mp4',
        kind: UploadCreateBodyKindEnum.sourceVideo,
        partSizeBytes: 10,
      ),
      throwsA(isA<UploadCancelledException>()),
    );
    svc.dispose();
  });
}
