import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';
import 'auth_repository.dart';
import 'config.dart';
import 'consent_controller.dart';
import 'force_update.dart';
import 'telemetry.dart';
import 'token_store.dart';

class AuthSessionState {
  const AuthSessionState({
    this.isBootstrapping = true,
    this.introSeen = false,
    this.isSignedIn = false,
    this.hasProfile = false,
    this.userName = 'friend',
    this.phoneE164 = '',
    this.isSubmitting = false,
    this.otpResendSeconds = 0,
    this.otpExpiresSeconds = 0,
    this.otpLocked = false,
    this.serverErrorMessage,
    this.errorCode,
  });

  final bool isBootstrapping;
  final bool introSeen;
  final bool isSignedIn;
  final bool hasProfile;
  final String userName;
  final String phoneE164;
  final bool isSubmitting;
  final int otpResendSeconds;
  final int otpExpiresSeconds;
  final bool otpLocked;
  final String? serverErrorMessage;
  final String? errorCode;

  AuthSessionState copyWith({
    bool? isBootstrapping,
    bool? introSeen,
    bool? isSignedIn,
    bool? hasProfile,
    String? userName,
    String? phoneE164,
    bool? isSubmitting,
    int? otpResendSeconds,
    int? otpExpiresSeconds,
    bool? otpLocked,
    String? serverErrorMessage,
    bool clearError = false,
    String? errorCode,
  }) {
    return AuthSessionState(
      isBootstrapping: isBootstrapping ?? this.isBootstrapping,
      introSeen: introSeen ?? this.introSeen,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      hasProfile: hasProfile ?? this.hasProfile,
      userName: userName ?? this.userName,
      phoneE164: phoneE164 ?? this.phoneE164,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      otpResendSeconds: otpResendSeconds ?? this.otpResendSeconds,
      otpExpiresSeconds: otpExpiresSeconds ?? this.otpExpiresSeconds,
      otpLocked: otpLocked ?? this.otpLocked,
      serverErrorMessage: clearError ? null : (serverErrorMessage ?? this.serverErrorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}

final Provider<TokenStore> tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((ref) {
  final store = ref.watch(tokenStoreProvider);
  // Dedicated bare Dio for /auth/refresh so refresh itself never recursively enters the auth interceptor.
  final refreshDio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  final refreshRepo = AuthRepository(dio: refreshDio, tokenStore: store);

  return ApiClient.fromConfig(
    localeCode: 'en',
    tokenStore: store,
    refreshTokensFn: refreshRepo.refresh,
    onForceUpdate: (url, msg) {
      ref.read(forceUpdateProvider.notifier).requireUpdate(updateUrl: url, message: msg);
    },
    onSessionExpired: () {
      ref.read(authControllerProvider.notifier).handleSessionExpired();
    },
    onApi5xx: (status, path, rid) {
      ref.read(analyticsServiceProvider).recordApi5xxNonFatal(
            statusCode: status,
            path: path,
            requestId: rid,
          );
    },
  );
});

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(apiClientProvider).dio,
    tokenStore: ref.watch(tokenStoreProvider),
  );
});

final StateNotifierProvider<AuthController, AuthSessionState> authControllerProvider =
    StateNotifierProvider<AuthController, AuthSessionState>((ref) {
  return AuthController(
    tokenStore: ref.watch(tokenStoreProvider),
    authRepo: ref.watch(authRepositoryProvider),
  );
});

class AuthController extends StateNotifier<AuthSessionState> {
  AuthController({
    required TokenStore tokenStore,
    required AuthRepository authRepo,
  })  : _tokenStore = tokenStore,
        _authRepo = authRepo,
        super(const AuthSessionState());

  final TokenStore _tokenStore;
  final AuthRepository _authRepo;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  Future<void> bootstrap() async {
    final seen = await _tokenStore.hasSeenIntro();
    await _tokenStore.getOrCreateDeviceId();
    final access = await _tokenStore.readAccessToken();
    if (access == null || access.isEmpty) {
      state = state.copyWith(isBootstrapping: false, introSeen: seen, isSignedIn: false);
      return;
    }
    try {
      final me = await _authRepo.fetchMe();
      final hasProfile = (me.firstName != null && me.firstName!.trim().isNotEmpty);
      final name = hasProfile ? me.firstName!.trim() : 'friend';
      await setTelemetryUserId(me.id);
      state = state.copyWith(
        isBootstrapping: false,
        introSeen: seen,
        isSignedIn: true,
        hasProfile: hasProfile,
        userName: name,
        phoneE164: me.phoneE164,
      );
    } catch (_) {
      await setTelemetryUserId(null);
      await _tokenStore.clearTokens();
      state = state.copyWith(isBootstrapping: false, introSeen: seen, isSignedIn: false);
    }
  }

  Future<void> completeIntro() async {
    await _tokenStore.markIntroSeen();
    state = state.copyWith(introSeen: true);
  }

  void _startResendCountdown(int seconds) {
    _resendTimer?.cancel();
    final clamped = seconds < 0 ? 0 : seconds;
    state = state.copyWith(otpResendSeconds: clamped);
    if (clamped == 0) return;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.otpResendSeconds - 1;
      if (next <= 0) {
        timer.cancel();
        state = state.copyWith(otpResendSeconds: 0);
      } else {
        state = state.copyWith(otpResendSeconds: next);
      }
    });
  }

  Future<bool> requestOtp(String phoneE164) async {
    state = state.copyWith(isSubmitting: true, clearError: true, otpLocked: false);
    try {
      final res = await _authRepo.requestOtp(phoneE164);
      state = state.copyWith(
        isSubmitting: false,
        phoneE164: phoneE164,
        otpExpiresSeconds: res.expiresInSeconds,
      );
      _startResendCountdown(res.resendAfterSeconds);
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      final code = data is Map<String, dynamic> ? data['code'] as String? : null;
      final msg = data is Map<String, dynamic> ? data['message'] as String? : null;
      final retry = data is Map<String, dynamic> ? data['retry_after_seconds'] as int? : null;
      state = state.copyWith(
        isSubmitting: false,
        errorCode: code,
        serverErrorMessage: msg,
        otpLocked: e.response?.statusCode == 429 || code == 'otp_locked',
      );
      if (retry != null && retry > 0) {
        _startResendCountdown(retry);
      }
      return false;
    } catch (_) {
      state = state.copyWith(isSubmitting: false, errorCode: 'unknown');
      return false;
    }
  }

  Future<bool> verifyOtp(String code) async {
    if (code.length != 6 || state.phoneE164.isEmpty) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _authRepo.verifyOtp(phoneE164: state.phoneE164, code: code);
      final me = await _authRepo.fetchMe();
      final hasProfile = (me.firstName != null && me.firstName!.trim().isNotEmpty);
      final name = hasProfile ? me.firstName!.trim() : 'friend';
      await setTelemetryUserId(me.id);
      _resendTimer?.cancel();
      state = state.copyWith(
        isSubmitting: false,
        isSignedIn: true,
        hasProfile: hasProfile,
        userName: name,
        phoneE164: me.phoneE164,
        otpResendSeconds: 0,
        otpLocked: false,
      );
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      final errCode = data is Map<String, dynamic> ? data['code'] as String? : null;
      final msg = data is Map<String, dynamic> ? data['message'] as String? : null;
      state = state.copyWith(
        isSubmitting: false,
        errorCode: errCode,
        serverErrorMessage: msg,
        otpLocked: e.response?.statusCode == 429 ||
            errCode == 'otp_locked' ||
            errCode == 'otp_attempts_exceeded',
      );
      return false;
    } catch (_) {
      state = state.copyWith(isSubmitting: false, errorCode: 'unknown');
      return false;
    }
  }

  void handleProfileUpdated({required String firstName}) {
    final trimmed = firstName.trim();
    state = state.copyWith(
      hasProfile: trimmed.isNotEmpty,
      userName: trimmed.isNotEmpty ? trimmed : state.userName,
    );
  }

  void handleSessionExpired() {
    _resendTimer?.cancel();
    setTelemetryUserId(null);
    state = state.copyWith(
      isSignedIn: false,
      hasProfile: false,
      errorCode: 'session_revoked',
      otpResendSeconds: 0,
    );
  }

  Future<void> logout() async {
    _resendTimer?.cancel();
    await setTelemetryUserId(null);
    await _authRepo.logout();
    state = state.copyWith(
      isSignedIn: false,
      hasProfile: false,
      phoneE164: '',
      clearError: true,
    );
  }

  Future<void> logoutAllDevices() async {
    _resendTimer?.cancel();
    await setTelemetryUserId(null);
    await _authRepo.logoutAllDevices();
    state = state.copyWith(
      isSignedIn: false,
      hasProfile: false,
      phoneE164: '',
      clearError: true,
    );
  }
}
