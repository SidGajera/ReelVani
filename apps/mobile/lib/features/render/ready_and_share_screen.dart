import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/auth_controller.dart';
import '../../core/render_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// P1-19 / P1-22: Ready outputs preview, MediaStore gallery download (no Android 10+
/// storage permission), worker ZIP download for sets, Wi-Fi hint, system share sheet
/// for 6 platforms, and 7-day signed short link copy. NEVER auto-posts.
class ReadyAndShareScreen extends ConsumerWidget {
  const ReadyAndShareScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final st = ref.watch(renderControllerProvider);
    final ctrl = ref.read(renderControllerProvider.notifier);
    final doneOutputs = (st.activeJob?.outputs?.toList() ?? const [])
        .where((o) => o.state == JobOutputItemStateEnum.done && o.assetId != null)
        .toList();
    final primaryAssetId = doneOutputs.isNotEmpty ? doneOutputs.first.assetId : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.readyTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.readyMediaStoreNote, style: AppTypeScale.caption),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.readyWifiHint, style: AppTypeScale.caption),
              const SizedBox(height: AppSpacing.lg),
              for (final out in doneOutputs) ...[
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: AppColors.ok),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(out.kind, style: AppTypeScale.label)),
                      const SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        width: 118,
                        child: SecondaryButton(
                          label: l10n.readyDownloadCta,
                          onPressed: () => ctrl.downloadOutputToGallery(
                            assetId: out.assetId!,
                            filename: '${out.kind}.mp4',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (doneOutputs.length > 1) ...[
                const SizedBox(height: AppSpacing.xs),
                SecondaryButton(
                  key: const Key('btn_download_all_zip'),
                  label: l10n.readyDownloadZipCta,
                  onPressed: () async {
                    final ok = await ctrl.requestZipDownload(jobId);
                    if (ok && context.mounted) {
                      AppToast.show(context, message: l10n.readyZipQueuedToast);
                    }
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.shareTitle, style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final p in [
                          ('whatsapp', l10n.shareWhatsApp),
                          ('instagram', l10n.shareInstagram),
                          ('facebook', l10n.shareFacebook),
                          ('youtube', l10n.shareYouTube),
                          ('linkedin', l10n.shareLinkedIn),
                          ('telegram', l10n.shareTelegram),
                        ])
                          BrandChip(
                            label: p.$2,
                            color: AppColors.ink,
                            softColor: AppColors.bg,
                            onTap: primaryAssetId == null
                                ? null
                                : () => ctrl.shareToPlatform(
                                      platform: p.$1,
                                      assetId: primaryAssetId,
                                      title: l10n.appName,
                                    ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      key: const Key('btn_copy_share_link'),
                      label: l10n.shareCopyLinkCta,
                      enabled: primaryAssetId != null,
                      onPressed: primaryAssetId == null
                          ? null
                          : () async {
                              final url = await ctrl.createAndCopyShareLink(primaryAssetId);
                              if (url != null && context.mounted) {
                                AppToast.show(context, message: l10n.shareLinkCopied);
                              }
                            },
                    ),
                  ],
                ),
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
