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
  String get signInTitle => 'ReelVani में आपका स्वागत है';

  @override
  String get signInSubtitle =>
      'अपना बिजनेस स्टूडियो खोलने के लिए साइन इन करें।';

  @override
  String get studioTitle => 'आपका स्टूडियो';

  @override
  String get studioEmptyBody =>
      'अपनी पहली रील बनाने के लिए एक छोटा क्लिप रिकॉर्ड या इम्पोर्ट करें।';
}
