// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'ReelVani';

  @override
  String greetingByName(String name) {
    return 'नमस्ते, $name. आज एक साफ रील तैयार करें?';
  }

  @override
  String get reassuranceLine =>
      'आपकी अनुमति के बिना कुछ भी पोस्ट नहीं होता। कभी भी आसानी से पूर्ववत करें।';

  @override
  String tailoredPreviewMark(String business) {
    return '$business के लिए तैयार';
  }

  @override
  String get splashLoading => 'आपका स्टूडियो तैयार हो रहा है...';

  @override
  String get updateRequiredTitle => 'कृपया ReelVani अपडेट करें';

  @override
  String get updateRequiredBody =>
      'सुरक्षित रूप से संपादित और एक्सपोर्ट करने के लिए नया संस्करण जरूरी है।';

  @override
  String get updateNowCta => 'Google Play पर अपडेट करें';

  @override
  String get retryCta => 'फिर से कोशिश करें';

  @override
  String get emptyTitle => 'अभी यहाँ कुछ नहीं है';

  @override
  String get emptyBody =>
      'जब आप क्लिप या प्रोजेक्ट जोड़ेंगे, तो वे यहाँ दिखेंगे।';

  @override
  String get offlineTitle => 'आप ऑफलाइन हैं';

  @override
  String get offlineBody => 'अपना इंटरनेट कनेक्शन जांचें और फिर से कोशिश करें।';

  @override
  String get errorGenericTitle => 'कुछ गलत हो गया';

  @override
  String get errorGenericBody =>
      'हम यह अनुरोध पूरा नहीं कर सके। कृपया थोड़ी देर में फिर प्रयास करें।';

  @override
  String get errorRateLimited =>
      'बहुत अधिक प्रयास हुए हैं। कृपया कुछ समय बाद फिर प्रयास करें।';

  @override
  String get errorSessionRevoked =>
      'आपका सत्र समाप्त हो गया है। कृपया फिर से साइन इन करें।';

  @override
  String get errorUnauthorized => 'जारी रखने के लिए कृपया साइन इन करें।';

  @override
  String get signInTitle => 'अपना स्टूडियो बनाएं';

  @override
  String get signInSubtitle =>
      '6-अंकों का कोड पाने के लिए अपना मोबाइल नंबर दर्ज करें।';

  @override
  String get studioTitle => 'आपका स्टूडियो';

  @override
  String get studioEmptyBody =>
      'अपनी पहली रील बनाने के लिए एक छोटा क्लिप रिकॉर्ड या इम्पोर्ट करें।';

  @override
  String get introSkip => 'छोड़ें';

  @override
  String get introNext => 'आगे';

  @override
  String get introGetStarted => 'शुरू करें';

  @override
  String get introSlide1Title => 'अपने फोन से रिकॉर्ड करें';

  @override
  String get introSlide1Body =>
      'आपका असली चेहरा और आवाज हमेशा आपके ही रहते हैं।';

  @override
  String get introSlide2Title => 'साफ और तेज कट्स';

  @override
  String get introSlide2Body =>
      'रुकावटें हटाएं और मुख्य बातों पर पंच-इन जोड़ें।';

  @override
  String get introSlide3Title => 'आपकी भाषा में कैप्शन';

  @override
  String get introSlide3Body =>
      'गुजराती, हिंदी, मराठी या अंग्रेजी कैप्शन आसानी से बनाएं।';

  @override
  String get introSlide4Title => 'Policy Shield से जांचें';

  @override
  String get introSlide4Body => 'एक्सपोर्ट से पहले दावे और संगीत की जांच करें।';

  @override
  String get introSlide5Title => 'आपकी मंजूरी के बाद एक्सपोर्ट';

  @override
  String get introSlide5Body =>
      'आपकी अनुमति के बिना कुछ भी पोस्ट नहीं होता। कभी भी पूर्ववत करें।';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get phoneHint => '98765 43210';

  @override
  String get phoneInvalidError => 'सही 10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get sendOtpCta => 'कोड भेजें';

  @override
  String get otpTitle => '6 अंकों का कोड दर्ज करें';

  @override
  String otpSubtitle(String phone) {
    return 'हमने $phone पर कोड भेजा है।';
  }

  @override
  String get otpCodeLabel => 'सत्यापन कोड';

  @override
  String get otpVerifyCta => 'सत्यापित करें और आगे बढ़ें';

  @override
  String otpResendIn(int seconds) {
    return '$seconds सेकंड में फिर भेजें';
  }

  @override
  String get otpResendCta => 'कोड फिर भेजें';

  @override
  String get otpChangeNumber => 'नंबर बदलें';

  @override
  String get otpPasteHint => 'आप अपना SMS कोड यहाँ पेस्ट कर सकते हैं।';

  @override
  String get profileStubTitle => 'अपनी प्रोफाइल पूरी करें';

  @override
  String get profileStubBody => 'प्रोफाइल सेटअप अगले चरण (F2) में जोड़ा जाएगा।';

  @override
  String get debugMenuTitle => 'डीबग सत्र';

  @override
  String get debugLogout => 'लॉगआउट';

  @override
  String get debugLogoutAll => 'सभी डिवाइस से लॉगआउट';

  @override
  String get onboardingTitle => 'अपनी प्रोफाइल और दुकान सेट करें';

  @override
  String get personalSectionTitle => 'व्यक्तिगत जानकारी';

  @override
  String get businessSectionTitle => 'व्यवसाय की जानकारी';

  @override
  String get firstNameLabel => 'पहला नाम';

  @override
  String get lastNameLabel => 'अंतिम नाम';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get verifiedMobileLabel => 'सत्यापित मोबाइल';

  @override
  String get verifiedBadge => 'सत्यापित';

  @override
  String get savePersonalCta => 'व्यक्तिगत जानकारी सहेजें';

  @override
  String get businessNameLabel => 'व्यवसाय का नाम';

  @override
  String get categoryLabel => 'श्रेणी';

  @override
  String get languageLabel => 'डिफॉल्ट भाषा';

  @override
  String get langGu => 'गुजराती';

  @override
  String get langHi => 'हिंदी';

  @override
  String get langMr => 'मराठी';

  @override
  String get langEn => 'अंग्रेजी';

  @override
  String get cityLabel => 'शहर';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get addressLine1Label => 'पता पंक्ति 1';

  @override
  String get addressLine2Label => 'पता पंक्ति 2 (वैकल्पिक)';

  @override
  String get pincodeLabel => 'पिनकोड';

  @override
  String get businessMobileLabel => 'व्यवसाय मोबाइल';

  @override
  String get descriptionLabel => 'व्यवसाय का विवरण';

  @override
  String get descriptionHelper =>
      'आपकी दुकान के लिए सही कैप्शन और लहजा तय करने में मदद करता है।';

  @override
  String descriptionCounter(int count) {
    return '$count/500';
  }

  @override
  String get saveBusinessCta => 'व्यवसाय सहेजें';

  @override
  String get draftRestoredBanner => 'पिछले सत्र का ड्राफ्ट वापस लाया गया।';

  @override
  String get errRequiredField => 'यह जानकारी जरूरी है।';

  @override
  String get errInvalidEmail => 'सही ईमेल पता दर्ज करें।';

  @override
  String get errInvalidPincode => 'सही 6 अंकों का पिनकोड दर्ज करें।';

  @override
  String get errDescriptionTooLong => 'विवरण 500 अक्षरों के अंदर रखें।';

  @override
  String get savedToast => 'सहेजा गया।';

  @override
  String get logoScreenTitle => 'व्यवसाय का लोगो';

  @override
  String get logoScreenSubtitle =>
      'एक चौकोर लोगो चुनें। हम अपने आप एक साफ ब्रांड रंग चुन लेंगे।';

  @override
  String get logoPickGallery => 'गैलरी से चुनें';

  @override
  String get logoPickCamera => 'फोटो लें';

  @override
  String get logoCropNote => 'लोगो अपने आप साफ चौकोर आकार में क्रॉप होगा।';

  @override
  String get logoUploading => 'लोगो अपलोड हो रहा है...';

  @override
  String get logoTintPreviewLabel => 'आपका ब्रांड रंग';

  @override
  String get logoSkipForNow => 'स्टूडियो में आगे बढ़ें';

  @override
  String get logoPickerUnavailable =>
      'गैलरी और कैमरा पिकर डिवाइस बिल्ड पर चालू होगा।';

  @override
  String get businessSwitcherTitle => 'आपके व्यवसाय';

  @override
  String get addBusinessCta => 'व्यवसाय जोड़ें';

  @override
  String get editBusinessCta => 'संपादित करें';

  @override
  String get archiveBusinessCta => 'आर्काइव करें';

  @override
  String get archiveConfirmTitle => 'क्या इस व्यवसाय को आर्काइव करें?';

  @override
  String get archiveConfirmBody =>
      'आप कभी भी नया व्यवसाय जोड़ सकते हैं। मौजूदा प्रोजेक्ट सुरक्षित रहेंगे।';

  @override
  String get cancelCta => 'रद्द करें';

  @override
  String get activeBusinessBadge => 'सक्रिय';

  @override
  String get brandMemoryTitle => 'ब्रांड मेमोरी';

  @override
  String get brandMemorySubtitle =>
      'इस व्यवसाय के कैप्शन, लहजे और सुरक्षा नियमों को तय करती है।';

  @override
  String get memoryToneLabel => 'लहजा';

  @override
  String get toneWarm => 'आत्मीय';

  @override
  String get toneFriendly => 'दोस्ताना';

  @override
  String get toneProfessional => 'पेशेवर';

  @override
  String get memoryCaptionStyleLabel => 'कैप्शन शैली';

  @override
  String get captionCleanBottom => 'साफ बॉटम';

  @override
  String get captionWarmPill => 'वॉर्म पिल';

  @override
  String get captionCrispCard => 'क्रिस्प कार्ड';

  @override
  String get memoryRulesTitle => 'सुरक्षा नियम';

  @override
  String get ruleNeverBlameCustomers => 'Never blame customers';

  @override
  String get lockedRuleLabel => 'लॉक किया गया नियम';

  @override
  String get saveMemoryCta => 'ब्रांड मेमोरी सहेजें';

  @override
  String get manageMemoryCta => 'ब्रांड मेमोरी';

  @override
  String get manageLogoCta => 'लोगो और रंग';

  @override
  String get catFarmFresh => 'फार्म फ्रेश';

  @override
  String get catHomeKitchen => 'होम किचन';

  @override
  String get catFlourMill => 'आटा चक्की';

  @override
  String get catColdPressedOil => 'कच्ची घानी तेल';

  @override
  String get catWholesaleGrain => 'थोक अनाज';

  @override
  String get noBusinessesYet =>
      'ब्रांड मेमोरी और लोगो शुरू करने के लिए अपना पहला व्यवसाय जोड़ें।';

  @override
  String get importTitle => 'वीडियो इम्पोर्ट करें';

  @override
  String get importSubtitle =>
      'एक या अधिक वीडियो चुनें। पायलट में बिना कम्प्रेशन के मूल क्वालिटी अपलोड होती है।';

  @override
  String get importPickCta => 'गैलरी से चुनें';

  @override
  String get importNoCompressionNote =>
      'मूल क्वालिटी सुरक्षित रहती है। सर्वर हर फाइल फिर से जांचता है।';

  @override
  String get importEmptyBody =>
      'चुने गए क्लिप की अवधि, साइज और जांच स्थिति यहाँ दिखेगी।';

  @override
  String get importAddToQueueCta => 'चुने गए क्लिप अपलोड करें';

  @override
  String get importPickerUnavailable => 'गैलरी पिकर डिवाइस बिल्ड पर चालू होगा।';

  @override
  String clipDurationSize(String duration, String size) {
    return '$duration  |  $size';
  }

  @override
  String get rejectNotAVideo => 'यह वीडियो फाइल नहीं है।';

  @override
  String get rejectTooLong => 'वीडियो आपकी प्लान सीमा से लंबा है।';

  @override
  String get rejectTooLarge => 'फाइल आपकी प्लान सीमा से बड़ी है।';

  @override
  String get rejectCorrupted => 'फाइल खराब या खाली लग रही है।';

  @override
  String get rejectUnsupported => 'यह वीडियो फॉर्मेट समर्थित नहीं है।';

  @override
  String get recordTitle => 'रील रिकॉर्ड करें';

  @override
  String get recordSafeSaveNote =>
      'पोर्ट्रेट 9:16 में ऐप स्टोरेज में सुरक्षित सेव होता है।';

  @override
  String get recordSafeZoneLabel => '9:16 सेफ जोन';

  @override
  String get recordPermissionTitle => 'कैमरा और माइक की अनुमति चाहिए';

  @override
  String get recordPermissionBody =>
      'कैमरा और माइक का उपयोग सिर्फ आपकी असली रिकॉर्डिंग के समय होता है।';

  @override
  String get recordGrantPermissionCta => 'कैमरा और माइक की अनुमति दें';

  @override
  String get recordPermissionUnavailable =>
      'कैमरा प्लगइन डिवाइस बिल्ड पर चालू होगा।';

  @override
  String get recordTimerLabel => 'टाइमर';

  @override
  String recordTimerValue(int seconds) {
    return '$secondsसे';
  }

  @override
  String get recordFlipCamera => 'कैमरा बदलें';

  @override
  String get recordFlashLabel => 'फ्लैश';

  @override
  String get recordFlashOff => 'बंद';

  @override
  String get recordFlashOn => 'चालू';

  @override
  String get recordFlashAuto => 'ऑटो';

  @override
  String get recordStartCta => 'रिकॉर्डिंग शुरू करें';

  @override
  String get recordStopCta => 'रिकॉर्डिंग रोकें';

  @override
  String get uploadQueueTitle => 'अपलोड कतार';

  @override
  String get uploadQueueWifiOnly => 'सिर्फ Wi-Fi पर अपलोड करें';

  @override
  String get uploadQueueBgNote =>
      'बड़े अपलोड बैकग्राउंड में नोटिफिकेशन के साथ चलते रहते हैं।';

  @override
  String get uploadQueueEmpty =>
      'अभी कोई अपलोड नहीं है। वीडियो इम्पोर्ट या रिकॉर्ड करें।';

  @override
  String get stateQueued => 'कतार में';

  @override
  String get stateWaitingWifi => 'Wi-Fi की प्रतीक्षा';

  @override
  String get stateUploading => 'अपलोड हो रहा है';

  @override
  String get statePaused => 'रुका हुआ';

  @override
  String get stateVerifying => 'जांच हो रही है';

  @override
  String get stateReady => 'तैयार';

  @override
  String get stateRejected => 'अस्वीकृत';

  @override
  String get stateFailed => 'विफल';

  @override
  String get stateCancelled => 'रद्द';

  @override
  String get actionPause => 'रोकें';

  @override
  String get actionResume => 'फिर शुरू करें';

  @override
  String get actionCancel => 'रद्द करें';

  @override
  String get actionRetry => 'पुनः प्रयास';

  @override
  String get createProjectCta => 'प्रोजेक्ट बनाएं';

  @override
  String get createProjectTitle => 'नया प्रोजेक्ट';

  @override
  String get createProjectSubtitle =>
      'तैयार क्लिप चुनें, क्रम तय करें और नाम दें।';

  @override
  String get projectNameLabel => 'प्रोजेक्ट का नाम';

  @override
  String get projectNameRequired => 'प्रोजेक्ट का नाम दर्ज करें।';

  @override
  String get projectNoReadyClips =>
      'प्रोजेक्ट शुरू करने के लिए कम से कम एक क्लिप तैयार होना चाहिए।';

  @override
  String get projectSelectAtLeastOne => 'कम से कम एक तैयार क्लिप चुनें।';

  @override
  String get projectGoToEditorCta => 'एडिटर खोलें';

  @override
  String get moveUpLabel => 'ऊपर ले जाएं';

  @override
  String get moveDownLabel => 'नीचे ले जाएं';

  @override
  String get editorStubTitle => 'एडिटर';

  @override
  String get editorStubBody => 'आपके क्लिप तैयार हैं। पूरा एडिटर F4 में आएगा।';

  @override
  String get navImport => 'इम्पोर्ट';

  @override
  String get navRecord => 'रिकॉर्ड';

  @override
  String get navUploads => 'अपलोड्स';

  @override
  String get editorTitle => 'रील संपादित करें';

  @override
  String get editorServerPreviewNote =>
      'सर्वर लो-रेज प्रीव्यू। आपके फोन पर FFmpeg नहीं है।';

  @override
  String get editorSaved => 'सहेजा गया';

  @override
  String get editorSaving => 'सहेजा जा रहा है...';

  @override
  String get editorConflictTitle => 'दूसरे डिवाइस पर संपादित हुआ';

  @override
  String get editorConflictBody =>
      'सर्वर पर नया संस्करण मौजूद है। इसे फिर से लोड करें या अपना ड्राफ्ट रखें।';

  @override
  String get editorReloadLatest => 'नवीनतम लोड करें';

  @override
  String get editorCrashRecoveryTitle => 'असहेजे बदलाव मिले';

  @override
  String get editorCrashRecoveryBody =>
      'ऐप बंद होने से पहले का ड्राफ्ट वापस लाएं?';

  @override
  String get editorRecoverCta => 'वापस लाएं';

  @override
  String get editorDiscardCta => 'हटाएं';

  @override
  String get editorUndo => 'पूर्ववत';

  @override
  String get editorRedo => 'फिर करें';

  @override
  String get editorPlay => 'चलाएं';

  @override
  String get editorPause => 'रोकें';

  @override
  String get editorBefore => 'पहले';

  @override
  String get editorAfter => 'बाद में';

  @override
  String get editorAnalyzeCta => 'विश्लेषण करें';

  @override
  String get editorSuggestionsTitle => 'स्मार्ट सुझाव';

  @override
  String get editorApplyCta => 'लागू करें';

  @override
  String get editorDismissCta => 'छोड़ें';

  @override
  String get editorResetCta => 'रीसेट';

  @override
  String get editorDoneCta => 'हो गया';

  @override
  String get toolTrimDeadAir => 'चुप्पी काटें';

  @override
  String get toolJumpCut => 'जंप कट';

  @override
  String get toolPunchIn => 'पंच-इन';

  @override
  String get toolSwapClip => 'क्लिप बदलें';

  @override
  String get toolVoiceover => 'वॉइसओवर';

  @override
  String get toolCaptions => 'कैप्शन';

  @override
  String get toolAudioEq => 'ऑडियो EQ';

  @override
  String get trimStartLabel => 'शुरुआत काटें (ms)';

  @override
  String get trimEndLabel => 'अंत काटें (ms)';

  @override
  String get jumpCutSplitLabel => 'प्लेहेड पर काटें';

  @override
  String get jumpCutApplyCta => 'जंप कट जोड़ें';

  @override
  String get punchInZoomLabel => 'जूम स्तर';

  @override
  String get swapClipHint => 'पहली दो क्लिप का क्रम आपस में बदलें।';

  @override
  String get swapClipCta => 'पहली दो क्लिप बदलें';

  @override
  String get swapClipNeedTwo => 'क्रम बदलने के लिए कम से कम दो क्लिप जोड़ें।';

  @override
  String get voSourceNone => 'मूल ऑडियो';

  @override
  String get voSourceRecord => 'आवाज रिकॉर्ड करें';

  @override
  String get voSourceTts => 'TTS आवाज';

  @override
  String get voRecordRationale =>
      'माइक्रोफोन अनुमति केवल आपकी आवाज रिकॉर्ड करते समय ली जाती है।';

  @override
  String get voTtsConfirmLabel =>
      'मैं पुष्टि करता हूँ कि यह सामान्य नैरेशन है (वॉइस क्लोनिंग नहीं)।';

  @override
  String get voFaceLockWarningTitle => 'Zero-AI Face Lock चेतावनी';

  @override
  String get voFaceLockCloneBlocked =>
      'वॉइस क्लोनिंग प्रतिबंधित है। केवल असली आवाज या पुष्टि की गई नैरेशन की अनुमति है।';

  @override
  String get voFaceLockConfirmNeeded =>
      'TTS ऑडियो एक्सपोर्ट करने से पहले नैरेशन की पुष्टि करें।';

  @override
  String get captionsTextLabel => 'कैप्शन टेक्स्ट संपादित करें';

  @override
  String get captionsStyleLabel => 'कैप्शन शैली';

  @override
  String get captionStyleKesar => 'केसर गोल्ड';

  @override
  String get captionsSrtToggle => 'SRT सबटाइटल फाइल एक्सपोर्ट करें';

  @override
  String get eqClearVoice => 'साफ आवाज';

  @override
  String get eqLoudShop => 'भीड़भाड़ वाली दुकान';

  @override
  String get eqSoftMusic => 'हल्का संगीत';

  @override
  String get eqDuckingToggle => 'बोलते समय संगीत धीमा करें';

  @override
  String eqLoudnessTarget(String lufs) {
    return 'लाउडनेस लक्ष्य: $lufs LUFS';
  }

  @override
  String get policyShieldTitle => 'Policy Shield';

  @override
  String get policyCheckCta => 'पॉलिसी जांचें';

  @override
  String get policyClear => 'सब सही है';

  @override
  String get policyWarn => 'चेतावनियाँ देखें';

  @override
  String get policyBlock => 'एक्सपोर्ट से पहले रोका गया';

  @override
  String get policyNeverAutoEdit =>
      'हम आपका टेक्स्ट अपने आप नहीं बदलते। कृपया खुद जांच कर बदलें।';

  @override
  String policySuggestionLabel(String fix) {
    return 'सुझाया गया सुधार: $fix';
  }

  @override
  String get exportQualityTitle => 'एक्सपोर्ट क्वालिटी';

  @override
  String get exportQualityCta => 'एक्सपोर्ट';

  @override
  String get exportAspectRatio => 'आस्पेक्ट रेशियो';

  @override
  String get exportFpsLabel => 'फ्रेम रेट';

  @override
  String get exportPlanFreeNote =>
      'फ्री प्लान में एक्सपोर्ट पर छोटा ReelVani चिन्ह रहता है।';

  @override
  String get exportPlanStudioNote =>
      'स्टूडियो प्लान में बिना वॉटरमार्क 1080p एक्सपोर्ट होता है।';

  @override
  String get exportSaveQualityCta => 'एक्सपोर्ट सेटिंग सहेजें';

  @override
  String get generateTitle => 'एक्सपोर्ट तैयार करें';

  @override
  String get generateSubtitle =>
      'वे फाइलें चुनें जिन्हें आप हमारे सर्वर पर रेंडर करना चाहते हैं।';

  @override
  String get generateReel916 => 'रील 9:16 (हमेशा चालू)';

  @override
  String get generateSquare11 => 'स्क्वायर 1:1';

  @override
  String get generateCoverLogo => 'लोगो वाला कवर';

  @override
  String get generateSrt => 'SRT कैप्शन फाइल';

  @override
  String get generateMp3 => 'MP3 ऑडियो फाइल';

  @override
  String get generateHindi => 'हिंदी संस्करण';

  @override
  String get generateEnglish => 'अंग्रेजी संस्करण';

  @override
  String get generateHookVariants => '3 हुक वेरिएंट';

  @override
  String generateQuotaLeft(int count) {
    return 'इस महीने बचे रेंडर: $count';
  }

  @override
  String get generateQuotaUnlimited => 'स्टूडियो प्लान में अनलिमिटेड रेंडर';

  @override
  String get generateQuotaZeroMessage =>
      'इस महीने कोई रेंडर नहीं बचा है। अधिक के लिए स्टूडियो में अपग्रेड करें।';

  @override
  String get generateCta => 'अभी तैयार करें';

  @override
  String get notifPromptTitle => 'तैयार होने पर सूचना पाएं';

  @override
  String get notifPromptBody =>
      'वीडियो तैयार होने पर हम एक संदेश भेजेंगे ताकि आप ऐप बंद कर सकें।';

  @override
  String get notifAllowCta => 'सूचनाओं की अनुमति दें';

  @override
  String get notifEnabledBadge => 'सूचनाएं चालू हैं';

  @override
  String get progressTitle => 'आपकी रील रेंडर हो रही है';

  @override
  String get progressKeepEditing => 'रेंडर होते समय संपादन जारी रखें';

  @override
  String get progressCancelCta => 'रेंडर रद्द करें';

  @override
  String get progressCancelConfirmTitle => 'क्या यह रेंडर रद्द करें?';

  @override
  String get progressCancelConfirmBody =>
      'पहले से पूरी हो चुकी फाइलें सुरक्षित रहेंगी।';

  @override
  String get progressStagePolicy => 'Policy Shield की जांच हुई';

  @override
  String get progressStageEdits => 'आपके बदलाव लागू हुए';

  @override
  String get progressStageRender => 'वीडियो रेंडर हो रहा है';

  @override
  String get progressStagePackage => 'कैप्शन और कवर तैयार हो रहे हैं';

  @override
  String get progressOfflineBanner =>
      'अभी ऑफलाइन हैं। पिछली स्थिति दिख रही है और कनेक्ट होने पर फिर शुरू होगा।';

  @override
  String get progressPartialTitle => 'कुछ फाइलों को फिर से कोशिश चाहिए';

  @override
  String get progressFailedTitle => 'रेंडर पूरा नहीं हो सका';

  @override
  String get progressRetryFailedCta => 'विफल फाइलें फिर चलाएं';

  @override
  String get progressViewReadyCta => 'तैयार फाइलें देखें';

  @override
  String get readyTitle => 'डाउनलोड और शेयर के लिए तैयार';

  @override
  String get readyMediaStoreNote =>
      'Android MediaStore से सेव होता है। Android 10+ पर स्टोरेज अनुमति नहीं चाहिए।';

  @override
  String get readyWifiHint =>
      'बड़ी वीडियो फाइलें Wi-Fi पर तेजी से डाउनलोड होती हैं।';

  @override
  String get readyDownloadCta => 'डाउनलोड';

  @override
  String get readyDownloadZipCta => 'सभी को ZIP में डाउनलोड करें';

  @override
  String get readyZipQueuedToast => 'आपकी ZIP फाइल तैयार हो रही है।';

  @override
  String get shareTitle => 'अपनी रील शेयर करें';

  @override
  String get shareCopyLinkCta => '7-दिन का लिंक कॉपी करें';

  @override
  String get shareLinkCopied => '7-दिन का लिंक कॉपी हो गया।';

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
  String get studioContinueEditing => 'संपादन जारी रखें';

  @override
  String get studioRecentVideos => 'हाल के वीडियो';

  @override
  String get navGallery => 'गैलरी';

  @override
  String get navPlans => 'प्लान';

  @override
  String get navHelp => 'मदद';

  @override
  String get navAccount => 'खाता';

  @override
  String get galleryTitle => 'गैलरी और फोल्डर';

  @override
  String get gallerySearchHint => 'क्लिप या एक्सपोर्ट खोजें';

  @override
  String get galleryRenameCta => 'नाम बदलें';

  @override
  String get galleryMoveFolderCta => 'फोल्डर बदलें';

  @override
  String get galleryDeleteCta => 'हटाएं';

  @override
  String get galleryDeletedToast => 'हटाया गया।';

  @override
  String get galleryUndoCta => 'पूर्ववत करें';

  @override
  String get galleryEmpty => 'इस दृश्य में कोई फाइल नहीं है।';

  @override
  String get plansTitle => 'आपका प्लान';

  @override
  String plansCurrentLabel(String plan) {
    return 'वर्तमान प्लान: $plan';
  }

  @override
  String get plansPilotNote =>
      'पायलट में बिलिंग बंद है। अपग्रेड के लिए हमारी टीम से बात करें।';

  @override
  String get plansWatermarkFree => 'बिना वॉटरमार्क एक्सपोर्ट';

  @override
  String get plansWatermarkFreePlan =>
      'फ्री प्लान एक्सपोर्ट पर छोटा ReelVani चिन्ह';

  @override
  String get plansTalkToUsCta => 'हमसे बात करें';

  @override
  String get helpTitle => 'मदद और सहायता';

  @override
  String get helpFaqTitle => 'अक्सर पूछे जाने वाले प्रश्न';

  @override
  String get helpFaqQ1 => 'क्या ReelVani मेरा चेहरा या आवाज बदलता है?';

  @override
  String get helpFaqA1 =>
      'नहीं। Zero-AI Face Lock आपका असली चेहरा और आवाज सुरक्षित रखता है।';

  @override
  String get helpFaqQ2 => 'क्या कुछ अपने आप पोस्ट होगा?';

  @override
  String get helpFaqA2 =>
      'कभी नहीं। आपकी अनुमति के बिना कुछ भी पोस्ट नहीं होता।';

  @override
  String get helpCreateTicketTitle => 'सहायता टिकट बनाएं';

  @override
  String get helpCategoryLabel => 'श्रेणी';

  @override
  String get helpSubjectLabel => 'विषय';

  @override
  String get helpMessageLabel => 'संदेश';

  @override
  String get helpAttachmentsNote =>
      'अधिकतम 3 अटैचमेंट सुरक्षित रूप से अपलोड होते हैं।';

  @override
  String get helpSubmitTicketCta => 'टिकट भेजें';

  @override
  String get helpMyTicketsTitle => 'मेरे टिकट';

  @override
  String get helpReplyHint => 'जवाब लिखें';

  @override
  String get helpReplyCta => 'जवाब भेजें';

  @override
  String get helpTicketCreated => 'सहायता टिकट बन गया।';

  @override
  String get accountTitle => 'खाता';

  @override
  String get accountEditProfile => 'प्रोफाइल संपादित करें';

  @override
  String get accountNotifications => 'सूचनाएं';

  @override
  String get accountLanguageLabel => 'ऐप की भाषा';

  @override
  String get accountActiveDevices => 'सक्रिय डिवाइस';

  @override
  String get accountRevokeCta => 'हटाएं';

  @override
  String get accountLogoutCta => 'लॉगआउट';

  @override
  String get accountPrivacyCta => 'गोपनीयता नीति';

  @override
  String get accountTermsCta => 'सेवा की शर्तें';

  @override
  String get accountDeleteCta => 'खाता हटाएं';

  @override
  String get accountDeleteTitle => 'अपना खाता हटाएं';

  @override
  String get accountDeleteGraceBody =>
      'आपका खाता और फाइलें ग्रेस अवधि के बाद हटाई जाएंगी। पुष्टि के लिए 6 अंकों का OTP दर्ज करें।';

  @override
  String get accountDeleteSendOtpCta => 'पुष्टि OTP भेजें';

  @override
  String get accountDeleteOtpLabel => '6 अंकों का OTP';

  @override
  String get accountDeleteConfirmCta => 'हटाने की पुष्टि करें';

  @override
  String get consentTitle => 'गोपनीयता प्राथमिकताएं';

  @override
  String get consentBody =>
      'दोनों विकल्प पहले से बंद हैं। ReelVani बेहतर बनाने में मदद करनी हो तभी चालू करें। हम फोन नंबर, नाम, ईमेल या फाइल नाम कभी नहीं भेजते।';

  @override
  String get consentAnalyticsLabel => 'अनाम उपयोग आंकड़े साझा करें';

  @override
  String get consentAnalyticsDesc =>
      'हैश्ड ID के साथ केवल 12 बुनियादी ऐप इवेंट।';

  @override
  String get consentCrashLabel => 'क्रैश रिपोर्ट साझा करें';

  @override
  String get consentCrashDesc =>
      'बग और धीमी स्क्रीन तेजी से ठीक करने में मदद करता है।';

  @override
  String get consentSaveCta => 'प्राथमिकताएं सहेजें';

  @override
  String get debugTestCrash => 'क्रैश टेस्ट (केवल डिबग)';

  @override
  String get notifChannelProgressName => 'वीडियो प्रगति';

  @override
  String get notifChannelProgressDesc =>
      'बैकग्राउंड में रील रेंडर होते समय शांत प्रगति बार।';

  @override
  String get notifChannelReadyName => 'वीडियो तैयार';

  @override
  String get notifChannelReadyDesc =>
      'रील तैयार होने या दोबारा कोशिश की सूचना।';

  @override
  String get notifChannelUpdatesName => 'ऐप अपडेट';

  @override
  String get notifChannelUpdatesDesc => 'ReelVani ऐप के महत्वपूर्ण अपडेट।';

  @override
  String get notifTapToOpen => 'खोलने के लिए टैप करें';

  @override
  String get notifDeniedTipBody =>
      'सूचनाएं बंद हैं। रेंडर अलर्ट पाने के लिए सेटिंग्स में कभी भी चालू करें।';

  @override
  String get notifOpenSettingsCta => 'सेटिंग्स खोलें';
}
