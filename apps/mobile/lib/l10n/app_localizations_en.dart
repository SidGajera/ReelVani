// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ReelVani';

  @override
  String greetingByName(String name) {
    return 'Hello, $name. Ready to make a clean reel today?';
  }

  @override
  String get reassuranceLine =>
      'Nothing posts without your approval. Easy undo anytime.';

  @override
  String tailoredPreviewMark(String business) {
    return 'Tailored for $business';
  }

  @override
  String get splashLoading => 'Preparing your studio...';

  @override
  String get updateRequiredTitle => 'Please update ReelVani';

  @override
  String get updateRequiredBody =>
      'A newer version is needed to keep editing and exporting safely.';

  @override
  String get updateNowCta => 'Update on Google Play';

  @override
  String get retryCta => 'Try again';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyBody =>
      'When you add clips or projects, they will appear right here.';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineBody => 'Check your internet connection and tap Try again.';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericBody =>
      'We could not finish that request. Please try again in a moment.';

  @override
  String get errorRateLimited =>
      'Too many attempts right now. Please wait a little before trying again.';

  @override
  String get errorSessionRevoked => 'Your session ended. Please sign in again.';

  @override
  String get errorUnauthorized => 'Please sign in to continue.';

  @override
  String get signInTitle => 'Welcome to ReelVani';

  @override
  String get signInSubtitle => 'Sign in to open your business studio.';

  @override
  String get studioTitle => 'Your Studio';

  @override
  String get studioEmptyBody =>
      'Record or import a short clip to build your first reel.';
}
