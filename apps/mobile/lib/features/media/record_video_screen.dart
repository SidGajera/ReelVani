import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/media_services.dart';
import '../../core/upload_queue.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// P1-04 / P1-05: In-app portrait camera screen with permission rationale,
/// timer (0s/3s/10s), flip camera, flash toggle, 9:16 obsidian stage, and safe saving.
class RecordVideoScreen extends ConsumerStatefulWidget {
  const RecordVideoScreen({super.key, this.onRecorded});

  final VoidCallback? onRecorded;

  @override
  ConsumerState<RecordVideoScreen> createState() => _RecordVideoScreenState();
}

class _RecordVideoScreenState extends ConsumerState<RecordVideoScreen> {
  CameraPermissionStatus _permissions =
      const CameraPermissionStatus(cameraGranted: false, microphoneGranted: false);
  bool _checked = false;
  bool _isRecording = false;
  bool _frontCamera = false;
  int _timerSeconds = 0;
  FlashModeOption _flash = FlashModeOption.off;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    Future.microtask(_checkPermissions);
  }

  Future<void> _checkPermissions() async {
    final svc = ref.read(cameraRecorderServiceProvider);
    final status = await svc.checkPermissions();
    if (!mounted) return;
    setState(() {
      _permissions = status;
      _checked = true;
    });
  }

  Future<void> _requestPermissions() async {
    final l10n = AppLocalizations.of(context);
    final svc = ref.read(cameraRecorderServiceProvider);
    final status = await svc.requestPermissions();
    if (!mounted) return;
    setState(() {
      _permissions = status;
      _statusNote = status.allGranted ? null : l10n.recordPermissionUnavailable;
    });
  }

  void _cycleTimer() {
    setState(() {
      _timerSeconds = switch (_timerSeconds) {
        0 => 3,
        3 => 10,
        _ => 0,
      };
    });
  }

  void _cycleFlash() {
    setState(() {
      _flash = switch (_flash) {
        FlashModeOption.off => FlashModeOption.on,
        FlashModeOption.on => FlashModeOption.auto,
        FlashModeOption.auto => FlashModeOption.off,
      };
    });
  }

  Future<void> _toggleRecord() async {
    final l10n = AppLocalizations.of(context);
    if (_isRecording) {
      setState(() => _isRecording = false);
      return;
    }
    setState(() => _isRecording = true);
    final clip = await ref.read(cameraRecorderServiceProvider).recordClip(
          countdownSeconds: _timerSeconds,
          frontCamera: _frontCamera,
          flashMode: _flash,
        );
    if (!mounted) return;
    setState(() => _isRecording = false);
    if (clip == null) {
      setState(() => _statusNote = l10n.recordPermissionUnavailable);
      return;
    }
    final queue = ref.read(uploadQueueProvider.notifier);
    final added = await queue.enqueueClips([clip]);
    for (final item in added) {
      if (item.state == UploadQueueItemState.queued) {
        queue.processItem(item.id);
      }
    }
    if (mounted) widget.onRecorded?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final flashLabel = switch (_flash) {
      FlashModeOption.on => l10n.recordFlashOn,
      FlashModeOption.auto => l10n.recordFlashAuto,
      FlashModeOption.off => l10n.recordFlashOff,
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.recordTitle)),
      body: SafeArea(
        child: !_checked
            ? const Center(child: ProgressRing(progress: 0.0, isLoading: true))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.md),
                    if (!_permissions.allGranted) ...[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(Icons.videocam_outlined, size: 40, color: AppColors.accent),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.recordPermissionTitle,
                              style: AppTypeScale.heading,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.recordPermissionBody,
                              style: AppTypeScale.bodyMuted,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            PrimaryButton(
                              key: const Key('btn_grant_camera_permission'),
                              label: l10n.recordGrantPermissionCta,
                              onPressed: _requestPermissions,
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Obsidian #0B0F19 strictly around the 9:16 video stage.
                      AspectRatio(
                        aspectRatio: 9 / 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.stage,
                            borderRadius: BorderRadius.circular(AppRadius.stage),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                margin: const EdgeInsets.all(AppSpacing.xl),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                              Positioned(
                                top: AppSpacing.md,
                                child: Text(
                                  l10n.recordSafeZoneLabel,
                                  style: AppTypeScale.caption.copyWith(color: Colors.white70),
                                ),
                              ),
                              Icon(
                                _frontCamera ? Icons.camera_front : Icons.camera_rear,
                                size: 56,
                                color: Colors.white54,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          BrandChip(
                            key: const Key('btn_record_timer'),
                            label: '${l10n.recordTimerLabel}: ${l10n.recordTimerValue(_timerSeconds)}',
                            color: AppColors.ink,
                            softColor: AppColors.surface,
                            onTap: _cycleTimer,
                          ),
                          BrandChip(
                            key: const Key('btn_record_flip'),
                            label: l10n.recordFlipCamera,
                            color: AppColors.ink,
                            softColor: AppColors.surface,
                            onTap: () => setState(() => _frontCamera = !_frontCamera),
                          ),
                          BrandChip(
                            key: const Key('btn_record_flash'),
                            label: '${l10n.recordFlashLabel}: $flashLabel',
                            color: AppColors.ink,
                            softColor: AppColors.surface,
                            onTap: _cycleFlash,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        key: const Key('btn_record_toggle'),
                        label: _isRecording ? l10n.recordStopCta : l10n.recordStartCta,
                        onPressed: _toggleRecord,
                      ),
                    ],
                    if (_statusNote != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _statusNote!,
                        style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.recordSafeSaveNote,
                      style: AppTypeScale.caption,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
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
