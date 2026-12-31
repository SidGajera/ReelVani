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
  String get signInTitle => 'ReelVani માં આપનું સ્વાગત છે';

  @override
  String get signInSubtitle => 'તમારો બિઝનેસ સ્ટુડિયો ખોલવા સાઇન ઇન કરો.';

  @override
  String get studioTitle => 'તમારો સ્ટુડિયો';

  @override
  String get studioEmptyBody =>
      'તમારી પહેલી રીલ બનાવવા માટે નાની ક્લિપ રેકોર્ડ અથવા ઇમ્પોર્ટ કરો.';
}
