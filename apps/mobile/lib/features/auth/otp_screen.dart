import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/sms_user_consent.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneE164,
    required this.resendSeconds,
    required this.isSubmitting,
    required this.isLocked,
    required this.onVerify,
    required this.onResend,
    required this.onChangeNumber,
    this.serverErrorMessage,
    this.smsConsentService,
  });

  final String phoneE164;
  final int resendSeconds;
  final bool isSubmitting;
  final bool isLocked;
  final String? serverErrorMessage;
  final Future<void> Function(String code) onVerify;
  final Future<void> Function() onResend;
  final VoidCallback onChangeNumber;
  final SmsUserConsentService? smsConsentService;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _codeController = TextEditingController();
  late final SmsUserConsentService _smsService;
  String _digits = '';

  @override
  void initState() {
    super.initState();
    _smsService = widget.smsConsentService ?? PlatformSmsUserConsentService();
    _listenForSmsConsent();
  }

  Future<void> _listenForSmsConsent() async {
    final code = await _smsService.listenForOneTimeCode();
    if (mounted && code != null && code.length == 6) {
      _applyRawCode(code);
    }
  }

  void _applyRawCode(String raw) {
    final extracted = extractSixDigitOtp(raw) ?? raw.replaceAll(RegExp(r'\D'), '');
    final clipped = extracted.length > 6 ? extracted.substring(0, 6) : extracted;
    if (_codeController.text != clipped) {
      _codeController.value = TextEditingValue(
        text: clipped,
        selection: TextSelection.collapsed(offset: clipped.length),
      );
    }
    setState(() => _digits = clipped);
  }

  @override
  void dispose() {
    _smsService.stop();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSubmit = _digits.length == 6 && !widget.isSubmitting && !widget.isLocked;
    final canResend = widget.resendSeconds == 0 && !widget.isSubmitting && !widget.isLocked;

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
                  Text(l10n.otpTitle, style: AppTypeScale.display),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.otpSubtitle(widget.phoneE164), style: AppTypeScale.bodyMuted),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    key: const Key('otp_code_input'),
                    controller: _codeController,
                    enabled: !widget.isSubmitting && !widget.isLocked,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      // Accept paste of full SMS sentence so user can paste directly.
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        final maybe = extractSixDigitOtp(newValue.text);
                        if (maybe != null) {
                          return TextEditingValue(
                            text: maybe,
                            selection: TextSelection.collapsed(offset: maybe.length),
                          );
                        }
                        final d = newValue.text.replaceAll(RegExp(r'\D'), '');
                        final clipped = d.length > 6 ? d.substring(0, 6) : d;
                        return TextEditingValue(
                          text: clipped,
                          selection: TextSelection.collapsed(offset: clipped.length),
                        );
                      }),
                    ],
                    onChanged: (val) => setState(() => _digits = val),
                    style: AppTypeScale.heading.copyWith(letterSpacing: 6),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: l10n.otpCodeLabel,
                      helperText: l10n.otpPasteHint,
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                  ),
                  if (widget.serverErrorMessage != null && widget.serverErrorMessage!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      widget.serverErrorMessage!,
                      key: const Key('otp_server_error'),
                      style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    key: const Key('otp_submit_button'),
                    label: l10n.otpVerifyCta,
                    isLoading: widget.isSubmitting,
                    enabled: canSubmit,
                    onPressed: canSubmit ? () => widget.onVerify(_digits) : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    key: const Key('otp_resend_button'),
                    label: widget.resendSeconds > 0
                        ? l10n.otpResendIn(widget.resendSeconds)
                        : l10n.otpResendCta,
                    enabled: canResend,
                    onPressed: canResend ? widget.onResend : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: widget.isSubmitting ? null : widget.onChangeNumber,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                    ),
                    child: Text(l10n.otpChangeNumber),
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
