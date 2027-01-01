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

/// P1-02 / P1-03: Pick one or many videos from gallery, show duration and size,
/// reject invalid clips on device before upload (no device compression in pilot).
class ImportVideosScreen extends ConsumerStatefulWidget {
  const ImportVideosScreen({
    super.key,
    this.onOpenQueue,
    this.limits = const VideoValidationLimits(),
  });

  final VoidCallback? onOpenQueue;
  final VideoValidationLimits limits;

  @override
  ConsumerState<ImportVideosScreen> createState() => _ImportVideosScreenState();
}

class _ImportVideosScreenState extends ConsumerState<ImportVideosScreen> {
  final List<PickedVideoClip> _picked = [];
  String? _statusNote;

  Future<void> _pickFromGallery() async {
    final l10n = AppLocalizations.of(context);
    final picker = ref.read(galleryVideoPickerProvider);
    final clips = await picker.pickVideos();
    if (!mounted) return;
    if (clips.isEmpty) {
      setState(() => _statusNote = l10n.importPickerUnavailable);
      return;
    }
    setState(() {
      _picked.addAll(clips);
      _statusNote = null;
    });
  }

  Future<void> _enqueueSelected() async {
    if (_picked.isEmpty) return;
    final queue = ref.read(uploadQueueProvider.notifier);
    final added = await queue.enqueueClips(List<PickedVideoClip>.from(_picked));
    for (final item in added) {
      if (item.state == UploadQueueItemState.queued) {
        queue.processItem(item.id);
      }
    }
    if (mounted) {
      setState(() => _picked.clear());
      widget.onOpenQueue?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final validCount =
        _picked.where((c) => validateVideoClip(c, limits: widget.limits) == null).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.importSubtitle, style: AppTypeScale.bodyMuted),
              const SizedBox(height: AppSpacing.md),
              BrandChip(
                label: l10n.importNoCompressionNote,
                color: AppColors.ok,
                softColor: AppColors.okSoft,
              ),
              const SizedBox(height: AppSpacing.lg),
              SecondaryButton(
                key: const Key('btn_pick_gallery_videos'),
                label: l10n.importPickCta,
                onPressed: _pickFromGallery,
              ),
              if (_statusNote != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _statusNote!,
                  style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (_picked.isEmpty)
                EmptyState(title: l10n.emptyTitle, body: l10n.importEmptyBody)
              else ...[
                for (var i = 0; i < _picked.length; i++) ...[
                  _PickedClipCard(
                    clip: _picked[i],
                    rejectReason: validateVideoClip(_picked[i], limits: widget.limits),
                    onRemove: () => setState(() => _picked.removeAt(i)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  key: const Key('btn_enqueue_selected_videos'),
                  label: l10n.importAddToQueueCta,
                  enabled: validCount > 0,
                  onPressed: _enqueueSelected,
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

class _PickedClipCard extends StatelessWidget {
  const _PickedClipCard({
    required this.clip,
    required this.rejectReason,
    required this.onRemove,
  });

  final PickedVideoClip clip;
  final AssetRejectReason? rejectReason;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBad = rejectReason != null;

    return AppCard(
      child: Row(
        children: [
          Icon(
            isBad ? Icons.error_outline : Icons.videocam_outlined,
            color: isBad ? AppColors.danger : AppColors.ok,
            size: 28,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(clip.filename, style: AppTypeScale.label),
                const SizedBox(height: 2),
                Text(
                  l10n.clipDurationSize(
                    formatDurationMs(clip.durationMs),
                    formatFileSizeBytes(clip.bytesSize),
                  ),
                  style: AppTypeScale.caption,
                ),
                if (isBad) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    localizeRejectReason(l10n, rejectReason!),
                    style: AppTypeScale.caption.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.cancelCta,
            onPressed: onRemove,
            icon: const Icon(Icons.close),
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
          ),
        ],
      ),
    );
  }
}
