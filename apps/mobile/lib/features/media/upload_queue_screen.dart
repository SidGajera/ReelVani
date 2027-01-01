import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/media_services.dart';
import '../../core/upload_queue.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'media_l10n_helpers.dart';

/// P1-06: Upload queue screen showing progress, pause, resume, cancel, retry,
/// Wi-Fi only toggle, background notification note, and asset verification states.
class UploadQueueScreen extends ConsumerWidget {
  const UploadQueueScreen({
    super.key,
    this.onCreateProject,
    this.onImportMore,
  });

  final VoidCallback? onCreateProject;
  final VoidCallback? onImportMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final queue = ref.watch(uploadQueueProvider);
    final hasReady = queue.readyItems.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.uploadQueueTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      key: const Key('switch_wifi_only'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.uploadQueueWifiOnly, style: AppTypeScale.label),
                      value: queue.wifiOnly,
                      onChanged: (v) => ref.read(uploadQueueProvider.notifier).setWifiOnly(v),
                    ),
                    Text(l10n.uploadQueueBgNote, style: AppTypeScale.caption),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (queue.items.isEmpty)
                EmptyState(
                  title: l10n.emptyTitle,
                  body: l10n.uploadQueueEmpty,
                  actionLabel: l10n.importPickCta,
                  onAction: onImportMore,
                )
              else ...[
                for (final item in queue.items) ...[
                  _QueueItemCard(item: item),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  key: const Key('btn_queue_create_project'),
                  label: l10n.createProjectCta,
                  enabled: hasReady,
                  onPressed: onCreateProject,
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

class _QueueItemCard extends ConsumerWidget {
  const _QueueItemCard({required this.item});

  final UploadQueueItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ctrl = ref.read(uploadQueueProvider.notifier);
    final color = queueStateColor(item.state);
    final soft = queueStateSoftColor(item.state);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: item.state == UploadQueueItemState.ready ? 1.0 : item.progress,
                size: 48,
                isLoading: item.state == UploadQueueItemState.verifying,
                errorText: (item.state == UploadQueueItemState.rejected ||
                        item.state == UploadQueueItemState.failed)
                    ? '!'
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.filename, style: AppTypeScale.label),
                    const SizedBox(height: 2),
                    Text(
                      l10n.clipDurationSize(
                        formatDurationMs(item.durationMs),
                        formatFileSizeBytes(item.totalBytes),
                      ),
                      style: AppTypeScale.caption,
                    ),
                  ],
                ),
              ),
              BrandChip(
                label: localizeQueueState(l10n, item.state),
                color: color,
                softColor: soft,
              ),
            ],
          ),
          if (item.rejectReason != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              localizeRejectReason(l10n, item.rejectReason!),
              style: AppTypeScale.caption.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (item.state == UploadQueueItemState.uploading ||
                  item.state == UploadQueueItemState.queued ||
                  item.state == UploadQueueItemState.waitingWifi)
                TextButton(
                  onPressed: () => ctrl.pause(item.id),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(l10n.actionPause),
                ),
              if (item.state == UploadQueueItemState.paused)
                TextButton(
                  onPressed: () async {
                    await ctrl.resume(item.id);
                    await ctrl.processItem(item.id);
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(l10n.actionResume),
                ),
              if (item.state == UploadQueueItemState.failed ||
                  item.state == UploadQueueItemState.cancelled)
                TextButton(
                  onPressed: () async {
                    await ctrl.retry(item.id);
                    await ctrl.processItem(item.id);
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(l10n.actionRetry),
                ),
              if (item.state != UploadQueueItemState.ready &&
                  item.state != UploadQueueItemState.rejected &&
                  item.state != UploadQueueItemState.cancelled)
                TextButton(
                  onPressed: () => ctrl.cancel(item.id),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(
                    l10n.actionCancel,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
