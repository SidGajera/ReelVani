import 'package:flutter/foundation.dart';
import 'analytics_and_crash.dart';
import 'force_update.dart';
import 'token_store.dart';

const _kDismissedAtKey = 'rv_update_dismissed_at_v1';
const _kLastCheckAtKey = 'rv_update_last_check_at_v1';
const _kFirstSeenLatestKey = 'rv_update_first_seen_v1';

enum UpdateDecision {
  none,
  immediateRequired,
  flexibleAvailable,
  flexibleReadyToRestart,
  fallbackPlayLink,
}

enum UpdateErrorKind { none, noSpace, cancelled, noNetwork, unavailable, unknown }

class RemoteAppConfig {
  const RemoteAppConfig({
    required this.minAppVersion,
    required this.latestAppVersion,
    required this.updateUrl,
    this.maintenance = false,
    this.message,
  });

  final String minAppVersion;
  final String latestAppVersion;
  final String updateUrl;
  final bool maintenance;
  final String? message;
}

class PlayUpdateInfo {
  const PlayUpdateInfo({
    required this.installedFromPlay,
    required this.updateAvailable,
    this.immediateAllowed = false,
    this.flexibleAllowed = false,
    this.stalenessDays = 0,
  });

  final bool installedFromPlay;
  final bool updateAvailable;
  final bool immediateAllowed;
  final bool flexibleAllowed;
  final int stalenessDays;
}

enum PlayUpdateResult { ok, cancelled, noSpace, noNetwork, unavailable, failed }

/// Abstracts `package:in_app_update` so unit tests stay deterministic without Play Store.
abstract interface class PlayUpdateGateway {
  Future<PlayUpdateInfo> checkForUpdate();
  Future<PlayUpdateResult> performImmediateUpdate();
  Future<PlayUpdateResult> startFlexibleUpdate();
  Future<PlayUpdateResult> completeUpdate();
}

class UnavailablePlayUpdateGateway implements PlayUpdateGateway {
  const UnavailablePlayUpdateGateway();

  @override
  Future<PlayUpdateInfo> checkForUpdate() async =>
      const PlayUpdateInfo(installedFromPlay: false, updateAvailable: false);

  @override
  Future<PlayUpdateResult> performImmediateUpdate() async => PlayUpdateResult.unavailable;

  @override
  Future<PlayUpdateResult> startFlexibleUpdate() async => PlayUpdateResult.unavailable;

  @override
  Future<PlayUpdateResult> completeUpdate() async => PlayUpdateResult.unavailable;
}

class InAppUpdateState {
  const InAppUpdateState({
    this.decision = UpdateDecision.none,
    this.updateUrl,
    this.message,
    this.errorKind = UpdateErrorKind.none,
    this.debugOnlyPlayNotice = false,
    this.isBusy = false,
  });

  final UpdateDecision decision;
  final String? updateUrl;
  final String? message;
  final UpdateErrorKind errorKind;
  final bool debugOnlyPlayNotice;
  final bool isBusy;

  InAppUpdateState copyWith({
    UpdateDecision? decision,
    String? updateUrl,
    String? message,
    UpdateErrorKind? errorKind,
    bool? debugOnlyPlayNotice,
    bool? isBusy,
  }) {
    return InAppUpdateState(
      decision: decision ?? this.decision,
      updateUrl: updateUrl ?? this.updateUrl,
      message: message ?? this.message,
      errorKind: errorKind ?? this.errorKind,
      debugOnlyPlayNotice: debugOnlyPlayNotice ?? this.debugOnlyPlayNotice,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

/// Manages Google Play Immediate & Flexible in-app updates with 6 h check cap,
/// 2-day flexible staleness gate, 24 h dismissal persistence, and safe Play Store fallback.
/// Never downloads an APK and never requests REQUEST_INSTALL_PACKAGES.
class InAppUpdateController {
  InAppUpdateController({
    required PlayUpdateGateway playGateway,
    required Future<RemoteAppConfig> Function() fetchAppConfig,
    required Future<bool> Function(String url) openExternalUrl,
    required SecureKeyValueStore store,
    required AnalyticsService analytics,
    required String currentVersion,
    bool? isDebugBuild,
    this.minCheckInterval = const Duration(hours: 6),
    this.flexibleMinAge = const Duration(days: 2),
    this.dismissCooldown = const Duration(hours: 24),
  })  : _play = playGateway,
        _fetchConfig = fetchAppConfig,
        _openUrl = openExternalUrl,
        _store = store,
        _analytics = analytics,
        _currentVersion = currentVersion,
        _isDebugBuild = isDebugBuild ?? kDebugMode;

  final PlayUpdateGateway _play;
  final Future<RemoteAppConfig> Function() _fetchConfig;
  final Future<bool> Function(String url) _openUrl;
  final SecureKeyValueStore _store;
  final AnalyticsService _analytics;
  final String _currentVersion;
  final bool _isDebugBuild;
  final Duration minCheckInterval;
  final Duration flexibleMinAge;
  final Duration dismissCooldown;

  InAppUpdateState _state = const InAppUpdateState();
  InAppUpdateState get state => _state;

  Future<UpdateDecision> check({bool force = false, DateTime? now}) async {
    final ts = now ?? DateTime.now().toUtc();
    if (!force) {
      final rawLast = await _store.read(_kLastCheckAtKey);
      final last = rawLast == null ? null : DateTime.tryParse(rawLast);
      if (last != null && ts.difference(last) < minCheckInterval) {
        return _state.decision;
      }
    }
    await _store.write(_kLastCheckAtKey, ts.toIso8601String());

    RemoteAppConfig cfg;
    try {
      cfg = await _fetchConfig();
    } catch (_) {
      _state = _state.copyWith(errorKind: UpdateErrorKind.noNetwork);
      return _state.decision;
    }

    PlayUpdateInfo playInfo;
    try {
      playInfo = await _play.checkForUpdate();
    } catch (_) {
      playInfo = const PlayUpdateInfo(installedFromPlay: false, updateAvailable: false);
    }

    final belowMin = isVersionBelowMinimum(_currentVersion, cfg.minAppVersion);
    final belowLatest = isVersionBelowMinimum(_currentVersion, cfg.latestAppVersion);

    // 1. Required update (below min_app_version): IMMEDIATE flow or Play Store URL fallback.
    if (belowMin) {
      final canImmediate = playInfo.installedFromPlay && playInfo.immediateAllowed && !_isDebugBuild;
      final decision = canImmediate ? UpdateDecision.immediateRequired : UpdateDecision.fallbackPlayLink;
      _state = InAppUpdateState(
        decision: decision,
        updateUrl: cfg.updateUrl,
        message: cfg.message,
        debugOnlyPlayNotice: _isDebugBuild || !playInfo.installedFromPlay,
      );
      await _analytics.logEvent(
        AnalyticsEvent.updatePromptShown,
        parameters: {'flow': canImmediate ? 'immediate' : 'fallback_link'},
      );
      return decision;
    }

    // 2. No newer version available.
    if (!belowLatest && !playInfo.updateAvailable) {
      _state = const InAppUpdateState(decision: UpdateDecision.none);
      return UpdateDecision.none;
    }

    // 3. Optional update (FLEXIBLE): check 24 h dismissal first.
    final rawDismiss = await _store.read(_kDismissedAtKey);
    final dismissedAt = rawDismiss == null ? null : DateTime.tryParse(rawDismiss);
    if (dismissedAt != null && ts.difference(dismissedAt) < dismissCooldown) {
      _state = const InAppUpdateState(decision: UpdateDecision.none);
      return UpdateDecision.none;
    }

    // 4. Show flexible banner ONLY when available for >= 2 days.
    var isStaleEnough = playInfo.stalenessDays >= flexibleMinAge.inDays;
    if (!isStaleEnough) {
      final key = '${cfg.latestAppVersion}|';
      final rawSeen = await _store.read(_kFirstSeenLatestKey);
      if (rawSeen != null && rawSeen.startsWith(key)) {
        final seenAt = DateTime.tryParse(rawSeen.substring(key.length));
        if (seenAt != null && ts.difference(seenAt) >= flexibleMinAge) {
          isStaleEnough = true;
        }
      } else {
        await _store.write(_kFirstSeenLatestKey, '$key${ts.toIso8601String()}');
      }
    }
    if (!isStaleEnough) {
      _state = const InAppUpdateState(decision: UpdateDecision.none);
      return UpdateDecision.none;
    }

    final canFlexible = playInfo.installedFromPlay && playInfo.flexibleAllowed && !_isDebugBuild;
    final decision = canFlexible ? UpdateDecision.flexibleAvailable : UpdateDecision.fallbackPlayLink;
    _state = InAppUpdateState(
      decision: decision,
      updateUrl: cfg.updateUrl,
      message: cfg.message,
      debugOnlyPlayNotice: _isDebugBuild || !playInfo.installedFromPlay,
    );
    await _analytics.logEvent(
      AnalyticsEvent.updatePromptShown,
      parameters: {'flow': canFlexible ? 'flexible' : 'fallback_link'},
    );
    return decision;
  }

  Future<void> dismissFlexible({DateTime? now}) async {
    final ts = now ?? DateTime.now().toUtc();
    await _store.write(_kDismissedAtKey, ts.toIso8601String());
    _state = const InAppUpdateState(decision: UpdateDecision.none);
  }

  Future<void> startUpdate() async {
    final decision = _state.decision;
    if (decision == UpdateDecision.none) return;
    _state = _state.copyWith(isBusy: true, errorKind: UpdateErrorKind.none);
    await _analytics.logEvent(
      AnalyticsEvent.updateTapped,
      parameters: {'flow': decision.name},
    );

    if (decision == UpdateDecision.fallbackPlayLink) {
      final url = _state.updateUrl ?? '';
      final ok = url.isNotEmpty ? await _openUrl(url) : false;
      _state = _state.copyWith(
        isBusy: false,
        errorKind: ok ? UpdateErrorKind.none : UpdateErrorKind.unavailable,
      );
      if (!ok) {
        await _analytics.logEvent(
          AnalyticsEvent.updateFailed,
          parameters: {'flow': 'fallback_link', 'reason': 'open_url_failed'},
        );
      }
      return;
    }

    if (decision == UpdateDecision.immediateRequired) {
      final res = await _play.performImmediateUpdate();
      if (res == PlayUpdateResult.ok) {
        _state = _state.copyWith(isBusy: false);
        return;
      }
      final err = _mapError(res);
      // If user cancels or update fails, keep the blocking screen visible.
      _state = _state.copyWith(
        decision: UpdateDecision.immediateRequired,
        isBusy: false,
        errorKind: err,
      );
      await _analytics.logEvent(
        AnalyticsEvent.updateFailed,
        parameters: {'flow': 'immediate', 'reason': err.name},
      );
      return;
    }

    if (decision == UpdateDecision.flexibleAvailable) {
      final res = await _play.startFlexibleUpdate();
      if (res == PlayUpdateResult.ok) {
        _state = _state.copyWith(
          decision: UpdateDecision.flexibleReadyToRestart,
          isBusy: false,
        );
        return;
      }
      final err = _mapError(res);
      _state = _state.copyWith(isBusy: false, errorKind: err);
      await _analytics.logEvent(
        AnalyticsEvent.updateFailed,
        parameters: {'flow': 'flexible', 'reason': err.name},
      );
    }
  }

  Future<void> restartToCompleteUpdate() async {
    _state = _state.copyWith(isBusy: true);
    final res = await _play.completeUpdate();
    if (res == PlayUpdateResult.ok) {
      _state = const InAppUpdateState(decision: UpdateDecision.none);
      return;
    }
    final err = _mapError(res);
    _state = _state.copyWith(isBusy: false, errorKind: err);
    await _analytics.logEvent(
      AnalyticsEvent.updateFailed,
      parameters: {'flow': 'complete_update', 'reason': err.name},
    );
  }

  static UpdateErrorKind _mapError(PlayUpdateResult r) {
    return switch (r) {
      PlayUpdateResult.ok => UpdateErrorKind.none,
      PlayUpdateResult.cancelled => UpdateErrorKind.cancelled,
      PlayUpdateResult.noSpace => UpdateErrorKind.noSpace,
      PlayUpdateResult.noNetwork => UpdateErrorKind.noNetwork,
      PlayUpdateResult.unavailable => UpdateErrorKind.unavailable,
      PlayUpdateResult.failed => UpdateErrorKind.unknown,
    };
  }
}
