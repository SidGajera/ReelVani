import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/consent_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// First-run privacy consent sheet: two toggles defaulting OFF until accepted.
class ConsentSheet extends ConsumerStatefulWidget {
  const ConsentSheet({super.key, this.onDone});

  final VoidCallback? onDone;

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) => ConsentSheet(onDone: () => Navigator.of(ctx).pop()),
    );
  }

  @override
  ConsumerState<ConsentSheet> createState() => _ConsentSheetState();
}

class _ConsentSheetState extends ConsumerState<ConsentSheet> {
  bool _analytics = false;
  bool _crash = false;

  Future<void> _save() async {
    await ref.read(consentControllerProvider.notifier).saveChoices(
          analyticsEnabled: _analytics,
          crashReportsEnabled: _crash,
        );
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.consentTitle, style: AppTypeScale.heading),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.consentBody, style: AppTypeScale.bodyMuted),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              key: const Key('toggle_consent_analytics'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.consentAnalyticsLabel, style: AppTypeScale.label),
              subtitle: Text(l10n.consentAnalyticsDesc, style: AppTypeScale.caption),
              value: _analytics,
              onChanged: (v) => setState(() => _analytics = v),
            ),
            SwitchListTile(
              key: const Key('toggle_consent_crash'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.consentCrashLabel, style: AppTypeScale.label),
              subtitle: Text(l10n.consentCrashDesc, style: AppTypeScale.caption),
              value: _crash,
              onChanged: (v) => setState(() => _crash = v),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              key: const Key('btn_consent_save'),
              label: l10n.consentSaveCta,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
