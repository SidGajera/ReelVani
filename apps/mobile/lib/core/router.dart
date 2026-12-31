import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../design/components/inputs_and_buttons.dart';
import '../design/components/surfaces_and_feedback.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import 'force_update.dart';

/// Auth guard stub (wired to secure token session state in the auth feature step).
final isSignedInProvider = StateProvider<bool>((ref) => false);

final routerProvider = Provider<GoRouter>((ref) {
  final forceUpdate = ref.watch(forceUpdateProvider);
  final signedIn = ref.watch(isSignedInProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.uri.path;
      if (forceUpdate.required && path != '/update-required') {
        return '/update-required';
      }
      if (!forceUpdate.required && path == '/update-required') {
        return '/splash';
      }
      if (path == '/studio' && !signedIn) {
        return '/sign-in';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/update-required',
        builder: (context, state) => ForceUpdateScreen(
          updateUrl: forceUpdate.updateUrl,
          customMessage: forceUpdate.message,
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInStubScreen(),
      ),
      GoRoute(
        path: '/studio',
        builder: (context, state) => const StudioShellScreen(),
      ),
    ],
  );
});

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.appName, style: AppTypeScale.display),
                const SizedBox(height: AppSpacing.lg),
                const ProgressRing(progress: 0.0, isLoading: true),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.splashLoading, style: AppTypeScale.bodyMuted, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignInStubScreen extends StatelessWidget {
  const SignInStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  PrimaryButton(label: l10n.signInTitle, onPressed: null),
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

class StudioShellScreen extends StatelessWidget {
  const StudioShellScreen({super.key, this.userName = 'friend'});

  final String userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.studioTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.greetingByName(userName), style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.lg),
              EmptyState(
                title: l10n.emptyTitle,
                body: l10n.studioEmptyBody,
              ),
              const SizedBox(height: AppSpacing.lg),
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
