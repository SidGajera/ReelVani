import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/render_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// P1-17: Generate options with plan-aware defaults, API quota left (disabled when 0),
/// notification permission rationale + FCM registration, and idempotent Generate CTA.
class GenerateOptionsScreen extends ConsumerStatefulWidget {
  const GenerateOptionsScreen({
    super.key,
    required this.projectId,
    this.onJobCreated,
  });

  final String projectId;
  final ValueChanged<String>? onJobCreated;

  @override
  ConsumerState<GenerateOptionsScreen> createState() => _GenerateOptionsScreenState();
}

class _GenerateOptionsScreenState extends ConsumerState<GenerateOptionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(renderControllerProvider.notifier).loadUsageAndDefaults();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final st = ref.watch(renderControllerProvider);
    final ctrl = ref.read(renderControllerProvider.notifier);
    final opts = st.options;
    final left = st.quotaLeft;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.generateTitle)),
      body: SafeArea(
        child: st.isLoadingUsage
            ? const Center(child: ProgressRing(progress: 0.0, isLoading: true))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.generateSubtitle, style: AppTypeScale.bodyMuted),
                    const SizedBox(height: AppSpacing.md),

                    // Quota status pill
                    BrandChip(
                      key: const Key('chip_quota_status'),
                      label: left == null
                          ? l10n.generateQuotaUnlimited
                          : l10n.generateQuotaLeft(left),
                      color: left == 0 ? AppColors.danger : AppColors.ok,
                      softColor: left == 0 ? AppColors.dangerSoft : AppColors.okSoft,
                    ),
                    if (left == 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.generateQuotaZeroMessage,
                        style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(
                        children: [
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateReel916, style: AppTypeScale.label),
                            value: true,
                            onChanged: null, // Always on
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateSquare11, style: AppTypeScale.label),
                            value: opts.square11 ?? false,
                            onChanged: (v) =>
                                ctrl.updateOptions(opts.rebuild((b) => b..square11 = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateCoverLogo, style: AppTypeScale.label),
                            value: opts.coverWithLogo ?? false,
                            onChanged: (v) => ctrl.updateOptions(
                                opts.rebuild((b) => b..coverWithLogo = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateSrt, style: AppTypeScale.label),
                            value: opts.srt ?? false,
                            onChanged: (v) =>
                                ctrl.updateOptions(opts.rebuild((b) => b..srt = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateMp3, style: AppTypeScale.label),
                            value: opts.mp3 ?? false,
                            onChanged: (v) =>
                                ctrl.updateOptions(opts.rebuild((b) => b..mp3 = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateHindi, style: AppTypeScale.label),
                            value: opts.hindiVersion ?? false,
                            onChanged: (v) => ctrl.updateOptions(
                                opts.rebuild((b) => b..hindiVersion = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateEnglish, style: AppTypeScale.label),
                            value: opts.englishVersion ?? false,
                            onChanged: (v) => ctrl.updateOptions(
                                opts.rebuild((b) => b..englishVersion = v ?? false)),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.generateHookVariants, style: AppTypeScale.label),
                            value: opts.hookVariants ?? false,
                            onChanged: (v) => ctrl.updateOptions(
                                opts.rebuild((b) => b..hookVariants = v ?? false)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),
                    // Notification permission rationale + push token registration (F5)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.notifPromptTitle, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.xs),
                          Text(l10n.notifPromptBody, style: AppTypeScale.caption),
                          const SizedBox(height: AppSpacing.sm),
                          st.notificationGranted
                              ? BrandChip(
                                  label: l10n.notifEnabledBadge,
                                  color: AppColors.ok,
                                  softColor: AppColors.okSoft,
                                )
                              : SecondaryButton(
                                  key: const Key('btn_allow_notifications'),
                                  label: l10n.notifAllowCta,
                                  onPressed: ctrl.requestNotificationsAndRegisterPush,
                                ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      key: const Key('btn_generate_now'),
                      label: l10n.generateCta,
                      isLoading: st.isGenerating,
                      enabled: st.canGenerate,
                      errorText: left == 0 ? l10n.generateQuotaZeroMessage : null,
                      onPressed: () async {
                        final jobId = await ctrl.generate(projectId: widget.projectId);
                        if (jobId != null && context.mounted) {
                          widget.onJobCreated?.call(jobId);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.reassuranceLine,
                      style: AppTypeScale.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
