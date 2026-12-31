import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design/components/inputs_and_buttons.dart';
import '../design/components/surfaces_and_feedback.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';

/// Compare semantic versions `a < b`. Returns true when `current` is strictly below `minimum`.
bool isVersionBelowMinimum(String current, String minimum) {
  List<int> parse(String raw) => raw
      .split('.')
      .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
      .toList();
  final a = parse(current);
  final b = parse(minimum);
  final len = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    final av = i < a.length ? a[i] : 0;
    final bv = i < b.length ? b[i] : 0;
    if (av < bv) return true;
    if (av > bv) return false;
  }
  return false;
}

class ForceUpdateState {
  const ForceUpdateState({
    this.required = false,
    this.updateUrl,
    this.message,
  });

  final bool required;
  final String? updateUrl;
  final String? message;
}

class ForceUpdateNotifier extends StateNotifier<ForceUpdateState> {
  ForceUpdateNotifier() : super(const ForceUpdateState());

  void requireUpdate({String? updateUrl, String? message}) {
    state = ForceUpdateState(required: true, updateUrl: updateUrl, message: message);
  }

  void clear() {
    state = const ForceUpdateState();
  }
}

final forceUpdateProvider =
    StateNotifierProvider<ForceUpdateNotifier, ForceUpdateState>((ref) {
  return ForceUpdateNotifier();
});

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({
    super.key,
    this.updateUrl,
    this.customMessage,
  });

  final String? updateUrl;
  final String? customMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.system_update, size: 48, color: AppColors.brand),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.updateRequiredTitle,
                    style: AppTypeScale.display,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    customMessage ?? l10n.updateRequiredBody,
                    style: AppTypeScale.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: l10n.updateNowCta,
                    onPressed: () async {
                      final target = updateUrl;
                      if (target != null && target.isNotEmpty) {
                        final uri = Uri.tryParse(target);
                        if (uri != null) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
