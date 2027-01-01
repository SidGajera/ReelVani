import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:built_collection/built_collection.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'token_store.dart';

const _kUploadStatePrefix = 'rv_upload_state_v1_';

enum UploadStatus {
  idle,
  initializing,
  uploading,
  completing,
  completed,
  cancelled,
  failed,
}

class UploadProgress {
  const UploadProgress({
    required this.uploadKey,
    required this.status,
    required this.uploadedBytes,
    required this.totalBytes,
    required this.completedParts,
    required this.totalParts,
    this.assetId,
    this.errorMessage,
  });

  final String uploadKey;
  final UploadStatus status;
  final int uploadedBytes;
  final int totalBytes;
  final int completedParts;
  final int totalParts;
  final String? assetId;
  final String? errorMessage;

  double get fraction => totalBytes <= 0 ? 0.0 : (uploadedBytes / totalBytes).clamp(0.0, 1.0);
}

class StoredUploadPart {
  const StoredUploadPart({required this.partNumber, required this.url});
  final int partNumber;
  final String url;

  Map<String, dynamic> toJson() => {'part_number': partNumber, 'url': url};

  static StoredUploadPart fromJson(Map<String, dynamic> json) => StoredUploadPart(
        partNumber: (json['part_number'] as num).toInt(),
        url: json['url'] as String,
      );
}

class StoredCompletedPart {
  const StoredCompletedPart({required this.partNumber, required this.etag});
  final int partNumber;
  final String etag;

  Map<String, dynamic> toJson() => {'part_number': partNumber, 'etag': etag};

  static StoredCompletedPart fromJson(Map<String, dynamic> json) => StoredCompletedPart(
        partNumber: (json['part_number'] as num).toInt(),
        etag: json['etag'] as String,
      );
}

/// Persisted multipart upload checkpoint so a killed app or dropped network resumes
/// strictly from the last uncompleted part without re-uploading finished parts.
class UploadCheckpoint {
  const UploadCheckpoint({
    required this.uploadKey,
    required this.assetId,
    required this.uploadId,
    required this.storageKey,
    required this.partSizeBytes,
    required this.totalBytes,
    required this.parts,
    required this.completedParts,
  });

  final String uploadKey;
  final String assetId;
  final String uploadId;
  final String storageKey;
  final int partSizeBytes;
  final int totalBytes;
  final List<StoredUploadPart> parts;
  final List<StoredCompletedPart> completedParts;

  Map<String, dynamic> toJson() => {
        'upload_key': uploadKey,
        'asset_id': assetId,
        'upload_id': uploadId,
        'storage_key': storageKey,
        'part_size_bytes': partSizeBytes,
        'total_bytes': totalBytes,
        'parts': parts.map((p) => p.toJson()).toList(),
        'completed_parts': completedParts.map((p) => p.toJson()).toList(),
      };

  static UploadCheckpoint? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final partsRaw = (map['parts'] as List<dynamic>? ?? const []);
      final completedRaw = (map['completed_parts'] as List<dynamic>? ?? const []);
      return UploadCheckpoint(
        uploadKey: map['upload_key'] as String,
        assetId: map['asset_id'] as String,
        uploadId: map['upload_id'] as String,
        storageKey: map['storage_key'] as String,
        partSizeBytes: (map['part_size_bytes'] as num).toInt(),
        totalBytes: (map['total_bytes'] as num).toInt(),
        parts: partsRaw
            .map((e) => StoredUploadPart.fromJson(e as Map<String, dynamic>))
            .toList(),
        completedParts: completedRaw
            .map((e) => StoredCompletedPart.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      return null;
    }
  }
}

class UploadResult {
  const UploadResult({
    required this.assetId,
    required this.storageKey,
    required this.bytes,
    required this.sha256Hex,
    required this.verificationQueued,
  });

  final String assetId;
  final String storageKey;
  final int bytes;
  final String sha256Hex;
  final bool verificationQueued;
}

class UploadCancelledException implements Exception {
  const UploadCancelledException();
}

/// Shared resumable multipart upload service used by F2 (logo) and F3 (videos).
/// Uses generated AssetsApi (`POST /v1/assets/uploads` + `/complete`) and a bare Dio
/// for presigned PUT part URLs (never sends API Authorization header to object storage).
class UploadService {
  UploadService({
    required AssetsApi assetsApi,
    required SecureKeyValueStore stateStore,
    Dio? storageDio,
    this.maxPartRetries = 3,
    this.baseBackoff = const Duration(milliseconds: 200),
    this.defaultPartSizeBytes = 5 * 1024 * 1024,
  })  : _assetsApi = assetsApi,
        _stateStore = stateStore,
        _storageDio = storageDio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  final AssetsApi _assetsApi;
  final SecureKeyValueStore _stateStore;
  final Dio _storageDio;
  final int maxPartRetries;
  final Duration baseBackoff;
  final int defaultPartSizeBytes;

  final Map<String, CancelToken> _activeTokens = {};
  final StreamController<UploadProgress> _progressController =
      StreamController<UploadProgress>.broadcast();

  Stream<UploadProgress> get progressStream => _progressController.stream;

  void dispose() {
    for (final token in _activeTokens.values) {
      if (!token.isCancelled) token.cancel('disposed');
    }
    _activeTokens.clear();
    _progressController.close();
  }

  void cancel(String uploadKey) {
    final token = _activeTokens[uploadKey];
    if (token != null && !token.isCancelled) {
      token.cancel('user_cancelled');
    }
  }

  Future<void> clearCheckpoint(String uploadKey) =>
      _stateStore.delete('$_kUploadStatePrefix$uploadKey');

  Future<UploadCheckpoint?> loadCheckpoint(String uploadKey) async {
    final raw = await _stateStore.read('$_kUploadStatePrefix$uploadKey');
    return UploadCheckpoint.fromJsonString(raw);
  }

  Future<void> _saveCheckpoint(UploadCheckpoint cp) =>
      _stateStore.write('$_kUploadStatePrefix${cp.uploadKey}', jsonEncode(cp.toJson()));

  /// Uploads raw bytes (small logo or chunked video) with persistent resume across restarts.
  Future<UploadResult> uploadBytes({
    required String uploadKey,
    required Uint8List bytes,
    required String mime,
    required UploadCreateBodyKindEnum kind,
    String? businessId,
    int? partSizeBytes,
    int? durationMs,
    int? width,
    int? height,
  }) async {
    final totalBytes = bytes.length;
    final sha256Hex = sha256.convert(bytes).toString();
    final cancelToken = CancelToken();
    _activeTokens[uploadKey] = cancelToken;

    try {
      final loaded = await loadCheckpoint(uploadKey);
      late UploadCheckpoint cp;
      if (loaded != null && loaded.totalBytes == totalBytes) {
        cp = loaded;
      } else {
        _emit(
          UploadProgress(
            uploadKey: uploadKey,
            status: UploadStatus.initializing,
            uploadedBytes: 0,
            totalBytes: totalBytes,
            completedParts: 0,
            totalParts: 0,
          ),
        );
        final createBody = UploadCreateBody(
          (b) => b
            ..bytes = totalBytes
            ..mime = mime
            ..kind = kind
            ..sha256 = sha256Hex
            ..partSizeBytes = partSizeBytes ?? defaultPartSizeBytes
            ..durationMs = durationMs,
        );
        final res = await _assetsApi.postAssetUploadV1AssetsUploadsPost(
          uploadCreateBody: createBody,
          xBusinessId: businessId,
          cancelToken: cancelToken,
        );
        final created = res.data;
        if (created == null) {
          throw StateError('Upload session returned empty response.');
        }
        cp = UploadCheckpoint(
          uploadKey: uploadKey,
          assetId: created.assetId,
          uploadId: created.uploadId,
          storageKey: created.storageKey,
          partSizeBytes: created.partSizeBytes,
          totalBytes: totalBytes,
          parts: created.parts
              .map((p) => StoredUploadPart(partNumber: p.partNumber, url: p.url))
              .toList()
            ..sort((a, b) => a.partNumber.compareTo(b.partNumber)),
          completedParts: const [],
        );
        await _saveCheckpoint(cp);
      }

      final completedMap = <int, String>{
        for (final c in cp.completedParts) c.partNumber: c.etag,
      };
      final effectivePartSize =
          cp.partSizeBytes > 0 ? cp.partSizeBytes : (partSizeBytes ?? defaultPartSizeBytes);

      int calcUploadedBytes() {
        var sum = 0;
        for (final partNum in completedMap.keys) {
          final start = (partNum - 1) * effectivePartSize;
          final end = min(start + effectivePartSize, totalBytes);
          if (start < totalBytes) {
            sum += (end - start);
          }
        }
        return sum;
      }

      for (final part in cp.parts) {
        if (cancelToken.isCancelled) {
          throw const UploadCancelledException();
        }
        if (completedMap.containsKey(part.partNumber)) {
          continue;
        }
        final start = (part.partNumber - 1) * effectivePartSize;
        final end = min(start + effectivePartSize, totalBytes);
        final slice = Uint8List.sublistView(bytes, start, end);

        final etag = await _putPartWithRetry(
          url: part.url,
          slice: slice,
          mime: mime,
          cancelToken: cancelToken,
          onChunkProgress: (sent) {
            _emit(
              UploadProgress(
                uploadKey: uploadKey,
                status: UploadStatus.uploading,
                uploadedBytes: min(totalBytes, calcUploadedBytes() + sent),
                totalBytes: totalBytes,
                completedParts: completedMap.length,
                totalParts: cp.parts.length,
                assetId: cp.assetId,
              ),
            );
          },
        );

        completedMap[part.partNumber] = etag;
        cp = UploadCheckpoint(
          uploadKey: cp.uploadKey,
          assetId: cp.assetId,
          uploadId: cp.uploadId,
          storageKey: cp.storageKey,
          partSizeBytes: cp.partSizeBytes,
          totalBytes: cp.totalBytes,
          parts: cp.parts,
          completedParts: completedMap.entries
              .map((e) => StoredCompletedPart(partNumber: e.key, etag: e.value))
              .toList()
            ..sort((a, b) => a.partNumber.compareTo(b.partNumber)),
        );
        await _saveCheckpoint(cp);

        _emit(
          UploadProgress(
            uploadKey: uploadKey,
            status: UploadStatus.uploading,
            uploadedBytes: calcUploadedBytes(),
            totalBytes: totalBytes,
            completedParts: completedMap.length,
            totalParts: cp.parts.length,
            assetId: cp.assetId,
          ),
        );
      }

      if (cancelToken.isCancelled) {
        throw const UploadCancelledException();
      }

      _emit(
        UploadProgress(
          uploadKey: uploadKey,
          status: UploadStatus.completing,
          uploadedBytes: totalBytes,
          totalBytes: totalBytes,
          completedParts: completedMap.length,
          totalParts: cp.parts.length,
          assetId: cp.assetId,
        ),
      );

      final completeBody = UploadCompleteBody(
        (b) => b
          ..uploadId = cp.uploadId
          ..width = width
          ..height = height
          ..durationMs = durationMs
          ..parts = ListBuilder<CompletedPartInput>(
            cp.completedParts.map(
              (c) => CompletedPartInput(
                (pb) => pb
                  ..partNumber = c.partNumber
                  ..etag = c.etag,
              ),
            ),
          ),
      );
      final completeRes =
          await _assetsApi.postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost(
        assetId: cp.assetId,
        uploadCompleteBody: completeBody,
        xBusinessId: businessId,
        cancelToken: cancelToken,
      );
      final queued = completeRes.data?.verificationQueued ?? true;
      await clearCheckpoint(uploadKey);

      _emit(
        UploadProgress(
          uploadKey: uploadKey,
          status: UploadStatus.completed,
          uploadedBytes: totalBytes,
          totalBytes: totalBytes,
          completedParts: completedMap.length,
          totalParts: cp.parts.length,
          assetId: cp.assetId,
        ),
      );

      return UploadResult(
        assetId: cp.assetId,
        storageKey: cp.storageKey,
        bytes: totalBytes,
        sha256Hex: sha256Hex,
        verificationQueued: queued,
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || cancelToken.isCancelled) {
        _emit(
          UploadProgress(
            uploadKey: uploadKey,
            status: UploadStatus.cancelled,
            uploadedBytes: 0,
            totalBytes: totalBytes,
            completedParts: 0,
            totalParts: 0,
          ),
        );
        throw const UploadCancelledException();
      }
      _emit(
        UploadProgress(
          uploadKey: uploadKey,
          status: UploadStatus.failed,
          uploadedBytes: 0,
          totalBytes: totalBytes,
          completedParts: 0,
          totalParts: 0,
          errorMessage: e.message,
        ),
      );
      rethrow;
    } on UploadCancelledException {
      _emit(
        UploadProgress(
          uploadKey: uploadKey,
          status: UploadStatus.cancelled,
          uploadedBytes: 0,
          totalBytes: totalBytes,
          completedParts: 0,
          totalParts: 0,
        ),
      );
      rethrow;
    } finally {
      _activeTokens.remove(uploadKey);
    }
  }

  Future<String> _putPartWithRetry({
    required String url,
    required Uint8List slice,
    required String mime,
    required CancelToken cancelToken,
    required void Function(int sent) onChunkProgress,
  }) async {
    Object? lastError;
    for (var attempt = 0; attempt <= maxPartRetries; attempt++) {
      if (cancelToken.isCancelled) {
        throw const UploadCancelledException();
      }
      try {
        final resp = await _storageDio.put<Object>(
          url,
          data: Stream<List<int>>.fromIterable([slice]),
          cancelToken: cancelToken,
          options: Options(
            headers: {
              Headers.contentTypeHeader: mime,
              Headers.contentLengthHeader: slice.length,
            },
          ),
          onSendProgress: (sent, _) => onChunkProgress(sent),
        );
        final status = resp.statusCode ?? 0;
        if (status >= 200 && status < 300) {
          final etag = resp.headers.value('etag') ??
              resp.headers.value('ETag') ??
              '"part-${sha256.convert(slice).toString().substring(0, 12)}"';
          return etag;
        }
        lastError = StateError('Storage PUT returned status $status');
      } on DioException catch (e) {
        if (CancelToken.isCancel(e) || cancelToken.isCancelled) {
          throw const UploadCancelledException();
        }
        lastError = e;
        final status = e.response?.statusCode;
        // Do not retry 4xx errors other than 408/429.
        if (status != null && status >= 400 && status < 500 && status != 408 && status != 429) {
          rethrow;
        }
      }
      if (attempt < maxPartRetries) {
        final waitMs = baseBackoff.inMilliseconds * (1 << attempt);
        await Future<void>.delayed(Duration(milliseconds: waitMs));
      }
    }
    throw lastError ?? StateError('Part upload failed after retries.');
  }

  void _emit(UploadProgress progress) {
    if (!_progressController.isClosed) {
      _progressController.add(progress);
    }
  }
}
