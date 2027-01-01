import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/editor_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Policy Shield sheet (P1-15 / P1-16): displays clear/warn/block findings and fix suggestions.
/// NEVER modifies caption text automatically.
class PolicyShieldSheet extends ConsumerWidget {
  const PolicyShieldSheet({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(projectId));
    final policy = st.policyCheck;
    final ctrl = ref.read(editorControllerProvider(projectId).notifier);

    final statusLabel = switch (policy?.result) {
      PolicyCheckResponseResultEnum.block => l10n.policyBlock,
      PolicyCheckResponseResultEnum.warn => l10n.policyWarn,
      _ => l10n.policyClear,
    };
    final statusColor = switch (policy?.result) {
      PolicyCheckResponseResultEnum.block => AppColors.danger,
      PolicyCheckResponseResultEnum.warn => AppColors.accent,
      _ => AppColors.ok,
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.policyShieldTitle, style: AppTypeScale.heading),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.policyNeverAutoEdit, style: AppTypeScale.caption),
            const SizedBox(height: AppSpacing.md),
            if (policy != null) ...[
              BrandChip(
                label: statusLabel,
                color: statusColor,
                softColor: statusColor.withValues(alpha: 0.12),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final finding in policy.findings) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        finding.title,
                        style: AppTypeScale.label.copyWith(
                          color: finding.severity == PolicyFindingResponseSeverityEnum.block
                              ? AppColors.danger
                              : AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(finding.message, style: AppTypeScale.bodyMuted),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.policySuggestionLabel(finding.suggestion),
                        style: AppTypeScale.caption.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              key: const Key('btn_run_policy_check'),
              label: l10n.policyCheckCta,
              isLoading: st.isCheckingPolicy,
              onPressed: ctrl.runPolicyShield,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.reassuranceLine,
              style: AppTypeScale.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Plan-aware Export quality sheet (Free keeps watermark, Studio exports watermark-free 1080p).
class ExportQualitySheet extends ConsumerStatefulWidget {
  const ExportQualitySheet({super.key, required this.projectId, this.onSaved});

  final String projectId;
  final VoidCallback? onSaved;

  @override
  ConsumerState<ExportQualitySheet> createState() => _ExportQualitySheetState();
}

class _ExportQualitySheetState extends ConsumerState<ExportQualitySheet> {
  OutputSettingsAspectRatioEnum _ratio = OutputSettingsAspectRatioEnum.n9colon16;
  OutputSettingsFpsEnum _fps = OutputSettingsFpsEnum.number30;
  bool _seeded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    if (!_seeded) {
      _ratio = st.edl.output?.aspectRatio ?? OutputSettingsAspectRatioEnum.n9colon16;
      _fps = st.edl.output?.fps ?? OutputSettingsFpsEnum.number30;
      _seeded = true;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.exportQualityTitle, style: AppTypeScale.heading),
            const SizedBox(height: AppSpacing.md),
            BrandChip(
              label: st.isStudioPlan ? l10n.exportPlanStudioNote : l10n.exportPlanFreeNote,
              color: st.isStudioPlan ? AppColors.ok : AppColors.accent,
              softColor: st.isStudioPlan ? AppColors.okSoft : AppColors.accentSoft,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.exportAspectRatio, style: AppTypeScale.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: const Text('9:16'),
                  selected: _ratio == OutputSettingsAspectRatioEnum.n9colon16,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) =>
                      setState(() => _ratio = OutputSettingsAspectRatioEnum.n9colon16),
                ),
                ChoiceChip(
                  label: const Text('1:1'),
                  selected: _ratio == OutputSettingsAspectRatioEnum.n1colon1,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) =>
                      setState(() => _ratio = OutputSettingsAspectRatioEnum.n1colon1),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.exportFpsLabel, style: AppTypeScale.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: const Text('24 fps'),
                  selected: _fps == OutputSettingsFpsEnum.number24,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _fps = OutputSettingsFpsEnum.number24),
                ),
                ChoiceChip(
                  label: const Text('30 fps'),
                  selected: _fps == OutputSettingsFpsEnum.number30,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _fps = OutputSettingsFpsEnum.number30),
                ),
                ChoiceChip(
                  label: const Text('60 fps'),
                  selected: _fps == OutputSettingsFpsEnum.number60,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _fps = OutputSettingsFpsEnum.number60),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              key: const Key('btn_save_export_quality'),
              label: l10n.exportSaveQualityCta,
              onPressed: () {
                ref
                    .read(editorControllerProvider(widget.projectId).notifier)
                    .setExportQuality(aspectRatio: _ratio, fps: _fps);
                widget.onSaved?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
