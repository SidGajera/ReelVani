import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/account_and_help_controllers.dart';
import '../../core/auth_controller.dart';
import '../../core/consent_controller.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/brand_memory_helpers.dart';
import '../onboarding/business_switcher_sheet.dart';

/// Your Studio (design P1-23): greeting by name, memory chips, continue editing,
/// recent videos, empty state for new users, and navigation to F6 screens.
class StudioShellScreen extends ConsumerStatefulWidget {
  const StudioShellScreen({super.key, this.userName});

  final String? userName;

  @override
  ConsumerState<StudioShellScreen> createState() => _StudioShellScreenState();
}

class _StudioShellScreenState extends ConsumerState<StudioShellScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(studioHomeProvider.notifier).load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final onboarding = ref.watch(onboardingControllerProvider);
    final home = ref.watch(studioHomeProvider);
    final displayName = widget.userName ?? auth.userName;
    final activeMemory = onboarding.activeMemory;
    final latestProject = home.projects.isNotEmpty ? home.projects.first : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.studioTitle),
        actions: [
          if (onboarding.businesses.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: BusinessSwitcherHeaderButton(
                onAddBusiness: () => context.push('/profile'),
                onEditBusiness: (_) => context.push('/profile'),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(studioHomeProvider.notifier).load(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.greetingByName(displayName), style: AppTypeScale.heading),
                if (activeMemory.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final item in activeMemory)
                        BrandChip(
                          label: formatMemoryChipLabel(l10n, item),
                          color: item.locked == true ? AppColors.accent : AppColors.ok,
                          softColor: item.locked == true ? AppColors.accentSoft : AppColors.okSoft,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                if (home.isLoading && home.projects.isEmpty)
                  const AppSkeleton(height: 96)
                else if (latestProject != null) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.studioContinueEditing, style: AppTypeScale.label),
                        const SizedBox(height: AppSpacing.xs),
                        Text(latestProject.title, style: AppTypeScale.heading),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          latestProject.status,
                          style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PrimaryButton(
                          label: l10n.studioContinueEditing,
                          onPressed: () => context.push('/editor/${latestProject.projectId}'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.studioRecentVideos, style: AppTypeScale.label),
                  const SizedBox(height: AppSpacing.sm),
                  for (final project in home.projects) ...[
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        minVerticalPadding: AppSpacing.sm,
                        leading: const Icon(Icons.movie_outlined, color: AppColors.ink2),
                        title: Text(project.title, style: AppTypeScale.body),
                        subtitle: Text(project.status, style: AppTypeScale.caption),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/editor/${project.projectId}'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ] else ...[
                  EmptyState(
                    title: l10n.emptyTitle,
                    body: l10n.studioEmptyBody,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrimaryButton(
                    label: l10n.navImport,
                    onPressed: () => context.push('/import'),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    _StudioNavButton(
                      icon: Icons.video_library_outlined,
                      label: l10n.navImport,
                      onPressed: () => context.push('/import'),
                    ),
                    _StudioNavButton(
                      icon: Icons.videocam_outlined,
                      label: l10n.navRecord,
                      onPressed: () => context.push('/record'),
                    ),
                    _StudioNavButton(
                      icon: Icons.cloud_upload_outlined,
                      label: l10n.navUploads,
                      onPressed: () => context.push('/uploads'),
                    ),
                    _StudioNavButton(
                      icon: Icons.folder_outlined,
                      label: l10n.navGallery,
                      onPressed: () => context.push('/gallery'),
                    ),
                    _StudioNavButton(
                      icon: Icons.workspace_premium_outlined,
                      label: l10n.navPlans,
                      onPressed: () => context.push('/plans'),
                    ),
                    _StudioNavButton(
                      icon: Icons.help_outline,
                      label: l10n.navHelp,
                      onPressed: () => context.push('/help'),
                    ),
                    _StudioNavButton(
                      icon: Icons.person_outline,
                      label: l10n.navAccount,
                      onPressed: () => context.push('/account'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    _StudioNavButton(
                      icon: Icons.storefront_outlined,
                      label: l10n.businessSectionTitle,
                      onPressed: () => context.push('/profile'),
                    ),
                    _StudioNavButton(
                      icon: Icons.image_outlined,
                      label: l10n.manageLogoCta,
                      onPressed: () => context.push('/onboarding/logo'),
                    ),
                    _StudioNavButton(
                      icon: Icons.auto_awesome_outlined,
                      label: l10n.manageMemoryCta,
                      onPressed: () => context.push('/brand-memory'),
                    ),
                  ],
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.debugMenuTitle, style: AppTypeScale.label),
                        const SizedBox(height: AppSpacing.sm),
                        SecondaryButton(
                          label: l10n.debugLogout,
                          onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SecondaryButton(
                          label: l10n.debugLogoutAll,
                          onPressed: () =>
                              ref.read(authControllerProvider.notifier).logoutAllDevices(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SecondaryButton(
                          key: const Key('btn_debug_test_crash'),
                          label: l10n.debugTestCrash,
                          onPressed: () =>
                              ref.read(analyticsServiceProvider).triggerDebugTestCrash(),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.reassuranceLine,
                  style: AppTypeScale.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioNavButton extends StatelessWidget {
  const _StudioNavButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.minTouchTarget,
        ),
      ),
    );
  }
}
