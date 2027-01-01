// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'ReelVani';

  @override
  String greetingByName(String name) {
    return 'નમસ્તે, $name. આજે એક સરસ રીલ બનાવીએ?';
  }

  @override
  String get reassuranceLine =>
      'તમારી મંજૂરી વગર કંઈ પણ પોસ્ટ થતું નથી. ગમે ત્યારે સરળતાથી અનડુ કરી શકાય છે.';

  @override
  String tailoredPreviewMark(String business) {
    return '$business માટે તૈયાર';
  }

  @override
  String get splashLoading => 'તમારો સ્ટુડિયો તૈયાર થઈ રહ્યો છે...';

  @override
  String get updateRequiredTitle => 'કૃપા કરીને ReelVani અપડેટ કરો';

  @override
  String get updateRequiredBody =>
      'સુરક્ષિત રીતે એડિટ અને એક્સપોર્ટ કરવા માટે નવું વર્ઝન જરૂરી છે.';

  @override
  String get updateNowCta => 'Google Play પર અપડેટ કરો';

  @override
  String get retryCta => 'ફરી પ્રયત્ન કરો';

  @override
  String get emptyTitle => 'હજુ અહીં કંઈ નથી';

  @override
  String get emptyBody =>
      'તમે ક્લિપ અથવા પ્રોજેક્ટ ઉમેરશો ત્યારે તે અહીં દેખાશે.';

  @override
  String get offlineTitle => 'તમે ઓફલાઇન છો';

  @override
  String get offlineBody =>
      'તમારું ઇન્ટરનેટ કનેક્શન તપાસો અને ફરી પ્રયત્ન કરો.';

  @override
  String get errorGenericTitle => 'કંઈક ખોટું થયું';

  @override
  String get errorGenericBody =>
      'આ વિનંતી પૂર્ણ થઈ શકી નથી. કૃપા કરીને થોડી વારમાં ફરી પ્રયત્ન કરો.';

  @override
  String get errorRateLimited =>
      'ઘણા પ્રયત્નો થયા છે. કૃપા કરીને થોડી રાહ જોઈને ફરી પ્રયત્ન કરો.';

  @override
  String get errorSessionRevoked =>
      'તમારું સત્ર સમાપ્ત થઈ ગયું છે. કૃપા કરીને ફરીથી સાઇન ઇન કરો.';

  @override
  String get errorUnauthorized => 'આગળ વધવા માટે કૃપા કરીને સાઇન ઇન કરો.';

  @override
  String get signInTitle => 'તમારો સ્ટુડિયો બનાવો';

  @override
  String get signInSubtitle =>
      '6 અંકનો કોડ મેળવવા માટે તમારો મોબાઇલ નંબર દાખલ કરો.';

  @override
  String get studioTitle => 'તમારો સ્ટુડિયો';

  @override
  String get studioEmptyBody =>
      'તમારી પહેલી રીલ બનાવવા માટે નાની ક્લિપ રેકોર્ડ અથવા ઇમ્પોર્ટ કરો.';

  @override
  String get introSkip => 'છોડો';

  @override
  String get introNext => 'આગળ';

  @override
  String get introGetStarted => 'શરૂ કરો';

  @override
  String get introSlide1Title => 'તમારા ફોનથી રેકોર્ડ કરો';

  @override
  String get introSlide1Body =>
      'તમારો અસલી ચહેરો અને અવાજ હંમેશા તમારો જ રહે છે.';

  @override
  String get introSlide2Title => 'ઝડપી અને સાફ કટ્સ';

  @override
  String get introSlide2Body =>
      'લાંબા વિરામ દૂર કરો અને મહત્વની પળો પર ફોકસ કરો.';

  @override
  String get introSlide3Title => 'તમારી ભાષામાં કેપ્શન';

  @override
  String get introSlide3Body =>
      'ગુજરાતી, હિન્દી, મરાઠી કે અંગ્રેજી કેપ્શન સરળતાથી બનાવો.';

  @override
  String get introSlide4Title => 'Policy Shield થી ચકાસો';

  @override
  String get introSlide4Body =>
      'એક્સપોર્ટ પહેલાં દાવાઓ અને સંગીતની ચકાસણી કરો.';

  @override
  String get introSlide5Title => 'તમારી મંજૂરી પછી એક્સપોર્ટ';

  @override
  String get introSlide5Body => 'તમારી મંજૂરી વગર કંઈ પણ પોસ્ટ થતું નથી.';

  @override
  String get phoneLabel => 'મોબાઇલ નંબર';

  @override
  String get phoneHint => '98765 43210';

  @override
  String get phoneInvalidError => 'માન્ય 10 અંકનો મોબાઇલ નંબર દાખલ કરો.';

  @override
  String get sendOtpCta => 'કોડ મોકલો';

  @override
  String get otpTitle => '6 અંકનો કોડ દાખલ કરો';

  @override
  String otpSubtitle(String phone) {
    return 'અમે $phone પર કોડ મોકલ્યો છે.';
  }

  @override
  String get otpCodeLabel => 'ચકાસણી કોડ';

  @override
  String get otpVerifyCta => 'ચકાસો અને આગળ વધો';

  @override
  String otpResendIn(int seconds) {
    return '$seconds સેકન્ડમાં ફરી મોકલો';
  }

  @override
  String get otpResendCta => 'કોડ ફરી મોકલો';

  @override
  String get otpChangeNumber => 'નંબર બદલો';

  @override
  String get otpPasteHint => 'તમે તમારો SMS કોડ અહીં પેસ્ટ કરી શકો છો.';

  @override
  String get profileStubTitle => 'તમારી પ્રોફાઇલ પૂર્ણ કરો';

  @override
  String get profileStubBody => 'પ્રોફાઇલ સેટઅપ આગલા પગલામાં (F2) આવશે.';

  @override
  String get debugMenuTitle => 'ડીબગ સત્ર';

  @override
  String get debugLogout => 'લોગઆઉટ';

  @override
  String get debugLogoutAll => 'બધા ઉપકરણોમાંથી લોગઆઉટ';

  @override
  String get onboardingTitle => 'તમારી પ્રોફાઇલ અને દુકાન સેટ કરો';

  @override
  String get personalSectionTitle => 'વ્યક્તિગત વિગતો';

  @override
  String get businessSectionTitle => 'વ્યવસાયની વિગતો';

  @override
  String get firstNameLabel => 'પહેલું નામ';

  @override
  String get lastNameLabel => 'અટક';

  @override
  String get emailLabel => 'ઇમેઇલ સરનામું';

  @override
  String get verifiedMobileLabel => 'ચકાસાયેલ મોબાઇલ';

  @override
  String get verifiedBadge => 'ચકાસાયેલ';

  @override
  String get savePersonalCta => 'વ્યક્તિગત વિગતો સાચવો';

  @override
  String get businessNameLabel => 'વ્યવસાયનું નામ';

  @override
  String get categoryLabel => 'શ્રેણી';

  @override
  String get languageLabel => 'મૂળભૂત ભાષા';

  @override
  String get langGu => 'ગુજરાતી';

  @override
  String get langHi => 'હિન્દી';

  @override
  String get langMr => 'મરાઠી';

  @override
  String get langEn => 'અંગ્રેજી';

  @override
  String get cityLabel => 'શહેર';

  @override
  String get stateLabel => 'રાજ્ય';

  @override
  String get addressLine1Label => 'સરનામું લાઇન 1';

  @override
  String get addressLine2Label => 'સરનામું લાઇન 2 (વૈકલ્પિક)';

  @override
  String get pincodeLabel => 'પિનકોડ';

  @override
  String get businessMobileLabel => 'વ્યવસાય મોબાઇલ';

  @override
  String get descriptionLabel => 'વ્યવસાયનું વર્ણન';

  @override
  String get descriptionHelper =>
      'તમારી દુકાન માટે યોગ્ય કેપ્શન અને શૈલી પસંદ કરવામાં મદદ કરે છે.';

  @override
  String descriptionCounter(int count) {
    return '$count/500';
  }

  @override
  String get saveBusinessCta => 'વ્યવસાય સાચવો';

  @override
  String get draftRestoredBanner => 'અગાઉનો ડ્રાફ્ટ પાછો લાવવામાં આવ્યો છે.';

  @override
  String get errRequiredField => 'આ વિગત જરૂરી છે.';

  @override
  String get errInvalidEmail => 'માન્ય ઇમેઇલ સરનામું દાખલ કરો.';

  @override
  String get errInvalidPincode => 'માન્ય 6 અંકનો પિનકોડ દાખલ કરો.';

  @override
  String get errDescriptionTooLong => 'વર્ણન 500 અક્ષરોમાં રાખો.';

  @override
  String get savedToast => 'સાચવાયું.';

  @override
  String get logoScreenTitle => 'વ્યવસાયનો લોગો';

  @override
  String get logoScreenSubtitle =>
      'ચોરસ લોગો પસંદ કરો. અમે આપમેળે એક સ્પષ્ટ બ્રાન્ડ રંગ પસંદ કરીશું.';

  @override
  String get logoPickGallery => 'ગેલેરીમાંથી પસંદ કરો';

  @override
  String get logoPickCamera => 'ફોટો લો';

  @override
  String get logoCropNote => 'લોગો આપમેળે ચોરસ આકારમાં ક્રોપ થશે.';

  @override
  String get logoUploading => 'લોગો અપલોડ થઈ રહ્યો છે...';

  @override
  String get logoTintPreviewLabel => 'તમારો બ્રાન્ડ રંગ';

  @override
  String get logoSkipForNow => 'સ્ટુડિયોમાં આગળ વધો';

  @override
  String get logoPickerUnavailable =>
      'ગેલેરી અને કેમેરા પિકર ડિવાઇસ બિલ્ડમાં ચાલુ થશે.';

  @override
  String get businessSwitcherTitle => 'તમારા વ્યવસાયો';

  @override
  String get addBusinessCta => 'વ્યવસાય ઉમેરો';

  @override
  String get editBusinessCta => 'ફેરફાર કરો';

  @override
  String get archiveBusinessCta => 'આર્કાઇવ કરો';

  @override
  String get archiveConfirmTitle => 'શું આ વ્યવસાય આર્કાઇવ કરવો છે?';

  @override
  String get archiveConfirmBody =>
      'તમે ગમે ત્યારે નવો વ્યવસાય ઉમેરી શકો છો. ચાલુ પ્રોજેક્ટ સુરક્ષિત રહેશે.';

  @override
  String get cancelCta => 'રદ કરો';

  @override
  String get activeBusinessBadge => 'સક્રિય';

  @override
  String get brandMemoryTitle => 'બ્રાન્ડ મેમરી';

  @override
  String get brandMemorySubtitle =>
      'આ વ્યવસાયના કેપ્શન, શૈલી અને સુરક્ષા નિયમો માર્ગદર્શન કરે છે.';

  @override
  String get memoryToneLabel => 'શૈલી';

  @override
  String get toneWarm => 'આત્મીય';

  @override
  String get toneFriendly => 'મૈત્રીપૂર્ણ';

  @override
  String get toneProfessional => 'વ્યાવસાયિક';

  @override
  String get memoryCaptionStyleLabel => 'કેપ્શન સ્ટાઇલ';

  @override
  String get captionCleanBottom => 'ક્લીન બોટમ';

  @override
  String get captionWarmPill => 'વોર્મ પિલ';

  @override
  String get captionCrispCard => 'ક્રિસ્પ કાર્ડ';

  @override
  String get memoryRulesTitle => 'સુરક્ષા નિયમો';

  @override
  String get ruleNeverBlameCustomers => 'Never blame customers';

  @override
  String get lockedRuleLabel => 'લોક કરેલ નિયમ';

  @override
  String get saveMemoryCta => 'બ્રાન્ડ મેમરી સાચવો';

  @override
  String get manageMemoryCta => 'બ્રાન્ડ મેમરી';

  @override
  String get manageLogoCta => 'લોગો અને રંગ';

  @override
  String get catFarmFresh => 'ફાર્મ ફ્રેશ';

  @override
  String get catHomeKitchen => 'હોમ કિચન';

  @override
  String get catFlourMill => 'લોટની ઘંટી';

  @override
  String get catColdPressedOil => 'ઘાણીનું તેલ';

  @override
  String get catWholesaleGrain => 'જથ્થાબંધ અનાજ';

  @override
  String get noBusinessesYet =>
      'બ્રાન્ડ મેમરી અને લોગો માટે તમારો પહેલો વ્યવસાય ઉમેરો.';

  @override
  String get importTitle => 'વીડિયો ઇમ્પોર્ટ કરો';

  @override
  String get importSubtitle =>
      'એક અથવા વધુ વીડિયો પસંદ કરો. પાયલટમાં કમ્પ્રેશન વગર મૂળ ક્વોલિટી અપલોડ થાય છે.';

  @override
  String get importPickCta => 'ગેલેરીમાંથી પસંદ કરો';

  @override
  String get importNoCompressionNote =>
      'મૂળ ક્વોલિટી સચવાય છે. સર્વર દરેક ફાઇલ ફરીથી તપાસે છે.';

  @override
  String get importEmptyBody =>
      'પસંદ કરેલી ક્લિપનો સમય, સાઇઝ અને સ્થિતિ અહીં દેખાશે.';

  @override
  String get importAddToQueueCta => 'પસંદ કરેલી ક્લિપ અપલોડ કરો';

  @override
  String get importPickerUnavailable => 'ગેલેરી પિકર ડિવાઇસ બિલ્ડમાં ચાલુ થશે.';

  @override
  String clipDurationSize(String duration, String size) {
    return '$duration  |  $size';
  }

  @override
  String get rejectNotAVideo => 'આ વીડિયો ફાઇલ નથી.';

  @override
  String get rejectTooLong => 'વીડિયો તમારા પ્લાનની મર્યાદા કરતાં લાંબો છે.';

  @override
  String get rejectTooLarge => 'ફાઇલ તમારા પ્લાનની મર્યાદા કરતાં મોટી છે.';

  @override
  String get rejectCorrupted => 'ફાઇલ ખામીયુક્ત અથવા ખાલી લાગે છે.';

  @override
  String get rejectUnsupported => 'આ વીડિયો ફોર્મેટ સમર્થિત નથી.';

  @override
  String get recordTitle => 'રીલ રેકોર્ડ કરો';

  @override
  String get recordSafeSaveNote =>
      'પોર્ટ્રેટ 9:16 માં એપ સ્ટોરેજમાં સુરક્ષિત સેવ થાય છે.';

  @override
  String get recordSafeZoneLabel => '9:16 સેફ ઝોન';

  @override
  String get recordPermissionTitle => 'કેમેરા અને માઇકની મંજૂરી જરૂરી છે';

  @override
  String get recordPermissionBody =>
      'કેમેરા અને માઇકનો ઉપયોગ ફક્ત તમારું અસલી રેકોર્ડિંગ કરતી વખતે જ થાય છે.';

  @override
  String get recordGrantPermissionCta => 'કેમેરા અને માઇકની મંજૂરી આપો';

  @override
  String get recordPermissionUnavailable =>
      'કેમેરા પ્લગઇન ડિવાઇસ બિલ્ડમાં ચાલુ થશે.';

  @override
  String get recordTimerLabel => 'ટાઇમર';

  @override
  String recordTimerValue(int seconds) {
    return '$secondsસે';
  }

  @override
  String get recordFlipCamera => 'કેમેરા બદલો';

  @override
  String get recordFlashLabel => 'ફ્લેશ';

  @override
  String get recordFlashOff => 'બંધ';

  @override
  String get recordFlashOn => 'ચાલુ';

  @override
  String get recordFlashAuto => 'ઓટો';

  @override
  String get recordStartCta => 'રેકોર્ડિંગ શરૂ કરો';

  @override
  String get recordStopCta => 'રેકોર્ડિંગ રોકો';

  @override
  String get uploadQueueTitle => 'અપલોડ કતાર';

  @override
  String get uploadQueueWifiOnly => 'ફક્ત Wi-Fi પર અપલોડ કરો';

  @override
  String get uploadQueueBgNote =>
      'મોટા અપલોડ બેકગ્રાઉન્ડમાં નોટિફિકેશન સાથે ચાલુ રહે છે.';

  @override
  String get uploadQueueEmpty =>
      'હજુ કોઈ અપલોડ નથી. વીડિયો ઇમ્પોર્ટ કે રેકોર્ડ કરો.';

  @override
  String get stateQueued => 'કતારમાં';

  @override
  String get stateWaitingWifi => 'Wi-Fi ની રાહ';

  @override
  String get stateUploading => 'અપલોડ થઈ રહ્યું છે';

  @override
  String get statePaused => 'થોભાવેલ';

  @override
  String get stateVerifying => 'ચકાસણી ચાલુ';

  @override
  String get stateReady => 'તૈયાર';

  @override
  String get stateRejected => 'નકારાયેલ';

  @override
  String get stateFailed => 'નિષ્ફળ';

  @override
  String get stateCancelled => 'રદ';

  @override
  String get actionPause => 'થોભાવો';

  @override
  String get actionResume => 'ફરી શરૂ કરો';

  @override
  String get actionCancel => 'રદ કરો';

  @override
  String get actionRetry => 'ફરી પ્રયત્ન કરો';

  @override
  String get createProjectCta => 'પ્રોજેક્ટ બનાવો';

  @override
  String get createProjectTitle => 'નવો પ્રોજેક્ટ';

  @override
  String get createProjectSubtitle =>
      'તૈયાર ક્લિપ પસંદ કરો, ક્રમ ગોઠવો અને નામ આપો.';

  @override
  String get projectNameLabel => 'પ્રોજેક્ટનું નામ';

  @override
  String get projectNameRequired => 'પ્રોજેક્ટનું નામ દાખલ કરો.';

  @override
  String get projectNoReadyClips =>
      'પ્રોજેક્ટ શરૂ કરવા ઓછામાં ઓછી એક ક્લિપ તૈયાર હોવી જોઈએ.';

  @override
  String get projectSelectAtLeastOne => 'ઓછામાં ઓછી એક તૈયાર ક્લિપ પસંદ કરો.';

  @override
  String get projectGoToEditorCta => 'એડિટર ખોલો';

  @override
  String get moveUpLabel => 'ઉપર ખસેડો';

  @override
  String get moveDownLabel => 'નીચે ખસેડો';

  @override
  String get editorStubTitle => 'એડિટર';

  @override
  String get editorStubBody =>
      'તમારી ક્લિપ તૈયાર છે. સંપૂર્ણ એડિટર F4 માં આવશે.';

  @override
  String get navImport => 'ઇમ્પોર્ટ';

  @override
  String get navRecord => 'રેકોર્ડ';

  @override
  String get navUploads => 'અપલોડ્સ';

  @override
  String get editorTitle => 'રીલ એડિટ કરો';

  @override
  String get editorServerPreviewNote =>
      'સર્વર લો-રેઝ પ્રિવ્યૂ. તમારા ફોન પર FFmpeg નથી.';

  @override
  String get editorSaved => 'સાચવાયું';

  @override
  String get editorSaving => 'સાચવી રહ્યું છે...';

  @override
  String get editorConflictTitle => 'બીજા ડિવાઇસ પર એડિટ થયું';

  @override
  String get editorConflictBody =>
      'સર્વર પર નવું વર્ઝન છે. તેને ફરી લોડ કરો અથવા તમારો ડ્રાફ્ટ રાખો.';

  @override
  String get editorReloadLatest => 'નવું લોડ કરો';

  @override
  String get editorCrashRecoveryTitle => 'અસુરક્ષિત ફેરફારો મળ્યા';

  @override
  String get editorCrashRecoveryBody =>
      'એપ બંધ થતા પહેલાનો ડ્રાફ્ટ પાછો લાવવો છે?';

  @override
  String get editorRecoverCta => 'પાછો લાવો';

  @override
  String get editorDiscardCta => 'કાઢી નાખો';

  @override
  String get editorUndo => 'અનડુ';

  @override
  String get editorRedo => 'રીડુ';

  @override
  String get editorPlay => 'ચલાવો';

  @override
  String get editorPause => 'રોકો';

  @override
  String get editorBefore => 'પહેલાં';

  @override
  String get editorAfter => 'પછી';

  @override
  String get editorAnalyzeCta => 'વિશ્લેષણ કરો';

  @override
  String get editorSuggestionsTitle => 'સ્માર્ટ સૂચનો';

  @override
  String get editorApplyCta => 'લાગુ કરો';

  @override
  String get editorDismissCta => 'છોડો';

  @override
  String get editorResetCta => 'રીસેટ';

  @override
  String get editorDoneCta => 'થઈ ગયું';

  @override
  String get toolTrimDeadAir => 'ખાલી વિરામ કાપો';

  @override
  String get toolJumpCut => 'જમ્પ કટ';

  @override
  String get toolPunchIn => 'પંચ-ઇન';

  @override
  String get toolSwapClip => 'ક્લિપ બદલો';

  @override
  String get toolVoiceover => 'વોઇસઓવર';

  @override
  String get toolCaptions => 'કેપ્શન';

  @override
  String get toolAudioEq => 'ઓડિયો EQ';

  @override
  String get trimStartLabel => 'શરૂઆત કાપો (ms)';

  @override
  String get trimEndLabel => 'અંત કાપો (ms)';

  @override
  String get jumpCutSplitLabel => 'પ્લેહેડ પર કાપો';

  @override
  String get jumpCutApplyCta => 'જમ્પ કટ ઉમેરો';

  @override
  String get punchInZoomLabel => 'ઝૂમ લેવલ';

  @override
  String get swapClipHint => 'પહેલી બે ક્લિપનો ક્રમ અદલાબદલી કરો.';

  @override
  String get swapClipCta => 'પહેલી બે ક્લિપ બદલો';

  @override
  String get swapClipNeedTwo => 'ક્રમ બદલવા ઓછામાં ઓછી બે ક્લિપ ઉમેરો.';

  @override
  String get voSourceNone => 'મૂળ ઓડિયો';

  @override
  String get voSourceRecord => 'અવાજ રેકોર્ડ કરો';

  @override
  String get voSourceTts => 'TTS અવાજ';

  @override
  String get voRecordRationale =>
      'માઇક્રોફોનની મંજૂરી ફક્ત રેકોર્ડિંગ સમયે જ લેવામાં આવે છે.';

  @override
  String get voTtsConfirmLabel =>
      'હું પુષ્ટિ કરું છું કે આ સામાન્ય નેરેશન છે (વોઇસ ક્લોનિંગ નથી).';

  @override
  String get voFaceLockWarningTitle => 'Zero-AI Face Lock ચેતવણી';

  @override
  String get voFaceLockCloneBlocked =>
      'વોઇસ ક્લોનિંગ બંધ છે. ફક્ત તમારો અસલી અવાજ કે પુષ્ટિ થયેલ નેરેશન માન્ય છે.';

  @override
  String get voFaceLockConfirmNeeded =>
      'TTS ઓડિયો એક્સપોર્ટ પહેલાં નેરેશનની પુષ્ટિ કરો.';

  @override
  String get captionsTextLabel => 'કેપ્શન લખાણ એડિટ કરો';

  @override
  String get captionsStyleLabel => 'કેપ્શન સ્ટાઇલ';

  @override
  String get captionStyleKesar => 'કેસર ગોલ્ડ';

  @override
  String get captionsSrtToggle => 'SRT સબટાઇટલ ફાઇલ એક્સપોર્ટ કરો';

  @override
  String get eqClearVoice => 'સ્પષ્ટ અવાજ';

  @override
  String get eqLoudShop => 'ધમાલવાળી દુકાન';

  @override
  String get eqSoftMusic => 'હળવું સંગીત';

  @override
  String get eqDuckingToggle => 'બોલતી વખતે સંગીત ધીમું કરો';

  @override
  String eqLoudnessTarget(String lufs) {
    return 'લાઉડનેસ લક્ષ્ય: $lufs LUFS';
  }

  @override
  String get policyShieldTitle => 'Policy Shield';

  @override
  String get policyCheckCta => 'પોલિસી તપાસો';

  @override
  String get policyClear => 'બધું બરાબર છે';

  @override
  String get policyWarn => 'ચેતવણીઓ જુઓ';

  @override
  String get policyBlock => 'એક્સપોર્ટ પહેલાં અટકાવ્યું';

  @override
  String get policyNeverAutoEdit =>
      'અમે તમારું લખાણ આપમેળે બદલતા નથી. કૃપા કરીને જાતે તપાસીને બદલો.';

  @override
  String policySuggestionLabel(String fix) {
    return 'સૂચવેલો સુધારો: $fix';
  }

  @override
  String get exportQualityTitle => 'એક્સપોર્ટ ક્વોલિટી';

  @override
  String get exportQualityCta => 'એક્સપોર્ટ';

  @override
  String get exportAspectRatio => 'આસ્પેક્ટ રેશિયો';

  @override
  String get exportFpsLabel => 'ફ્રેમ રેટ';

  @override
  String get exportPlanFreeNote =>
      'ફ્રી પ્લાનમાં એક્સપોર્ટ પર નાનું ReelVani ચિહ્ન રહે છે.';

  @override
  String get exportPlanStudioNote =>
      'સ્ટુડિયો પ્લાનમાં વોટરમાર્ક વગર 1080p એક્સપોર્ટ થાય છે.';

  @override
  String get exportSaveQualityCta => 'એક્સપોર્ટ સેટિંગ સાચવો';

  @override
  String get generateTitle => 'એક્સપોર્ટ તૈયાર કરો';

  @override
  String get generateSubtitle => 'અમારા સર્વર પર રેન્ડર કરવાની ફાઇલો પસંદ કરો.';

  @override
  String get generateReel916 => 'રીલ 9:16 (હંમેશા ચાલુ)';

  @override
  String get generateSquare11 => 'સ્ક્વેર 1:1';

  @override
  String get generateCoverLogo => 'લોગો સાથે કવર';

  @override
  String get generateSrt => 'SRT કેપ્શન ફાઇલ';

  @override
  String get generateMp3 => 'MP3 ઓડિયો ફાઇલ';

  @override
  String get generateHindi => 'હિન્દી વર્ઝન';

  @override
  String get generateEnglish => 'અંગ્રેજી વર્ઝન';

  @override
  String get generateHookVariants => '3 હુક વેરિઅન્ટ';

  @override
  String generateQuotaLeft(int count) {
    return 'આ મહિને બાકી રેન્ડર: $count';
  }

  @override
  String get generateQuotaUnlimited => 'સ્ટુડિયો પ્લાનમાં અનલિમિટેડ રેન્ડર';

  @override
  String get generateQuotaZeroMessage =>
      'આ મહિને કોઈ રેન્ડર બાકી નથી. વધુ માટે સ્ટુડિયોમાં અપગ્રેડ કરો.';

  @override
  String get generateCta => 'હવે બનાવો';

  @override
  String get notifPromptTitle => 'તૈયાર થાય ત્યારે જાણ મેળવો';

  @override
  String get notifPromptBody =>
      'વીડિયો તૈયાર થાય ત્યારે અમે એક મેસેજ મોકલીશું જેથી તમે એપ બંધ કરી શકો.';

  @override
  String get notifAllowCta => 'નોટિફિકેશનની મંજૂરી આપો';

  @override
  String get notifEnabledBadge => 'નોટિફિકેશન ચાલુ છે';

  @override
  String get progressTitle => 'તમારી રીલ રેન્ડર થઈ રહી છે';

  @override
  String get progressKeepEditing => 'રેન્ડર દરમિયાન એડિટિંગ ચાલુ રાખો';

  @override
  String get progressCancelCta => 'રેન્ડર રદ કરો';

  @override
  String get progressCancelConfirmTitle => 'આ રેન્ડર રદ કરવું છે?';

  @override
  String get progressCancelConfirmBody => 'પહેલેથી તૈયાર ફાઇલો સુરક્ષિત રહેશે.';

  @override
  String get progressStagePolicy => 'Policy Shield ચકાસણી થઈ';

  @override
  String get progressStageEdits => 'તમારા ફેરફારો લાગુ થયા';

  @override
  String get progressStageRender => 'વીડિયો રેન્ડર થઈ રહ્યો છે';

  @override
  String get progressStagePackage => 'કેપ્શન અને કવર તૈયાર થઈ રહ્યા છે';

  @override
  String get progressOfflineBanner =>
      'અત્યારે ઓફલાઇન છો. છેલ્લી સ્થિતિ દેખાય છે અને ફરી શરૂ થશે.';

  @override
  String get progressPartialTitle => 'અમુક ફાઇલો માટે ફરી પ્રયત્ન જરૂરી છે';

  @override
  String get progressFailedTitle => 'રેન્ડર પૂરું થઈ શક્યું નથી';

  @override
  String get progressRetryFailedCta => 'નિષ્ફળ ફાઇલો ફરી ચલાવો';

  @override
  String get progressViewReadyCta => 'તૈયાર ફાઇલો જુઓ';

  @override
  String get readyTitle => 'ડાઉનલોડ અને શેર માટે તૈયાર';

  @override
  String get readyMediaStoreNote =>
      'Android MediaStore થી સેવ થાય છે. Android 10+ પર સ્ટોરેજ મંજૂરી જરૂરી નથી.';

  @override
  String get readyWifiHint =>
      'મોટી વીડિયો ફાઇલો Wi-Fi પર ઝડપથી ડાઉનલોડ થાય છે.';

  @override
  String get readyDownloadCta => 'ડાઉનલોડ';

  @override
  String get readyDownloadZipCta => 'બધું ZIP માં ડાઉનલોડ કરો';

  @override
  String get readyZipQueuedToast => 'તમારી ZIP ફાઇલ તૈયાર થઈ રહી છે.';

  @override
  String get shareTitle => 'તમારી રીલ શેર કરો';

  @override
  String get shareCopyLinkCta => '7-દિવસની લિંક કોપી કરો';

  @override
  String get shareLinkCopied => '7-દિવસની લિંક કોપી થઈ ગઈ.';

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
  String get studioContinueEditing => 'એડિટિંગ ચાલુ રાખો';

  @override
  String get studioRecentVideos => 'તાજેતરના વીડિયો';

  @override
  String get navGallery => 'ગેલેરી';

  @override
  String get navPlans => 'પ્લાન';

  @override
  String get navHelp => 'મદદ';

  @override
  String get navAccount => 'ખાતું';

  @override
  String get galleryTitle => 'ગેલેરી અને ફોલ્ડર';

  @override
  String get gallerySearchHint => 'ક્લિપ અથવા એક્સપોર્ટ શોધો';

  @override
  String get galleryRenameCta => 'નામ બદલો';

  @override
  String get galleryMoveFolderCta => 'ફોલ્ડર બદલો';

  @override
  String get galleryDeleteCta => 'કાઢી નાખો';

  @override
  String get galleryDeletedToast => 'કાઢી નાખ્યું.';

  @override
  String get galleryUndoCta => 'અનડુ';

  @override
  String get galleryEmpty => 'અહીં કોઈ ફાઇલ મળી નથી.';

  @override
  String get plansTitle => 'તમારો પ્લાન';

  @override
  String plansCurrentLabel(String plan) {
    return 'હાલનો પ્લાન: $plan';
  }

  @override
  String get plansPilotNote =>
      'પાયલટ દરમિયાન બિલિંગ બંધ છે. અપગ્રેડ માટે અમારી ટીમ સાથે વાત કરો.';

  @override
  String get plansWatermarkFree => 'વોટરમાર્ક વગર એક્સપોર્ટ';

  @override
  String get plansWatermarkFreePlan =>
      'ફ્રી પ્લાન એક્સપોર્ટ પર નાનું ReelVani ચિહ્ન';

  @override
  String get plansTalkToUsCta => 'અમારી સાથે વાત કરો';

  @override
  String get helpTitle => 'મદદ અને સપોર્ટ';

  @override
  String get helpFaqTitle => 'સામાન્ય પ્રશ્નો';

  @override
  String get helpFaqQ1 => 'શું ReelVani મારો ચહેરો કે અવાજ બદલે છે?';

  @override
  String get helpFaqA1 =>
      'ના. Zero-AI Face Lock તમારો અસલી ચહેરો અને અવાજ તમારો જ રાખે છે.';

  @override
  String get helpFaqQ2 => 'શું કંઈ આપમેળે પોસ્ટ થશે?';

  @override
  String get helpFaqA2 => 'ક્યારેય નહીં. તમારી મંજૂરી વગર કંઈ પોસ્ટ થતું નથી.';

  @override
  String get helpCreateTicketTitle => 'સપોર્ટ ટિકિટ બનાવો';

  @override
  String get helpCategoryLabel => 'શ્રેણી';

  @override
  String get helpSubjectLabel => 'વિષય';

  @override
  String get helpMessageLabel => 'સંદેશ';

  @override
  String get helpAttachmentsNote =>
      'વધુમાં વધુ 3 એટેચમેન્ટ સુરક્ષિત રીતે અપલોડ થાય છે.';

  @override
  String get helpSubmitTicketCta => 'ટિકિટ મોકલો';

  @override
  String get helpMyTicketsTitle => 'મારી ટિકિટ';

  @override
  String get helpReplyHint => 'જવાબ લખો';

  @override
  String get helpReplyCta => 'જવાબ મોકલો';

  @override
  String get helpTicketCreated => 'સપોર્ટ ટિકિટ બની ગઈ.';

  @override
  String get accountTitle => 'ખાતું';

  @override
  String get accountEditProfile => 'પ્રોફાઇલ ફેરફાર';

  @override
  String get accountNotifications => 'નોટિફિકેશન';

  @override
  String get accountLanguageLabel => 'એપની ભાષા';

  @override
  String get accountActiveDevices => 'સક્રિય ડિવાઇસ';

  @override
  String get accountRevokeCta => 'દૂર કરો';

  @override
  String get accountLogoutCta => 'લોગઆઉટ';

  @override
  String get accountPrivacyCta => 'પ્રાઇવસી પોલિસી';

  @override
  String get accountTermsCta => 'શરતો અને નિયમો';

  @override
  String get accountDeleteCta => 'ખાતું કાઢી નાખો';

  @override
  String get accountDeleteTitle => 'તમારું ખાતું કાઢી નાખો';

  @override
  String get accountDeleteGraceBody =>
      'ગ્રેસ સમયગાળા પછી તમારું ખાતું અને ફાઇલો કાઢી નાખવામાં આવશે. ખાતરી કરવા 6 અંકનો OTP દાખલ કરો.';

  @override
  String get accountDeleteSendOtpCta => 'ખાતરી OTP મોકલો';

  @override
  String get accountDeleteOtpLabel => '6 અંકનો OTP';

  @override
  String get accountDeleteConfirmCta => 'કાઢવાની ખાતરી કરો';

  @override
  String get consentTitle => 'ગોપનીયતા પસંદગીઓ';

  @override
  String get consentBody =>
      'બંને વિકલ્પો પહેલાથી બંધ છે. ReelVani સુધારવામાં મદદ કરવી હોય તો જ ચાલુ કરો. અમે ફોન નંબર, નામ, ઇમેઇલ કે ફાઇલ નામ ક્યારેય મોકલતા નથી.';

  @override
  String get consentAnalyticsLabel => 'અનામી ઉપયોગ વિગતો શેર કરો';

  @override
  String get consentAnalyticsDesc => 'હેશ્ડ ID સાથે માત્ર 12 મૂળભૂત એપ ઇવેન્ટ.';

  @override
  String get consentCrashLabel => 'ક્રેશ રિપોર્ટ શેર કરો';

  @override
  String get consentCrashDesc =>
      'બગ અને ધીમી સ્ક્રીન ઝડપથી સુધારવામાં મદદ કરે છે.';

  @override
  String get consentSaveCta => 'પસંદગીઓ સાચવો';

  @override
  String get debugTestCrash => 'ક્રેશ ટેસ્ટ (માત્ર ડિબગ)';

  @override
  String get notifChannelProgressName => 'વિડિયો પ્રગતિ';

  @override
  String get notifChannelProgressDesc =>
      'બેકગ્રાઉન્ડમાં રીલ રેન્ડર થાય ત્યારે શાંત પ્રગતિ બાર.';

  @override
  String get notifChannelReadyName => 'વિડિયો તૈયાર';

  @override
  String get notifChannelReadyDesc =>
      'રીલ તૈયાર થાય અથવા ફરી પ્રયાસ કરવાની સૂચના.';

  @override
  String get notifChannelUpdatesName => 'એપ અપડેટ';

  @override
  String get notifChannelUpdatesDesc => 'ReelVani એપના મહત્વપૂર્ણ અપડેટ.';

  @override
  String get notifTapToOpen => 'ખોલવા માટે ટેપ કરો';

  @override
  String get notifDeniedTipBody =>
      'સૂચનાઓ બંધ છે. રેન્ડર એલર્ટ માટે સેટિંગ્સમાં ગમે ત્યારે ચાલુ કરો.';

  @override
  String get notifOpenSettingsCta => 'સેટિંગ્સ ખોલો';
}
