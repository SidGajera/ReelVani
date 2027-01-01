import 'package:flutter/material.dart';
import '../../core/media_services.dart';
import '../../core/upload_queue.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

String localizeRejectReason(AppLocalizations l10n, AssetRejectReason reason) {
  return switch (reason) {
    AssetRejectReason.notAVideo => l10n.rejectNotAVideo,
    AssetRejectReason.tooLong => l10n.rejectTooLong,
    AssetRejectReason.tooLarge => l10n.rejectTooLarge,
    AssetRejectReason.corrupted => l10n.rejectCorrupted,
    AssetRejectReason.unsupported => l10n.rejectUnsupported,
  };
}

String localizeQueueState(AppLocalizations l10n, UploadQueueItemState state) {
  return switch (state) {
    UploadQueueItemState.queued => l10n.stateQueued,
    UploadQueueItemState.waitingWifi => l10n.stateWaitingWifi,
    UploadQueueItemState.uploading => l10n.stateUploading,
    UploadQueueItemState.paused => l10n.statePaused,
    UploadQueueItemState.verifying => l10n.stateVerifying,
    UploadQueueItemState.ready => l10n.stateReady,
    UploadQueueItemState.rejected => l10n.stateRejected,
    UploadQueueItemState.failed => l10n.stateFailed,
    UploadQueueItemState.cancelled => l10n.stateCancelled,
  };
}

Color queueStateColor(UploadQueueItemState state) {
  return switch (state) {
    UploadQueueItemState.ready => AppColors.ok,
    UploadQueueItemState.rejected || UploadQueueItemState.failed => AppColors.danger,
    UploadQueueItemState.verifying || UploadQueueItemState.waitingWifi => AppColors.accent,
    UploadQueueItemState.uploading => AppColors.brand,
    _ => AppColors.ink2,
  };
}

Color queueStateSoftColor(UploadQueueItemState state) {
  return switch (state) {
    UploadQueueItemState.ready => AppColors.okSoft,
    UploadQueueItemState.rejected || UploadQueueItemState.failed => AppColors.dangerSoft,
    UploadQueueItemState.verifying || UploadQueueItemState.waitingWifi => AppColors.accentSoft,
    _ => AppColors.bg,
  };
}
