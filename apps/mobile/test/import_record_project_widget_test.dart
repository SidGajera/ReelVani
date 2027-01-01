import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/media_repository.dart';
import 'package:reelvani_mobile/core/media_services.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_queue.dart';
import 'package:reelvani_mobile/core/upload_service.dart';
import 'package:reelvani_mobile/features/media/create_project_screen.dart';
import 'package:reelvani_mobile/features/media/import_videos_screen.dart';
import 'package:reelvani_mobile/features/media/record_video_screen.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FakeGalleryPicker implements GalleryVideoPicker {
  @override
  Future<List<PickedVideoClip>> pickVideos() async => const [
        PickedVideoClip(
          localPath: '/tmp/good.mp4',
          filename: 'good_clip.mp4',
          mime: 'video/mp4',
          bytesSize: 5 * 1024 * 1024,
          durationMs: 12000,
        ),
        PickedVideoClip(
          localPath: '/tmp/photo.jpg',
          filename: 'not_video.jpg',
          mime: 'image/jpeg',
          bytesSize: 500 * 1024,
          durationMs: 0,
        ),
      ];
}

class _FakeCameraService implements CameraRecorderService {
  bool granted = false;

  @override
  Future<CameraPermissionStatus> checkPermissions() async =>
      CameraPermissionStatus(cameraGranted: granted, microphoneGranted: granted);

  @override
  Future<CameraPermissionStatus> requestPermissions() async {
    granted = true;
    return const CameraPermissionStatus(cameraGranted: true, microphoneGranted: true);
  }

  @override
  Future<PickedVideoClip?> recordClip({
    required int countdownSeconds,
    required bool frontCamera,
    required FlashModeOption flashMode,
  }) async =>
      null;
}

class _FakeMediaRepo extends MediaRepository {
  _FakeMediaRepo() : super(dio: Dio());

  String? lastTitle;
  List<String> lastAssetIds = const [];

  @override
  Future<ProjectResponse> createProjectFromClips({
    required String title,
    required List<UploadQueueItem> orderedReadyClips,
    required String? businessId,
  }) async {
    lastTitle = title;
    lastAssetIds = orderedReadyClips.map((e) => e.assetId!).toList();
    return ProjectResponse(
      (b) => b
        ..projectId = 'proj-42'
        ..businessId = businessId ?? 'biz-1'
        ..title = title
        ..status = 'draft'
        ..edlVersion = 1
        ..edl.replace(EdlDocument()),
    );
  }
}

void main() {
  testWidgets('ImportVideosScreen shows duration/size and rejects non-video on device',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          galleryVideoPickerProvider.overrideWithValue(_FakeGalleryPicker()),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: ImportVideosScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_pick_gallery_videos')));
    await tester.pump();

    expect(find.text('good_clip.mp4'), findsOneWidget);
    expect(find.textContaining('0:12'), findsOneWidget);
    expect(find.textContaining('5.0 MB'), findsOneWidget);
    expect(find.text('not_video.jpg'), findsOneWidget);
    expect(find.text('Not a video file.'), findsOneWidget);
  });

  testWidgets('RecordVideoScreen shows permission rationale then portrait controls',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final cam = _FakeCameraService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraRecorderServiceProvider.overrideWithValue(cam),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: RecordVideoScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Camera and microphone needed'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_grant_camera_permission')));
    await tester.pump();

    expect(find.text('9:16 Safe zone'), findsOneWidget);
    expect(find.byKey(const Key('btn_record_timer')), findsOneWidget);
    expect(find.byKey(const Key('btn_record_flip')), findsOneWidget);
    expect(find.byKey(const Key('btn_record_flash')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('btn_record_timer')));
    await tester.tap(find.byKey(const Key('btn_record_timer')));
    await tester.pump();
    expect(find.textContaining('3s'), findsOneWidget);
  });

  testWidgets('CreateProjectScreen reorders ready clips and creates project via EditorApi',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _FakeMediaRepo();
    final uploadSvc = UploadService(
      assetsApi: AssetsApi(Dio(), standardSerializers),
      stateStore: mem,
    );
    final queueCtrl = UploadQueueController(
      uploadService: uploadSvc,
      stateStore: mem,
      tokenStore: tokenStore,
      scheduler: const NoopBackgroundUploadScheduler(),
      networkPolicy: const AlwaysWifiNetworkPolicy(),
      cacheManager: LocalCacheManager(store: const IoLocalCacheStore('')),
      statusFetcher: (_, __) async => null,
    );
    queueCtrl.state = const UploadQueueState(
      isHydrated: true,
      items: [
        UploadQueueItem(
          id: 'i1',
          uploadKey: 'k1',
          filename: 'clip_one.mp4',
          localPath: '/1.mp4',
          mime: 'video/mp4',
          totalBytes: 2048,
          durationMs: 5000,
          origin: VideoClipItemSourceOriginEnum.imported,
          assetId: 'asset-one',
          state: UploadQueueItemState.ready,
          progress: 1.0,
        ),
        UploadQueueItem(
          id: 'i2',
          uploadKey: 'k2',
          filename: 'clip_two.mp4',
          localPath: '/2.mp4',
          mime: 'video/mp4',
          totalBytes: 4096,
          durationMs: 7000,
          origin: VideoClipItemSourceOriginEnum.recorded,
          assetId: 'asset-two',
          state: UploadQueueItemState.ready,
          progress: 1.0,
        ),
      ],
    );

    String? openedProjectId;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStoreProvider.overrideWithValue(tokenStore),
          mediaRepositoryProvider.overrideWithValue(repo),
          uploadQueueProvider.overrideWith((_) => queueCtrl),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: CreateProjectScreen(
            onProjectCreated: (id) => openedProjectId = id,
          ),
        ),
      ),
    );
    await tester.pump();

    // Move second clip to top.
    await tester.tap(find.byKey(const Key('btn_move_up_1')));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('field_project_name')), 'Festival Reel');
    await tester.ensureVisible(find.byKey(const Key('btn_open_editor')));
    await tester.tap(find.byKey(const Key('btn_open_editor')));
    await tester.pumpAndSettle();

    expect(repo.lastTitle, 'Festival Reel');
    expect(repo.lastAssetIds, ['asset-two', 'asset-one']);
    expect(openedProjectId, 'proj-42');

    uploadSvc.dispose();
  });
}
