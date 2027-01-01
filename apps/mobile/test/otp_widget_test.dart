import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/sms_user_consent.dart';
import 'package:reelvani_mobile/design/theme.dart';
import 'package:reelvani_mobile/features/auth/otp_screen.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';

class _NoopSmsConsent implements SmsUserConsentService {
  @override
  Future<String?> listenForOneTimeCode() async => null;

  @override
  Future<void> stop() async {}
}

Widget _wrapOtp(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en')],
    home: child,
  );
}

void main() {
  testWidgets('OTP submit enables ONLY at exactly 6 digits and supports paste extraction', (tester) async {
    String? verifiedCode;
    await tester.pumpWidget(
      _wrapOtp(
        OtpScreen(
          phoneE164: '+919876543210',
          resendSeconds: 25,
          isSubmitting: false,
          isLocked: false,
          smsConsentService: _NoopSmsConsent(),
          onVerify: (c) async => verifiedCode = c,
          onResend: () async {},
          onChangeNumber: () {},
        ),
      ),
    );
    await tester.pump();

    // Resend timer text shown and disabled.
    expect(find.text('Resend code in 25s'), findsOneWidget);

    // 4 digits -> button disabled.
    await tester.enterText(find.byKey(const Key('otp_code_input')), '1234');
    await tester.pump();
    final btn4 = tester.widget<ElevatedButton>(
      find.descendant(
        of: find.byKey(const Key('otp_submit_button')),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(btn4.onPressed, isNull);

    // Paste full SMS sentence -> extracts 6 digits and enables submit.
    await tester.enterText(find.byKey(const Key('otp_code_input')), 'Your ReelVani code is 482910');
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byKey(const Key('otp_submit_button')),
      matching: find.byType(ElevatedButton),
    ));
    expect(verifiedCode, '482910');
  });

  testWidgets('OTP lockout shows server message and disables submit and resend', (tester) async {
    await tester.pumpWidget(
      _wrapOtp(
        OtpScreen(
          phoneE164: '+919876543210',
          resendSeconds: 0,
          isSubmitting: false,
          isLocked: true,
          serverErrorMessage: 'Too many wrong codes. Try again in 15 minutes.',
          smsConsentService: _NoopSmsConsent(),
          onVerify: (_) async {},
          onResend: () async {},
          onChangeNumber: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Too many wrong codes. Try again in 15 minutes.'), findsOneWidget);
    final submitBtn = tester.widget<ElevatedButton>(
      find.descendant(
        of: find.byKey(const Key('otp_submit_button')),
        matching: find.byType(ElevatedButton),
      ),
    );
    final resendBtn = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const Key('otp_resend_button')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(submitBtn.onPressed, isNull);
    expect(resendBtn.onPressed, isNull);
  });
}
