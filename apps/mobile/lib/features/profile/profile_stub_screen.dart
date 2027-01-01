import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Placeholder reached when signed in with no profile yet (full form arrives in F2).
class ProfileStubScreen extends ConsumerWidget {
  const ProfileStubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.profileStubTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.profileStubTitle, style: AppTypeScale.heading),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.profileStubBody, style: AppTypeScale.bodyMuted),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(l10n.debugMenuTitle, style: AppTypeScale.label),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: l10n.debugLogout,
                    onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: l10n.debugLogoutAll,
                    onPressed: () => ref.read(authControllerProvider.notifier).logoutAllDevices(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
