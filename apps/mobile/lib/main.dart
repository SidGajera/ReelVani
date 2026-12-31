import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'core/config.dart';
import 'core/router.dart';
import 'design/theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) {
        options.dsn = AppConfig.sentryDsn;
        options.environment = AppConfig.flavor;
        options.sendDefaultPii = false;
      },
      appRunner: () => runApp(const ProviderScope(child: ReelVaniApp())),
    );
  } else {
    runApp(const ProviderScope(child: ReelVaniApp()));
  }
}

class ReelVaniApp extends ConsumerWidget {
  const ReelVaniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'ReelVani',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('gu'),
        Locale('mr'),
      ],
      builder: (context, child) {
        // Support text scaling cleanly up to 200% without layout overflow.
        final mq = MediaQuery.of(context);
        final clampedScaler = mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 2.0);
        return MediaQuery(
          data: mq.copyWith(textScaler: clampedScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
