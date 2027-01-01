import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:url_launcher/url_launcher.dart';

class ETagFetchResult<T> {
  const ETagFetchResult({required this.notModified, this.data, this.etag});
  final bool notModified;
  final T? data;
  final String? etag;
}

/// Opens Privacy and Terms pages in an in-app browser.
abstract interface class InAppBrowserLauncher {
  Future<bool> openUrl(String url);
}

class UrlLauncherInAppBrowser implements InAppBrowserLauncher {
  const UrlLauncherInAppBrowser();

  @override
  Future<bool> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }
}

/// Repository strictly wrapping generated EditorApi, AssetsApi, BillingApi, TicketsApi, MobileApi.
class StudioRepository {
  StudioRepository({required Dio dio})
      : _editorApi = EditorApi(dio, standardSerializers),
        _assetsApi = AssetsApi(dio, standardSerializers),
        _billingApi = BillingApi(dio, standardSerializers),
        _ticketsApi = TicketsApi(dio, standardSerializers),
        _mobileApi = MobileApi(dio, standardSerializers);

  final EditorApi _editorApi;
  final AssetsApi _assetsApi;
  final BillingApi _billingApi;
  final TicketsApi _ticketsApi;
  final MobileApi _mobileApi;

  Future<List<ProjectListItem>> listRecentProjects({String? businessId, int limit = 20}) async {
    final res = await _editorApi.getProjectsV1ProjectsGet(
      limit: limit,
      xBusinessId: businessId,
    );
    return res.data?.items?.toList() ?? const [];
  }

  /// Fetches business assets with ETag / If-None-Match caching (handles 304 Not Modified).
  Future<ETagFetchResult<List<AssetListItem>>> listAssetsWithEtag({
    String? businessId,
    String? ifNoneMatch,
    int limit = 20,
  }) async {
    try {
      final res = await _assetsApi.getAssetsV1AssetsGet(
        limit: limit,
        xBusinessId: businessId,
        headers: ifNoneMatch != null && ifNoneMatch.isNotEmpty
            ? <String, dynamic>{'If-None-Match': ifNoneMatch}
            : null,
        validateStatus: (s) => s != null && (s == 304 || (s >= 200 && s < 300)),
      );
      final etag = res.headers.value('etag') ?? res.headers.value('ETag');
      if (res.statusCode == 304) {
        return ETagFetchResult(notModified: true, etag: etag ?? ifNoneMatch);
      }
      return ETagFetchResult(
        notModified: false,
        data: res.data?.items?.toList() ?? const [],
        etag: etag,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 304) {
        return ETagFetchResult(notModified: true, etag: ifNoneMatch);
      }
      rethrow;
    }
  }

  Future<void> deleteAsset({required String assetId, String? businessId}) async {
    await _assetsApi.deleteAssetV1AssetsAssetIdDelete(
      assetId: assetId,
      xBusinessId: businessId,
    );
  }

  Future<UsageResponse> getUsage({String? businessId}) async {
    final res = await _billingApi.getUsageV1UsageGet(xBusinessId: businessId);
    final data = res.data;
    if (data == null) throw StateError('Empty usage response');
    return data;
  }

  Future<List<TicketSectionResponse>> listTicketSections() async {
    final res = await _ticketsApi.listTicketSectionsV1TicketsSectionsGet();
    return res.data?.items.toList() ?? const [];
  }

  Future<List<TicketSummaryResponse>> listMyTickets({int limit = 20}) async {
    final res = await _ticketsApi.listMyTicketsV1TicketsGet(limit: limit);
    return res.data?.items.toList() ?? const [];
  }

  Future<TicketDetailResponse> getTicketDetail(String ticketId) async {
    final res = await _ticketsApi.getMyTicketV1TicketsTicketIdGet(ticketId: ticketId);
    final data = res.data;
    if (data == null) throw StateError('Empty ticket detail response');
    return data;
  }

  Future<TicketSummaryResponse> createTicket({
    required String sectionCode,
    required String subject,
    required String message,
    String? businessId,
  }) async {
    final body = TicketCreateBody(
      (b) => b
        ..sectionCode = sectionCode
        ..subject = subject.trim()
        ..message = message.trim()
        ..businessId = businessId
        ..priority = TicketCreateBodyPriorityEnum.normal,
    );
    final res = await _ticketsApi.createTicketV1TicketsPost(ticketCreateBody: body);
    final data = res.data;
    if (data == null) throw StateError('Empty create ticket response');
    return data;
  }

  Future<TicketMessagePublic> replyToTicket({
    required String ticketId,
    required String message,
  }) async {
    final res = await _ticketsApi.replyToMyTicketV1TicketsTicketIdRepliesPost(
      ticketId: ticketId,
      ticketReplyBody: TicketReplyBody((b) => b..body = message.trim()),
    );
    final data = res.data;
    if (data == null) throw StateError('Empty reply response');
    return data;
  }

  Future<List<SessionItem>> listSessions({String? cursor, int limit = 20}) async {
    final res = await _mobileApi.listMySessionsV1MeSessionsGet(
      limit: limit,
      cursor: cursor,
    );
    return res.data?.items.toList() ?? const [];
  }

  Future<void> revokeSession(String sessionId) async {
    await _mobileApi.revokeMySessionV1MeSessionsSessionIdDelete(sessionId: sessionId);
  }

  Future<DeleteAccountResponse> deleteMyAccount({required String otpCode}) async {
    final res = await _mobileApi.deleteMyAccountV1MeDelete(
      deleteAccountBody: DeleteAccountBody((b) => b..otpCode = otpCode.trim()),
    );
    final data = res.data;
    if (data == null) throw StateError('Empty delete account response');
    return data;
  }
}
