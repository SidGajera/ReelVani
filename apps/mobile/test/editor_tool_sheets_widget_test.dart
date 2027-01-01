import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/editor_controller.dart';
import 'package:reelvani_mobile/core/editor_repository.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/features/editor/policy_and_export_sheets.dart';
import 'package:reelvani_mobile/features/editor/tool_sheets.dart';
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

class _StubRepo extends EditorRepository {
  _StubRepo() : super(dio: Dio());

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
        ..result = PolicyCheckResponseResultEnum.block
        ..blocksExport = true
        ..checkedAt = DateTime.utc(2027, 1, 1)
        ..findings = ListBuilder<PolicyFindingResponse>([
          PolicyFindingResponse(
            (fb) => fb
              ..category = PolicyFindingResponseCategoryEnum.riskyClaim
              ..code = 'risky'
              ..severity = PolicyFindingResponseSeverityEnum.block
              ..title = 'Hook claim risk'
              ..message = 'Avoid guaranteed health claim.'
              ..suggestion = 'Lead with freshness instead.',
          ),
        ]),
    );
  }
}

EdlDocument _twoClipEdl() => EdlDocument(
      (b) => b
        ..videoClips = ListBuilder<VideoClipItem>([
          VideoClipItem(
            (c) => c
              ..id = 'c1'
              ..sourceAssetId = 'a1'
              ..inMs = 0
              ..outMs = 5000,
          ),
          VideoClipItem(
            (c) => c
              ..id = 'c2'
              ..sourceAssetId = 'a2'
              ..inMs = 0
              ..outMs = 4000,
          ),
        ])
        ..captions.replace(
          CaptionTrack(
            (ct) => ct
              ..language = CaptionTrackLanguageEnum.en
              ..words = ListBuilder<CaptionWord>([
                CaptionWord(
                  (w) => w
                    ..text = 'Hello'
                    ..startMs = 0
                    ..endMs = 400,
                ),
              ]),
          ),
        )
        ..audio.replace(AudioTrack()),
    );

(Widget, EditorController) _mountSheet(
  Widget child, {
  String planCode = 'free',
}) {
  final mem = _MemStore();
  final ctrl = EditorController(
    projectId: 'p1',
    repo: _StubRepo(),
    tokenStore: TokenStore(mem),
    draftStore: mem,
    autosaveDelay: const Duration(hours: 1),
  );
  ctrl.state = EditorState(projectId: 'p1', edl: _twoClipEdl(), planCode: planCode);
  final widget = ProviderScope(
    overrides: [
      editorControllerProvider('p1').overrideWith((_) => ctrl),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: child),
    ),
  );
  return (widget, ctrl);
}

void main() {
  testWidgets('1. TrimDeadAirSheet applies trim, toggles Before/After, and resets', (tester) async {
    final (w, ctrl) = _mountSheet(const TrimDeadAirSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.trimDeadAir);
    await tester.pumpWidget(w);

    await tester.enterText(find.byKey(const Key('field_trim_start')), '400');
    await tester.tap(find.byKey(const Key('btn_apply_trim')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.inMs, 400);

    await tester.tap(find.byKey(const Key('btn_tool_before_after')));
    await tester.pump();
    expect(ctrl.state.showBeforePreview, isTrue);

    await tester.tap(find.byKey(const Key('btn_tool_reset')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.inMs, 0);
  });

  testWidgets('2. JumpCutSheet splits clip and resets cleanly', (tester) async {
    final (w, ctrl) = _mountSheet(const JumpCutSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.jumpCut);
    ctrl.scrubTo(2000);
    await tester.pumpWidget(w);

    await tester.tap(find.byKey(const Key('btn_apply_jump_cut')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.length, 3);

    await tester.tap(find.byKey(const Key('btn_tool_reset')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.length, 2);
  });

  testWidgets('3. PunchInSheet applies crop zoom keyframe and resets', (tester) async {
    final (w, ctrl) = _mountSheet(const PunchInSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.punchIn);
    await tester.pumpWidget(w);

    await tester.tap(find.byKey(const Key('btn_apply_punch_in')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.cropKeyframes?.isNotEmpty, isTrue);

    await tester.tap(find.byKey(const Key('btn_tool_reset')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.cropKeyframes?.isEmpty ?? true, isTrue);
  });

  testWidgets('4. SwapClipSheet swaps first two clips and resets', (tester) async {
    final (w, ctrl) = _mountSheet(const SwapClipSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.swapClip);
    await tester.pumpWidget(w);

    await tester.tap(find.byKey(const Key('btn_apply_swap_clip')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.id, 'c2');

    await tester.tap(find.byKey(const Key('btn_tool_reset')));
    await tester.pump();
    expect(ctrl.state.edl.videoClips?.first.id, 'c1');
  });

  testWidgets('5. VoiceoverSheet shows record rationale, TTS confirmation, and Face Lock warning',
      (tester) async {
    final (w, ctrl) = _mountSheet(const VoiceoverSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.voiceover);
    await tester.pumpWidget(w);

    await tester.tap(find.text('Record voice'));
    await tester.pump();
    expect(find.textContaining('Microphone permission'), findsOneWidget);

    await tester.tap(find.text('TTS voice'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_voiceover')));
    await tester.pump();
    expect(find.text('Zero-AI Face Lock warning'), findsOneWidget);
  });

  testWidgets('6. CaptionsSheet edits text, switches Kesar gold style, and toggles SRT',
      (tester) async {
    final (w, ctrl) = _mountSheet(const CaptionsSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.captions);
    await tester.pumpWidget(w);

    await tester.tap(find.text('Kesar gold'));
    await tester.enterText(find.byKey(const Key('field_caption_text')), 'Fresh pure oil');
    await tester.tap(find.byKey(const Key('switch_export_srt')));
    await tester.tap(find.byKey(const Key('btn_apply_captions')));
    await tester.pump();

    expect(ctrl.state.edl.captions?.stylePreset, CaptionTrackStylePresetEnum.kesar);
    expect(ctrl.state.captionPlainText, 'Fresh pure oil');
    expect(ctrl.state.exportSrt, isFalse);
  });

  testWidgets('7. AudioEqSheet shows Clear voice, Loud shop, Soft music and -14.0 LUFS target',
      (tester) async {
    final (w, ctrl) = _mountSheet(const AudioEqSheet(projectId: 'p1'));
    ctrl.openTool(EditorToolKind.audioEq);
    await tester.pumpWidget(w);

    expect(find.text('Clear voice'), findsOneWidget);
    expect(find.text('Loud shop'), findsOneWidget);
    expect(find.text('Soft music'), findsOneWidget);
    expect(find.textContaining('-14.0 LUFS'), findsOneWidget);

    await tester.tap(find.text('Loud shop'));
    await tester.tap(find.byKey(const Key('btn_apply_eq')));
    await tester.pump();
    expect(ctrl.state.edl.audio?.eqPreset, AudioTrackEqPresetEnum.warm);
  });

  testWidgets('PolicyShieldSheet displays block finding + fix suggestion without auto-editing text',
      (tester) async {
    final (w, ctrl) = _mountSheet(const PolicyShieldSheet(projectId: 'p1'));
    await tester.pumpWidget(w);

    await tester.tap(find.byKey(const Key('btn_run_policy_check')));
    await tester.pumpAndSettle();

    expect(find.text('Blocked before export'), findsOneWidget);
    expect(find.textContaining('Lead with freshness instead.'), findsOneWidget);
    expect(ctrl.state.captionPlainText, 'Hello');
  });

  testWidgets('ExportQualitySheet is plan-aware (Free watermark vs Studio watermark-free)',
      (tester) async {
    final (freeW, freeCtrl) = _mountSheet(
      const ExportQualitySheet(projectId: 'p1'),
      planCode: 'free',
    );
    await tester.pumpWidget(freeW);
    expect(find.textContaining('ReelVani mark'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_save_export_quality')));
    await tester.pump();
    expect(freeCtrl.state.edl.output?.watermarkFree, isFalse);

    final (studioW, studioCtrl) = _mountSheet(
      const ExportQualitySheet(key: ValueKey('studio_export'), projectId: 'p1'),
      planCode: 'studio',
    );
    await tester.pumpWidget(SizedBox(key: const ValueKey('studio_scope'), child: studioW));
    expect(find.textContaining('watermark-free'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_save_export_quality')));
    await tester.pump();
    expect(studioCtrl.state.edl.output?.watermarkFree, isTrue);
  });
}
