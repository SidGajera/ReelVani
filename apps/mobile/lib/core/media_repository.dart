import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:uuid/uuid.dart';
import 'auth_controller.dart';
import 'upload_queue.dart';

/// Repository wrapping the generated EditorApi for creating a project from ready assets.
class MediaRepository {
  MediaRepository({required Dio dio}) : _editorApi = EditorApi(dio, standardSerializers);

  final EditorApi _editorApi;

  Future<ProjectResponse> createProjectFromClips({
    required String title,
    required List<UploadQueueItem> orderedReadyClips,
    required String? businessId,
  }) async {
    final videoClips = <VideoClipItem>[
      for (final clip in orderedReadyClips)
        VideoClipItem(
          (b) => b
            ..id = const Uuid().v4()
            ..sourceAssetId = clip.assetId!
            ..inMs = 0
            ..outMs = clip.durationMs > 0 ? clip.durationMs : 1000
            ..speed = 1.0
            ..sourceOrigin = clip.origin
            ..aiGenerated = false,
        ),
    ];

    final edl = EdlDocument(
      (b) => b
        ..schemaVersion = EdlDocumentSchemaVersionEnum.n1period0
        ..videoClips = ListBuilder<VideoClipItem>(videoClips),
    );
    final body = ProjectCreateBody(
      (b) => b
        ..title = title.trim()
        ..edl.replace(edl),
    );
    final res = await _editorApi.postCreateProjectV1ProjectsPost(
      projectCreateBody: body,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty create project response');
    return data;
  }
}

final Provider<MediaRepository> mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepository(dio: ref.watch(apiClientProvider).dio),
);
