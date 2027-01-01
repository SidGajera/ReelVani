// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'ReelVani';

  @override
  String greetingByName(String name) {
    return 'नमस्कार, $name. आज एक स्वच्छ रील तयार करूया का?';
  }

  @override
  String get reassuranceLine =>
      'तुमच्या परवानगीशिवाय काहीही पोस्ट होत नाही. कधीही सहज पूर्ववत करता येते.';

  @override
  String tailoredPreviewMark(String business) {
    return '$business साठी तयार';
  }

  @override
  String get splashLoading => 'तुमचा स्टुडिओ तयार होत आहे...';

  @override
  String get updateRequiredTitle => 'कृपया ReelVani अपडेट करा';

  @override
  String get updateRequiredBody =>
      'सुरक्षितपणे संपादित आणि एक्सपोर्ट करण्यासाठी नवीन आवृत्ती आवश्यक आहे.';

  @override
  String get updateNowCta => 'Google Play वर अपडेट करा';

  @override
  String get retryCta => 'पुन्हा प्रयत्न करा';

  @override
  String get emptyTitle => 'इथे अजून काही नाही';

  @override
  String get emptyBody =>
      'तुम्ही क्लिप किंवा प्रोजेक्ट जोडल्यावर ते इथे दिसतील.';

  @override
  String get offlineTitle => 'तुम्ही ऑफलाइन आहात';

  @override
  String get offlineBody =>
      'तुमचे इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get errorGenericTitle => 'काहीतरी चुकले';

  @override
  String get errorGenericBody =>
      'आम्ही ही विनंती पूर्ण करू शकलो नाही. कृपया थोड्या वेळाने पुन्हा प्रयत्न करा.';

  @override
  String get errorRateLimited =>
      'खूप प्रयत्न झाले आहेत. कृपया थोडा वेळ थांबून पुन्हा प्रयत्न करा.';

  @override
  String get errorSessionRevoked =>
      'तुमचे सत्र संपले आहे. कृपया पुन्हा साइन इन करा.';

  @override
  String get errorUnauthorized => 'पुढे जाण्यासाठी कृपया साइन इन करा.';

  @override
  String get signInTitle => 'तुमचा स्टुडिओ तयार करा';

  @override
  String get signInSubtitle =>
      '6 अंकी कोड मिळवण्यासाठी तुमचा मोबाईल नंबर टाका.';

  @override
  String get studioTitle => 'तुमचा स्टुडिओ';

  @override
  String get studioEmptyBody =>
      'तुमची पहिली रील तयार करण्यासाठी लहान क्लिप रेकॉर्ड किंवा इम्पोर्ट करा.';

  @override
  String get introSkip => 'वगळा';

  @override
  String get introNext => 'पुढे';

  @override
  String get introGetStarted => 'सुरू करा';

  @override
  String get introSlide1Title => 'तुमच्या फोनवर रेकॉर्ड करा';

  @override
  String get introSlide1Body => 'तुमचा खरा चेहरा आणि आवाज नेहमी तुमचाच राहतो.';

  @override
  String get introSlide2Title => 'स्वच्छ आणि जलद कट्स';

  @override
  String get introSlide2Body =>
      'अडथळे काढून टाका आणि महत्त्वाच्या क्षणांवर लक्ष केंद्रित करा.';

  @override
  String get introSlide3Title => 'तुमच्या भाषेत कॅप्शन';

  @override
  String get introSlide3Body =>
      'गुजराती, हिंदी, मराठी किंवा इंग्रजी कॅप्शन सहज बनवा.';

  @override
  String get introSlide4Title => 'Policy Shield ने तपासा';

  @override
  String get introSlide4Body => 'एक्सपोर्ट करण्यापूर्वी दावे आणि संगीत तपासा.';

  @override
  String get introSlide5Title => 'तुमच्या मंजुरीनंतर एक्सपोर्ट';

  @override
  String get introSlide5Body => 'तुमच्या परवानगीशिवाय काहीही पोस्ट होत नाही.';

  @override
  String get phoneLabel => 'मोबाईल नंबर';

  @override
  String get phoneHint => '98765 43210';

  @override
  String get phoneInvalidError => 'वैध 10 अंकी मोबाईल नंबर टाका.';

  @override
  String get sendOtpCta => 'कोड पाठवा';

  @override
  String get otpTitle => '6 अंकी कोड टाका';

  @override
  String otpSubtitle(String phone) {
    return 'आम्ही $phone वर कोड पाठवला आहे.';
  }

  @override
  String get otpCodeLabel => 'पडताळणी कोड';

  @override
  String get otpVerifyCta => 'पडताळणी करा आणि पुढे जा';

  @override
  String otpResendIn(int seconds) {
    return '$seconds सेकंदात पुन्हा पाठवा';
  }

  @override
  String get otpResendCta => 'कोड पुन्हा पाठवा';

  @override
  String get otpChangeNumber => 'नंबर बदला';

  @override
  String get otpPasteHint => 'तुम्ही तुमचा SMS कोड इथे पेस्ट करू शकता.';

  @override
  String get profileStubTitle => 'तुमची प्रोफाइल पूर्ण करा';

  @override
  String get profileStubBody => 'प्रोफाइल सेटअप पुढील टप्प्यात (F2) येईल.';

  @override
  String get debugMenuTitle => 'डीबग सत्र';

  @override
  String get debugLogout => 'लॉगआउट';

  @override
  String get debugLogoutAll => 'सर्व डिव्हाइसवरून लॉगआउट';

  @override
  String get onboardingTitle => 'तुमची प्रोफाइल आणि दुकान सेट करा';

  @override
  String get personalSectionTitle => 'वैयक्तिक तपशील';

  @override
  String get businessSectionTitle => 'व्यवसायाचा तपशील';

  @override
  String get firstNameLabel => 'पहिले नाव';

  @override
  String get lastNameLabel => 'आडनाव';

  @override
  String get emailLabel => 'ईमेल पत्ता';

  @override
  String get verifiedMobileLabel => 'पडताळणी केलेला मोबाईल';

  @override
  String get verifiedBadge => 'पडताळणी झाली';

  @override
  String get savePersonalCta => 'वैयक्तिक तपशील जतन करा';

  @override
  String get businessNameLabel => 'व्यवसायाचे नाव';

  @override
  String get categoryLabel => 'प्रकार';

  @override
  String get languageLabel => 'मूळ भाषा';

  @override
  String get langGu => 'गुजराती';

  @override
  String get langHi => 'हिंदी';

  @override
  String get langMr => 'मराठी';

  @override
  String get langEn => 'इंग्रजी';

  @override
  String get cityLabel => 'शहर';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get addressLine1Label => 'पत्ता ओळ 1';

  @override
  String get addressLine2Label => 'पत्ता ओळ 2 (पर्यायी)';

  @override
  String get pincodeLabel => 'पिनकोड';

  @override
  String get businessMobileLabel => 'व्यवसाय मोबाईल';

  @override
  String get descriptionLabel => 'व्यवसायाचे वर्णन';

  @override
  String get descriptionHelper =>
      'तुमच्या दुकानासाठी योग्य कॅप्शन आणि भाषा ठरवायला मदत करते.';

  @override
  String descriptionCounter(int count) {
    return '$count/500';
  }

  @override
  String get saveBusinessCta => 'व्यवसाय जतन करा';

  @override
  String get draftRestoredBanner => 'मागील सत्रातील ड्राफ्ट परत आणला आहे.';

  @override
  String get errRequiredField => 'ही माहिती आवश्यक आहे.';

  @override
  String get errInvalidEmail => 'वैध ईमेल पत्ता टाका.';

  @override
  String get errInvalidPincode => 'वैध 6 अंकी पिनकोड टाका.';

  @override
  String get errDescriptionTooLong => 'वर्णन 500 अक्षरांमध्ये ठेवा.';

  @override
  String get savedToast => 'जतन झाले.';

  @override
  String get logoScreenTitle => 'व्यवसायाचा लोगो';

  @override
  String get logoScreenSubtitle =>
      'चौकोनी लोगो निवडा. आम्ही आपोआप स्पष्ट ब्रँड रंग निवडू.';

  @override
  String get logoPickGallery => 'गॅलरीमधून निवडा';

  @override
  String get logoPickCamera => 'फोटो घ्या';

  @override
  String get logoCropNote => 'लोगो आपोआप चौकोनी आकारात क्रॉप होईल.';

  @override
  String get logoUploading => 'लोगो अपलोड होत आहे...';

  @override
  String get logoTintPreviewLabel => 'तुमचा ब्रँड रंग';

  @override
  String get logoSkipForNow => 'स्टुडिओमध्ये पुढे जा';

  @override
  String get logoPickerUnavailable =>
      'गॅलरी आणि कॅमेरा पिकर डिव्हाइस बिल्डमध्ये सुरू होईल.';

  @override
  String get businessSwitcherTitle => 'तुमचे व्यवसाय';

  @override
  String get addBusinessCta => 'व्यवसाय जोडा';

  @override
  String get editBusinessCta => 'संपादित करा';

  @override
  String get archiveBusinessCta => 'आर्काइव्ह करा';

  @override
  String get archiveConfirmTitle => 'हा व्यवसाय आर्काइव्ह करायचा का?';

  @override
  String get archiveConfirmBody =>
      'तुम्ही कधीही नवीन व्यवसाय जोडू शकता. प्रोजेक्ट सुरक्षित राहतील.';

  @override
  String get cancelCta => 'रद्द करा';

  @override
  String get activeBusinessBadge => 'सक्रिय';

  @override
  String get brandMemoryTitle => 'ब्रँड मेमरी';

  @override
  String get brandMemorySubtitle =>
      'या व्यवसायाच्या कॅप्शन, शैली आणि सुरक्षा नियमांसाठी मार्गदर्शन करते.';

  @override
  String get memoryToneLabel => 'शैली';

  @override
  String get toneWarm => 'आत्मीय';

  @override
  String get toneFriendly => 'मैत्रीपूर्ण';

  @override
  String get toneProfessional => 'व्यावसायिक';

  @override
  String get memoryCaptionStyleLabel => 'कॅप्शन स्टाइल';

  @override
  String get captionCleanBottom => 'क्लीन बॉटम';

  @override
  String get captionWarmPill => 'वॉर्म पिल';

  @override
  String get captionCrispCard => 'क्रिस्प कार्ड';

  @override
  String get memoryRulesTitle => 'सुरक्षा नियम';

  @override
  String get ruleNeverBlameCustomers => 'Never blame customers';

  @override
  String get lockedRuleLabel => 'लॉक केलेला नियम';

  @override
  String get saveMemoryCta => 'ब्रँड मेमरी जतन करा';

  @override
  String get manageMemoryCta => 'ब्रँड मेमरी';

  @override
  String get manageLogoCta => 'लोगो आणि रंग';

  @override
  String get catFarmFresh => 'फार्म फ्रेश';

  @override
  String get catHomeKitchen => 'होम किचन';

  @override
  String get catFlourMill => 'पीठ गिरणी';

  @override
  String get catColdPressedOil => 'लाकडी घाण्याचे तेल';

  @override
  String get catWholesaleGrain => 'घाऊक धान्य';

  @override
  String get noBusinessesYet =>
      'ब्रँड मेमरी आणि लोगोसाठी तुमचा पहिला व्यवसाय जोडा.';

  @override
  String get importTitle => 'व्हिडिओ इम्पोर्ट करा';

  @override
  String get importSubtitle =>
      'एक किंवा अनेक व्हिडिओ निवडा. पायलटमध्ये कॉम्प्रेशनशिवाय मूळ क्वालिटी अपलोड होते.';

  @override
  String get importPickCta => 'गॅलरीमधून निवडा';

  @override
  String get importNoCompressionNote =>
      'मूळ क्वालिटी जपली जाते. सर्व्हर प्रत्येक फाइल पुन्हा तपासतो.';

  @override
  String get importEmptyBody =>
      'निवडलेल्या क्लिपचा कालावधी, आकार आणि स्थिती येथे दिसेल.';

  @override
  String get importAddToQueueCta => 'निवडलेल्या क्लिप अपलोड करा';

  @override
  String get importPickerUnavailable =>
      'गॅलरी पिकर डिव्हाइस बिल्डमध्ये सुरू होईल.';

  @override
  String clipDurationSize(String duration, String size) {
    return '$duration  |  $size';
  }

  @override
  String get rejectNotAVideo => 'ही व्हिडिओ फाइल नाही.';

  @override
  String get rejectTooLong => 'व्हिडिओ तुमच्या प्लॅन मर्यादेपेक्षा मोठा आहे.';

  @override
  String get rejectTooLarge => 'फाइल तुमच्या प्लॅन मर्यादेपेक्षा मोठी आहे.';

  @override
  String get rejectCorrupted => 'फाइल खराब किंवा रिकामी दिसते.';

  @override
  String get rejectUnsupported => 'हे व्हिडिओ फॉरमॅट समर्थित नाही.';

  @override
  String get recordTitle => 'रील रेकॉर्ड करा';

  @override
  String get recordSafeSaveNote =>
      'पोर्ट्रेट 9:16 मध्ये अ‍ॅप स्टोरेजमध्ये सुरक्षित जतन होते.';

  @override
  String get recordSafeZoneLabel => '9:16 सेफ झोन';

  @override
  String get recordPermissionTitle => 'कॅमेरा आणि माइकची परवानगी आवश्यक आहे';

  @override
  String get recordPermissionBody =>
      'कॅमेरा आणि माइक फक्त तुमचे खरे रेकॉर्डिंग करतानाच वापरले जातात.';

  @override
  String get recordGrantPermissionCta => 'कॅमेरा आणि माइकची परवानगी द्या';

  @override
  String get recordPermissionUnavailable =>
      'कॅमेरा प्लगइन डिव्हाइस बिल्डमध्ये सुरू होईल.';

  @override
  String get recordTimerLabel => 'टाइमर';

  @override
  String recordTimerValue(int seconds) {
    return '$secondsसे';
  }

  @override
  String get recordFlipCamera => 'कॅमेरा बदला';

  @override
  String get recordFlashLabel => 'फ्लॅश';

  @override
  String get recordFlashOff => 'बंद';

  @override
  String get recordFlashOn => 'सुरू';

  @override
  String get recordFlashAuto => 'ऑटो';

  @override
  String get recordStartCta => 'रेकॉर्डिंग सुरू करा';

  @override
  String get recordStopCta => 'रेकॉर्डिंग थांबवा';

  @override
  String get uploadQueueTitle => 'अपलोड रांग';

  @override
  String get uploadQueueWifiOnly => 'फक्त Wi-Fi वर अपलोड करा';

  @override
  String get uploadQueueBgNote =>
      'मोठे अपलोड बॅकग्राउंडमध्ये नोटिफिकेशनसह सुरू राहतात.';

  @override
  String get uploadQueueEmpty =>
      'अजून कोणतेही अपलोड नाही. व्हिडिओ इम्पोर्ट किंवा रेकॉर्ड करा.';

  @override
  String get stateQueued => 'रांगेत';

  @override
  String get stateWaitingWifi => 'Wi-Fi ची प्रतीक्षा';

  @override
  String get stateUploading => 'अपलोड होत आहे';

  @override
  String get statePaused => 'थांबवले';

  @override
  String get stateVerifying => 'तपासणी सुरू';

  @override
  String get stateReady => 'तयार';

  @override
  String get stateRejected => 'नाकारले';

  @override
  String get stateFailed => 'अयशस्वी';

  @override
  String get stateCancelled => 'रद्द';

  @override
  String get actionPause => 'थांबवा';

  @override
  String get actionResume => 'पुन्हा सुरू करा';

  @override
  String get actionCancel => 'रद्द करा';

  @override
  String get actionRetry => 'पुन्हा प्रयत्न';

  @override
  String get createProjectCta => 'प्रोजेक्ट तयार करा';

  @override
  String get createProjectTitle => 'नवीन प्रोजेक्ट';

  @override
  String get createProjectSubtitle =>
      'तयार क्लिप निवडा, क्रम ठरवा आणि नाव द्या.';

  @override
  String get projectNameLabel => 'प्रोजेक्टचे नाव';

  @override
  String get projectNameRequired => 'प्रोजेक्टचे नाव टाका.';

  @override
  String get projectNoReadyClips =>
      'प्रोजेक्ट सुरू करण्यासाठी किमान एक क्लिप तयार असणे आवश्यक आहे.';

  @override
  String get projectSelectAtLeastOne => 'किमान एक तयार क्लिप निवडा.';

  @override
  String get projectGoToEditorCta => 'एडिटर उघडा';

  @override
  String get moveUpLabel => 'वर हलवा';

  @override
  String get moveDownLabel => 'खाली हलवा';

  @override
  String get editorStubTitle => 'एडिटर';

  @override
  String get editorStubBody =>
      'तुमच्या क्लिप तयार आहेत. संपूर्ण एडिटर F4 मध्ये येईल.';

  @override
  String get navImport => 'इम्पोर्ट';

  @override
  String get navRecord => 'रेकॉर्ड';

  @override
  String get navUploads => 'अपलोड्स';

  @override
  String get editorTitle => 'रील संपादित करा';

  @override
  String get editorServerPreviewNote =>
      'सर्व्हर लो-रेज प्रीव्ह्यू. तुमच्या फोनवर FFmpeg नाही.';

  @override
  String get editorSaved => 'जतन झाले';

  @override
  String get editorSaving => 'जतन करत आहे...';

  @override
  String get editorConflictTitle => 'दुसऱ्या डिव्हाइसवर संपादित झाले';

  @override
  String get editorConflictBody =>
      'सर्व्हरवर नवीन आवृत्ती आहे. ती पुन्हा लोड करा किंवा तुमचा ड्राफ्ट ठेवा.';

  @override
  String get editorReloadLatest => 'नवीनतम लोड करा';

  @override
  String get editorCrashRecoveryTitle => 'जतन न केलेले बदल सापडले';

  @override
  String get editorCrashRecoveryBody =>
      'अ‍ॅप बंद होण्यापूर्वीचा ड्राफ्ट परत आणायचा का?';

  @override
  String get editorRecoverCta => 'परत आणा';

  @override
  String get editorDiscardCta => 'काढून टाका';

  @override
  String get editorUndo => 'पूर्ववत';

  @override
  String get editorRedo => 'पुन्हा करा';

  @override
  String get editorPlay => 'चालवा';

  @override
  String get editorPause => 'थांबवा';

  @override
  String get editorBefore => 'पूर्वी';

  @override
  String get editorAfter => 'नंतर';

  @override
  String get editorAnalyzeCta => 'विश्लेषण करा';

  @override
  String get editorSuggestionsTitle => 'स्मार्ट सूचना';

  @override
  String get editorApplyCta => 'लागू करा';

  @override
  String get editorDismissCta => 'वगळा';

  @override
  String get editorResetCta => 'रीसेट';

  @override
  String get editorDoneCta => 'झाले';

  @override
  String get toolTrimDeadAir => 'शांतता कापा';

  @override
  String get toolJumpCut => 'जंप कट';

  @override
  String get toolPunchIn => 'पंच-इन';

  @override
  String get toolSwapClip => 'क्लिप बदला';

  @override
  String get toolVoiceover => 'व्हॉइसओव्हर';

  @override
  String get toolCaptions => 'कॅप्शन';

  @override
  String get toolAudioEq => 'ऑडिओ EQ';

  @override
  String get trimStartLabel => 'सुरुवात कापा (ms)';

  @override
  String get trimEndLabel => 'शेवट कापा (ms)';

  @override
  String get jumpCutSplitLabel => 'प्लेहेडवर कापा';

  @override
  String get jumpCutApplyCta => 'जंप कट जोडा';

  @override
  String get punchInZoomLabel => 'झूम पातळी';

  @override
  String get swapClipHint => 'पहिल्या दोन क्लिपचा क्रम अदलाबदल करा.';

  @override
  String get swapClipCta => 'पहिल्या दोन क्लिप बदला';

  @override
  String get swapClipNeedTwo => 'क्रम बदलण्यासाठी किमान दोन क्लिप जोडा.';

  @override
  String get voSourceNone => 'मूळ ऑडिओ';

  @override
  String get voSourceRecord => 'आवाज रेकॉर्ड करा';

  @override
  String get voSourceTts => 'TTS आवाज';

  @override
  String get voRecordRationale =>
      'मायक्रोफोन परवानगी फक्त रेकॉर्डिंग करतानाच घेतली जाते.';

  @override
  String get voTtsConfirmLabel =>
      'मी पुष्टी करतो की हे सामान्य नॅरेशन आहे (व्हॉइस क्लोनिंग नाही).';

  @override
  String get voFaceLockWarningTitle => 'Zero-AI Face Lock चेतावणी';

  @override
  String get voFaceLockCloneBlocked =>
      'व्हॉइस क्लोनिंग बंद आहे. फक्त तुमचा खरा आवाज किंवा पुष्टी केलेले नॅरेशन चालेल.';

  @override
  String get voFaceLockConfirmNeeded =>
      'TTS ऑडिओ एक्सपोर्ट करण्यापूर्वी नॅरेशनची पुष्टी करा.';

  @override
  String get captionsTextLabel => 'कॅप्शन मजकूर बदला';

  @override
  String get captionsStyleLabel => 'कॅप्शन स्टाइल';

  @override
  String get captionStyleKesar => 'केसर गोल्ड';

  @override
  String get captionsSrtToggle => 'SRT सबटायटल फाइल एक्सपोर्ट करा';

  @override
  String get eqClearVoice => 'स्पष्ट आवाज';

  @override
  String get eqLoudShop => 'गोंगाटाचे दुकान';

  @override
  String get eqSoftMusic => 'हलके संगीत';

  @override
  String get eqDuckingToggle => 'बोलताना संगीत कमी करा';

  @override
  String eqLoudnessTarget(String lufs) {
    return 'लाउडनेस लक्ष्य: $lufs LUFS';
  }

  @override
  String get policyShieldTitle => 'Policy Shield';

  @override
  String get policyCheckCta => 'पॉलिसी तपासा';

  @override
  String get policyClear => 'सर्व ठीक आहे';

  @override
  String get policyWarn => 'चेतावण्या पहा';

  @override
  String get policyBlock => 'एक्सपोर्टपूर्वी थांबवले';

  @override
  String get policyNeverAutoEdit =>
      'आम्ही तुमचा मजकूर आपोआप बदलत नाही. कृपया स्वतः तपासून बदला.';

  @override
  String policySuggestionLabel(String fix) {
    return 'सुचवलेली दुरुस्ती: $fix';
  }

  @override
  String get exportQualityTitle => 'एक्सपोर्ट क्वालिटी';

  @override
  String get exportQualityCta => 'एक्सपोर्ट';

  @override
  String get exportAspectRatio => 'आस्पेक्ट रेशिओ';

  @override
  String get exportFpsLabel => 'फ्रेम रेट';

  @override
  String get exportPlanFreeNote =>
      'फ्री प्लॅनमध्ये एक्सपोर्टवर लहान ReelVani चिन्ह राहते.';

  @override
  String get exportPlanStudioNote =>
      'स्टुडिओ प्लॅनमध्ये वॉटरमार्कशिवाय 1080p एक्सपोर्ट होते.';

  @override
  String get exportSaveQualityCta => 'एक्सपोर्ट सेटिंग जतन करा';

  @override
  String get generateTitle => 'एक्सपोर्ट तयार करा';

  @override
  String get generateSubtitle =>
      'आमच्या सर्व्हरवर रेंडर करायच्या फाइल्स निवडा.';

  @override
  String get generateReel916 => 'रील 9:16 (नेहमी सुरू)';

  @override
  String get generateSquare11 => 'स्क्वेअर 1:1';

  @override
  String get generateCoverLogo => 'लोगोसह कव्हर';

  @override
  String get generateSrt => 'SRT कॅप्शन फाइल';

  @override
  String get generateMp3 => 'MP3 ऑडिओ फाइल';

  @override
  String get generateHindi => 'हिंदी आवृत्ती';

  @override
  String get generateEnglish => 'इंग्रजी आवृत्ती';

  @override
  String get generateHookVariants => '3 हुक प्रकार';

  @override
  String generateQuotaLeft(int count) {
    return 'या महिन्यात उरलेले रेंडर: $count';
  }

  @override
  String get generateQuotaUnlimited => 'स्टुडिओ प्लॅनवर अमर्यादित रेंडर';

  @override
  String get generateQuotaZeroMessage =>
      'या महिन्यात रेंडर शिल्लक नाहीत. अधिकसाठी स्टुडिओमध्ये अपग्रेड करा.';

  @override
  String get generateCta => 'आता तयार करा';

  @override
  String get notifPromptTitle => 'तयार झाल्यावर सूचना मिळवा';

  @override
  String get notifPromptBody =>
      'व्हिडिओ तयार झाल्यावर आम्ही एक सूचना पाठवू जेणेकरून तुम्ही अ‍ॅप बंद करू शकाल.';

  @override
  String get notifAllowCta => 'सूचनांना परवानगी द्या';

  @override
  String get notifEnabledBadge => 'सूचना सुरू आहेत';

  @override
  String get progressTitle => 'तुमची रील रेंडर होत आहे';

  @override
  String get progressKeepEditing => 'रेंडर होताना संपादन सुरू ठेवा';

  @override
  String get progressCancelCta => 'रेंडर रद्द करा';

  @override
  String get progressCancelConfirmTitle => 'हे रेंडर रद्द करायचे का?';

  @override
  String get progressCancelConfirmBody =>
      'आधीच पूर्ण झालेल्या फाइल्स सुरक्षित राहतील.';

  @override
  String get progressStagePolicy => 'Policy Shield तपासले';

  @override
  String get progressStageEdits => 'तुमचे बदल लागू केले';

  @override
  String get progressStageRender => 'व्हिडिओ रेंडर होत आहे';

  @override
  String get progressStagePackage => 'कॅप्शन आणि कव्हर तयार होत आहेत';

  @override
  String get progressOfflineBanner =>
      'सध्या ऑफलाइन आहात. शेवटची स्थिती दिसत आहे आणि पुन्हा सुरू होईल.';

  @override
  String get progressPartialTitle => 'काही फाइल्सना पुन्हा प्रयत्न आवश्यक आहे';

  @override
  String get progressFailedTitle => 'रेंडर पूर्ण होऊ शकले नाही';

  @override
  String get progressRetryFailedCta => 'अयशस्वी फाइल्स पुन्हा चालवा';

  @override
  String get progressViewReadyCta => 'तयार फाइल्स पहा';

  @override
  String get readyTitle => 'डाउनलोड आणि शेअरसाठी तयार';

  @override
  String get readyMediaStoreNote =>
      'Android MediaStore ने जतन होते. Android 10+ वर स्टोरेज परवानगी लागत नाही.';

  @override
  String get readyWifiHint =>
      'मोठ्या व्हिडिओ फाइल्स Wi-Fi वर वेगाने डाउनलोड होतात.';

  @override
  String get readyDownloadCta => 'डाउनलोड';

  @override
  String get readyDownloadZipCta => 'सर्व ZIP मध्ये डाउनलोड करा';

  @override
  String get readyZipQueuedToast => 'तुमची ZIP फाइल तयार होत आहे.';

  @override
  String get shareTitle => 'तुमची रील शेअर करा';

  @override
  String get shareCopyLinkCta => '7-दिवसांची लिंक कॉपी करा';

  @override
  String get shareLinkCopied => '7-दिवसांची लिंक कॉपी झाली.';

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
  String get studioContinueEditing => 'संपादन सुरू ठेवा';

  @override
  String get studioRecentVideos => 'अलीकडील व्हिडिओ';

  @override
  String get navGallery => 'गॅलरी';

  @override
  String get navPlans => 'प्लॅन्स';

  @override
  String get navHelp => 'मदत';

  @override
  String get navAccount => 'खाते';

  @override
  String get galleryTitle => 'गॅलरी आणि फोल्डर';

  @override
  String get gallerySearchHint => 'क्लिप किंवा एक्सपोर्ट शोधा';

  @override
  String get galleryRenameCta => 'नाव बदला';

  @override
  String get galleryMoveFolderCta => 'फोल्डर बदला';

  @override
  String get galleryDeleteCta => 'हटवा';

  @override
  String get galleryDeletedToast => 'हटवले.';

  @override
  String get galleryUndoCta => 'पूर्ववत करा';

  @override
  String get galleryEmpty => 'इथे कोणत्याही फाइल्स नाहीत.';

  @override
  String get plansTitle => 'तुमचा प्लॅन';

  @override
  String plansCurrentLabel(String plan) {
    return 'सध्याचा प्लॅन: $plan';
  }

  @override
  String get plansPilotNote =>
      'पायलटमध्ये बिलिंग बंद आहे. अपग्रेडसाठी आमच्या टीमशी बोला.';

  @override
  String get plansWatermarkFree => 'वॉटरमार्कशिवाय एक्सपोर्ट';

  @override
  String get plansWatermarkFreePlan =>
      'फ्री प्लॅन एक्सपोर्टवर लहान ReelVani चिन्ह';

  @override
  String get plansTalkToUsCta => 'आमच्याशी बोला';

  @override
  String get helpTitle => 'मदत आणि सपोर्ट';

  @override
  String get helpFaqTitle => 'नेहमीचे प्रश्न';

  @override
  String get helpFaqQ1 => 'ReelVani माझा चेहरा किंवा आवाज बदलते का?';

  @override
  String get helpFaqA1 =>
      'नाही. Zero-AI Face Lock तुमचा खरा चेहरा आणि आवाज तुमचाच ठेवते.';

  @override
  String get helpFaqQ2 => 'काहीही आपोआप पोस्ट होईल का?';

  @override
  String get helpFaqA2 =>
      'कधीच नाही. तुमच्या परवानगीशिवाय काहीही पोस्ट होत नाही.';

  @override
  String get helpCreateTicketTitle => 'सपोर्ट तिकीट तयार करा';

  @override
  String get helpCategoryLabel => 'प्रकार';

  @override
  String get helpSubjectLabel => 'विषय';

  @override
  String get helpMessageLabel => 'संदेश';

  @override
  String get helpAttachmentsNote =>
      'कमाल 3 संलग्न फाइल्स सुरक्षितपणे अपलोड होतात.';

  @override
  String get helpSubmitTicketCta => 'तिकीट पाठवा';

  @override
  String get helpMyTicketsTitle => 'माझी तिकिटे';

  @override
  String get helpReplyHint => 'उत्तर लिहा';

  @override
  String get helpReplyCta => 'उत्तर पाठवा';

  @override
  String get helpTicketCreated => 'सपोर्ट तिकीट तयार झाले.';

  @override
  String get accountTitle => 'खाते';

  @override
  String get accountEditProfile => 'प्रोफाइल संपादित करा';

  @override
  String get accountNotifications => 'सूचना';

  @override
  String get accountLanguageLabel => 'अ‍ॅपची भाषा';

  @override
  String get accountActiveDevices => 'सक्रिय डिव्हाइस';

  @override
  String get accountRevokeCta => 'रद्द करा';

  @override
  String get accountLogoutCta => 'लॉगआउट';

  @override
  String get accountPrivacyCta => 'गोपनीयता धोरण';

  @override
  String get accountTermsCta => 'सेवा अटी';

  @override
  String get accountDeleteCta => 'खाते हटवा';

  @override
  String get accountDeleteTitle => 'तुमचे खाते हटवा';

  @override
  String get accountDeleteGraceBody =>
      'ग्रेस कालावधीनंतर तुमचे खाते आणि फाइल्स हटवल्या जातील. पुष्टी करण्यासाठी 6 अंकी OTP टाका.';

  @override
  String get accountDeleteSendOtpCta => 'पुष्टी OTP पाठवा';

  @override
  String get accountDeleteOtpLabel => '6 अंकी OTP';

  @override
  String get accountDeleteConfirmCta => 'हटवण्याची पुष्टी करा';

  @override
  String get consentTitle => 'गोपनीयता प्राधान्ये';

  @override
  String get consentBody =>
      'दोन्ही पर्याय आधीपासून बंद आहेत. ReelVani सुधारण्यास मदत करायची असेल तरच चालू करा. आम्ही फोन नंबर, नाव, ईमेल किंवा फाइल नावे कधीही पाठवत नाही.';

  @override
  String get consentAnalyticsLabel => 'निनावी वापर आकडेवारी शेअर करा';

  @override
  String get consentAnalyticsDesc =>
      'हॅश्ड ID सह फक्त 12 मूलभूत अॅप इव्हेंट्स.';

  @override
  String get consentCrashLabel => 'क्रॅश रिपोर्ट शेअर करा';

  @override
  String get consentCrashDesc =>
      'बग आणि मंद स्क्रीन लवकर दुरुस्त करण्यास मदत होते.';

  @override
  String get consentSaveCta => 'प्राधान्ये जतन करा';

  @override
  String get debugTestCrash => 'क्रॅश टेस्ट (फक्त डिबग)';

  @override
  String get notifChannelProgressName => 'व्हिडिओ प्रगती';

  @override
  String get notifChannelProgressDesc =>
      'बॅकग्राउंडमध्ये रील रेंडर होताना शांत प्रगती बार.';

  @override
  String get notifChannelReadyName => 'व्हिडिओ तयार';

  @override
  String get notifChannelReadyDesc =>
      'रील तयार झाल्याची किंवा पुन्हा प्रयत्न करण्याची सूचना.';

  @override
  String get notifChannelUpdatesName => 'अॅप अपडेट्स';

  @override
  String get notifChannelUpdatesDesc => 'ReelVani अॅपचे महत्त्वाचे अपडेट्स.';

  @override
  String get notifTapToOpen => 'उघडण्यासाठी टॅप करा';

  @override
  String get notifDeniedTipBody =>
      'सूचना बंद आहेत. रेंडर अलर्टसाठी सेटिंग्जमध्ये कधीही चालू करा.';

  @override
  String get notifOpenSettingsCta => 'सेटिंग्ज उघडा';
}
