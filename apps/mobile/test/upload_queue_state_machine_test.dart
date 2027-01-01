import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/media_services.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_queue.dart';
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

class _FakeScheduler implements BackgroundUploadScheduler {
  final List<String> scheduled = [];
  final List<String> cancelled = [];
  int progressUpdates = 0;

  @override
  Future<void> scheduleUpload({
    required String itemId,
    required String filename,
    required bool wifiOnly,
    required bool largeFile,
  }) async {
    scheduled.add(itemId);
  }

  @override
  Future<void> updateNotificationProgress({
    required String itemId,
    required String filename,
    required int progressPct,
  }) async {
    progressUpdates++;
  }

  @override
  Future<void> cancelUploadTask(String itemId) async {
    cancelled.add(itemId);
  }
}

class _FakeNetwork implements NetworkPolicy {
  _FakeNetwork(this.wifi);
  bool wifi;

  @override
  Future<bool> isOnWifi() async => wifi;
}

class _FakeCacheStore implements LocalCacheStore {
  final Map<String, CachedFileEntry> files = {};
  final List<String> deleted = [];

  @override
  Future<void> deleteFile(String path) async {
    deleted.add(path);
    files.remove(path);
  }

  @override
  Future<List<CachedFileEntry>> listCacheFiles() async => files.values.toList();
}

class _FnAdapter implements HttpClientAdapter {
  _FnAdapter(this.handler);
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

UploadService _makeFakeUploadService(_MemStore store, {String assetId = 'asset-1'}) {
  final apiDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
    ..httpClientAdapter = _FnAdapter((opts) async {
      if (opts.path == '/v1/assets/uploads') {
        return ResponseBody.fromString(
          jsonEncode({
            'asset_id': assetId,
            'upload_id': 'up-1',
            'storage_key': 'biz-1/$assetId/original',
            'part_size_bytes': 1024,
            'expires_in_seconds': 900,
            'parts': [
              {'part_number': 1, 'url': 'https://storage.example.com/1'},
            ],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      return ResponseBody.fromString(
        jsonEncode({
          'asset_id': assetId,
          'status': 'uploading',
          'verification_queued': true,
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });
  final storageDio = Dio()
    ..httpClientAdapter = _FnAdapter((_) async {
      return ResponseBody.fromString('', 200, headers: {'etag': ['"e1"']});
    });

  return UploadService(
    assetsApi: AssetsApi(apiDio, standardSerializers),
    stateStore: store,
    storageDio: storageDio,
  );
}

void main() {
  test('State machine enforces allowed transitions and rejects invalid ones', () {
    const item = UploadQueueItem(
      id: '1',
      uploadKey: 'k1',
      filename: 'a.mp4',
      localPath: '/tmp/a.mp4',
      mime: 'video/mp4',
      totalBytes: 100,
      durationMs: 5000,
      origin: VideoClipItemSourceOriginEnum.imported,
    );
    final uploading = item.copyWith(state: UploadQueueItemState.uploading);
    final verifying = uploading.copyWith(state: UploadQueueItemState.verifying);
    final ready = verifying.copyWith(state: UploadQueueItemState.ready);

    // Terminal state ready cannot revert to uploading.
    expect(
      () => ready.copyWith(state: UploadQueueItemState.uploading),
      throwsA(isA<StateError>()),
    );
    // Queued cannot jump directly to ready without uploading & verifying.
    expect(
      () => item.copyWith(state: UploadQueueItemState.ready),
      throwsA(isA<StateError>()),
    );
  });

  test('Device validation catches not a video, too long, too large, unsupported, corrupted', () {
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'pic.jpg',
        mime: 'image/jpeg',
        bytesSize: 1000,
        durationMs: 0,
      )),
      AssetRejectReason.notAVideo,
    );
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'long.mp4',
        mime: 'video/mp4',
        bytesSize: 1000,
        durationMs: 200 * 1000,
      )),
      AssetRejectReason.tooLong,
    );
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'huge.mp4',
        mime: 'video/mp4',
        bytesSize: 600 * 1024 * 1024,
        durationMs: 5000,
      )),
      AssetRejectReason.tooLarge,
    );
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'avi.avi',
        mime: 'video/x-msvideo',
        bytesSize: 1000,
        durationMs: 5000,
      )),
      AssetRejectReason.unsupported,
    );
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'empty.mp4',
        mime: 'video/mp4',
        bytesSize: 0,
        durationMs: 5000,
      )),
      AssetRejectReason.corrupted,
    );
    expect(
      validateVideoClip(const PickedVideoClip(
        localPath: '/p',
        filename: 'ok.mp4',
        mime: 'video/mp4',
        bytesSize: 50000,
        durationMs: 5000,
      )),
      isNull,
    );
  });

  test('Wi-Fi only gate holds in waitingWifi, then uploads, polls to ready, and deletes temp file',
      () async {
    final mem = _MemStore();
    final scheduler = _FakeScheduler();
    final net = _FakeNetwork(false);
    final cacheStore = _FakeCacheStore()
      ..files['/tmp/clip.mp4'] = CachedFileEntry(
        path: '/tmp/clip.mp4',
        bytes: 10,
        modifiedAt: DateTime(2027, 1, 1),
      );
    final cache = LocalCacheManager(store: cacheStore, maxCacheBytes: 100);
    final uploadSvc = _makeFakeUploadService(mem);
    var pollCount = 0;

    final ctrl = UploadQueueController(
      uploadService: uploadSvc,
      stateStore: mem,
      tokenStore: TokenStore(mem),
      scheduler: scheduler,
      networkPolicy: net,
      cacheManager: cache,
      pollBaseDelay: const Duration(milliseconds: 5),
      statusFetcher: (assetId, bizId) async {
        pollCount++;
        if (pollCount < 2) {
          return const AssetPollResult(status: AssetListItemStatusEnum.uploading);
        }
        return const AssetPollResult(status: AssetListItemStatusEnum.ready);
      },
    );

    final added = await ctrl.enqueueClips([
      PickedVideoClip(
        localPath: '/tmp/clip.mp4',
        filename: 'clip.mp4',
        mime: 'video/mp4',
        bytesSize: 16,
        durationMs: 5000,
        previewBytes: Uint8List.fromList(List.filled(16, 42)),
      ),
    ]);
    final id = added.first.id;
    expect(scheduler.scheduled, [id]);

    // While off Wi-Fi and wifiOnly=true -> waitingWifi
    await ctrl.processItem(id);
    expect(ctrl.state.items.first.state, UploadQueueItemState.waitingWifi);

    // Connect Wi-Fi -> uploads -> polls -> ready -> temp file deleted
    net.wifi = true;
    await ctrl.processItem(id);
    expect(ctrl.state.items.first.state, UploadQueueItemState.ready);
    expect(pollCount, 2);
    expect(cacheStore.deleted, contains('/tmp/clip.mp4'));
    expect(scheduler.cancelled, contains(id));

    ctrl.dispose();
    uploadSvc.dispose();
  });

  test('Rejected verification stores reason copy and pause/resume/cancel/retry persist across kill',
      () async {
    final mem = _MemStore();
    final uploadSvc = _makeFakeUploadService(mem, assetId: 'asset-bad');
    final ctrl = UploadQueueController(
      uploadService: uploadSvc,
      stateStore: mem,
      tokenStore: TokenStore(mem),
      scheduler: _FakeScheduler(),
      networkPolicy: _FakeNetwork(true),
      cacheManager: LocalCacheManager(store: _FakeCacheStore()),
      pollBaseDelay: const Duration(milliseconds: 5),
      statusFetcher: (_, __) async => const AssetPollResult(
        status: AssetListItemStatusEnum.rejected,
        rejectReason: AssetRejectReason.corrupted,
      ),
    );

    final added = await ctrl.enqueueClips([
      PickedVideoClip(
        localPath: '/tmp/bad.mp4',
        filename: 'bad.mp4',
        mime: 'video/mp4',
        bytesSize: 16,
        durationMs: 5000,
        previewBytes: Uint8List.fromList(List.filled(16, 1)),
      ),
      PickedVideoClip(
        localPath: '/tmp/other.mp4',
        filename: 'other.mp4',
        mime: 'video/mp4',
        bytesSize: 16,
        durationMs: 5000,
        previewBytes: Uint8List.fromList(List.filled(16, 2)),
      ),
    ]);

    await ctrl.processItem(added[0].id);
    expect(ctrl.state.items[0].state, UploadQueueItemState.rejected);
    expect(ctrl.state.items[0].rejectReason, AssetRejectReason.corrupted);

    await ctrl.pause(added[1].id);
    expect(ctrl.state.items[1].state, UploadQueueItemState.paused);

    // Simulate app kill -> brand new controller hydrates persisted queue.
    final ctrl2 = UploadQueueController(
      uploadService: uploadSvc,
      stateStore: mem,
      tokenStore: TokenStore(mem),
      scheduler: _FakeScheduler(),
      networkPolicy: _FakeNetwork(true),
      cacheManager: LocalCacheManager(store: _FakeCacheStore()),
      statusFetcher: (_, __) async => null,
    );
    await ctrl2.hydrate();
    expect(ctrl2.state.items.length, 2);
    expect(ctrl2.state.items[0].state, UploadQueueItemState.rejected);
    expect(ctrl2.state.items[1].state, UploadQueueItemState.paused);

    await ctrl2.resume(added[1].id);
    expect(ctrl2.state.items[1].state, UploadQueueItemState.queued);
    await ctrl2.cancel(added[1].id);
    expect(ctrl2.state.items[1].state, UploadQueueItemState.cancelled);
    await ctrl2.retry(added[1].id);
    expect(ctrl2.state.items[1].state, UploadQueueItemState.queued);

    ctrl.dispose();
    ctrl2.dispose();
    uploadSvc.dispose();
  });

  test('LocalCacheManager enforces byte cap by evicting oldest files first', () async {
    final store = _FakeCacheStore();
    store.files['/old.mp4'] = CachedFileEntry(
      path: '/old.mp4',
      bytes: 60,
      modifiedAt: DateTime(2026, 1, 1),
    );
    store.files['/mid.mp4'] = CachedFileEntry(
      path: '/mid.mp4',
      bytes: 50,
      modifiedAt: DateTime(2026, 6, 1),
    );
    store.files['/new.mp4'] = CachedFileEntry(
      path: '/new.mp4',
      bytes: 40,
      modifiedAt: DateTime(2027, 1, 1),
    );

    final mgr = LocalCacheManager(store: store, maxCacheBytes: 100);
    final deletedCount = await mgr.enforceCap();
    expect(deletedCount, 1);
    expect(store.deleted, ['/old.mp4']);
    expect(store.files.keys, containsAll(['/mid.mp4', '/new.mp4']));
  });
}
