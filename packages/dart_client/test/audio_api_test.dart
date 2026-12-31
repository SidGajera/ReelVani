import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for AudioApi
void main() {
  final instance = ReelvaniApi().getAudioApi();

  group(AudioApi, () {
    // Export timed EDL captions as UTF-8 SubRip (.srt)
    //
    //Future getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet(String projectId, { String xBusinessId, String authorization }) async
    test('test getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet', () async {
      // TODO
    });

    // List licensed background music tracks (only verified licence_id rows)
    //
    //Future<BuiltList<MusicTrackItem>> listMusicTracksV1MusicTracksGet() async
    test('test listMusicTracksV1MusicTracksGet', () async {
      // TODO
    });

    // Policy Shield check warning when uploaded music lacks a licence ID
    //
    //Future<MusicPolicyCheckResponse> postMusicPolicyCheckV1MusicPolicyCheckPost(MusicPolicyCheckBody musicPolicyCheckBody) async
    test('test postMusicPolicyCheckV1MusicPolicyCheckPost', () async {
      // TODO
    });

    // Generate standard AI narration (explicit opt-in; Zero-AI Face Lock blocks cloning)
    //
    //Future<TtsResponseBody> postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost(String projectId, TtsRequestBody ttsRequestBody, { String xBusinessId, String authorization }) async
    test('test postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost', () async {
      // TODO
    });

  });
}
