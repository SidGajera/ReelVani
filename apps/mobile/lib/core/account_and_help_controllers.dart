import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'auth_controller.dart';
import 'onboarding_controller.dart';
import 'studio_repository.dart';
import 'token_store.dart';
import 'upload_service.dart';

const _kGalleryMetaKey = 'rv_gallery_meta_v1';
const _kNotifPrefKey = 'rv_notif_pref_v1';

final Provider<StudioRepository> studioRepositoryProvider = Provider<StudioRepository>(
  (ref) => StudioRepository(dio: ref.watch(apiClientProvider).dio),
);

final Provider<InAppBrowserLauncher> inAppBrowserProvider = Provider<InAppBrowserLauncher>(
  (ref) => const UrlLauncherInAppBrowser(),
);

// ----------------- Gallery & Folders (ETag caching + delete with Undo) -----------------

class GalleryState {
  const GalleryState({
    this.isLoading = false,
    this.assets = const [],
    this.etag,
    this.folderByAsset = const {},
    this.nameByAsset = const {},
    this.selectedFolder = 'All',
    this.searchQuery = '',
    this.deletedPendingUndo,
    this.errorMessage,
  });

  final bool isLoading;
  final List<AssetListItem> assets;
  final String? etag;
  final Map<String, String> folderByAsset;
  final Map<String, String> nameByAsset;
  final String selectedFolder;
  final String searchQuery;
  final AssetListItem? deletedPendingUndo;
  final String? errorMessage;

  List<String> get folders {
    final set = <String>{'All', 'Raw clips', 'Exports', ...folderByAsset.values};
    return set.toList();
  }

  List<AssetListItem> get filteredAssets {
    final q = searchQuery.trim().toLowerCase();
    return assets.where((a) {
      if (deletedPendingUndo?.id == a.id) return false;
      final folder = folderByAsset[a.id] ?? (a.kind == AssetListItemKindEnum.export_ ? 'Exports' : 'Raw clips');
      if (selectedFolder != 'All' && folder != selectedFolder) return false;
      if (q.isEmpty) return true;
      final label = (nameByAsset[a.id] ?? a.id).toLowerCase();
      return label.contains(q) || a.kind.name.toLowerCase().contains(q);
    }).toList();
  }

  GalleryState copyWith({
    bool? isLoading,
    List<AssetListItem>? assets,
    String? etag,
    Map<String, String>? folderByAsset,
    Map<String, String>? nameByAsset,
    String? selectedFolder,
    String? searchQuery,
    AssetListItem? deletedPendingUndo,
    bool clearUndo = false,
    String? errorMessage,
  }) {
    return GalleryState(
      isLoading: isLoading ?? this.isLoading,
      assets: assets ?? this.assets,
      etag: etag ?? this.etag,
      folderByAsset: folderByAsset ?? this.folderByAsset,
      nameByAsset: nameByAsset ?? this.nameByAsset,
      selectedFolder: selectedFolder ?? this.selectedFolder,
      searchQuery: searchQuery ?? this.searchQuery,
      deletedPendingUndo: clearUndo ? null : (deletedPendingUndo ?? this.deletedPendingUndo),
      errorMessage: errorMessage,
    );
  }
}

final StateNotifierProvider<GalleryController, GalleryState> galleryControllerProvider =
    StateNotifierProvider<GalleryController, GalleryState>((ref) {
  return GalleryController(
    repo: ref.watch(studioRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    metaStore: ref.watch(secureKvStoreProvider),
  );
});

class GalleryController extends StateNotifier<GalleryState> {
  GalleryController({
    required StudioRepository repo,
    required TokenStore tokenStore,
    required SecureKeyValueStore metaStore,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _metaStore = metaStore,
        super(const GalleryState());

  final StudioRepository _repo;
  final TokenStore _tokenStore;
  final SecureKeyValueStore _metaStore;

  Future<void> load({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true);
    try {
      final rawMeta = await _metaStore.read(_kGalleryMetaKey);
      var folders = Map<String, String>.from(state.folderByAsset);
      var names = Map<String, String>.from(state.nameByAsset);
      if (rawMeta != null && rawMeta.isNotEmpty) {
        final decoded = jsonDecode(rawMeta) as Map<String, dynamic>;
        folders = Map<String, String>.from((decoded['folders'] as Map?) ?? const {});
        names = Map<String, String>.from((decoded['names'] as Map?) ?? const {});
      }

      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.listAssetsWithEtag(
        businessId: bizId,
        ifNoneMatch: forceRefresh ? null : state.etag,
      );
      if (res.notModified) {
        state = state.copyWith(
          isLoading: false,
          etag: res.etag,
          folderByAsset: folders,
          nameByAsset: names,
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        assets: res.data ?? const [],
        etag: res.etag,
        folderByAsset: folders,
        nameByAsset: names,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> _persistMeta() async {
    await _metaStore.write(
      _kGalleryMetaKey,
      jsonEncode({
        'folders': state.folderByAsset,
        'names': state.nameByAsset,
      }),
    );
  }

  void setFolderFilter(String folder) => state = state.copyWith(selectedFolder: folder);
  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);

  Future<void> renameAsset(String assetId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final next = Map<String, String>.from(state.nameByAsset)..[assetId] = trimmed;
    state = state.copyWith(nameByAsset: next);
    await _persistMeta();
  }

  Future<void> moveToFolder(String assetId, String folder) async {
    final next = Map<String, String>.from(state.folderByAsset)..[assetId] = folder;
    state = state.copyWith(folderByAsset: next);
    await _persistMeta();
  }

  void softDeleteWithUndo(AssetListItem asset) {
    state = state.copyWith(deletedPendingUndo: asset);
  }

  void undoDelete() {
    state = state.copyWith(clearUndo: true);
  }

  Future<void> commitPendingDelete() async {
    final pending = state.deletedPendingUndo;
    if (pending == null) return;
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      await _repo.deleteAsset(assetId: pending.id, businessId: bizId);
    } catch (_) {}
    state = state.copyWith(
      assets: state.assets.where((a) => a.id != pending.id).toList(),
      clearUndo: true,
    );
  }
}

// ----------------- Studio Projects & Plans -----------------

class StudioHomeState {
  const StudioHomeState({
    this.isLoading = false,
    this.projects = const [],
    this.usage,
  });

  final bool isLoading;
  final List<ProjectListItem> projects;
  final UsageResponse? usage;
}

final StateNotifierProvider<StudioHomeController, StudioHomeState> studioHomeProvider =
    StateNotifierProvider<StudioHomeController, StudioHomeState>((ref) {
  return StudioHomeController(
    repo: ref.watch(studioRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  );
});

class StudioHomeController extends StateNotifier<StudioHomeState> {
  StudioHomeController({
    required StudioRepository repo,
    required TokenStore tokenStore,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        super(const StudioHomeState());

  final StudioRepository _repo;
  final TokenStore _tokenStore;

  Future<void> load() async {
    state = StudioHomeState(isLoading: true, projects: state.projects, usage: state.usage);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final projects = await _repo.listRecentProjects(businessId: bizId);
      UsageResponse? usage;
      try {
        usage = await _repo.getUsage(businessId: bizId);
      } catch (_) {}
      state = StudioHomeState(isLoading: false, projects: projects, usage: usage);
    } catch (_) {
      state = StudioHomeState(isLoading: false, projects: state.projects, usage: state.usage);
    }
  }
}

// ----------------- Help & Tickets (max 3 attachments via UploadService) -----------------

class HelpState {
  const HelpState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.sections = const [],
    this.tickets = const [],
    this.selectedTicket,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSubmitting;
  final List<TicketSectionResponse> sections;
  final List<TicketSummaryResponse> tickets;
  final TicketDetailResponse? selectedTicket;
  final String? errorMessage;

  HelpState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<TicketSectionResponse>? sections,
    List<TicketSummaryResponse>? tickets,
    TicketDetailResponse? selectedTicket,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HelpState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      sections: sections ?? this.sections,
      tickets: tickets ?? this.tickets,
      selectedTicket: selectedTicket ?? this.selectedTicket,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final StateNotifierProvider<HelpController, HelpState> helpControllerProvider =
    StateNotifierProvider<HelpController, HelpState>((ref) {
  return HelpController(
    repo: ref.watch(studioRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    uploadService: ref.watch(uploadServiceProvider),
  );
});

class HelpController extends StateNotifier<HelpState> {
  HelpController({
    required StudioRepository repo,
    required TokenStore tokenStore,
    required UploadService uploadService,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _uploadService = uploadService,
        super(const HelpState());

  final StudioRepository _repo;
  final TokenStore _tokenStore;
  final UploadService _uploadService;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sections = await _repo.listTicketSections();
      final tickets = await _repo.listMyTickets();
      state = state.copyWith(isLoading: false, sections: sections, tickets: tickets);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Creates a ticket with up to 3 attachments uploaded via the shared UploadService.
  Future<TicketSummaryResponse?> createTicket({
    required String sectionCode,
    required String subject,
    required String message,
    List<({String filename, Uint8List bytes, String mime})> attachments = const [],
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final uploadedIds = <String>[];
      // Hard cap: max 3 attachments per ticket.
      for (final att in attachments.take(3)) {
        final res = await _uploadService.uploadBytes(
          uploadKey: 'ticket_${DateTime.now().millisecondsSinceEpoch}_${att.filename}',
          bytes: att.bytes,
          mime: att.mime,
          kind: UploadCreateBodyKindEnum.sourceImage,
          businessId: bizId,
        );
        uploadedIds.add(res.assetId);
      }

      final fullMessage = uploadedIds.isEmpty
          ? message.trim()
          : '${message.trim()}\n\nAttachments: ${uploadedIds.join(', ')}';

      final created = await _repo.createTicket(
        sectionCode: sectionCode,
        subject: subject,
        message: fullMessage,
        businessId: bizId,
      );
      state = state.copyWith(
        isSubmitting: false,
        tickets: [created, ...state.tickets],
      );
      return created;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> openTicket(String ticketId) async {
    try {
      final detail = await _repo.getTicketDetail(ticketId);
      state = state.copyWith(selectedTicket: detail);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<bool> reply(String ticketId, String message) async {
    if (message.trim().isEmpty) return false;
    try {
      await _repo.replyToTicket(ticketId: ticketId, message: message);
      await openTicket(ticketId);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

// ----------------- Account, Sessions, & In-App Account Deletion -----------------

class AccountState {
  const AccountState({
    this.notificationsEnabled = true,
    this.sessions = const [],
    this.isLoadingSessions = false,
    this.isDeleting = false,
    this.deletionScheduled = false,
    this.graceDays,
    this.errorMessage,
  });

  final bool notificationsEnabled;
  final List<SessionItem> sessions;
  final bool isLoadingSessions;
  final bool isDeleting;
  final bool deletionScheduled;
  final int? graceDays;
  final String? errorMessage;

  AccountState copyWith({
    bool? notificationsEnabled,
    List<SessionItem>? sessions,
    bool? isLoadingSessions,
    bool? isDeleting,
    bool? deletionScheduled,
    int? graceDays,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AccountState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      sessions: sessions ?? this.sessions,
      isLoadingSessions: isLoadingSessions ?? this.isLoadingSessions,
      isDeleting: isDeleting ?? this.isDeleting,
      deletionScheduled: deletionScheduled ?? this.deletionScheduled,
      graceDays: graceDays ?? this.graceDays,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final StateNotifierProvider<AccountController, AccountState> accountControllerProvider =
    StateNotifierProvider<AccountController, AccountState>((ref) {
  return AccountController(
    repo: ref.watch(studioRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    kvStore: ref.watch(secureKvStoreProvider),
    onDeleted: () => ref.read(authControllerProvider.notifier).handleSessionExpired(),
  );
});

class AccountController extends StateNotifier<AccountState> {
  AccountController({
    required StudioRepository repo,
    required TokenStore tokenStore,
    required SecureKeyValueStore kvStore,
    void Function()? onDeleted,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _kvStore = kvStore,
        _onDeleted = onDeleted,
        super(const AccountState());

  final StudioRepository _repo;
  final TokenStore _tokenStore;
  final SecureKeyValueStore _kvStore;
  final void Function()? _onDeleted;

  Future<void> load() async {
    final rawNotif = await _kvStore.read(_kNotifPrefKey);
    final notifOn = rawNotif == null ? true : rawNotif == '1';
    state = state.copyWith(notificationsEnabled: notifOn, isLoadingSessions: true);
    try {
      final sessions = await _repo.listSessions();
      state = state.copyWith(isLoadingSessions: false, sessions: sessions);
    } catch (_) {
      state = state.copyWith(isLoadingSessions: false);
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _kvStore.write(_kNotifPrefKey, enabled ? '1' : '0');
  }

  Future<void> revokeSession(String sessionId) async {
    try {
      await _repo.revokeSession(sessionId);
      state = state.copyWith(
        sessions: state.sessions.where((s) => s.id != sessionId).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  /// In-app deletion: requires 6-digit OTP re-confirm, calls DELETE /v1/me, clears tokens.
  Future<bool> confirmDeleteAccount({required String otpCode}) async {
    if (otpCode.trim().length != 6) return false;
    state = state.copyWith(isDeleting: true, clearError: true);
    try {
      final res = await _repo.deleteMyAccount(otpCode: otpCode);
      await _tokenStore.clearTokens();
      final days = res.deletionScheduledFor.difference(DateTime.now().toUtc()).inDays;
      state = state.copyWith(
        isDeleting: false,
        deletionScheduled: true,
        graceDays: days < 0 ? 0 : days,
      );
      _onDeleted?.call();
      return true;
    } catch (e) {
      state = state.copyWith(isDeleting: false, errorMessage: e.toString());
      return false;
    }
  }
}
