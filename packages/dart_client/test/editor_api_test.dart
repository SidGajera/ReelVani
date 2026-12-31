import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for EditorApi
void main() {
  final instance = ReelvaniApi().getEditorApi();

  group(EditorApi, () {
    // Get project EDL JSON
    //
    //Future<EdlStateResponse> getEdlV1ProjectsProjectIdEdlGet(String projectId, { String xBusinessId, String authorization }) async
    test('test getEdlV1ProjectsProjectIdEdlGet', () async {
      // TODO
    });

    // List recent projects for the active business (Your Studio P1-23, ETag supported)
    //
    //Future<ProjectListResponse> getProjectsV1ProjectsGet({ int limit, String xBusinessId, String authorization }) async
    test('test getProjectsV1ProjectsGet', () async {
      // TODO
    });

    // Get analysis suggestions and P1-16 hook check result
    //
    //Future<SuggestionsResponse> getSuggestionsV1ProjectsProjectIdSuggestionsGet(String projectId, { String xBusinessId, String authorization }) async
    test('test getSuggestionsV1ProjectsProjectIdSuggestionsGet', () async {
      // TODO
    });

    // Queue Whisper transcription + dead-air/jump-cut/punch-in/hook analysis
    //
    //Future<AnalyzeResponse> postAnalyzeV1ProjectsProjectIdAnalyzePost(String projectId, AnalyzeRequestBody analyzeRequestBody, { String xBusinessId, String authorization }) async
    test('test postAnalyzeV1ProjectsProjectIdAnalyzePost', () async {
      // TODO
    });

    // Apply an approved suggestion onto the EDL without touching source media
    //
    //Future<EdlStateResponse> postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost(String projectId, String suggestionId, { String xBusinessId, String authorization }) async
    test('test postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost', () async {
      // TODO
    });

    // Create a draft video project with optional initial EDL JSON
    //
    //Future<ProjectResponse> postCreateProjectV1ProjectsPost(ProjectCreateBody projectCreateBody, { String xBusinessId, String authorization }) async
    test('test postCreateProjectV1ProjectsPost', () async {
      // TODO
    });

    // Convert typed edit instruction to a previewable suggestion (approve before apply)
    //
    //Future<InstructionPreviewResponse> postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost(String projectId, TypedInstructionBody typedInstructionBody, { String xBusinessId, String authorization }) async
    test('test postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost', () async {
      // TODO
    });

    // Save non-destructive EDL JSON with optimistic locking (edl_version)
    //
    //Future<EdlStateResponse> putEdlV1ProjectsProjectIdEdlPut(String projectId, EdlUpdateBody edlUpdateBody, { String xBusinessId, String authorization }) async
    test('test putEdlV1ProjectsProjectIdEdlPut', () async {
      // TODO
    });

  });
}
