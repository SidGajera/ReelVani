import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/force_update.dart';
import 'package:reelvani_mobile/core/router.dart';
import 'package:reelvani_mobile/design/theme.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';

Widget _goldenApp(Widget home) {
  return MaterialApp(
    theme: buildAppTheme(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en')],
    home: home,
  );
}

void main() {
  testWidgets('Golden: SplashScreen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_goldenApp(const SplashScreen()));
    await tester.pump();
    await expectLater(
      find.byType(SplashScreen),
      matchesGoldenFile('goldens/splash_screen.png'),
    );
  });

  testWidgets('Golden: ForceUpdateScreen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _goldenApp(
        const ForceUpdateScreen(
          updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ForceUpdateScreen),
      matchesGoldenFile('goldens/force_update_screen.png'),
    );
  });
}
