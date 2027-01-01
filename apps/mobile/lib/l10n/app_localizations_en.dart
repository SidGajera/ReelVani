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
  String get signInTitle => 'Create your studio';

  @override
  String get signInSubtitle =>
      'Enter your mobile number to get a 6-digit code.';

  @override
  String get studioTitle => 'Your Studio';

  @override
  String get studioEmptyBody =>
      'Record or import a short clip to build your first reel.';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introGetStarted => 'Get started';

  @override
  String get introSlide1Title => 'Record on your phone';

  @override
  String get introSlide1Body =>
      'Use your own real footage. Zero-AI Face Lock keeps your face and voice yours.';

  @override
  String get introSlide2Title => 'Smart cuts, zero fuss';

  @override
  String get introSlide2Body =>
      'Trim dead air, add jump cuts, and punch in on key moments safely.';

  @override
  String get introSlide3Title => 'Captions in your language';

  @override
  String get introSlide3Body =>
      'Create readable Gujarati, Hindi, Marathi, or English captions and SRT files.';

  @override
  String get introSlide4Title => 'Check with Policy Shield';

  @override
  String get introSlide4Body =>
      'Spot risky claims, unlicensed songs, or harsh wording before you export.';

  @override
  String get introSlide5Title => 'Export when you approve';

  @override
  String get introSlide5Body =>
      'Nothing posts without your approval. Easy undo anytime.';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '98765 43210';

  @override
  String get phoneInvalidError => 'Enter a valid 10-digit mobile number.';

  @override
  String get sendOtpCta => 'Send code';

  @override
  String get otpTitle => 'Enter 6-digit code';

  @override
  String otpSubtitle(String phone) {
    return 'We sent a code to $phone.';
  }

  @override
  String get otpCodeLabel => 'Verification code';

  @override
  String get otpVerifyCta => 'Verify and continue';

  @override
  String otpResendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get otpResendCta => 'Resend code';

  @override
  String get otpChangeNumber => 'Change number';

  @override
  String get otpPasteHint => 'You can paste your SMS code here.';

  @override
  String get profileStubTitle => 'Complete your profile';

  @override
  String get profileStubBody => 'Profile setup arrives in the next step (F2).';

  @override
  String get debugMenuTitle => 'Debug session';

  @override
  String get debugLogout => 'Logout';

  @override
  String get debugLogoutAll => 'Logout all devices';

  @override
  String get onboardingTitle => 'Set up your profile and shop';

  @override
  String get personalSectionTitle => 'Personal details';

  @override
  String get businessSectionTitle => 'Business details';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get emailLabel => 'Email address';

  @override
  String get verifiedMobileLabel => 'Verified mobile';

  @override
  String get verifiedBadge => 'Verified';

  @override
  String get savePersonalCta => 'Save personal details';

  @override
  String get businessNameLabel => 'Business name';

  @override
  String get categoryLabel => 'Category';

  @override
  String get languageLabel => 'Default language';

  @override
  String get langGu => 'Gujarati';

  @override
  String get langHi => 'Hindi';

  @override
  String get langMr => 'Marathi';

  @override
  String get langEn => 'English';

  @override
  String get cityLabel => 'City';

  @override
  String get stateLabel => 'State';

  @override
  String get addressLine1Label => 'Address line 1';

  @override
  String get addressLine2Label => 'Address line 2 (optional)';

  @override
  String get pincodeLabel => 'Pincode';

  @override
  String get businessMobileLabel => 'Business mobile';

  @override
  String get descriptionLabel => 'Business description';

  @override
  String get descriptionHelper =>
      'Helps tailor captions and tone for your shop.';

  @override
  String descriptionCounter(int count) {
    return '$count/500';
  }

  @override
  String get saveBusinessCta => 'Save business';

  @override
  String get draftRestoredBanner => 'Draft restored from your last session.';

  @override
  String get errRequiredField => 'This field is required.';

  @override
  String get errInvalidEmail => 'Enter a valid email address.';

  @override
  String get errInvalidPincode => 'Enter a valid 6-digit pincode.';

  @override
  String get errDescriptionTooLong =>
      'Keep the description within 500 characters.';

  @override
  String get savedToast => 'Saved.';

  @override
  String get logoScreenTitle => 'Business logo';

  @override
  String get logoScreenSubtitle =>
      'Pick a square logo. We choose one readable brand color automatically.';

  @override
  String get logoPickGallery => 'Choose from gallery';

  @override
  String get logoPickCamera => 'Take photo';

  @override
  String get logoCropNote => 'Cropped to a clean square automatically.';

  @override
  String get logoUploading => 'Uploading logo...';

  @override
  String get logoTintPreviewLabel => 'Your brand tint';

  @override
  String get logoSkipForNow => 'Continue to Studio';

  @override
  String get logoPickerUnavailable =>
      'Gallery and camera picker will be enabled on device build.';

  @override
  String get businessSwitcherTitle => 'Your businesses';

  @override
  String get addBusinessCta => 'Add business';

  @override
  String get editBusinessCta => 'Edit';

  @override
  String get archiveBusinessCta => 'Archive';

  @override
  String get archiveConfirmTitle => 'Archive this business?';

  @override
  String get archiveConfirmBody =>
      'You can add another business anytime. Active projects are kept safely.';

  @override
  String get cancelCta => 'Cancel';

  @override
  String get activeBusinessBadge => 'Active';

  @override
  String get brandMemoryTitle => 'Brand memory';

  @override
  String get brandMemorySubtitle =>
      'Guides your captions, tone, and safety rules for this business.';

  @override
  String get memoryToneLabel => 'Tone';

  @override
  String get toneWarm => 'Warm';

  @override
  String get toneFriendly => 'Friendly';

  @override
  String get toneProfessional => 'Professional';

  @override
  String get memoryCaptionStyleLabel => 'Caption style';

  @override
  String get captionCleanBottom => 'Clean bottom';

  @override
  String get captionWarmPill => 'Warm pill';

  @override
  String get captionCrispCard => 'Crisp card';

  @override
  String get memoryRulesTitle => 'Safety rules';

  @override
  String get ruleNeverBlameCustomers => 'Never blame customers';

  @override
  String get lockedRuleLabel => 'Locked rule';

  @override
  String get saveMemoryCta => 'Save brand memory';

  @override
  String get manageMemoryCta => 'Brand memory';

  @override
  String get manageLogoCta => 'Logo & tint';

  @override
  String get catFarmFresh => 'Farm fresh';

  @override
  String get catHomeKitchen => 'Home kitchen';

  @override
  String get catFlourMill => 'Flour mill';

  @override
  String get catColdPressedOil => 'Cold-pressed oil';

  @override
  String get catWholesaleGrain => 'Wholesale grain';

  @override
  String get noBusinessesYet =>
      'Add your first business to unlock brand memory and logos.';

  @override
  String get importTitle => 'Import videos';

  @override
  String get importSubtitle =>
      'Pick one or many videos. Originals upload safely with no compression in the pilot.';

  @override
  String get importPickCta => 'Choose from gallery';

  @override
  String get importNoCompressionNote =>
      'Original quality kept. We verify every file again on the server.';

  @override
  String get importEmptyBody =>
      'Selected clips will show their duration, size, and check status here.';

  @override
  String get importAddToQueueCta => 'Upload selected clips';

  @override
  String get importPickerUnavailable =>
      'Gallery picker will be enabled on device build.';

  @override
  String clipDurationSize(String duration, String size) {
    return '$duration  |  $size';
  }

  @override
  String get rejectNotAVideo => 'Not a video file.';

  @override
  String get rejectTooLong => 'Video is longer than your plan limit.';

  @override
  String get rejectTooLarge => 'File is larger than your plan limit.';

  @override
  String get rejectCorrupted => 'File appears corrupted or empty.';

  @override
  String get rejectUnsupported => 'Video format is not supported.';

  @override
  String get recordTitle => 'Record reel';

  @override
  String get recordSafeSaveNote =>
      'Saved safely to app storage in portrait 9:16.';

  @override
  String get recordSafeZoneLabel => '9:16 Safe zone';

  @override
  String get recordPermissionTitle => 'Camera and microphone needed';

  @override
  String get recordPermissionBody =>
      'We need camera and microphone access only while you record your own real footage. Zero-AI Face Lock keeps your face and voice yours.';

  @override
  String get recordGrantPermissionCta => 'Allow camera and mic';

  @override
  String get recordPermissionUnavailable =>
      'Camera plugin will be enabled on device build.';

  @override
  String get recordTimerLabel => 'Timer';

  @override
  String recordTimerValue(int seconds) {
    return '${seconds}s';
  }

  @override
  String get recordFlipCamera => 'Flip camera';

  @override
  String get recordFlashLabel => 'Flash';

  @override
  String get recordFlashOff => 'Off';

  @override
  String get recordFlashOn => 'On';

  @override
  String get recordFlashAuto => 'Auto';

  @override
  String get recordStartCta => 'Start recording';

  @override
  String get recordStopCta => 'Stop recording';

  @override
  String get uploadQueueTitle => 'Upload queue';

  @override
  String get uploadQueueWifiOnly => 'Upload on Wi-Fi only';

  @override
  String get uploadQueueBgNote =>
      'Large uploads continue in the background with a notification.';

  @override
  String get uploadQueueEmpty =>
      'No uploads yet. Import or record a video to get started.';

  @override
  String get stateQueued => 'Queued';

  @override
  String get stateWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String get stateUploading => 'Uploading';

  @override
  String get statePaused => 'Paused';

  @override
  String get stateVerifying => 'Verifying';

  @override
  String get stateReady => 'Ready';

  @override
  String get stateRejected => 'Rejected';

  @override
  String get stateFailed => 'Failed';

  @override
  String get stateCancelled => 'Cancelled';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get createProjectCta => 'Create project';

  @override
  String get createProjectTitle => 'New project';

  @override
  String get createProjectSubtitle =>
      'Pick ready clips, set their order, and give your reel a name.';

  @override
  String get projectNameLabel => 'Project name';

  @override
  String get projectNameRequired => 'Enter a project name.';

  @override
  String get projectNoReadyClips =>
      'Wait until at least one clip is Ready to start a project.';

  @override
  String get projectSelectAtLeastOne => 'Select at least one ready clip.';

  @override
  String get projectGoToEditorCta => 'Open editor';

  @override
  String get moveUpLabel => 'Move up';

  @override
  String get moveDownLabel => 'Move down';

  @override
  String get editorStubTitle => 'Editor';

  @override
  String get editorStubBody =>
      'Your clips are ready. Full editing arrives in F4.';

  @override
  String get navImport => 'Import';

  @override
  String get navRecord => 'Record';

  @override
  String get navUploads => 'Uploads';

  @override
  String get editorTitle => 'Edit reel';

  @override
  String get editorServerPreviewNote =>
      'Server low-res preview. No FFmpeg on your phone.';

  @override
  String get editorSaved => 'Saved';

  @override
  String get editorSaving => 'Saving...';

  @override
  String get editorConflictTitle => 'Edited on another device';

  @override
  String get editorConflictBody =>
      'A newer version exists on the server. Choose whether to reload it or keep your draft.';

  @override
  String get editorReloadLatest => 'Reload latest';

  @override
  String get editorCrashRecoveryTitle => 'Unsaved edits found';

  @override
  String get editorCrashRecoveryBody =>
      'Recover your draft from before the app closed?';

  @override
  String get editorRecoverCta => 'Recover';

  @override
  String get editorDiscardCta => 'Discard';

  @override
  String get editorUndo => 'Undo';

  @override
  String get editorRedo => 'Redo';

  @override
  String get editorPlay => 'Play';

  @override
  String get editorPause => 'Pause';

  @override
  String get editorBefore => 'Before';

  @override
  String get editorAfter => 'After';

  @override
  String get editorAnalyzeCta => 'Analyze';

  @override
  String get editorSuggestionsTitle => 'Smart suggestions';

  @override
  String get editorApplyCta => 'Apply';

  @override
  String get editorDismissCta => 'Dismiss';

  @override
  String get editorResetCta => 'Reset';

  @override
  String get editorDoneCta => 'Done';

  @override
  String get toolTrimDeadAir => 'Trim dead air';

  @override
  String get toolJumpCut => 'Jump cut';

  @override
  String get toolPunchIn => 'Punch-in';

  @override
  String get toolSwapClip => 'Swap clip';

  @override
  String get toolVoiceover => 'Voiceover';

  @override
  String get toolCaptions => 'Captions';

  @override
  String get toolAudioEq => 'Audio EQ';

  @override
  String get trimStartLabel => 'Trim start (ms)';

  @override
  String get trimEndLabel => 'Trim end (ms)';

  @override
  String get jumpCutSplitLabel => 'Split at playhead';

  @override
  String get jumpCutApplyCta => 'Add jump cut';

  @override
  String get punchInZoomLabel => 'Zoom level';

  @override
  String get swapClipHint => 'Swap the order of your first two clips.';

  @override
  String get swapClipCta => 'Swap first two clips';

  @override
  String get swapClipNeedTwo => 'Add at least two clips to swap order.';

  @override
  String get voSourceNone => 'Original audio';

  @override
  String get voSourceRecord => 'Record voice';

  @override
  String get voSourceTts => 'TTS voice';

  @override
  String get voRecordRationale =>
      'Microphone permission is needed only while recording your narration.';

  @override
  String get voTtsConfirmLabel =>
      'I confirm this is standard narration (no voice cloning).';

  @override
  String get voFaceLockWarningTitle => 'Zero-AI Face Lock warning';

  @override
  String get voFaceLockCloneBlocked =>
      'Voice cloning is blocked. Only your real voice or confirmed narration is allowed.';

  @override
  String get voFaceLockConfirmNeeded =>
      'Confirm narration before exporting TTS audio.';

  @override
  String get captionsTextLabel => 'Edit caption text';

  @override
  String get captionsStyleLabel => 'Caption style';

  @override
  String get captionStyleKesar => 'Kesar gold';

  @override
  String get captionsSrtToggle => 'Export SRT subtitle file';

  @override
  String get eqClearVoice => 'Clear voice';

  @override
  String get eqLoudShop => 'Loud shop';

  @override
  String get eqSoftMusic => 'Soft music';

  @override
  String get eqDuckingToggle => 'Lower music while speaking';

  @override
  String eqLoudnessTarget(String lufs) {
    return 'Loudness target: $lufs LUFS';
  }

  @override
  String get policyShieldTitle => 'Policy Shield';

  @override
  String get policyCheckCta => 'Check Policy';

  @override
  String get policyClear => 'All clear';

  @override
  String get policyWarn => 'Review warnings';

  @override
  String get policyBlock => 'Blocked before export';

  @override
  String get policyNeverAutoEdit =>
      'We never change your text automatically. Review and edit yourself.';

  @override
  String policySuggestionLabel(String fix) {
    return 'Suggested fix: $fix';
  }

  @override
  String get exportQualityTitle => 'Export quality';

  @override
  String get exportQualityCta => 'Export';

  @override
  String get exportAspectRatio => 'Aspect ratio';

  @override
  String get exportFpsLabel => 'Frame rate';

  @override
  String get exportPlanFreeNote =>
      'Free plan includes a small ReelVani mark on exports.';

  @override
  String get exportPlanStudioNote =>
      'Studio plan exports watermark-free 1080p.';

  @override
  String get exportSaveQualityCta => 'Save export settings';

  @override
  String get generateTitle => 'Generate exports';

  @override
  String get generateSubtitle =>
      'Choose the files you want to render safely on our server.';

  @override
  String get generateReel916 => 'Reel 9:16 (always on)';

  @override
  String get generateSquare11 => 'Square 1:1';

  @override
  String get generateCoverLogo => 'Cover with logo';

  @override
  String get generateSrt => 'SRT captions file';

  @override
  String get generateMp3 => 'MP3 audio file';

  @override
  String get generateHindi => 'Hindi version';

  @override
  String get generateEnglish => 'English version';

  @override
  String get generateHookVariants => '3 hook variants';

  @override
  String generateQuotaLeft(int count) {
    return 'Renders left this month: $count';
  }

  @override
  String get generateQuotaUnlimited => 'Unlimited renders on Studio plan';

  @override
  String get generateQuotaZeroMessage =>
      'No renders left this month. Upgrade to Studio to generate more.';

  @override
  String get generateCta => 'Generate now';

  @override
  String get notifPromptTitle => 'Get notified when ready';

  @override
  String get notifPromptBody =>
      'We will send one alert when your video finishes rendering so you can close the app.';

  @override
  String get notifAllowCta => 'Allow notifications';

  @override
  String get notifEnabledBadge => 'Notifications enabled';

  @override
  String get progressTitle => 'Rendering your reel';

  @override
  String get progressKeepEditing => 'Keep editing while it renders';

  @override
  String get progressCancelCta => 'Cancel render';

  @override
  String get progressCancelConfirmTitle => 'Cancel this render?';

  @override
  String get progressCancelConfirmBody =>
      'Files already finished will be kept safely.';

  @override
  String get progressStagePolicy => 'Checked Policy Shield';

  @override
  String get progressStageEdits => 'Applied your edits';

  @override
  String get progressStageRender => 'Rendering video';

  @override
  String get progressStagePackage => 'Writing captions and cover';

  @override
  String get progressOfflineBanner =>
      'Offline right now. Showing last known progress and resuming automatically.';

  @override
  String get progressPartialTitle => 'Some outputs need a retry';

  @override
  String get progressFailedTitle => 'Render could not finish';

  @override
  String get progressRetryFailedCta => 'Retry failed outputs';

  @override
  String get progressViewReadyCta => 'View ready files';

  @override
  String get readyTitle => 'Ready to download & share';

  @override
  String get readyMediaStoreNote =>
      'Saved via Android MediaStore. No storage permission needed on Android 10+.';

  @override
  String get readyWifiHint => 'Large video files download faster on Wi-Fi.';

  @override
  String get readyDownloadCta => 'Download';

  @override
  String get readyDownloadZipCta => 'Download all as ZIP';

  @override
  String get readyZipQueuedToast =>
      'Preparing your ZIP download. Your files stay private.';

  @override
  String get shareTitle => 'Share your reel';

  @override
  String get shareCopyLinkCta => 'Copy 7-day link';

  @override
  String get shareLinkCopied => '7-day link copied.';

  @override
  String get shareWhatsApp => 'WhatsApp';

  @override
  String get shareInstagram => 'Instagram';

  @override
  String get shareFacebook => 'Facebook';

  @override
  String get shareYouTube => 'YouTube';

  @override
  String get shareLinkedIn => 'LinkedIn';

  @override
  String get shareTelegram => 'Telegram';

  @override
  String get studioContinueEditing => 'Continue editing';

  @override
  String get studioRecentVideos => 'Recent videos';

  @override
  String get navGallery => 'Gallery';

  @override
  String get navPlans => 'Plans';

  @override
  String get navHelp => 'Help';

  @override
  String get navAccount => 'Account';

  @override
  String get galleryTitle => 'Gallery & folders';

  @override
  String get gallerySearchHint => 'Search clips or exports';

  @override
  String get galleryRenameCta => 'Rename';

  @override
  String get galleryMoveFolderCta => 'Move folder';

  @override
  String get galleryDeleteCta => 'Delete';

  @override
  String get galleryDeletedToast => 'Deleted.';

  @override
  String get galleryUndoCta => 'Undo';

  @override
  String get galleryEmpty => 'No files match this view.';

  @override
  String get plansTitle => 'Your plan';

  @override
  String plansCurrentLabel(String plan) {
    return 'Current plan: $plan';
  }

  @override
  String get plansPilotNote =>
      'Billing is turned off during the pilot. Talk to our team to upgrade.';

  @override
  String get plansWatermarkFree => 'Watermark-free exports';

  @override
  String get plansWatermarkFreePlan =>
      'Small ReelVani mark on Free plan exports';

  @override
  String get plansTalkToUsCta => 'Talk to us';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpFaqTitle => 'Common questions';

  @override
  String get helpFaqQ1 => 'Does ReelVani change my face or voice?';

  @override
  String get helpFaqA1 =>
      'No. Zero-AI Face Lock keeps your own real face and voice yours.';

  @override
  String get helpFaqQ2 => 'Will anything post automatically?';

  @override
  String get helpFaqA2 =>
      'Never. Nothing posts without your approval. Easy undo anytime.';

  @override
  String get helpCreateTicketTitle => 'Raise a support ticket';

  @override
  String get helpCategoryLabel => 'Category';

  @override
  String get helpSubjectLabel => 'Subject';

  @override
  String get helpMessageLabel => 'Message';

  @override
  String get helpAttachmentsNote => 'Up to 3 attachments uploaded safely.';

  @override
  String get helpSubmitTicketCta => 'Send ticket';

  @override
  String get helpMyTicketsTitle => 'My tickets';

  @override
  String get helpReplyHint => 'Write a reply';

  @override
  String get helpReplyCta => 'Send reply';

  @override
  String get helpTicketCreated => 'Support ticket created.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountNotifications => 'Notifications';

  @override
  String get accountLanguageLabel => 'App language';

  @override
  String get accountActiveDevices => 'Active devices';

  @override
  String get accountRevokeCta => 'Revoke';

  @override
  String get accountLogoutCta => 'Log out';

  @override
  String get accountPrivacyCta => 'Privacy policy';

  @override
  String get accountTermsCta => 'Terms of service';

  @override
  String get accountDeleteCta => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account';

  @override
  String get accountDeleteGraceBody =>
      'Your account and files will be scheduled for deletion after a grace period. Enter the 6-digit OTP sent to your phone to confirm.';

  @override
  String get accountDeleteSendOtpCta => 'Send confirmation OTP';

  @override
  String get accountDeleteOtpLabel => '6-digit OTP';

  @override
  String get accountDeleteConfirmCta => 'Confirm deletion';

  @override
  String get consentTitle => 'Privacy preferences';

  @override
  String get consentBody =>
      'Both toggles start OFF. Turn them on only if you want to help improve ReelVani. We never send phone numbers, names, emails, or file names.';

  @override
  String get consentAnalyticsLabel => 'Share anonymous usage analytics';

  @override
  String get consentAnalyticsDesc =>
      'Only 12 basic app events with a hashed ID.';

  @override
  String get consentCrashLabel => 'Share crash reports';

  @override
  String get consentCrashDesc => 'Helps us fix bugs and slow screens faster.';

  @override
  String get consentSaveCta => 'Save preferences';

  @override
  String get debugTestCrash => 'Test crash (debug only)';

  @override
  String get notifChannelProgressName => 'Video progress';

  @override
  String get notifChannelProgressDesc =>
      'Silent progress bar while your reel renders in the background.';

  @override
  String get notifChannelReadyName => 'Video ready';

  @override
  String get notifChannelReadyDesc =>
      'Alerts when your reel finishes or needs a retry.';

  @override
  String get notifChannelUpdatesName => 'App updates';

  @override
  String get notifChannelUpdatesDesc => 'Important ReelVani app updates.';

  @override
  String get notifTapToOpen => 'Tap to open';

  @override
  String get notifDeniedTipBody =>
      'Notifications are off. You can turn them on anytime in Settings to get render alerts.';

  @override
  String get notifOpenSettingsCta => 'Open settings';
}
