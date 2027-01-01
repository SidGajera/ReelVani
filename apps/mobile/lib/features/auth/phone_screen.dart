import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _normalizeIndianPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
    return null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final e164 = _normalizeIndianPhone(_phoneController.text);
    if (e164 == null) {
      setState(() => _localError = l10n.phoneInvalidError);
      return;
    }
    setState(() => _localError = null);
    final ok = await ref.read(authControllerProvider.notifier).requestOtp(e164);
    if (ok && mounted) {
      context.push('/sign-in/otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final serverErr = auth.errorCode == 'session_revoked'
        ? l10n.errorSessionRevoked
        : auth.serverErrorMessage;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.signInTitle, style: AppTypeScale.display),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.signInSubtitle, style: AppTypeScale.bodyMuted),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                          minWidth: 64,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          border: Border.all(color: AppColors.line),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Text('+91', style: AppTypeScale.label),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: l10n.phoneLabel,
                          hintText: l10n.phoneHint,
                          controller: _phoneController,
                          errorText: _localError,
                          enabled: !auth.isSubmitting,
                          onChanged: (_) {
                            if (_localError != null) setState(() => _localError = null);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (serverErr != null && serverErr.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      serverErr,
                      style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: l10n.sendOtpCta,
                    isLoading: auth.isSubmitting,
                    onPressed: _submit,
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
        ),
      ),
    );
  }
}
