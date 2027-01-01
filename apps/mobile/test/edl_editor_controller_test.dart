import 'dart:convert';
import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/editor_controller.dart';
import 'package:reelvani_mobile/core/editor_repository.dart';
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

EdlDocument _sampleEdl() {
  return EdlDocument(
    (b) => b
      ..videoClips = ListBuilder<VideoClipItem>([
        VideoClipItem(
          (cb) => cb
            ..id = 'c1'
            ..sourceAssetId = 'a1'
            ..inMs = 0
            ..outMs = 5000
            ..sourceOrigin = VideoClipItemSourceOriginEnum.imported,
        ),
        VideoClipItem(
          (cb) => cb
            ..id = 'c2'
            ..sourceAssetId = 'a2'
            ..inMs = 0
            ..outMs = 4000
            ..sourceOrigin = VideoClipItemSourceOriginEnum.recorded,
        ),
      ])
      ..captions.replace(
        CaptionTrack(
          (ct) => ct
            ..language = CaptionTrackLanguageEnum.gu
            ..stylePreset = CaptionTrackStylePresetEnum.kesar
            ..words = ListBuilder<CaptionWord>([
              CaptionWord(
                (w) => w
                  ..text = 'Pure'
                  ..startMs = 0
                  ..endMs = 400,
              ),
            ]),
        ),
      )
      ..audio.replace(AudioTrack()),
  );
}

class _FakeEditorRepo extends EditorRepository {
  _FakeEditorRepo({this.conflictStatus}) : super(dio: Dio());

  int? conflictStatus;
  String? lastIfMatch;
  int? lastExpectedVersion;
  EdlDocument serverEdl = _sampleEdl();
  int serverVersion = 1;
  String serverEtag = '"v1"';

  @override
  Future<EdlSyncResult> getEdl({required String projectId, String? businessId}) async {
    return EdlSyncResult(
      projectId: projectId,
      edl: serverEdl,
      edlVersion: serverVersion,
      etag: serverEtag,
    );
  }

  @override
  Future<EdlSyncResult> putEdl({
    required String projectId,
    required EdlDocument edl,
    required int expectedEdlVersion,
    String? ifMatchEtag,
    String? businessId,
  }) async {
    lastExpectedVersion = expectedEdlVersion;
    lastIfMatch = ifMatchEtag;
    if (conflictStatus == 409 || conflictStatus == 412) {
      throw EdlConflictException(
        statusCode: conflictStatus!,
        serverEtag: '"v2"',
        message: 'Version conflict',
      );
    }
    serverEdl = edl;
    serverVersion = expectedEdlVersion + 1;
    serverEtag = '"v$serverVersion"';
    return EdlSyncResult(
      projectId: projectId,
      edl: serverEdl,
      edlVersion: serverVersion,
      etag: serverEtag,
    );
  }

  @override
  Future<List<SuggestionItem>> getSuggestions({
    required String projectId,
    String? businessId,
  }) async =>
      const [];

  @override
  Future<PolicyCheckResponse?> getLatestPolicyCheck({
    required String projectId,
    String? businessId,
  }) async =>
      null;

  @override
  Future<PolicyCheckResponse> runPolicyCheck({
    required String projectId,
    String? transcriptText,
    String? musicLicenceId,
    String? businessId,
  }) async {
    return PolicyCheckResponse(
      (b) => b
        ..id = 'pol-1'
        ..projectId = projectId
        ..result = PolicyCheckResponseResultEnum.warn
        ..blocksExport = false
        ..checkedAt = DateTime.utc(2027, 1, 1)
        ..findings = ListBuilder<PolicyFindingResponse>([
          PolicyFindingResponse(
            (fb) => fb
              ..category = PolicyFindingResponseCategoryEnum.riskyClaim
              ..code = 'unverified_claim'
              ..severity = PolicyFindingResponseSeverityEnum.warn
              ..title = 'Verify claim'
              ..message = 'Avoid guaranteed claims without proof.'
              ..suggestion = 'Say "freshly pressed daily".',
          ),
        ]),
    );
  }
}

void main() {
  test('EDL round-trip preserves clips, captions, and audio tracks', () {
    final original = _sampleEdl();
    final jsonStr = jsonEncode(edlToJsonMap(original));
    final decoded = edlFromJsonMap(jsonDecode(jsonStr) as Map<String, dynamic>);

    expect(decoded.videoClips?.length, 2);
    expect(decoded.videoClips?.first.sourceAssetId, 'a1');
    expect(decoded.captions?.stylePreset, CaptionTrackStylePresetEnum.kesar);
    expect(decoded.captions?.words?.first.text, 'Pure');
    expect(decoded.audio?.eqPreset, AudioTrackEqPresetEnum.voiceClarity);
  });

  test('Undo and redo stack works and clears redo on new edit branch', () async {
    final mem = _MemStore();
    final repo = _FakeEditorRepo();
    final ctrl = EditorController(
      projectId: 'p1',
      repo: repo,
      tokenStore: TokenStore(mem),
      draftStore: mem,
      autosaveDelay: const Duration(hours: 1),
    );
    await ctrl.load();

    expect(ctrl.state.canUndo, isFalse);
    ctrl.trimDeadAir(trimStartMs: 500, trimEndMs: 3500);
    expect(ctrl.state.edl.videoClips?.first.inMs, 500);
    expect(ctrl.state.canUndo, isTrue);

    ctrl.undo();
    expect(ctrl.state.edl.videoClips?.first.inMs, 0);
    expect(ctrl.state.canRedo, isTrue);

    ctrl.redo();
    expect(ctrl.state.edl.videoClips?.first.inMs, 500);

    ctrl.undo();
    ctrl.swapClips(0, 1);
    expect(ctrl.state.canRedo, isFalse);
    expect(ctrl.state.edl.videoClips?.first.id, 'c2');
    ctrl.dispose();
  });

  test('409 and 412 conflict keep local edits and never silently overwrite', () async {
    for (final status in [409, 412]) {
      final mem = _MemStore();
      final repo = _FakeEditorRepo(conflictStatus: status);
      final ctrl = EditorController(
        projectId: 'p1',
        repo: repo,
        tokenStore: TokenStore(mem),
        draftStore: mem,
        autosaveDelay: const Duration(hours: 1),
      );
      await ctrl.load();

      ctrl.trimDeadAir(trimStartMs: 300, trimEndMs: 3000);
      final ok = await ctrl.saveNow();

      expect(ok, isFalse);
      expect(repo.lastExpectedVersion, 1);
      expect(repo.lastIfMatch, '"v1"');
      expect(ctrl.state.saveState, EditorSaveState.conflict);
      // Local edit preserved!
      expect(ctrl.state.edl.videoClips?.first.inMs, 300);
      ctrl.dispose();
    }
  });

  test('Crash recovery draft restores unsaved edits after simulated restart', () async {
    final mem = _MemStore();
    final repo = _FakeEditorRepo();

    final ctrl1 = EditorController(
      projectId: 'p1',
      repo: repo,
      tokenStore: TokenStore(mem),
      draftStore: mem,
      autosaveDelay: const Duration(hours: 1),
    );
    await ctrl1.load();
    ctrl1.updateCaptions(
      language: CaptionTrackLanguageEnum.en,
      stylePreset: CaptionTrackStylePresetEnum.kesar,
      editedText: 'Recovered caption',
      exportSrt: true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    ctrl1.dispose();

    // New controller simulates restart after crash.
    final ctrl2 = EditorController(
      projectId: 'p1',
      repo: repo,
      tokenStore: TokenStore(mem),
      draftStore: mem,
      autosaveDelay: const Duration(hours: 1),
    );
    await ctrl2.load();
    expect(ctrl2.state.hasCrashRecovery, isTrue);

    await ctrl2.recoverCrashDraft();
    expect(ctrl2.state.hasCrashRecovery, isFalse);
    expect(ctrl2.state.captionPlainText, 'Recovered caption');
    ctrl2.dispose();
  });

  test('Policy Shield reports findings without auto-changing caption text', () async {
    final mem = _MemStore();
    final repo = _FakeEditorRepo();
    final ctrl = EditorController(
      projectId: 'p1',
      repo: repo,
      tokenStore: TokenStore(mem),
      draftStore: mem,
      autosaveDelay: const Duration(hours: 1),
    );
    await ctrl.load();
    ctrl.updateCaptions(
      language: CaptionTrackLanguageEnum.en,
      stylePreset: CaptionTrackStylePresetEnum.cleanBottom,
      editedText: '100% guaranteed cure',
      exportSrt: true,
    );

    final res = await ctrl.runPolicyShield();
    expect(res?.result, PolicyCheckResponseResultEnum.warn);
    expect(ctrl.state.captionPlainText, '100% guaranteed cure');
    ctrl.dispose();
  });
}
