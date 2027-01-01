import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/logo_picker.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'brand_memory_helpers.dart';

/// Logo step (P1-01b): pick from gallery or camera, square crop, upload via shared
/// resumable UploadService, and display returned WCAG AA brand tint as a chip preview.
class LogoStepScreen extends ConsumerStatefulWidget {
  const LogoStepScreen({super.key, this.onContinue});

  final VoidCallback? onContinue;

  @override
  ConsumerState<LogoStepScreen> createState() => _LogoStepScreenState();
}

class _LogoStepScreenState extends ConsumerState<LogoStepScreen> {
  PickedLogo? _selectedLogo;
  String? _statusNote;

  Future<void> _pickAndUpload(LogoSource source) async {
    final l10n = AppLocalizations.of(context);
    final active = ref.read(onboardingControllerProvider).activeBusiness;
    if (active == null) return;

    final picker = ref.read(logoPickerServiceProvider);
    final picked = await picker.pickAndCropSquare(source);
    if (picked == null) {
      if (mounted) {
        setState(() => _statusNote = l10n.logoPickerUnavailable);
      }
      return;
    }

    setState(() {
      _selectedLogo = picked;
      _statusNote = null;
    });

    final tint = await ref
        .read(onboardingControllerProvider.notifier)
        .uploadLogo(businessId: active.id, logo: picked);
    if (tint != null && mounted) {
      AppToast.show(context, message: l10n.savedToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final state = ref.watch(onboardingControllerProvider);
    final active = state.activeBusiness;
    final displayName = state.profile?.firstName?.trim().isNotEmpty == true
        ? state.profile!.firstName!.trim()
        : auth.userName;
    final tintHex = state.lastUploadedBrandTintHex ?? active?.brandTintHex ?? '#059669';
    final tintColor = parseBrandHex(tintHex);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.logoScreenTitle)),
      body: SafeArea(
        child: active == null
            ? EmptyState(title: l10n.emptyTitle, body: l10n.noBusinessesYet)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(displayName), style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.logoScreenSubtitle, style: AppTypeScale.bodyMuted),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: AppColors.bg,
                              borderRadius: BorderRadius.circular(AppRadius.card),
                              border: Border.all(color: tintColor, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: state.isUploadingLogo
                                ? ProgressRing(progress: state.logoUploadProgress)
                                : _selectedLogo != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(AppRadius.card - 2),
                                        child: Image.memory(
                                          _selectedLogo!.bytes,
                                          width: 136,
                                          height: 136,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.storefront_outlined,
                                            size: 56,
                                            color: tintColor,
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        Icons.storefront_outlined,
                                        size: 56,
                                        color: tintColor,
                                      ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            state.isUploadingLogo ? l10n.logoUploading : l10n.logoCropNote,
                            style: AppTypeScale.caption,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(l10n.logoTintPreviewLabel, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.sm),
                          BrandChip(
                            label: '${l10n.tailoredPreviewMark(active.name)} ($tintHex)',
                            color: tintColor,
                            softColor: tintColor.withValues(alpha: 0.12),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SecondaryButton(
                            label: l10n.logoPickGallery,
                            enabled: !state.isUploadingLogo,
                            onPressed: () => _pickAndUpload(LogoSource.gallery),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SecondaryButton(
                            label: l10n.logoPickCamera,
                            enabled: !state.isUploadingLogo,
                            onPressed: () => _pickAndUpload(LogoSource.camera),
                          ),
                          if (_statusNote != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _statusNote!,
                              style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              state.errorMessage!,
                              style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: l10n.logoSkipForNow,
                      enabled: !state.isUploadingLogo,
                      onPressed: widget.onContinue,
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
