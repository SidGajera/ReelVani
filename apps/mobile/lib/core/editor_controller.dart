import 'dart:async';
import 'dart:convert';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/serializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:uuid/uuid.dart';
import 'auth_controller.dart';
import 'editor_repository.dart';
import 'onboarding_controller.dart';
import 'token_store.dart';

const _kEdlDraftPrefix = 'rv_edl_crash_draft_v1_';

enum EditorToolKind {
  trimDeadAir,
  jumpCut,
  punchIn,
  swapClip,
  voiceover,
  captions,
  audioEq,
}

enum EditorSaveState {
  idle,
  saving,
  saved,
  conflict,
  error,
}

/// Helper for EDL JSON round-trip using generated built_value serializers.
Map<String, dynamic> edlToJsonMap(EdlDocument edl) {
  final raw = standardSerializers.serialize(edl, specifiedType: const FullType(EdlDocument));
  return Map<String, dynamic>.from(raw! as Map);
}

EdlDocument edlFromJsonMap(Map<String, dynamic> map) {
  return standardSerializers.deserialize(
    map,
    specifiedType: const FullType(EdlDocument),
  )! as EdlDocument;
}

class EditorState {
  EditorState({
    required this.projectId,
    EdlDocument? edl,
    this.edlVersion = 1,
    this.etag,
    this.isLoading = false,
    this.isAnalyzing = false,
    this.isCheckingPolicy = false,
    this.saveState = EditorSaveState.idle,
    this.saveError,
    this.hasCrashRecovery = false,
    this.undoStack = const [],
    this.redoStack = const [],
    this.suggestions = const [],
    this.dismissedSuggestionIds = const {},
    this.policyCheck,
    this.playheadMs = 0,
    this.isPlaying = false,
    this.showBeforePreview = false,
    this.exportSrt = true,
    this.loudnessTargetLufs = -14.0,
    this.planCode = 'free',
    this.activeTool,
    this.toolEntrySnapshot,
    this.faceLockWarning,
    this.lastSavedAt,
  }) : edl = edl ?? EdlDocument();

  final String projectId;
  final EdlDocument edl;
  final int edlVersion;
  final String? etag;
  final bool isLoading;
  final bool isAnalyzing;
  final bool isCheckingPolicy;
  final EditorSaveState saveState;
  final String? saveError;
  final bool hasCrashRecovery;
  final List<EdlDocument> undoStack;
  final List<EdlDocument> redoStack;
  final List<SuggestionItem> suggestions;
  final Set<String> dismissedSuggestionIds;
  final PolicyCheckResponse? policyCheck;
  final int playheadMs;
  final bool isPlaying;
  final bool showBeforePreview;
  final bool exportSrt;
  final double loudnessTargetLufs;
  final String planCode;
  final EditorToolKind? activeTool;
  final EdlDocument? toolEntrySnapshot;
  final String? faceLockWarning;
  final DateTime? lastSavedAt;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
  bool get isStudioPlan => planCode.toLowerCase() == 'studio';

  int get totalDurationMs {
    final clips = edl.videoClips;
    if (clips == null || clips.isEmpty) return 0;
    var sum = 0;
    for (final c in clips) {
      final d = (c.outMs - c.inMs);
      if (d > 0) sum += d;
    }
    return sum;
  }

  List<SuggestionItem> get visibleSuggestions =>
      suggestions.where((s) => !dismissedSuggestionIds.contains(s.id)).toList();

  String get captionPlainText {
    final words = edl.captions?.words;
    if (words == null || words.isEmpty) return '';
    return words.map((w) => w.text).join(' ');
  }

  EditorState copyWith({
    EdlDocument? edl,
    int? edlVersion,
    String? etag,
    bool? isLoading,
    bool? isAnalyzing,
    bool? isCheckingPolicy,
    EditorSaveState? saveState,
    String? saveError,
    bool clearSaveError = false,
    bool? hasCrashRecovery,
    List<EdlDocument>? undoStack,
    List<EdlDocument>? redoStack,
    List<SuggestionItem>? suggestions,
    Set<String>? dismissedSuggestionIds,
    PolicyCheckResponse? policyCheck,
    int? playheadMs,
    bool? isPlaying,
    bool? showBeforePreview,
    bool? exportSrt,
    double? loudnessTargetLufs,
    String? planCode,
    EditorToolKind? activeTool,
    bool clearActiveTool = false,
    EdlDocument? toolEntrySnapshot,
    String? faceLockWarning,
    bool clearFaceLockWarning = false,
    DateTime? lastSavedAt,
  }) {
    return EditorState(
      projectId: projectId,
      edl: edl ?? this.edl,
      edlVersion: edlVersion ?? this.edlVersion,
      etag: etag ?? this.etag,
      isLoading: isLoading ?? this.isLoading,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isCheckingPolicy: isCheckingPolicy ?? this.isCheckingPolicy,
      saveState: saveState ?? this.saveState,
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
      hasCrashRecovery: hasCrashRecovery ?? this.hasCrashRecovery,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      suggestions: suggestions ?? this.suggestions,
      dismissedSuggestionIds: dismissedSuggestionIds ?? this.dismissedSuggestionIds,
      policyCheck: policyCheck ?? this.policyCheck,
      playheadMs: playheadMs ?? this.playheadMs,
      isPlaying: isPlaying ?? this.isPlaying,
      showBeforePreview: showBeforePreview ?? this.showBeforePreview,
      exportSrt: exportSrt ?? this.exportSrt,
      loudnessTargetLufs: loudnessTargetLufs ?? this.loudnessTargetLufs,
      planCode: planCode ?? this.planCode,
      activeTool: clearActiveTool ? null : (activeTool ?? this.activeTool),
      toolEntrySnapshot: clearActiveTool ? null : (toolEntrySnapshot ?? this.toolEntrySnapshot),
      faceLockWarning:
          clearFaceLockWarning ? null : (faceLockWarning ?? this.faceLockWarning),
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }
}

final Provider<EditorRepository> editorRepositoryProvider = Provider<EditorRepository>(
  (ref) => EditorRepository(dio: ref.watch(apiClientProvider).dio),
);

final StateNotifierProviderFamily<EditorController, EditorState, String>
    editorControllerProvider =
    StateNotifierProvider.family<EditorController, EditorState, String>((ref, projectId) {
  return EditorController(
    projectId: projectId,
    repo: ref.watch(editorRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    draftStore: ref.watch(secureKvStoreProvider),
  );
});

class EditorController extends StateNotifier<EditorState> {
  EditorController({
    required String projectId,
    required EditorRepository repo,
    required TokenStore tokenStore,
    required SecureKeyValueStore draftStore,
    this.autosaveDelay = const Duration(milliseconds: 500),
    this.maxHistory = 50,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _draftStore = draftStore,
        super(EditorState(projectId: projectId));

  final EditorRepository _repo;
  final TokenStore _tokenStore;
  final SecureKeyValueStore _draftStore;
  final Duration autosaveDelay;
  final int maxHistory;

  Timer? _autosaveTimer;
  EdlDocument? _initialEdlBeforeSession;

  String get _crashDraftKey => '$_kEdlDraftPrefix${state.projectId}';

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    super.dispose();
  }

  EdlDocument? get initialEdl => _initialEdlBeforeSession;

  Future<void> load({bool autoAnalyze = false}) async {
    state = state.copyWith(isLoading: true, clearSaveError: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final remote = await _repo.getEdl(projectId: state.projectId, businessId: bizId);
      _initialEdlBeforeSession = remote.edl;

      // Check for crash recovery draft saved locally before a kill/crash.
      final rawDraft = await _draftStore.read(_crashDraftKey);
      var hasRecovery = false;
      if (rawDraft != null && rawDraft.isNotEmpty) {
        hasRecovery = true;
      }

      List<SuggestionItem> suggestions = const [];
      try {
        suggestions = await _repo.getSuggestions(projectId: state.projectId, businessId: bizId);
      } catch (_) {}

      final policy = await _repo.getLatestPolicyCheck(
        projectId: state.projectId,
        businessId: bizId,
      );

      state = state.copyWith(
        isLoading: false,
        edl: remote.edl,
        edlVersion: remote.edlVersion,
        etag: remote.etag,
        suggestions: suggestions,
        policyCheck: policy,
        hasCrashRecovery: hasRecovery,
        saveState: EditorSaveState.saved,
      );

      if (autoAnalyze && suggestions.isEmpty) {
        await runAnalyze();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        saveState: EditorSaveState.error,
        saveError: e.toString(),
      );
    }
  }

  Future<void> recoverCrashDraft() async {
    final raw = await _draftStore.read(_crashDraftKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final recovered = edlFromJsonMap(decoded['edl'] as Map<String, dynamic>);
      pushEdit(recovered);
      state = state.copyWith(hasCrashRecovery: false);
    } catch (_) {
      await _draftStore.delete(_crashDraftKey);
      state = state.copyWith(hasCrashRecovery: false);
    }
  }

  Future<void> discardCrashDraft() async {
    await _draftStore.delete(_crashDraftKey);
    state = state.copyWith(hasCrashRecovery: false);
  }

  void togglePlay() => state = state.copyWith(isPlaying: !state.isPlaying);

  void scrubTo(int ms) {
    final maxMs = state.totalDurationMs;
    final clamped = maxMs <= 0 ? 0 : ms.clamp(0, maxMs);
    state = state.copyWith(playheadMs: clamped);
  }

  void toggleBeforeAfter() =>
      state = state.copyWith(showBeforePreview: !state.showBeforePreview);

  void openTool(EditorToolKind tool) {
    state = state.copyWith(
      activeTool: tool,
      toolEntrySnapshot: state.edl,
      showBeforePreview: false,
    );
  }

  void closeTool() => state = state.copyWith(clearActiveTool: true, showBeforePreview: false);

  /// Resets EDL back to the snapshot taken when the active tool sheet opened.
  void resetActiveTool() {
    final snap = state.toolEntrySnapshot;
    if (snap == null) return;
    pushEdit(snap);
  }

  void pushEdit(EdlDocument nextEdl, {bool scheduleAutosave = true}) {
    final nextUndo = [...state.undoStack, state.edl];
    if (nextUndo.length > maxHistory) {
      nextUndo.removeAt(0);
    }
    state = state.copyWith(
      edl: nextEdl,
      undoStack: nextUndo,
      redoStack: const [],
      saveState: EditorSaveState.saving,
      clearSaveError: true,
    );
    unawaited(_persistCrashDraft());
    if (scheduleAutosave) {
      _scheduleAutosave();
    }
  }

  void undo() {
    if (!state.canUndo) return;
    final nextUndo = [...state.undoStack];
    final previous = nextUndo.removeLast();
    final nextRedo = [...state.redoStack, state.edl];
    state = state.copyWith(
      edl: previous,
      undoStack: nextUndo,
      redoStack: nextRedo,
      saveState: EditorSaveState.saving,
    );
    unawaited(_persistCrashDraft());
    _scheduleAutosave();
  }

  void redo() {
    if (!state.canRedo) return;
    final nextRedo = [...state.redoStack];
    final next = nextRedo.removeLast();
    final nextUndo = [...state.undoStack, state.edl];
    state = state.copyWith(
      edl: next,
      undoStack: nextUndo,
      redoStack: nextRedo,
      saveState: EditorSaveState.saving,
    );
    unawaited(_persistCrashDraft());
    _scheduleAutosave();
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(autosaveDelay, () {
      unawaited(saveNow());
    });
  }

  Future<void> _persistCrashDraft() async {
    try {
      await _draftStore.write(
        _crashDraftKey,
        jsonEncode({
          'edl_version': state.edlVersion,
          'etag': state.etag,
          'edl': edlToJsonMap(state.edl),
        }),
      );
    } catch (_) {}
  }

  Future<bool> saveNow() async {
    _autosaveTimer?.cancel();
    state = state.copyWith(saveState: EditorSaveState.saving, clearSaveError: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.putEdl(
        projectId: state.projectId,
        edl: state.edl,
        expectedEdlVersion: state.edlVersion,
        ifMatchEtag: state.etag,
        businessId: bizId,
      );
      await _draftStore.delete(_crashDraftKey);
      state = state.copyWith(
        edlVersion: res.edlVersion,
        etag: res.etag ?? state.etag,
        saveState: EditorSaveState.saved,
        lastSavedAt: DateTime.now(),
        hasCrashRecovery: false,
      );
      return true;
    } on EdlConflictException catch (e) {
      // NEVER silently overwrite on 409 or 412; keep local edit intact and surface conflict.
      state = state.copyWith(
        saveState: EditorSaveState.conflict,
        saveError: e.message ?? 'conflict_${e.statusCode}',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        saveState: EditorSaveState.error,
        saveError: e.toString(),
      );
      return false;
    }
  }

  Future<void> resolveConflictReloadLatest() async {
    await _draftStore.delete(_crashDraftKey);
    await load();
  }

  Future<void> runAnalyze({String language = 'gu'}) async {
    state = state.copyWith(isAnalyzing: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      await _repo.triggerAnalyze(
        projectId: state.projectId,
        language: language,
        businessId: bizId,
      );
      final suggestions = await _repo.getSuggestions(
        projectId: state.projectId,
        businessId: bizId,
      );
      state = state.copyWith(isAnalyzing: false, suggestions: suggestions);
    } catch (_) {
      state = state.copyWith(isAnalyzing: false);
    }
  }

  Future<void> applySuggestion(String suggestionId) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.applySuggestion(
        projectId: state.projectId,
        suggestionId: suggestionId,
        businessId: bizId,
      );
      final nextUndo = [...state.undoStack, state.edl];
      final updatedSuggestions = state.suggestions.map((s) {
        if (s.id != suggestionId) return s;
        return s.rebuild((b) => b..applied = true);
      }).toList();
      state = state.copyWith(
        edl: res.edl,
        edlVersion: res.edlVersion,
        etag: res.etag ?? state.etag,
        undoStack: nextUndo,
        redoStack: const [],
        suggestions: updatedSuggestions,
        saveState: EditorSaveState.saved,
      );
    } catch (e) {
      state = state.copyWith(saveState: EditorSaveState.error, saveError: e.toString());
    }
  }

  void dismissSuggestion(String suggestionId) {
    final next = Set<String>.from(state.dismissedSuggestionIds)..add(suggestionId);
    state = state.copyWith(dismissedSuggestionIds: next);
  }

  /// Tool 1: Trim dead air (adjust first clip inMs and last clip outMs safely).
  void trimDeadAir({required int trimStartMs, required int trimEndMs}) {
    final clips = state.edl.videoClips?.toList() ?? [];
    if (clips.isEmpty) return;
    final first = clips.first;
    final newIn = trimStartMs.clamp(0, (first.outMs - 200).clamp(0, first.outMs));
    clips[0] = first.rebuild((b) => b..inMs = newIn);
    final lastIdx = clips.length - 1;
    final last = clips[lastIdx];
    final minOut = last.inMs + 200;
    final newOut = trimEndMs > minOut ? trimEndMs : minOut;
    clips[lastIdx] = last.rebuild((b) => b..outMs = newOut);
    pushEdit(state.edl.rebuild((b) => b..videoClips = ListBuilder<VideoClipItem>(clips)));
  }

  /// Tool 2: Jump cut (splits clip at [splitAtMs] into two tight consecutive clips).
  void addJumpCut({required int splitAtMs}) {
    final clips = state.edl.videoClips?.toList() ?? [];
    if (clips.isEmpty) return;
    final first = clips.first;
    if (splitAtMs <= first.inMs + 200 || splitAtMs >= first.outMs - 200) return;
    final partA = first.rebuild((b) => b..outMs = splitAtMs);
    final partB = first.rebuild(
      (b) => b
        ..id = const Uuid().v4()
        ..inMs = splitAtMs,
    );
    clips
      ..removeAt(0)
      ..insertAll(0, [partA, partB]);
    pushEdit(state.edl.rebuild((b) => b..videoClips = ListBuilder<VideoClipItem>(clips)));
  }

  /// Tool 3: Punch-in (sets zoom crop keyframe on the active clip).
  void setPunchIn({required double scale, required int atMs}) {
    final clips = state.edl.videoClips?.toList() ?? [];
    if (clips.isEmpty) return;
    final clamped = scale.clamp(1.0, 1.5);
    final kf = CropKeyframe(
      (b) => b
        ..atMs = atMs
        ..scale = clamped
        ..x = 0.5
        ..y = 0.5,
    );
    clips[0] = clips[0].rebuild((b) => b..cropKeyframes = ListBuilder<CropKeyframe>([kf]));
    pushEdit(state.edl.rebuild((b) => b..videoClips = ListBuilder<VideoClipItem>(clips)));
  }

  /// Tool 4: Swap clip positions.
  void swapClips(int indexA, int indexB) {
    final clips = state.edl.videoClips?.toList() ?? [];
    if (indexA < 0 || indexB < 0 || indexA >= clips.length || indexB >= clips.length) return;
    if (indexA == indexB) return;
    final tmp = clips[indexA];
    clips[indexA] = clips[indexB];
    clips[indexB] = tmp;
    pushEdit(state.edl.rebuild((b) => b..videoClips = ListBuilder<VideoClipItem>(clips)));
  }

  /// Tool 5: Voiceover (recorded in-app or explicit TTS opt-in; tracks Face Lock warnings).
  void setVoiceover({
    required AudioTrackVoiceoverSourceEnum source,
    bool ttsUserConfirmed = false,
    bool voiceCloneDetected = false,
  }) {
    final currentAudio = state.edl.audio ?? AudioTrack();
    final updated = currentAudio.rebuild(
      (b) => b
        ..voiceoverSource = source
        ..ttsUserConfirmed = source == AudioTrackVoiceoverSourceEnum.tts ? ttsUserConfirmed : false
        ..voiceCloneDetected = voiceCloneDetected,
    );
    pushEdit(state.edl.rebuild((b) => b..audio.replace(updated)));
    if (voiceCloneDetected) {
      state = state.copyWith(faceLockWarning: 'face_lock_voice_clone_blocked');
    } else if (source == AudioTrackVoiceoverSourceEnum.tts && !ttsUserConfirmed) {
      state = state.copyWith(faceLockWarning: 'face_lock_tts_confirmation_needed');
    } else {
      state = state.copyWith(clearFaceLockWarning: true);
    }
  }

  /// Tool 6: Captions (language, style presets incl. gold Kesar, editable text, SRT toggle).
  void updateCaptions({
    required CaptionTrackLanguageEnum language,
    required CaptionTrackStylePresetEnum stylePreset,
    required String editedText,
    required bool exportSrt,
  }) {
    final current = state.edl.captions ?? CaptionTrack();
    final tokens = editedText
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final words = <CaptionWord>[
      for (var i = 0; i < tokens.length; i++)
        CaptionWord(
          (b) => b
            ..text = tokens[i]
            ..startMs = i * 400
            ..endMs = (i + 1) * 400,
        ),
    ];
    final updated = current.rebuild(
      (b) => b
        ..language = language
        ..stylePreset = stylePreset
        ..words = ListBuilder<CaptionWord>(words),
    );
    state = state.copyWith(exportSrt: exportSrt);
    pushEdit(state.edl.rebuild((b) => b..captions.replace(updated)));
  }

  /// Tool 7: Audio EQ preset + ducking under voice.
  void setAudioEq({
    required AudioTrackEqPresetEnum preset,
    required bool duckingEnabled,
    double duckingDb = -12.0,
  }) {
    final currentAudio = state.edl.audio ?? AudioTrack();
    final updated = currentAudio.rebuild(
      (b) => b
        ..eqPreset = preset
        ..duckingEnabled = duckingEnabled
        ..duckingDb = duckingDb,
    );
    pushEdit(state.edl.rebuild((b) => b..audio.replace(updated)));
  }

  /// Policy Shield check: displays warnings/blocks + fix suggestions. NEVER auto-changes text.
  Future<PolicyCheckResponse?> runPolicyShield() async {
    state = state.copyWith(isCheckingPolicy: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.runPolicyCheck(
        projectId: state.projectId,
        transcriptText: state.captionPlainText,
        businessId: bizId,
      );
      state = state.copyWith(isCheckingPolicy: false, policyCheck: res);
      return res;
    } catch (_) {
      state = state.copyWith(isCheckingPolicy: false);
      return null;
    }
  }

  /// Plan-aware export quality settings (Free plan keeps watermark_free = false).
  void setExportQuality({
    required OutputSettingsAspectRatioEnum aspectRatio,
    required OutputSettingsFpsEnum fps,
  }) {
    final currentOut = state.edl.output ?? OutputSettings();
    final isSquare = aspectRatio == OutputSettingsAspectRatioEnum.n1colon1;
    final updated = currentOut.rebuild(
      (b) => b
        ..aspectRatio = aspectRatio
        ..fps = fps
        ..width = 1080
        ..height = isSquare ? 1080 : 1920
        ..watermarkFree = state.isStudioPlan,
    );
    pushEdit(state.edl.rebuild((b) => b..output.replace(updated)));
  }
}
