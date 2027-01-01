import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('mr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ReelVani'**
  String get appName;

  /// No description provided for @greetingByName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}. Ready to make a clean reel today?'**
  String greetingByName(String name);

  /// No description provided for @reassuranceLine.
  ///
  /// In en, this message translates to:
  /// **'Nothing posts without your approval. Easy undo anytime.'**
  String get reassuranceLine;

  /// No description provided for @tailoredPreviewMark.
  ///
  /// In en, this message translates to:
  /// **'Tailored for {business}'**
  String tailoredPreviewMark(String business);

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your studio...'**
  String get splashLoading;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Please update ReelVani'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version is needed to keep editing and exporting safely.'**
  String get updateRequiredBody;

  /// No description provided for @updateNowCta.
  ///
  /// In en, this message translates to:
  /// **'Update on Google Play'**
  String get updateNowCta;

  /// No description provided for @retryCta.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryCta;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you add clips or projects, they will appear right here.'**
  String get emptyBody;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and tap Try again.'**
  String get offlineBody;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericBody.
  ///
  /// In en, this message translates to:
  /// **'We could not finish that request. Please try again in a moment.'**
  String get errorGenericBody;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts right now. Please wait a little before trying again.'**
  String get errorRateLimited;

  /// No description provided for @errorSessionRevoked.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get errorSessionRevoked;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get errorUnauthorized;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your studio'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to get a 6-digit code.'**
  String get signInSubtitle;

  /// No description provided for @studioTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Studio'**
  String get studioTitle;

  /// No description provided for @studioEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record or import a short clip to build your first reel.'**
  String get studioEmptyBody;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// No description provided for @introSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Record on your phone'**
  String get introSlide1Title;

  /// No description provided for @introSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Use your own real footage. Zero-AI Face Lock keeps your face and voice yours.'**
  String get introSlide1Body;

  /// No description provided for @introSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Smart cuts, zero fuss'**
  String get introSlide2Title;

  /// No description provided for @introSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'Trim dead air, add jump cuts, and punch in on key moments safely.'**
  String get introSlide2Body;

  /// No description provided for @introSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Captions in your language'**
  String get introSlide3Title;

  /// No description provided for @introSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Create readable Gujarati, Hindi, Marathi, or English captions and SRT files.'**
  String get introSlide3Body;

  /// No description provided for @introSlide4Title.
  ///
  /// In en, this message translates to:
  /// **'Check with Policy Shield'**
  String get introSlide4Title;

  /// No description provided for @introSlide4Body.
  ///
  /// In en, this message translates to:
  /// **'Spot risky claims, unlicensed songs, or harsh wording before you export.'**
  String get introSlide4Body;

  /// No description provided for @introSlide5Title.
  ///
  /// In en, this message translates to:
  /// **'Export when you approve'**
  String get introSlide5Title;

  /// No description provided for @introSlide5Body.
  ///
  /// In en, this message translates to:
  /// **'Nothing posts without your approval. Easy undo anytime.'**
  String get introSlide5Body;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'98765 43210'**
  String get phoneHint;

  /// No description provided for @phoneInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get phoneInvalidError;

  /// No description provided for @sendOtpCta.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendOtpCta;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone}.'**
  String otpSubtitle(String phone);

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCodeLabel;

  /// No description provided for @otpVerifyCta.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get otpVerifyCta;

  /// No description provided for @otpResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String otpResendIn(int seconds);

  /// No description provided for @otpResendCta.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendCta;

  /// No description provided for @otpChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get otpChangeNumber;

  /// No description provided for @otpPasteHint.
  ///
  /// In en, this message translates to:
  /// **'You can paste your SMS code here.'**
  String get otpPasteHint;

  /// No description provided for @profileStubTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get profileStubTitle;

  /// No description provided for @profileStubBody.
  ///
  /// In en, this message translates to:
  /// **'Profile setup arrives in the next step (F2).'**
  String get profileStubBody;

  /// No description provided for @debugMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Debug session'**
  String get debugMenuTitle;

  /// No description provided for @debugLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get debugLogout;

  /// No description provided for @debugLogoutAll.
  ///
  /// In en, this message translates to:
  /// **'Logout all devices'**
  String get debugLogoutAll;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile and shop'**
  String get onboardingTitle;

  /// No description provided for @personalSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalSectionTitle;

  /// No description provided for @businessSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get businessSectionTitle;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @verifiedMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified mobile'**
  String get verifiedMobileLabel;

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBadge;

  /// No description provided for @savePersonalCta.
  ///
  /// In en, this message translates to:
  /// **'Save personal details'**
  String get savePersonalCta;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Default language'**
  String get languageLabel;

  /// No description provided for @langGu.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get langGu;

  /// No description provided for @langHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHi;

  /// No description provided for @langMr.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get langMr;

  /// No description provided for @langEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @addressLine1Label.
  ///
  /// In en, this message translates to:
  /// **'Address line 1'**
  String get addressLine1Label;

  /// No description provided for @addressLine2Label.
  ///
  /// In en, this message translates to:
  /// **'Address line 2 (optional)'**
  String get addressLine2Label;

  /// No description provided for @pincodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincodeLabel;

  /// No description provided for @businessMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Business mobile'**
  String get businessMobileLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Business description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHelper.
  ///
  /// In en, this message translates to:
  /// **'Helps tailor captions and tone for your shop.'**
  String get descriptionHelper;

  /// No description provided for @descriptionCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/500'**
  String descriptionCounter(int count);

  /// No description provided for @saveBusinessCta.
  ///
  /// In en, this message translates to:
  /// **'Save business'**
  String get saveBusinessCta;

  /// No description provided for @draftRestoredBanner.
  ///
  /// In en, this message translates to:
  /// **'Draft restored from your last session.'**
  String get draftRestoredBanner;

  /// No description provided for @errRequiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errRequiredField;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errInvalidEmail;

  /// No description provided for @errInvalidPincode.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit pincode.'**
  String get errInvalidPincode;

  /// No description provided for @errDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the description within 500 characters.'**
  String get errDescriptionTooLong;

  /// No description provided for @savedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get savedToast;

  /// No description provided for @logoScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Business logo'**
  String get logoScreenTitle;

  /// No description provided for @logoScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a square logo. We choose one readable brand color automatically.'**
  String get logoScreenSubtitle;

  /// No description provided for @logoPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get logoPickGallery;

  /// No description provided for @logoPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get logoPickCamera;

  /// No description provided for @logoCropNote.
  ///
  /// In en, this message translates to:
  /// **'Cropped to a clean square automatically.'**
  String get logoCropNote;

  /// No description provided for @logoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading logo...'**
  String get logoUploading;

  /// No description provided for @logoTintPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Your brand tint'**
  String get logoTintPreviewLabel;

  /// No description provided for @logoSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Continue to Studio'**
  String get logoSkipForNow;

  /// No description provided for @logoPickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gallery and camera picker will be enabled on device build.'**
  String get logoPickerUnavailable;

  /// No description provided for @businessSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Your businesses'**
  String get businessSwitcherTitle;

  /// No description provided for @addBusinessCta.
  ///
  /// In en, this message translates to:
  /// **'Add business'**
  String get addBusinessCta;

  /// No description provided for @editBusinessCta.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editBusinessCta;

  /// No description provided for @archiveBusinessCta.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveBusinessCta;

  /// No description provided for @archiveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this business?'**
  String get archiveConfirmTitle;

  /// No description provided for @archiveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can add another business anytime. Active projects are kept safely.'**
  String get archiveConfirmBody;

  /// No description provided for @cancelCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelCta;

  /// No description provided for @activeBusinessBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBusinessBadge;

  /// No description provided for @brandMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand memory'**
  String get brandMemoryTitle;

  /// No description provided for @brandMemorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guides your captions, tone, and safety rules for this business.'**
  String get brandMemorySubtitle;

  /// No description provided for @memoryToneLabel.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get memoryToneLabel;

  /// No description provided for @toneWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get toneWarm;

  /// No description provided for @toneFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get toneFriendly;

  /// No description provided for @toneProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get toneProfessional;

  /// No description provided for @memoryCaptionStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption style'**
  String get memoryCaptionStyleLabel;

  /// No description provided for @captionCleanBottom.
  ///
  /// In en, this message translates to:
  /// **'Clean bottom'**
  String get captionCleanBottom;

  /// No description provided for @captionWarmPill.
  ///
  /// In en, this message translates to:
  /// **'Warm pill'**
  String get captionWarmPill;

  /// No description provided for @captionCrispCard.
  ///
  /// In en, this message translates to:
  /// **'Crisp card'**
  String get captionCrispCard;

  /// No description provided for @memoryRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety rules'**
  String get memoryRulesTitle;

  /// No description provided for @ruleNeverBlameCustomers.
  ///
  /// In en, this message translates to:
  /// **'Never blame customers'**
  String get ruleNeverBlameCustomers;

  /// No description provided for @lockedRuleLabel.
  ///
  /// In en, this message translates to:
  /// **'Locked rule'**
  String get lockedRuleLabel;

  /// No description provided for @saveMemoryCta.
  ///
  /// In en, this message translates to:
  /// **'Save brand memory'**
  String get saveMemoryCta;

  /// No description provided for @manageMemoryCta.
  ///
  /// In en, this message translates to:
  /// **'Brand memory'**
  String get manageMemoryCta;

  /// No description provided for @manageLogoCta.
  ///
  /// In en, this message translates to:
  /// **'Logo & tint'**
  String get manageLogoCta;

  /// No description provided for @catFarmFresh.
  ///
  /// In en, this message translates to:
  /// **'Farm fresh'**
  String get catFarmFresh;

  /// No description provided for @catHomeKitchen.
  ///
  /// In en, this message translates to:
  /// **'Home kitchen'**
  String get catHomeKitchen;

  /// No description provided for @catFlourMill.
  ///
  /// In en, this message translates to:
  /// **'Flour mill'**
  String get catFlourMill;

  /// No description provided for @catColdPressedOil.
  ///
  /// In en, this message translates to:
  /// **'Cold-pressed oil'**
  String get catColdPressedOil;

  /// No description provided for @catWholesaleGrain.
  ///
  /// In en, this message translates to:
  /// **'Wholesale grain'**
  String get catWholesaleGrain;

  /// No description provided for @noBusinessesYet.
  ///
  /// In en, this message translates to:
  /// **'Add your first business to unlock brand memory and logos.'**
  String get noBusinessesYet;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import videos'**
  String get importTitle;

  /// No description provided for @importSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one or many videos. Originals upload safely with no compression in the pilot.'**
  String get importSubtitle;

  /// No description provided for @importPickCta.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get importPickCta;

  /// No description provided for @importNoCompressionNote.
  ///
  /// In en, this message translates to:
  /// **'Original quality kept. We verify every file again on the server.'**
  String get importNoCompressionNote;

  /// No description provided for @importEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Selected clips will show their duration, size, and check status here.'**
  String get importEmptyBody;

  /// No description provided for @importAddToQueueCta.
  ///
  /// In en, this message translates to:
  /// **'Upload selected clips'**
  String get importAddToQueueCta;

  /// No description provided for @importPickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gallery picker will be enabled on device build.'**
  String get importPickerUnavailable;

  /// No description provided for @clipDurationSize.
  ///
  /// In en, this message translates to:
  /// **'{duration}  |  {size}'**
  String clipDurationSize(String duration, String size);

  /// No description provided for @rejectNotAVideo.
  ///
  /// In en, this message translates to:
  /// **'Not a video file.'**
  String get rejectNotAVideo;

  /// No description provided for @rejectTooLong.
  ///
  /// In en, this message translates to:
  /// **'Video is longer than your plan limit.'**
  String get rejectTooLong;

  /// No description provided for @rejectTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is larger than your plan limit.'**
  String get rejectTooLarge;

  /// No description provided for @rejectCorrupted.
  ///
  /// In en, this message translates to:
  /// **'File appears corrupted or empty.'**
  String get rejectCorrupted;

  /// No description provided for @rejectUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Video format is not supported.'**
  String get rejectUnsupported;

  /// No description provided for @recordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record reel'**
  String get recordTitle;

  /// No description provided for @recordSafeSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Saved safely to app storage in portrait 9:16.'**
  String get recordSafeSaveNote;

  /// No description provided for @recordSafeZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'9:16 Safe zone'**
  String get recordSafeZoneLabel;

  /// No description provided for @recordPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone needed'**
  String get recordPermissionTitle;

  /// No description provided for @recordPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'We need camera and microphone access only while you record your own real footage. Zero-AI Face Lock keeps your face and voice yours.'**
  String get recordPermissionBody;

  /// No description provided for @recordGrantPermissionCta.
  ///
  /// In en, this message translates to:
  /// **'Allow camera and mic'**
  String get recordGrantPermissionCta;

  /// No description provided for @recordPermissionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera plugin will be enabled on device build.'**
  String get recordPermissionUnavailable;

  /// No description provided for @recordTimerLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get recordTimerLabel;

  /// No description provided for @recordTimerValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String recordTimerValue(int seconds);

  /// No description provided for @recordFlipCamera.
  ///
  /// In en, this message translates to:
  /// **'Flip camera'**
  String get recordFlipCamera;

  /// No description provided for @recordFlashLabel.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get recordFlashLabel;

  /// No description provided for @recordFlashOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get recordFlashOff;

  /// No description provided for @recordFlashOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get recordFlashOn;

  /// No description provided for @recordFlashAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get recordFlashAuto;

  /// No description provided for @recordStartCta.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get recordStartCta;

  /// No description provided for @recordStopCta.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recordStopCta;

  /// No description provided for @uploadQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload queue'**
  String get uploadQueueTitle;

  /// No description provided for @uploadQueueWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Upload on Wi-Fi only'**
  String get uploadQueueWifiOnly;

  /// No description provided for @uploadQueueBgNote.
  ///
  /// In en, this message translates to:
  /// **'Large uploads continue in the background with a notification.'**
  String get uploadQueueBgNote;

  /// No description provided for @uploadQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'No uploads yet. Import or record a video to get started.'**
  String get uploadQueueEmpty;

  /// No description provided for @stateQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get stateQueued;

  /// No description provided for @stateWaitingWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi'**
  String get stateWaitingWifi;

  /// No description provided for @stateUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get stateUploading;

  /// No description provided for @statePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statePaused;

  /// No description provided for @stateVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get stateVerifying;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stateReady;

  /// No description provided for @stateRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get stateRejected;

  /// No description provided for @stateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get stateFailed;

  /// No description provided for @stateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stateCancelled;

  /// No description provided for @actionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @createProjectCta.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get createProjectCta;

  /// No description provided for @createProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get createProjectTitle;

  /// No description provided for @createProjectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick ready clips, set their order, and give your reel a name.'**
  String get createProjectSubtitle;

  /// No description provided for @projectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectNameLabel;

  /// No description provided for @projectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a project name.'**
  String get projectNameRequired;

  /// No description provided for @projectNoReadyClips.
  ///
  /// In en, this message translates to:
  /// **'Wait until at least one clip is Ready to start a project.'**
  String get projectNoReadyClips;

  /// No description provided for @projectSelectAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one ready clip.'**
  String get projectSelectAtLeastOne;

  /// No description provided for @projectGoToEditorCta.
  ///
  /// In en, this message translates to:
  /// **'Open editor'**
  String get projectGoToEditorCta;

  /// No description provided for @moveUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUpLabel;

  /// No description provided for @moveDownLabel.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDownLabel;

  /// No description provided for @editorStubTitle.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editorStubTitle;

  /// No description provided for @editorStubBody.
  ///
  /// In en, this message translates to:
  /// **'Your clips are ready. Full editing arrives in F4.'**
  String get editorStubBody;

  /// No description provided for @navImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get navImport;

  /// No description provided for @navRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get navRecord;

  /// No description provided for @navUploads.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get navUploads;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reel'**
  String get editorTitle;

  /// No description provided for @editorServerPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Server low-res preview. No FFmpeg on your phone.'**
  String get editorServerPreviewNote;

  /// No description provided for @editorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get editorSaved;

  /// No description provided for @editorSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get editorSaving;

  /// No description provided for @editorConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Edited on another device'**
  String get editorConflictTitle;

  /// No description provided for @editorConflictBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version exists on the server. Choose whether to reload it or keep your draft.'**
  String get editorConflictBody;

  /// No description provided for @editorReloadLatest.
  ///
  /// In en, this message translates to:
  /// **'Reload latest'**
  String get editorReloadLatest;

  /// No description provided for @editorCrashRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved edits found'**
  String get editorCrashRecoveryTitle;

  /// No description provided for @editorCrashRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Recover your draft from before the app closed?'**
  String get editorCrashRecoveryBody;

  /// No description provided for @editorRecoverCta.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get editorRecoverCta;

  /// No description provided for @editorDiscardCta.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editorDiscardCta;

  /// No description provided for @editorUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editorUndo;

  /// No description provided for @editorRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editorRedo;

  /// No description provided for @editorPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get editorPlay;

  /// No description provided for @editorPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get editorPause;

  /// No description provided for @editorBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get editorBefore;

  /// No description provided for @editorAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get editorAfter;

  /// No description provided for @editorAnalyzeCta.
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get editorAnalyzeCta;

  /// No description provided for @editorSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart suggestions'**
  String get editorSuggestionsTitle;

  /// No description provided for @editorApplyCta.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get editorApplyCta;

  /// No description provided for @editorDismissCta.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get editorDismissCta;

  /// No description provided for @editorResetCta.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get editorResetCta;

  /// No description provided for @editorDoneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editorDoneCta;

  /// No description provided for @toolTrimDeadAir.
  ///
  /// In en, this message translates to:
  /// **'Trim dead air'**
  String get toolTrimDeadAir;

  /// No description provided for @toolJumpCut.
  ///
  /// In en, this message translates to:
  /// **'Jump cut'**
  String get toolJumpCut;

  /// No description provided for @toolPunchIn.
  ///
  /// In en, this message translates to:
  /// **'Punch-in'**
  String get toolPunchIn;

  /// No description provided for @toolSwapClip.
  ///
  /// In en, this message translates to:
  /// **'Swap clip'**
  String get toolSwapClip;

  /// No description provided for @toolVoiceover.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get toolVoiceover;

  /// No description provided for @toolCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get toolCaptions;

  /// No description provided for @toolAudioEq.
  ///
  /// In en, this message translates to:
  /// **'Audio EQ'**
  String get toolAudioEq;

  /// No description provided for @trimStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Trim start (ms)'**
  String get trimStartLabel;

  /// No description provided for @trimEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Trim end (ms)'**
  String get trimEndLabel;

  /// No description provided for @jumpCutSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split at playhead'**
  String get jumpCutSplitLabel;

  /// No description provided for @jumpCutApplyCta.
  ///
  /// In en, this message translates to:
  /// **'Add jump cut'**
  String get jumpCutApplyCta;

  /// No description provided for @punchInZoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Zoom level'**
  String get punchInZoomLabel;

  /// No description provided for @swapClipHint.
  ///
  /// In en, this message translates to:
  /// **'Swap the order of your first two clips.'**
  String get swapClipHint;

  /// No description provided for @swapClipCta.
  ///
  /// In en, this message translates to:
  /// **'Swap first two clips'**
  String get swapClipCta;

  /// No description provided for @swapClipNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add at least two clips to swap order.'**
  String get swapClipNeedTwo;

  /// No description provided for @voSourceNone.
  ///
  /// In en, this message translates to:
  /// **'Original audio'**
  String get voSourceNone;

  /// No description provided for @voSourceRecord.
  ///
  /// In en, this message translates to:
  /// **'Record voice'**
  String get voSourceRecord;

  /// No description provided for @voSourceTts.
  ///
  /// In en, this message translates to:
  /// **'TTS voice'**
  String get voSourceTts;

  /// No description provided for @voRecordRationale.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed only while recording your narration.'**
  String get voRecordRationale;

  /// No description provided for @voTtsConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'I confirm this is standard narration (no voice cloning).'**
  String get voTtsConfirmLabel;

  /// No description provided for @voFaceLockWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Zero-AI Face Lock warning'**
  String get voFaceLockWarningTitle;

  /// No description provided for @voFaceLockCloneBlocked.
  ///
  /// In en, this message translates to:
  /// **'Voice cloning is blocked. Only your real voice or confirmed narration is allowed.'**
  String get voFaceLockCloneBlocked;

  /// No description provided for @voFaceLockConfirmNeeded.
  ///
  /// In en, this message translates to:
  /// **'Confirm narration before exporting TTS audio.'**
  String get voFaceLockConfirmNeeded;

  /// No description provided for @captionsTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit caption text'**
  String get captionsTextLabel;

  /// No description provided for @captionsStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption style'**
  String get captionsStyleLabel;

  /// No description provided for @captionStyleKesar.
  ///
  /// In en, this message translates to:
  /// **'Kesar gold'**
  String get captionStyleKesar;

  /// No description provided for @captionsSrtToggle.
  ///
  /// In en, this message translates to:
  /// **'Export SRT subtitle file'**
  String get captionsSrtToggle;

  /// No description provided for @eqClearVoice.
  ///
  /// In en, this message translates to:
  /// **'Clear voice'**
  String get eqClearVoice;

  /// No description provided for @eqLoudShop.
  ///
  /// In en, this message translates to:
  /// **'Loud shop'**
  String get eqLoudShop;

  /// No description provided for @eqSoftMusic.
  ///
  /// In en, this message translates to:
  /// **'Soft music'**
  String get eqSoftMusic;

  /// No description provided for @eqDuckingToggle.
  ///
  /// In en, this message translates to:
  /// **'Lower music while speaking'**
  String get eqDuckingToggle;

  /// No description provided for @eqLoudnessTarget.
  ///
  /// In en, this message translates to:
  /// **'Loudness target: {lufs} LUFS'**
  String eqLoudnessTarget(String lufs);

  /// No description provided for @policyShieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Policy Shield'**
  String get policyShieldTitle;

  /// No description provided for @policyCheckCta.
  ///
  /// In en, this message translates to:
  /// **'Check Policy'**
  String get policyCheckCta;

  /// No description provided for @policyClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get policyClear;

  /// No description provided for @policyWarn.
  ///
  /// In en, this message translates to:
  /// **'Review warnings'**
  String get policyWarn;

  /// No description provided for @policyBlock.
  ///
  /// In en, this message translates to:
  /// **'Blocked before export'**
  String get policyBlock;

  /// No description provided for @policyNeverAutoEdit.
  ///
  /// In en, this message translates to:
  /// **'We never change your text automatically. Review and edit yourself.'**
  String get policyNeverAutoEdit;

  /// No description provided for @policySuggestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested fix: {fix}'**
  String policySuggestionLabel(String fix);

  /// No description provided for @exportQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Export quality'**
  String get exportQualityTitle;

  /// No description provided for @exportQualityCta.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportQualityCta;

  /// No description provided for @exportAspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get exportAspectRatio;

  /// No description provided for @exportFpsLabel.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get exportFpsLabel;

  /// No description provided for @exportPlanFreeNote.
  ///
  /// In en, this message translates to:
  /// **'Free plan includes a small ReelVani mark on exports.'**
  String get exportPlanFreeNote;

  /// No description provided for @exportPlanStudioNote.
  ///
  /// In en, this message translates to:
  /// **'Studio plan exports watermark-free 1080p.'**
  String get exportPlanStudioNote;

  /// No description provided for @exportSaveQualityCta.
  ///
  /// In en, this message translates to:
  /// **'Save export settings'**
  String get exportSaveQualityCta;

  /// No description provided for @generateTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate exports'**
  String get generateTitle;

  /// No description provided for @generateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the files you want to render safely on our server.'**
  String get generateSubtitle;

  /// No description provided for @generateReel916.
  ///
  /// In en, this message translates to:
  /// **'Reel 9:16 (always on)'**
  String get generateReel916;

  /// No description provided for @generateSquare11.
  ///
  /// In en, this message translates to:
  /// **'Square 1:1'**
  String get generateSquare11;

  /// No description provided for @generateCoverLogo.
  ///
  /// In en, this message translates to:
  /// **'Cover with logo'**
  String get generateCoverLogo;

  /// No description provided for @generateSrt.
  ///
  /// In en, this message translates to:
  /// **'SRT captions file'**
  String get generateSrt;

  /// No description provided for @generateMp3.
  ///
  /// In en, this message translates to:
  /// **'MP3 audio file'**
  String get generateMp3;

  /// No description provided for @generateHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi version'**
  String get generateHindi;

  /// No description provided for @generateEnglish.
  ///
  /// In en, this message translates to:
  /// **'English version'**
  String get generateEnglish;

  /// No description provided for @generateHookVariants.
  ///
  /// In en, this message translates to:
  /// **'3 hook variants'**
  String get generateHookVariants;

  /// No description provided for @generateQuotaLeft.
  ///
  /// In en, this message translates to:
  /// **'Renders left this month: {count}'**
  String generateQuotaLeft(int count);

  /// No description provided for @generateQuotaUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited renders on Studio plan'**
  String get generateQuotaUnlimited;

  /// No description provided for @generateQuotaZeroMessage.
  ///
  /// In en, this message translates to:
  /// **'No renders left this month. Upgrade to Studio to generate more.'**
  String get generateQuotaZeroMessage;

  /// No description provided for @generateCta.
  ///
  /// In en, this message translates to:
  /// **'Generate now'**
  String get generateCta;

  /// No description provided for @notifPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified when ready'**
  String get notifPromptTitle;

  /// No description provided for @notifPromptBody.
  ///
  /// In en, this message translates to:
  /// **'We will send one alert when your video finishes rendering so you can close the app.'**
  String get notifPromptBody;

  /// No description provided for @notifAllowCta.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notifAllowCta;

  /// No description provided for @notifEnabledBadge.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled'**
  String get notifEnabledBadge;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Rendering your reel'**
  String get progressTitle;

  /// No description provided for @progressKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing while it renders'**
  String get progressKeepEditing;

  /// No description provided for @progressCancelCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel render'**
  String get progressCancelCta;

  /// No description provided for @progressCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this render?'**
  String get progressCancelConfirmTitle;

  /// No description provided for @progressCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Files already finished will be kept safely.'**
  String get progressCancelConfirmBody;

  /// No description provided for @progressStagePolicy.
  ///
  /// In en, this message translates to:
  /// **'Checked Policy Shield'**
  String get progressStagePolicy;

  /// No description provided for @progressStageEdits.
  ///
  /// In en, this message translates to:
  /// **'Applied your edits'**
  String get progressStageEdits;

  /// No description provided for @progressStageRender.
  ///
  /// In en, this message translates to:
  /// **'Rendering video'**
  String get progressStageRender;

  /// No description provided for @progressStagePackage.
  ///
  /// In en, this message translates to:
  /// **'Writing captions and cover'**
  String get progressStagePackage;

  /// No description provided for @progressOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline right now. Showing last known progress and resuming automatically.'**
  String get progressOfflineBanner;

  /// No description provided for @progressPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Some outputs need a retry'**
  String get progressPartialTitle;

  /// No description provided for @progressFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Render could not finish'**
  String get progressFailedTitle;

  /// No description provided for @progressRetryFailedCta.
  ///
  /// In en, this message translates to:
  /// **'Retry failed outputs'**
  String get progressRetryFailedCta;

  /// No description provided for @progressViewReadyCta.
  ///
  /// In en, this message translates to:
  /// **'View ready files'**
  String get progressViewReadyCta;

  /// No description provided for @readyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to download & share'**
  String get readyTitle;

  /// No description provided for @readyMediaStoreNote.
  ///
  /// In en, this message translates to:
  /// **'Saved via Android MediaStore. No storage permission needed on Android 10+.'**
  String get readyMediaStoreNote;

  /// No description provided for @readyWifiHint.
  ///
  /// In en, this message translates to:
  /// **'Large video files download faster on Wi-Fi.'**
  String get readyWifiHint;

  /// No description provided for @readyDownloadCta.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get readyDownloadCta;

  /// No description provided for @readyDownloadZipCta.
  ///
  /// In en, this message translates to:
  /// **'Download all as ZIP'**
  String get readyDownloadZipCta;

  /// No description provided for @readyZipQueuedToast.
  ///
  /// In en, this message translates to:
  /// **'Preparing your ZIP download. Your files stay private.'**
  String get readyZipQueuedToast;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your reel'**
  String get shareTitle;

  /// No description provided for @shareCopyLinkCta.
  ///
  /// In en, this message translates to:
  /// **'Copy 7-day link'**
  String get shareCopyLinkCta;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'7-day link copied.'**
  String get shareLinkCopied;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @shareInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get shareInstagram;

  /// No description provided for @shareFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get shareFacebook;

  /// No description provided for @shareYouTube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get shareYouTube;

  /// No description provided for @shareLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn'**
  String get shareLinkedIn;

  /// No description provided for @shareTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get shareTelegram;

  /// No description provided for @studioContinueEditing.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get studioContinueEditing;

  /// No description provided for @studioRecentVideos.
  ///
  /// In en, this message translates to:
  /// **'Recent videos'**
  String get studioRecentVideos;

  /// No description provided for @navGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get navGallery;

  /// No description provided for @navPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get navPlans;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get navHelp;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery & folders'**
  String get galleryTitle;

  /// No description provided for @gallerySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search clips or exports'**
  String get gallerySearchHint;

  /// No description provided for @galleryRenameCta.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get galleryRenameCta;

  /// No description provided for @galleryMoveFolderCta.
  ///
  /// In en, this message translates to:
  /// **'Move folder'**
  String get galleryMoveFolderCta;

  /// No description provided for @galleryDeleteCta.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get galleryDeleteCta;

  /// No description provided for @galleryDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get galleryDeletedToast;

  /// No description provided for @galleryUndoCta.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get galleryUndoCta;

  /// No description provided for @galleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No files match this view.'**
  String get galleryEmpty;

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get plansTitle;

  /// No description provided for @plansCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current plan: {plan}'**
  String plansCurrentLabel(String plan);

  /// No description provided for @plansPilotNote.
  ///
  /// In en, this message translates to:
  /// **'Billing is turned off during the pilot. Talk to our team to upgrade.'**
  String get plansPilotNote;

  /// No description provided for @plansWatermarkFree.
  ///
  /// In en, this message translates to:
  /// **'Watermark-free exports'**
  String get plansWatermarkFree;

  /// No description provided for @plansWatermarkFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Small ReelVani mark on Free plan exports'**
  String get plansWatermarkFreePlan;

  /// No description provided for @plansTalkToUsCta.
  ///
  /// In en, this message translates to:
  /// **'Talk to us'**
  String get plansTalkToUsCta;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpFaqTitle;

  /// No description provided for @helpFaqQ1.
  ///
  /// In en, this message translates to:
  /// **'Does ReelVani change my face or voice?'**
  String get helpFaqQ1;

  /// No description provided for @helpFaqA1.
  ///
  /// In en, this message translates to:
  /// **'No. Zero-AI Face Lock keeps your own real face and voice yours.'**
  String get helpFaqA1;

  /// No description provided for @helpFaqQ2.
  ///
  /// In en, this message translates to:
  /// **'Will anything post automatically?'**
  String get helpFaqQ2;

  /// No description provided for @helpFaqA2.
  ///
  /// In en, this message translates to:
  /// **'Never. Nothing posts without your approval. Easy undo anytime.'**
  String get helpFaqA2;

  /// No description provided for @helpCreateTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise a support ticket'**
  String get helpCreateTicketTitle;

  /// No description provided for @helpCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get helpCategoryLabel;

  /// No description provided for @helpSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get helpSubjectLabel;

  /// No description provided for @helpMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get helpMessageLabel;

  /// No description provided for @helpAttachmentsNote.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 attachments uploaded safely.'**
  String get helpAttachmentsNote;

  /// No description provided for @helpSubmitTicketCta.
  ///
  /// In en, this message translates to:
  /// **'Send ticket'**
  String get helpSubmitTicketCta;

  /// No description provided for @helpMyTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get helpMyTicketsTitle;

  /// No description provided for @helpReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply'**
  String get helpReplyHint;

  /// No description provided for @helpReplyCta.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get helpReplyCta;

  /// No description provided for @helpTicketCreated.
  ///
  /// In en, this message translates to:
  /// **'Support ticket created.'**
  String get helpTicketCreated;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountNotifications;

  /// No description provided for @accountLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get accountLanguageLabel;

  /// No description provided for @accountActiveDevices.
  ///
  /// In en, this message translates to:
  /// **'Active devices'**
  String get accountActiveDevices;

  /// No description provided for @accountRevokeCta.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get accountRevokeCta;

  /// No description provided for @accountLogoutCta.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogoutCta;

  /// No description provided for @accountPrivacyCta.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get accountPrivacyCta;

  /// No description provided for @accountTermsCta.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get accountTermsCta;

  /// No description provided for @accountDeleteCta.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteCta;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteGraceBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and files will be scheduled for deletion after a grace period. Enter the 6-digit OTP sent to your phone to confirm.'**
  String get accountDeleteGraceBody;

  /// No description provided for @accountDeleteSendOtpCta.
  ///
  /// In en, this message translates to:
  /// **'Send confirmation OTP'**
  String get accountDeleteSendOtpCta;

  /// No description provided for @accountDeleteOtpLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP'**
  String get accountDeleteOtpLabel;

  /// No description provided for @accountDeleteConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get accountDeleteConfirmCta;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy preferences'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'Both toggles start OFF. Turn them on only if you want to help improve ReelVani. We never send phone numbers, names, emails, or file names.'**
  String get consentBody;

  /// No description provided for @consentAnalyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous usage analytics'**
  String get consentAnalyticsLabel;

  /// No description provided for @consentAnalyticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Only 12 basic app events with a hashed ID.'**
  String get consentAnalyticsDesc;

  /// No description provided for @consentCrashLabel.
  ///
  /// In en, this message translates to:
  /// **'Share crash reports'**
  String get consentCrashLabel;

  /// No description provided for @consentCrashDesc.
  ///
  /// In en, this message translates to:
  /// **'Helps us fix bugs and slow screens faster.'**
  String get consentCrashDesc;

  /// No description provided for @consentSaveCta.
  ///
  /// In en, this message translates to:
  /// **'Save preferences'**
  String get consentSaveCta;

  /// No description provided for @debugTestCrash.
  ///
  /// In en, this message translates to:
  /// **'Test crash (debug only)'**
  String get debugTestCrash;

  /// No description provided for @notifChannelProgressName.
  ///
  /// In en, this message translates to:
  /// **'Video progress'**
  String get notifChannelProgressName;

  /// No description provided for @notifChannelProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Silent progress bar while your reel renders in the background.'**
  String get notifChannelProgressDesc;

  /// No description provided for @notifChannelReadyName.
  ///
  /// In en, this message translates to:
  /// **'Video ready'**
  String get notifChannelReadyName;

  /// No description provided for @notifChannelReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Alerts when your reel finishes or needs a retry.'**
  String get notifChannelReadyDesc;

  /// No description provided for @notifChannelUpdatesName.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get notifChannelUpdatesName;

  /// No description provided for @notifChannelUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Important ReelVani app updates.'**
  String get notifChannelUpdatesDesc;

  /// No description provided for @notifTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get notifTapToOpen;

  /// No description provided for @notifDeniedTipBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on anytime in Settings to get render alerts.'**
  String get notifDeniedTipBody;

  /// No description provided for @notifOpenSettingsCta.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notifOpenSettingsCta;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
