import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../design/components/surfaces_and_feedback.dart';
import '../design/tokens.dart';
import '../features/account/account_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/phone_screen.dart';
import '../features/editor/editor_screen.dart';
import '../features/gallery/gallery_screen.dart';
import '../features/help/help_screen.dart';
import '../features/intro/intro_screen.dart';
import '../features/media/create_project_screen.dart';
import '../features/media/import_videos_screen.dart';
import '../features/media/record_video_screen.dart';
import '../features/media/upload_queue_screen.dart';
import '../features/onboarding/brand_memory_screen.dart';
import '../features/onboarding/logo_step_screen.dart';
import '../features/onboarding/profile_and_business_screen.dart';
import '../features/plans/plans_screen.dart';
import '../features/render/generate_options_screen.dart';
import '../features/render/ready_and_share_screen.dart';
import '../features/render/render_progress_screen.dart';
import '../features/studio/studio_shell_screen.dart';
import '../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'force_update.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final forceUpdate = ref.watch(forceUpdateProvider);
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.uri.path;
      if (forceUpdate.required) {
        return path == '/update-required' ? null : '/update-required';
      }
      if (!forceUpdate.required && path == '/update-required') {
        return '/splash';
      }
      if (auth.isBootstrapping) {
        return path == '/splash' ? null : '/splash';
      }
      if (!auth.isSignedIn) {
        if (!auth.introSeen) {
          return path == '/intro' ? null : '/intro';
        }
        return (path == '/sign-in' || path == '/sign-in/otp') ? null : '/sign-in';
      }
      // Signed in: no profile -> /profile (F2); otherwise -> allow F2/F3 routes and /studio (F6).
      const onboardingPaths = {'/profile', '/onboarding/logo', '/brand-memory'};
      const f6Paths = {'/gallery', '/plans', '/help', '/account'};
      final isMediaPath = path == '/import' ||
          path == '/record' ||
          path == '/uploads' ||
          path == '/projects/new' ||
          path.startsWith('/editor/') ||
          path.startsWith('/generate/') ||
          path.startsWith('/progress/') ||
          path.startsWith('/ready/');
      if (!auth.hasProfile) {
        return onboardingPaths.contains(path) ? null : '/profile';
      }
      if (path == '/studio' || onboardingPaths.contains(path) || f6Paths.contains(path) || isMediaPath) {
        return null;
      }
      return '/studio';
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
        path: '/intro',
        builder: (context, state) => IntroScreen(
          onComplete: () => ref.read(authControllerProvider.notifier).completeIntro(),
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const PhoneScreen(),
      ),
      GoRoute(
        path: '/sign-in/otp',
        builder: (context, state) => const _OtpRoutePage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => ProfileAndBusinessScreen(
          onOpenLogo: () => context.push('/onboarding/logo'),
          onOpenBrandMemory: () => context.push('/brand-memory'),
        ),
      ),
      GoRoute(
        path: '/onboarding/logo',
        builder: (context, state) => LogoStepScreen(
          onContinue: () => context.go('/studio'),
        ),
      ),
      GoRoute(
        path: '/brand-memory',
        builder: (context, state) => BrandMemoryScreen(
          onSaved: () => context.pop(),
        ),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) => ImportVideosScreen(
          onOpenQueue: () => context.push('/uploads'),
        ),
      ),
      GoRoute(
        path: '/record',
        builder: (context, state) => RecordVideoScreen(
          onRecorded: () => context.push('/uploads'),
        ),
      ),
      GoRoute(
        path: '/uploads',
        builder: (context, state) => UploadQueueScreen(
          onCreateProject: () => context.push('/projects/new'),
          onImportMore: () => context.push('/import'),
        ),
      ),
      GoRoute(
        path: '/projects/new',
        builder: (context, state) => CreateProjectScreen(
          onProjectCreated: (pid) => context.go('/editor/$pid'),
        ),
      ),
      GoRoute(
        path: '/editor/:projectId',
        builder: (context, state) => EditorScreen(
          projectId: state.pathParameters['projectId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/generate/:projectId',
        builder: (context, state) {
          final pid = state.pathParameters['projectId'] ?? '';
          return GenerateOptionsScreen(
            projectId: pid,
            onJobCreated: (jid) => context.go('/progress/$jid?projectId=$pid'),
          );
        },
      ),
      GoRoute(
        path: '/progress/:jobId',
        builder: (context, state) {
          final jid = state.pathParameters['jobId'] ?? '';
          final pid = state.uri.queryParameters['projectId'];
          return RenderProgressScreen(
            jobId: jid,
            projectId: pid,
            onKeepEditing: () => pid != null ? context.go('/editor/$pid') : context.go('/studio'),
            onViewReady: () => context.go('/ready/$jid'),
          );
        },
      ),
      GoRoute(
        path: '/ready/:jobId',
        builder: (context, state) => ReadyAndShareScreen(
          jobId: state.pathParameters['jobId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
      GoRoute(
        path: '/plans',
        builder: (context, state) => const PlansScreen(),
      ),
      GoRoute(
        path: '/help',
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: '/studio',
        builder: (context, state) => const StudioShellScreen(),
      ),
    ],
  );
});

class _OtpRoutePage extends ConsumerWidget {
  const _OtpRoutePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(authControllerProvider);
    return OtpScreen(
      phoneE164: current.phoneE164,
      resendSeconds: current.otpResendSeconds,
      isSubmitting: current.isSubmitting,
      isLocked: current.otpLocked,
      serverErrorMessage: current.serverErrorMessage,
      onVerify: (code) async {
        await ref.read(authControllerProvider.notifier).verifyOtp(code);
      },
      onResend: () async {
        if (current.phoneE164.isNotEmpty) {
          await ref.read(authControllerProvider.notifier).requestOtp(current.phoneE164);
        }
      },
      onChangeNumber: () => context.go('/sign-in'),
    );
  }
}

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
                Text(
                  l10n.splashLoading,
                  style: AppTypeScale.bodyMuted,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
