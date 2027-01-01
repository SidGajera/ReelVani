import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/auth_controller.dart';
import '../../core/render_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// P1-18 / P1-20 / P1-21: Progress ring, stage checklist, per-output bars,
/// Keep editing while it renders, cancel dialog, offline last-known banner,
/// background poll pause/resume, and partial/failure Retry.
class RenderProgressScreen extends ConsumerStatefulWidget {
  const RenderProgressScreen({
    super.key,
    required this.jobId,
    this.projectId,
    this.onKeepEditing,
    this.onViewReady,
  });

  final String jobId;
  final String? projectId;
  final VoidCallback? onKeepEditing;
  final VoidCallback? onViewReady;

  @override
  ConsumerState<RenderProgressScreen> createState() => _RenderProgressScreenState();
}

class _RenderProgressScreenState extends ConsumerState<RenderProgressScreen>
    with WidgetsBindingObserver {
  RenderController? _renderCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _renderCtrl = ref.read(renderControllerProvider.notifier);
    Future.microtask(() {
      _renderCtrl?.startPolling(widget.jobId);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inBg = state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached;
    _renderCtrl?.setAppInBackground(inBg);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_renderCtrl?.mounted == true) {
      _renderCtrl?.stopPolling();
    }
    super.dispose();
  }

  Future<void> _confirmCancel() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.progressCancelConfirmTitle),
        content: Text(l10n.progressCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelCta),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.progressCancelCta,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(renderControllerProvider.notifier).cancelJob(widget.jobId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final st = ref.watch(renderControllerProvider);
    final ctrl = ref.read(renderControllerProvider.notifier);
    final job = st.activeJob;
    final pct = ((job?.progressPct ?? 0) / 100.0).clamp(0.0, 1.0);
    final state = job?.state;
    final isPartial = state == JobResponseStateEnum.partial;
    final isFailed = state == JobResponseStateEnum.failed;
    final isDone = state == JobResponseStateEnum.done;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
              if (st.isOffline) ...[
                const SizedBox(height: AppSpacing.sm),
                BrandChip(
                  key: const Key('banner_progress_offline'),
                  label: l10n.progressOfflineBanner,
                  color: AppColors.accent,
                  softColor: AppColors.accentSoft,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: ProgressRing(
                  progress: pct,
                  size: 112,
                  errorText: isFailed ? '!' : null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StageRow(label: l10n.progressStagePolicy, done: (job?.progressPct ?? 0) >= 10),
                    _StageRow(label: l10n.progressStageEdits, done: (job?.progressPct ?? 0) >= 25),
                    _StageRow(label: l10n.progressStageRender, done: (job?.progressPct ?? 0) >= 85),
                    _StageRow(label: l10n.progressStagePackage, done: isDone || isPartial),
                  ],
                ),
              ),
              if (job?.outputs != null && job!.outputs!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final out in job.outputs!) ...[
                        Row(
                          children: [
                            Expanded(child: Text(out.kind, style: AppTypeScale.label)),
                            Text(out.state.name, style: AppTypeScale.caption),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: ((out.progressPct ?? 0) / 100.0).clamp(0.0, 1.0),
                          color: out.state == JobOutputItemStateEnum.failed
                              ? AppColors.danger
                              : (out.state == JobOutputItemStateEnum.done
                                  ? AppColors.ok
                                  : AppColors.brand),
                          backgroundColor: AppColors.line,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
              ],
              if (isPartial) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.progressPartialTitle,
                  style: AppTypeScale.label.copyWith(color: AppColors.accent),
                ),
              ],
              if (isFailed) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  job?.friendlyMessage ?? l10n.progressFailedTitle,
                  style: AppTypeScale.label.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (isPartial || isFailed) ...[
                PrimaryButton(
                  key: const Key('btn_retry_failed_outputs'),
                  label: l10n.progressRetryFailedCta,
                  onPressed: () => ctrl.retryFailed(widget.jobId),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (isDone || isPartial) ...[
                PrimaryButton(
                  key: const Key('btn_view_ready_outputs'),
                  label: l10n.progressViewReadyCta,
                  onPressed: widget.onViewReady,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (!isDone && !isFailed && state != JobResponseStateEnum.cancelled) ...[
                SecondaryButton(
                  key: const Key('btn_keep_editing'),
                  label: l10n.progressKeepEditing,
                  onPressed: widget.onKeepEditing,
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  key: const Key('btn_cancel_render'),
                  onPressed: _confirmCancel,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(
                    l10n.progressCancelCta,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              ],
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

class _StageRow extends StatelessWidget {
  const _StageRow({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: done ? AppColors.ok : AppColors.ink3,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: AppTypeScale.bodyMuted)),
        ],
      ),
    );
  }
}
