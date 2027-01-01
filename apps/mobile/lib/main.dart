import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'core/auth_controller.dart';
import 'core/config.dart';
import 'core/consent_controller.dart';
import 'core/locale_controller.dart';
import 'core/router.dart';
import 'core/telemetry.dart';
import 'design/theme.dart';
import 'features/consent/consent_sheet.dart';
import 'l10n/app_localizations.dart';

final Stopwatch _startupClock = Stopwatch()..start();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) {
        options.dsn = AppConfig.sentryDsn;
        options.environment = AppConfig.flavor;
        options.sendDefaultPii = false;
        options.attachViewHierarchy = false;
        options.enableAutoPerformanceTracing = true;
        options.tracesSampleRate = 0.1;
        options.anrEnabled = true;
        options.anrTimeoutInterval = const Duration(seconds: 5);
        options.beforeSend = sanitizeTelemetryEvent;
        options.beforeBreadcrumb = sanitizeBreadcrumb;
      },
      appRunner: () => runApp(const ProviderScope(child: ReelVaniApp())),
    );
  } else {
    runApp(const ProviderScope(child: ReelVaniApp()));
  }
}

class ReelVaniApp extends ConsumerStatefulWidget {
  const ReelVaniApp({super.key});

  @override
  ConsumerState<ReelVaniApp> createState() => _ReelVaniAppState();
}

class _ReelVaniAppState extends ConsumerState<ReelVaniApp> {
  bool _consentSheetShown = false;

  @override
  void initState() {
    super.initState();
    final analytics = ref.read(analyticsServiceProvider);
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      analytics.recordFlutterError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      analytics.recordPlatformError(error, stack);
      return true;
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_startupClock.isRunning) {
        _startupClock.stop();
        recordStartupTiming(_startupClock.elapsed);
      }
    });
    Future.microtask(() => ref.read(authControllerProvider.notifier).bootstrap());
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final activeLocale = ref.watch(localeControllerProvider);
    final consent = ref.watch(consentControllerProvider);
    if (consent.hydrated && !consent.decided && !_consentSheetShown) {
      _consentSheetShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ConsentSheet.show(context);
      });
    }
    return MaterialApp.router(
      title: 'ReelVani',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      locale: activeLocale,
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
