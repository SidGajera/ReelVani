import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'onboarding_controller.dart';
import 'token_store.dart';

const _kAppLocaleKey = 'rv_app_locale_v1';
const List<String> kSupportedLocaleCodes = ['en', 'hi', 'gu', 'mr'];

/// Persists and applies the user's selected locale (en, hi, gu, mr) immediately across the app.
final StateNotifierProvider<LocaleController, Locale> localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) {
  final ctrl = LocaleController(ref.watch(secureKvStoreProvider));
  Future.microtask(ctrl.hydrate);
  return ctrl;
});

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._store, [Locale initial = const Locale('en')]) : super(initial);

  final SecureKeyValueStore _store;

  Future<void> hydrate() async {
    final code = await _store.read(_kAppLocaleKey);
    if (code != null && kSupportedLocaleCodes.contains(code)) {
      state = Locale(code);
    }
  }

  Future<void> setLocaleCode(String code) async {
    if (!kSupportedLocaleCodes.contains(code)) return;
    state = Locale(code);
    await _store.write(_kAppLocaleKey, code);
  }
}
