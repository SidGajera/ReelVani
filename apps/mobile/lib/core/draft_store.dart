import 'dart:convert';
import 'token_store.dart';

const _kPersonalDraftKey = 'rv_draft_personal_v1';
const _kBusinessDraftPrefix = 'rv_draft_business_v1_';

/// Persisted draft for the personal profile section.
class PersonalDraft {
  const PersonalDraft({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.language = 'gu',
  });

  final String firstName;
  final String lastName;
  final String email;
  final String language;

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'language': language,
      };

  static PersonalDraft? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      return PersonalDraft(
        firstName: (map['first_name'] as String?) ?? '',
        lastName: (map['last_name'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        language: (map['language'] as String?) ?? 'gu',
      );
    } catch (_) {
      return null;
    }
  }
}

/// Persisted draft for the business details section (keyed per businessId or 'new').
class BusinessDraft {
  const BusinessDraft({
    this.name = '',
    this.category = '',
    this.languageDefault = 'gu',
    this.city = '',
    this.state = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.pincode = '',
    this.phone = '',
    this.description = '',
  });

  final String name;
  final String category;
  final String languageDefault;
  final String city;
  final String state;
  final String addressLine1;
  final String addressLine2;
  final String pincode;
  final String phone;
  final String description;

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'language_default': languageDefault,
        'city': city,
        'state': state,
        'address_line1': addressLine1,
        'address_line2': addressLine2,
        'pincode': pincode,
        'phone': phone,
        'description': description,
      };

  static BusinessDraft? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      return BusinessDraft(
        name: (map['name'] as String?) ?? '',
        category: (map['category'] as String?) ?? '',
        languageDefault: (map['language_default'] as String?) ?? 'gu',
        city: (map['city'] as String?) ?? '',
        state: (map['state'] as String?) ?? '',
        addressLine1: (map['address_line1'] as String?) ?? '',
        addressLine2: (map['address_line2'] as String?) ?? '',
        pincode: (map['pincode'] as String?) ?? '',
        phone: (map['phone'] as String?) ?? '',
        description: (map['description'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}

/// Local draft persistence so a killed app never loses onboarding input.
class DraftStore {
  DraftStore(this._store);

  final SecureKeyValueStore _store;

  String _businessKey(String? businessId) =>
      '$_kBusinessDraftPrefix${(businessId == null || businessId.isEmpty) ? 'new' : businessId}';

  Future<void> savePersonalDraft(PersonalDraft draft) =>
      _store.write(_kPersonalDraftKey, jsonEncode(draft.toJson()));

  Future<PersonalDraft?> readPersonalDraft() async =>
      PersonalDraft.fromJsonString(await _store.read(_kPersonalDraftKey));

  Future<void> clearPersonalDraft() => _store.delete(_kPersonalDraftKey);

  Future<void> saveBusinessDraft(BusinessDraft draft, {String? businessId}) =>
      _store.write(_businessKey(businessId), jsonEncode(draft.toJson()));

  Future<BusinessDraft?> readBusinessDraft({String? businessId}) async =>
      BusinessDraft.fromJsonString(await _store.read(_businessKey(businessId)));

  Future<void> clearBusinessDraft({String? businessId}) =>
      _store.delete(_businessKey(businessId));
}
