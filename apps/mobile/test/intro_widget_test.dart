import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/design/theme.dart';
import 'package:reelvani_mobile/features/intro/intro_screen.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';

Widget _wrapIntro(Widget child) {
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
  testWidgets('Intro shows 5 slides via Next and completes on final slide', (tester) async {
    var done = false;
    await tester.pumpWidget(_wrapIntro(IntroScreen(onComplete: () async => done = true)));

    expect(find.text('Record on your phone'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Export when you approve'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('Intro Skip triggers completion immediately', (tester) async {
    var done = false;
    await tester.pumpWidget(_wrapIntro(IntroScreen(onComplete: () async => done = true)));
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(done, isTrue);
  });
}
