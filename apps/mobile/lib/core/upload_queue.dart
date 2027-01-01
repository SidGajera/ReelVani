import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:uuid/uuid.dart';
import 'auth_controller.dart';
import 'media_services.dart';
import 'onboarding_controller.dart';
import 'token_store.dart';
import 'upload_service.dart';

const _kQueueStateKey = 'rv_upload_queue_v1';
const _kWifiOnlyKey = 'rv_upload_wifi_only_v1';
const _kLargeFileThresholdBytes = 25 * 1024 * 1024; // 25 MB uses foreground/WorkManager path

enum UploadQueueItemState {
  queued,
  waitingWifi,
  uploading,
  paused,
  verifying,
  ready,
  rejected,
  failed,
  cancelled,
}

/// Explicit state machine transition table for upload queue items.
const Map<UploadQueueItemState, Set<UploadQueueItemState>> kAllowedUploadTransitions = {
  UploadQueueItemState.queued: {
    UploadQueueItemState.waitingWifi,
    UploadQueueItemState.uploading,
    UploadQueueItemState.paused,
    UploadQueueItemState.cancelled,
    UploadQueueItemState.rejected,
  },
  UploadQueueItemState.waitingWifi: {
    UploadQueueItemState.queued,
    UploadQueueItemState.uploading,
    UploadQueueItemState.paused,
    UploadQueueItemState.cancelled,
  },
  UploadQueueItemState.uploading: {
    UploadQueueItemState.paused,
    UploadQueueItemState.waitingWifi,
    UploadQueueItemState.verifying,
    UploadQueueItemState.failed,
    UploadQueueItemState.cancelled,
  },
  UploadQueueItemState.paused: {
    UploadQueueItemState.queued,
    UploadQueueItemState.waitingWifi,
    UploadQueueItemState.uploading,
    UploadQueueItemState.cancelled,
  },
  UploadQueueItemState.verifying: {
    UploadQueueItemState.ready,
    UploadQueueItemState.rejected,
    UploadQueueItemState.failed,
    UploadQueueItemState.cancelled,
  },
  UploadQueueItemState.failed: {
    UploadQueueItemState.queued,
    UploadQueueItemState.uploading,
    UploadQueueItemState.cancelled,
  },
  UploadQueueItemState.ready: {},
  UploadQueueItemState.rejected: {},
  UploadQueueItemState.cancelled: {
    UploadQueueItemState.queued,
  },
};

bool canTransitionUploadState(UploadQueueItemState from, UploadQueueItemState to) {
  if (from == to) return true;
  return kAllowedUploadTransitions[from]?.contains(to) ?? false;
}

class UploadQueueItem {
  const UploadQueueItem({
    required this.id,
    required this.uploadKey,
    required this.filename,
    required this.localPath,
    required this.mime,
    required this.totalBytes,
    required this.durationMs,
    required this.origin,
    this.uploadedBytes = 0,
    this.progress = 0.0,
    this.assetId,
    this.state = UploadQueueItemState.queued,
    this.rejectReason,
    this.errorMessage,
    this.inMemoryBytes,
  });

  final String id;
  final String uploadKey;
  final String filename;
  final String localPath;
  final String mime;
  final int totalBytes;
  final int durationMs;
  final VideoClipItemSourceOriginEnum origin;
  final int uploadedBytes;
  final double progress;
  final String? assetId;
  final UploadQueueItemState state;
  final AssetRejectReason? rejectReason;
  final String? errorMessage;

  /// Optional test payload when not reading from disk.
  final Uint8List? inMemoryBytes;

  bool get isLargeFile => totalBytes >= _kLargeFileThresholdBytes;

  UploadQueueItem copyWith({
    int? uploadedBytes,
    double? progress,
    String? assetId,
    UploadQueueItemState? state,
    AssetRejectReason? rejectReason,
    bool clearRejectReason = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    final target = state ?? this.state;
    if (!canTransitionUploadState(this.state, target)) {
      throw StateError('Invalid upload queue transition: ${this.state.name} -> ${target.name}');
    }
    return UploadQueueItem(
      id: id,
      uploadKey: uploadKey,
      filename: filename,
      localPath: localPath,
      mime: mime,
      totalBytes: totalBytes,
      durationMs: durationMs,
      origin: origin,
      uploadedBytes: uploadedBytes ?? this.uploadedBytes,
      progress: (progress ?? this.progress).clamp(0.0, 1.0),
      assetId: assetId ?? this.assetId,
      state: target,
      rejectReason: clearRejectReason ? null : (rejectReason ?? this.rejectReason),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      inMemoryBytes: inMemoryBytes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'upload_key': uploadKey,
        'filename': filename,
        'local_path': localPath,
        'mime': mime,
        'total_bytes': totalBytes,
        'duration_ms': durationMs,
        'origin': origin.name,
        'uploaded_bytes': uploadedBytes,
        'progress': progress,
        'asset_id': assetId,
        'state': state.name,
        'reject_reason': rejectReason?.name,
        'error_message': errorMessage,
      };

  static UploadQueueItem fromJson(Map<String, dynamic> json) {
    final originName = (json['origin'] as String?) ?? 'imported';
    final origin = switch (originName) {
      'recorded' => VideoClipItemSourceOriginEnum.recorded,
      _ => VideoClipItemSourceOriginEnum.imported,
    };
    final stateName = (json['state'] as String?) ?? 'queued';
    final parsedState = UploadQueueItemState.values.firstWhere(
      (s) => s.name == stateName,
      orElse: () => UploadQueueItemState.queued,
    );
    final rejName = json['reject_reason'] as String?;
    final rej = rejName == null
        ? null
        : AssetRejectReason.values.firstWhere(
            (r) => r.name == rejName,
            orElse: () => AssetRejectReason.unsupported,
          );
    return UploadQueueItem(
      id: json['id'] as String,
      uploadKey: json['upload_key'] as String,
      filename: json['filename'] as String,
      localPath: json['local_path'] as String,
      mime: json['mime'] as String,
      totalBytes: (json['total_bytes'] as num).toInt(),
      durationMs: (json['duration_ms'] as num).toInt(),
      origin: origin,
      uploadedBytes: ((json['uploaded_bytes'] as num?) ?? 0).toInt(),
      progress: ((json['progress'] as num?) ?? 0.0).toDouble(),
      assetId: json['asset_id'] as String?,
      state: parsedState,
      rejectReason: rej,
      errorMessage: json['error_message'] as String?,
    );
  }
}

class UploadQueueState {
  const UploadQueueState({
    this.items = const [],
    this.wifiOnly = true,
    this.isHydrated = false,
  });

  final List<UploadQueueItem> items;
  final bool wifiOnly;
  final bool isHydrated;

  List<UploadQueueItem> get readyItems =>
      items.where((i) => i.state == UploadQueueItemState.ready && i.assetId != null).toList();

  UploadQueueState copyWith({
    List<UploadQueueItem>? items,
    bool? wifiOnly,
    bool? isHydrated,
  }) {
    return UploadQueueState(
      items: items ?? this.items,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

class AssetPollResult {
  const AssetPollResult({required this.status, this.rejectReason});

  final AssetListItemStatusEnum status;
  final AssetRejectReason? rejectReason;
}

/// Polls asset verification status every 3 s with exponential backoff until ready or rejected.
/// NOTE: GET /v1/assets/{id} is not yet in packages/shared-contracts/openapi.json, so this
/// uses the generated GET /v1/assets?kind=source_video&limit=50 list endpoint safely.
typedef AssetStatusFetcher = Future<AssetPollResult?> Function(
  String assetId,
  String? businessId,
);

final Provider<GalleryVideoPicker> galleryVideoPickerProvider =
    Provider<GalleryVideoPicker>((ref) => const UnconfiguredGalleryVideoPicker());

final Provider<CameraRecorderService> cameraRecorderServiceProvider =
    Provider<CameraRecorderService>((ref) => const UnconfiguredCameraRecorderService());

final Provider<BackgroundUploadScheduler> backgroundUploadSchedulerProvider =
    Provider<BackgroundUploadScheduler>((ref) => const NoopBackgroundUploadScheduler());

final Provider<NetworkPolicy> networkPolicyProvider =
    Provider<NetworkPolicy>((ref) => const AlwaysWifiNetworkPolicy());

final Provider<LocalCacheManager> localCacheManagerProvider = Provider<LocalCacheManager>(
  (ref) => LocalCacheManager(store: const IoLocalCacheStore('')),
);

final StateNotifierProvider<UploadQueueController, UploadQueueState> uploadQueueProvider =
    StateNotifierProvider<UploadQueueController, UploadQueueState>((ref) {
  final assetsApi = ref.watch(assetsApiProvider);
  final ctrl = UploadQueueController(
    uploadService: ref.watch(uploadServiceProvider),
    stateStore: ref.watch(secureKvStoreProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    scheduler: ref.watch(backgroundUploadSchedulerProvider),
    networkPolicy: ref.watch(networkPolicyProvider),
    cacheManager: ref.watch(localCacheManagerProvider),
    statusFetcher: (assetId, businessId) async {
      final res = await assetsApi.getAssetsV1AssetsGet(
        kind: 'source_video',
        limit: 50,
        xBusinessId: businessId,
      );
      final list = res.data?.items;
      if (list == null) return null;
      for (final item in list) {
        if (item.id == assetId) {
          return AssetPollResult(status: item.status);
        }
      }
      return null;
    },
  );
  Future.microtask(ctrl.hydrate);
  return ctrl;
});

class UploadQueueController extends StateNotifier<UploadQueueState> {
  UploadQueueController({
    required UploadService uploadService,
    required SecureKeyValueStore stateStore,
    required TokenStore tokenStore,
    required BackgroundUploadScheduler scheduler,
    required NetworkPolicy networkPolicy,
    required LocalCacheManager cacheManager,
    required AssetStatusFetcher statusFetcher,
    this.pollBaseDelay = const Duration(seconds: 3),
    this.maxPollAttempts = 10,
    this.limits = const VideoValidationLimits(),
  })  : _uploadService = uploadService,
        _stateStore = stateStore,
        _tokenStore = tokenStore,
        _scheduler = scheduler,
        _networkPolicy = networkPolicy,
        _cacheManager = cacheManager,
        _statusFetcher = statusFetcher,
        super(const UploadQueueState()) {
    _progressSub = _uploadService.progressStream.listen(_onUploadProgress);
  }

  final UploadService _uploadService;
  final SecureKeyValueStore _stateStore;
  final TokenStore _tokenStore;
  final BackgroundUploadScheduler _scheduler;
  final NetworkPolicy _networkPolicy;
  final LocalCacheManager _cacheManager;
  final AssetStatusFetcher _statusFetcher;
  final Duration pollBaseDelay;
  final int maxPollAttempts;
  final VideoValidationLimits limits;

  StreamSubscription<UploadProgress>? _progressSub;
  final Set<String> _pausedIds = {};
  final Set<String> _cancelledIds = {};
  final Set<String> _activeIds = {};

  @override
  void dispose() {
    _progressSub?.cancel();
    super.dispose();
  }

  Future<void> hydrate() async {
    final rawWifi = await _stateStore.read(_kWifiOnlyKey);
    final wifiOnly = rawWifi == null ? true : rawWifi == '1';
    final rawQueue = await _stateStore.read(_kQueueStateKey);
    var items = <UploadQueueItem>[];
    if (rawQueue != null && rawQueue.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawQueue);
        if (decoded is List<dynamic>) {
          items = decoded
              .map((e) => UploadQueueItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }
    state = state.copyWith(items: items, wifiOnly: wifiOnly, isHydrated: true);
  }

  Future<void> _persist() async {
    await _stateStore.write(
      _kQueueStateKey,
      jsonEncode(state.items.map((i) => i.toJson()).toList()),
    );
    await _stateStore.write(_kWifiOnlyKey, state.wifiOnly ? '1' : '0');
  }

  Future<void> setWifiOnly(bool value) async {
    state = state.copyWith(wifiOnly: value);
    await _persist();
    if (!value) {
      // Release items waiting on Wi-Fi immediately.
      final updated = state.items.map((i) {
        if (i.state == UploadQueueItemState.waitingWifi) {
          return i.copyWith(state: UploadQueueItemState.queued);
        }
        return i;
      }).toList();
      state = state.copyWith(items: updated);
      await _persist();
    }
  }

  /// Validates clips on device (no compression in pilot) and enqueues accepted clips.
  /// Rejected clips are still added in `rejected` state with a clear reason so the user sees why.
  Future<List<UploadQueueItem>> enqueueClips(List<PickedVideoClip> clips) async {
    final added = <UploadQueueItem>[];
    for (final clip in clips) {
      final id = const Uuid().v4();
      final reject = validateVideoClip(clip, limits: limits);
      final item = UploadQueueItem(
        id: id,
        uploadKey: 'clip_$id',
        filename: clip.filename,
        localPath: clip.localPath,
        mime: clip.mime,
        totalBytes: clip.bytesSize,
        durationMs: clip.durationMs,
        origin: clip.origin,
        state: reject != null ? UploadQueueItemState.rejected : UploadQueueItemState.queued,
        rejectReason: reject,
        inMemoryBytes: clip.previewBytes,
      );
      added.add(item);
      if (reject == null) {
        await _scheduler.scheduleUpload(
          itemId: item.id,
          filename: item.filename,
          wifiOnly: state.wifiOnly,
          largeFile: item.isLargeFile,
        );
      }
    }
    state = state.copyWith(items: [...state.items, ...added]);
    await _persist();
    return added;
  }

  Future<void> pause(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    if (!canTransitionUploadState(item.state, UploadQueueItemState.paused)) return;
    _pausedIds.add(itemId);
    _uploadService.cancel(item.uploadKey);
    _replace(item.copyWith(state: UploadQueueItemState.paused));
    await _persist();
  }

  Future<void> resume(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    if (!canTransitionUploadState(item.state, UploadQueueItemState.queued)) return;
    _pausedIds.remove(itemId);
    _cancelledIds.remove(itemId);
    _replace(item.copyWith(state: UploadQueueItemState.queued, clearError: true));
    await _persist();
  }

  Future<void> cancel(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    if (!canTransitionUploadState(item.state, UploadQueueItemState.cancelled)) return;
    _cancelledIds.add(itemId);
    _pausedIds.remove(itemId);
    _uploadService.cancel(item.uploadKey);
    await _uploadService.clearCheckpoint(item.uploadKey);
    await _scheduler.cancelUploadTask(item.id);
    _replace(item.copyWith(state: UploadQueueItemState.cancelled, progress: 0.0));
    await _persist();
  }

  Future<void> retry(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    if (!canTransitionUploadState(item.state, UploadQueueItemState.queued)) return;
    _cancelledIds.remove(itemId);
    _pausedIds.remove(itemId);
    _replace(item.copyWith(state: UploadQueueItemState.queued, clearError: true));
    await _persist();
  }

  /// Processes one queued item through Wi-Fi check -> multipart upload -> 3 s polling -> hygiene.
  Future<void> processItem(String itemId) async {
    var item = _find(itemId);
    if (item == null || _activeIds.contains(itemId)) return;
    if (item.state != UploadQueueItemState.queued &&
        item.state != UploadQueueItemState.waitingWifi) {
      return;
    }

    if (state.wifiOnly) {
      final onWifi = await _networkPolicy.isOnWifi();
      if (!onWifi) {
        _replace(item.copyWith(state: UploadQueueItemState.waitingWifi));
        await _persist();
        return;
      }
    }

    _activeIds.add(itemId);
    try {
      final businessId = await _tokenStore.readActiveBusinessId();
      item = item.copyWith(state: UploadQueueItemState.uploading, clearError: true);
      _replace(item);
      await _persist();

      final bytes = item.inMemoryBytes ?? await _readLocalBytes(item.localPath);
      final result = await _uploadService.uploadBytes(
        uploadKey: item.uploadKey,
        bytes: bytes,
        mime: item.mime,
        kind: UploadCreateBodyKindEnum.sourceVideo,
        businessId: businessId,
        durationMs: item.durationMs,
      );

      final latestAfterUpload = _find(itemId);
      if (latestAfterUpload == null ||
          _pausedIds.contains(itemId) ||
          _cancelledIds.contains(itemId)) {
        return;
      }

      item = latestAfterUpload.copyWith(
        assetId: result.assetId,
        uploadedBytes: result.bytes,
        progress: 1.0,
        state: UploadQueueItemState.verifying,
      );
      _replace(item);
      await _persist();

      await _pollUntilTerminal(itemId: itemId, assetId: result.assetId, businessId: businessId);
    } on UploadCancelledException {
      // pause()/cancel() already set the target state.
    } catch (e) {
      final current = _find(itemId);
      if (current != null &&
          !_pausedIds.contains(itemId) &&
          !_cancelledIds.contains(itemId) &&
          canTransitionUploadState(current.state, UploadQueueItemState.failed)) {
        _replace(
          current.copyWith(
            state: UploadQueueItemState.failed,
            errorMessage: e.toString(),
          ),
        );
        await _persist();
      }
    } finally {
      _activeIds.remove(itemId);
    }
  }

  Future<void> _pollUntilTerminal({
    required String itemId,
    required String assetId,
    required String? businessId,
  }) async {
    for (var attempt = 0; attempt < maxPollAttempts; attempt++) {
      if (_cancelledIds.contains(itemId)) return;
      final poll = await _statusFetcher(assetId, businessId);
      final current = _find(itemId);
      if (current == null || current.state != UploadQueueItemState.verifying) return;

      if (poll != null) {
        if (poll.status == AssetListItemStatusEnum.ready) {
          _replace(current.copyWith(state: UploadQueueItemState.ready, progress: 1.0));
          await _scheduler.cancelUploadTask(itemId);
          // Storage hygiene: delete local temp copy after success + enforce cache cap.
          await _cacheManager.deleteAfterSuccess(current.localPath);
          await _cacheManager.enforceCap();
          await _persist();
          return;
        }
        if (poll.status == AssetListItemStatusEnum.rejected) {
          _replace(
            current.copyWith(
              state: UploadQueueItemState.rejected,
              rejectReason: poll.rejectReason ?? AssetRejectReason.unsupported,
            ),
          );
          await _scheduler.cancelUploadTask(itemId);
          await _persist();
          return;
        }
      }

      if (attempt < maxPollAttempts - 1) {
        final factor = 1 << (attempt.clamp(0, 3)); // 3s, 6s, 12s, 24s cap
        await Future<void>.delayed(
          Duration(milliseconds: pollBaseDelay.inMilliseconds * factor),
        );
      }
    }
    final current = _find(itemId);
    if (current != null && canTransitionUploadState(current.state, UploadQueueItemState.failed)) {
      _replace(
        current.copyWith(
          state: UploadQueueItemState.failed,
          errorMessage: 'verification_timeout',
        ),
      );
      await _persist();
    }
  }

  Future<Uint8List> _readLocalBytes(String path) async {
    final file = File(path);
    return file.readAsBytes();
  }

  void _onUploadProgress(UploadProgress p) {
    final idx = state.items.indexWhere((i) => i.uploadKey == p.uploadKey);
    if (idx < 0) return;
    final item = state.items[idx];
    if (item.state != UploadQueueItemState.uploading) return;
    final updated = item.copyWith(
      uploadedBytes: p.uploadedBytes,
      progress: p.fraction,
      assetId: p.assetId,
    );
    _replace(updated);
    final pct = (p.fraction * 100).round();
    unawaited(
      _scheduler.updateNotificationProgress(
        itemId: item.id,
        filename: item.filename,
        progressPct: pct,
      ),
    );
  }

  UploadQueueItem? _find(String id) {
    for (final i in state.items) {
      if (i.id == id) return i;
    }
    return null;
  }

  void _replace(UploadQueueItem updated) {
    final next = state.items.map((i) => i.id == updated.id ? updated : i).toList();
    state = state.copyWith(items: next);
  }
}
