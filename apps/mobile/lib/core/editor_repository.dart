import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';

/// Thrown when PUT /v1/projects/{id}/edl fails with 409 Conflict or 412 Precondition Failed
/// so two devices can never silently overwrite each other.
class EdlConflictException implements Exception {
  const EdlConflictException({
    required this.statusCode,
    this.serverVersion,
    this.serverEtag,
    this.message,
  });

  final int statusCode;
  final int? serverVersion;
  final String? serverEtag;
  final String? message;
}

class EdlSyncResult {
  const EdlSyncResult({
    required this.projectId,
    required this.edl,
    required this.edlVersion,
    this.etag,
  });

  final String projectId;
  final EdlDocument edl;
  final int edlVersion;
  final String? etag;
}

/// Repository strictly wrapping generated EditorApi, AudioApi, and PolicyApi.
class EditorRepository {
  EditorRepository({required Dio dio})
      : _editorApi = EditorApi(dio, standardSerializers),
        _audioApi = AudioApi(dio, standardSerializers),
        _policyApi = PolicyApi(dio, standardSerializers);

  final EditorApi _editorApi;
  final AudioApi _audioApi;
  final PolicyApi _policyApi;

  Future<EdlSyncResult> getEdl({
    required String projectId,
    String? businessId,
  }) async {
    final res = await _editorApi.getEdlV1ProjectsProjectIdEdlGet(
      projectId: projectId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty EDL response');
    return EdlSyncResult(
      projectId: data.projectId,
      edl: data.edl,
      edlVersion: data.edlVersion,
      etag: res.headers.value('etag') ?? res.headers.value('ETag'),
    );
  }

  /// Saves EDL with optimistic concurrency using BOTH expected_edl_version and If-Match ETag.
  Future<EdlSyncResult> putEdl({
    required String projectId,
    required EdlDocument edl,
    required int expectedEdlVersion,
    String? ifMatchEtag,
    String? businessId,
  }) async {
    final body = EdlUpdateBody(
      (b) => b
        ..edl.replace(edl)
        ..expectedEdlVersion = expectedEdlVersion,
    );
    try {
      final res = await _editorApi.putEdlV1ProjectsProjectIdEdlPut(
        projectId: projectId,
        edlUpdateBody: body,
        xBusinessId: businessId,
        headers: ifMatchEtag != null && ifMatchEtag.isNotEmpty
            ? <String, dynamic>{'If-Match': ifMatchEtag}
            : null,
      );
      final data = res.data;
      if (data == null) throw StateError('Empty EDL update response');
      return EdlSyncResult(
        projectId: data.projectId,
        edl: data.edl,
        edlVersion: data.edlVersion,
        etag: res.headers.value('etag') ?? res.headers.value('ETag'),
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 409 || code == 412) {
        final raw = e.response?.data;
        final msg = raw is Map<String, dynamic> ? raw['message'] as String? : null;
        throw EdlConflictException(
          statusCode: code!,
          serverEtag: e.response?.headers.value('etag') ?? e.response?.headers.value('ETag'),
          message: msg,
        );
      }
      rethrow;
    }
  }

  Future<void> triggerAnalyze({
    required String projectId,
    required String language,
    String? businessId,
  }) async {
    final langEnum = switch (language) {
      'hi' => AnalyzeRequestBodyLanguageEnum.hi,
      'mr' => AnalyzeRequestBodyLanguageEnum.mr,
      'en' => AnalyzeRequestBodyLanguageEnum.en,
      _ => AnalyzeRequestBodyLanguageEnum.gu,
    };
    await _editorApi.postAnalyzeV1ProjectsProjectIdAnalyzePost(
      projectId: projectId,
      analyzeRequestBody: AnalyzeRequestBody(
        (b) => b
          ..language = langEnum
          ..includeHookCheck = true,
      ),
      xBusinessId: businessId,
    );
  }

  Future<List<SuggestionItem>> getSuggestions({
    required String projectId,
    String? businessId,
  }) async {
    final res = await _editorApi.getSuggestionsV1ProjectsProjectIdSuggestionsGet(
      projectId: projectId,
      xBusinessId: businessId,
    );
    return res.data?.items?.toList() ?? const [];
  }

  Future<EdlSyncResult> applySuggestion({
    required String projectId,
    required String suggestionId,
    String? businessId,
  }) async {
    final res = await _editorApi.postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost(
      projectId: projectId,
      suggestionId: suggestionId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty suggestion apply response');
    return EdlSyncResult(
      projectId: data.projectId,
      edl: data.edl,
      edlVersion: data.edlVersion,
      etag: res.headers.value('etag') ?? res.headers.value('ETag'),
    );
  }

  Future<TtsResponseBody> generateTts({
    required String projectId,
    required String text,
    required String language,
    required bool userConfirmedNarration,
    bool voiceCloneRequested = false,
    String? businessId,
  }) async {
    final langEnum = switch (language) {
      'hi' => TtsRequestBodyLanguageEnum.hi,
      'mr' => TtsRequestBodyLanguageEnum.mr,
      'en' => TtsRequestBodyLanguageEnum.en,
      _ => TtsRequestBodyLanguageEnum.gu,
    };
    final res = await _audioApi.postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost(
      projectId: projectId,
      ttsRequestBody: TtsRequestBody(
        (b) => b
          ..language = langEnum
          ..text = text.trim()
          ..userConfirmedNarration = userConfirmedNarration
          ..voiceCloneRequested = voiceCloneRequested,
      ),
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty TTS response');
    return data;
  }

  Future<PolicyCheckResponse> runPolicyCheck({
    required String projectId,
    String? transcriptText,
    String? musicLicenceId,
    String? businessId,
  }) async {
    final res = await _policyApi.postPolicyCheckV1ProjectsProjectIdPolicyCheckPost(
      projectId: projectId,
      policyCheckRequestBody: PolicyCheckRequestBody(
        (b) => b
          ..transcriptText = transcriptText
          ..musicLicenceId = musicLicenceId
          ..hasOrganicProof = false,
      ),
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty policy check response');
    return data;
  }

  Future<PolicyCheckResponse?> getLatestPolicyCheck({
    required String projectId,
    String? businessId,
  }) async {
    try {
      final res = await _policyApi.getPolicyCheckV1ProjectsProjectIdPolicyCheckGet(
        projectId: projectId,
        xBusinessId: businessId,
      );
      return res.data;
    } catch (_) {
      return null;
    }
  }
}
