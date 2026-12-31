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
  String get signInTitle => 'ReelVani मध्ये तुमचे स्वागत आहे';

  @override
  String get signInSubtitle => 'तुमचा बिझनेस स्टुडिओ उघडण्यासाठी साइन इन करा.';

  @override
  String get studioTitle => 'तुमचा स्टुडिओ';

  @override
  String get studioEmptyBody =>
      'तुमची पहिली रील तयार करण्यासाठी लहान क्लिप रेकॉर्ड किंवा इम्पोर्ट करा.';
}
