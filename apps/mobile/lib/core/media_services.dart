import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:reelvani_api/reelvani_api.dart';

enum AssetRejectReason {
  notAVideo,
  tooLong,
  tooLarge,
  corrupted,
  unsupported,
}

AssetRejectReason parseRejectReason(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'not_a_video':
    case 'not_video':
    case 'invalid_mime':
      return AssetRejectReason.notAVideo;
    case 'too_long':
    case 'duration_exceeded':
      return AssetRejectReason.tooLong;
    case 'too_large':
    case 'size_exceeded':
      return AssetRejectReason.tooLarge;
    case 'corrupted':
    case 'bad_file':
      return AssetRejectReason.corrupted;
    case 'unsupported':
    case 'unsupported_codec':
    default:
      return AssetRejectReason.unsupported;
  }
}

class PickedVideoClip {
  const PickedVideoClip({
    required this.localPath,
    required this.filename,
    required this.mime,
    required this.bytesSize,
    required this.durationMs,
    this.width,
    this.height,
    this.origin = VideoClipItemSourceOriginEnum.imported,
    this.previewBytes,
  });

  final String localPath;
  final String filename;
  final String mime;
  final int bytesSize;
  final int durationMs;
  final int? width;
  final int? height;
  final VideoClipItemSourceOriginEnum origin;

  /// Optional in-memory bytes used by unit tests; on device files are read from [localPath].
  final Uint8List? previewBytes;
}

class VideoValidationLimits {
  const VideoValidationLimits({
    this.maxBytes = 500 * 1024 * 1024, // 500 MB default
    this.maxDurationMs = 180 * 1000, // 3 minutes default
    this.allowedMimeTypes = const {
      'video/mp4',
      'video/quicktime',
      'video/webm',
      'video/3gpp',
    },
  });

  final int maxBytes;
  final int maxDurationMs;
  final Set<String> allowedMimeTypes;
}

/// Device-side pre-flight check (server always verifies again by magic bytes + ffprobe).
/// Pilot rule: NO device compression before upload.
AssetRejectReason? validateVideoClip(
  PickedVideoClip clip, {
  VideoValidationLimits limits = const VideoValidationLimits(),
}) {
  final mime = clip.mime.trim().toLowerCase();
  if (!mime.startsWith('video/')) {
    return AssetRejectReason.notAVideo;
  }
  if (!limits.allowedMimeTypes.contains(mime)) {
    return AssetRejectReason.unsupported;
  }
  if (clip.bytesSize <= 0) {
    return AssetRejectReason.corrupted;
  }
  if (clip.bytesSize > limits.maxBytes) {
    return AssetRejectReason.tooLarge;
  }
  if (clip.durationMs <= 0) {
    return AssetRejectReason.corrupted;
  }
  if (clip.durationMs > limits.maxDurationMs) {
    return AssetRejectReason.tooLong;
  }
  return null;
}

String formatDurationMs(int ms) {
  final totalSec = (ms / 1000).round().clamp(0, 86400);
  final min = totalSec ~/ 60;
  final sec = totalSec % 60;
  return '$min:${sec.toString().padLeft(2, '0')}';
}

String formatFileSizeBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Gallery multi-video picker abstraction (no device compression in pilot).
abstract interface class GalleryVideoPicker {
  Future<List<PickedVideoClip>> pickVideos();
}

class UnconfiguredGalleryVideoPicker implements GalleryVideoPicker {
  const UnconfiguredGalleryVideoPicker();

  @override
  Future<List<PickedVideoClip>> pickVideos() async => const [];
}

enum FlashModeOption { off, on, auto }

class CameraPermissionStatus {
  const CameraPermissionStatus({
    required this.cameraGranted,
    required this.microphoneGranted,
  });

  final bool cameraGranted;
  final bool microphoneGranted;

  bool get allGranted => cameraGranted && microphoneGranted;
}

/// In-app portrait camera recorder abstraction with permission rationale support.
abstract interface class CameraRecorderService {
  Future<CameraPermissionStatus> checkPermissions();
  Future<CameraPermissionStatus> requestPermissions();
  Future<PickedVideoClip?> recordClip({
    required int countdownSeconds,
    required bool frontCamera,
    required FlashModeOption flashMode,
  });
}

class UnconfiguredCameraRecorderService implements CameraRecorderService {
  const UnconfiguredCameraRecorderService();

  @override
  Future<CameraPermissionStatus> checkPermissions() async =>
      const CameraPermissionStatus(cameraGranted: false, microphoneGranted: false);

  @override
  Future<CameraPermissionStatus> requestPermissions() async =>
      const CameraPermissionStatus(cameraGranted: false, microphoneGranted: false);

  @override
  Future<PickedVideoClip?> recordClip({
    required int countdownSeconds,
    required bool frontCamera,
    required FlashModeOption flashMode,
  }) async =>
      null;
}

/// Abstraction for WorkManager / Android foreground service keeping large uploads alive
/// across app kills with a persistent notification.
abstract interface class BackgroundUploadScheduler {
  Future<void> scheduleUpload({
    required String itemId,
    required String filename,
    required bool wifiOnly,
    required bool largeFile,
  });

  Future<void> updateNotificationProgress({
    required String itemId,
    required String filename,
    required int progressPct,
  });

  Future<void> cancelUploadTask(String itemId);
}

class NoopBackgroundUploadScheduler implements BackgroundUploadScheduler {
  const NoopBackgroundUploadScheduler();

  @override
  Future<void> scheduleUpload({
    required String itemId,
    required String filename,
    required bool wifiOnly,
    required bool largeFile,
  }) async {}

  @override
  Future<void> updateNotificationProgress({
    required String itemId,
    required String filename,
    required int progressPct,
  }) async {}

  @override
  Future<void> cancelUploadTask(String itemId) async {}
}

/// Abstraction for checking Wi-Fi status (used by the Wi-Fi only queue toggle).
abstract interface class NetworkPolicy {
  Future<bool> isOnWifi();
}

class AlwaysWifiNetworkPolicy implements NetworkPolicy {
  const AlwaysWifiNetworkPolicy();

  @override
  Future<bool> isOnWifi() async => true;
}

class CachedFileEntry {
  const CachedFileEntry({
    required this.path,
    required this.bytes,
    required this.modifiedAt,
  });

  final String path;
  final int bytes;
  final DateTime modifiedAt;
}

/// Storage hygiene abstraction: deletes temp copies after upload success and caps cache size.
abstract interface class LocalCacheStore {
  Future<void> deleteFile(String path);
  Future<List<CachedFileEntry>> listCacheFiles();
}

class IoLocalCacheStore implements LocalCacheStore {
  const IoLocalCacheStore(this.cacheDirPath);

  final String cacheDirPath;

  @override
  Future<void> deleteFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  @override
  Future<List<CachedFileEntry>> listCacheFiles() async {
    try {
      final dir = Directory(cacheDirPath);
      if (!await dir.exists()) return const [];
      final entries = <CachedFileEntry>[];
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File) {
          final stat = await entity.stat();
          entries.add(
            CachedFileEntry(
              path: entity.path,
              bytes: stat.size,
              modifiedAt: stat.modified,
            ),
          );
        }
      }
      return entries;
    } catch (_) {
      return const [];
    }
  }
}

class LocalCacheManager {
  LocalCacheManager({
    required this.store,
    this.maxCacheBytes = 500 * 1024 * 1024, // 500 MB local temp cap
  });

  final LocalCacheStore store;
  final int maxCacheBytes;

  Future<void> deleteAfterSuccess(String localPath) => store.deleteFile(localPath);

  /// Evicts oldest files first until total cached bytes <= [maxCacheBytes].
  Future<int> enforceCap() async {
    final files = List<CachedFileEntry>.from(await store.listCacheFiles())
      ..sort((a, b) => a.modifiedAt.compareTo(b.modifiedAt));
    var total = files.fold<int>(0, (sum, f) => sum + f.bytes);
    var deleted = 0;
    for (final f in files) {
      if (total <= maxCacheBytes) break;
      await store.deleteFile(f.path);
      total -= f.bytes;
      deleted++;
    }
    return deleted;
  }
}
