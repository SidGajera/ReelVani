import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'analytics_and_crash.dart';
import 'onboarding_controller.dart';
import 'token_store.dart';

const _kConsentKey = 'rv_telemetry_consent_v1';

class ConsentState {
  const ConsentState({
    this.hydrated = false,
    this.decided = false,
    this.analyticsEnabled = false,
    this.crashReportsEnabled = false,
  });

  final bool hydrated;
  final bool decided;
  final bool analyticsEnabled;
  final bool crashReportsEnabled;

  ConsentState copyWith({
    bool? hydrated,
    bool? decided,
    bool? analyticsEnabled,
    bool? crashReportsEnabled,
  }) {
    return ConsentState(
      hydrated: hydrated ?? this.hydrated,
      decided: decided ?? this.decided,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
    );
  }
}

final Provider<AnalyticsService> analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(),
);

final StateNotifierProvider<ConsentController, ConsentState> consentControllerProvider =
    StateNotifierProvider<ConsentController, ConsentState>((ref) {
  final ctrl = ConsentController(
    store: ref.watch(secureKvStoreProvider),
    analytics: ref.watch(analyticsServiceProvider),
  );
  Future.microtask(ctrl.hydrate);
  return ctrl;
});

class ConsentController extends StateNotifier<ConsentState> {
  ConsentController({
    required SecureKeyValueStore store,
    required AnalyticsService analytics,
  })  : _store = store,
        _analytics = analytics,
        super(const ConsentState());

  final SecureKeyValueStore _store;
  final AnalyticsService _analytics;

  Future<void> hydrate() async {
    await _analytics.initKeys();
    final raw = await _store.read(_kConsentKey);
    if (raw == null || raw.isEmpty) {
      await _analytics.setAnalyticsCollectionEnabled(false);
      await _analytics.setCrashlyticsCollectionEnabled(false);
      state = const ConsentState(
        hydrated: true,
        decided: false,
        analyticsEnabled: false,
        crashReportsEnabled: false,
      );
      return;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final analyticsOn = decoded['analytics'] == true;
      final crashOn = decoded['crash'] == true;
      await _analytics.setAnalyticsCollectionEnabled(analyticsOn);
      await _analytics.setCrashlyticsCollectionEnabled(crashOn);
      state = ConsentState(
        hydrated: true,
        decided: true,
        analyticsEnabled: analyticsOn,
        crashReportsEnabled: crashOn,
      );
    } catch (_) {
      state = const ConsentState(hydrated: true, decided: false);
    }
  }

  Future<void> _save({
    required bool analyticsEnabled,
    required bool crashReportsEnabled,
  }) async {
    state = ConsentState(
      hydrated: true,
      decided: true,
      analyticsEnabled: analyticsEnabled,
      crashReportsEnabled: crashReportsEnabled,
    );
    await _analytics.setAnalyticsCollectionEnabled(analyticsEnabled);
    await _analytics.setCrashlyticsCollectionEnabled(crashReportsEnabled);
    await _store.write(
      _kConsentKey,
      jsonEncode({
        'analytics': analyticsEnabled,
        'crash': crashReportsEnabled,
      }),
    );
  }

  Future<void> saveChoices({
    required bool analyticsEnabled,
    required bool crashReportsEnabled,
  }) =>
      _save(
        analyticsEnabled: analyticsEnabled,
        crashReportsEnabled: crashReportsEnabled,
      );

  Future<void> setAnalyticsEnabled(bool enabled) => _save(
        analyticsEnabled: enabled,
        crashReportsEnabled: state.crashReportsEnabled,
      );

  Future<void> setCrashReportsEnabled(bool enabled) => _save(
        analyticsEnabled: state.analyticsEnabled,
        crashReportsEnabled: enabled,
      );
}
