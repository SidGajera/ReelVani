// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'policy_finding_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PolicyFindingResponseCategoryEnum
    _$policyFindingResponseCategoryEnum_musicLicence =
    const PolicyFindingResponseCategoryEnum._('musicLicence');
const PolicyFindingResponseCategoryEnum
    _$policyFindingResponseCategoryEnum_riskyClaim =
    const PolicyFindingResponseCategoryEnum._('riskyClaim');
const PolicyFindingResponseCategoryEnum
    _$policyFindingResponseCategoryEnum_customerBlame =
    const PolicyFindingResponseCategoryEnum._('customerBlame');
const PolicyFindingResponseCategoryEnum
    _$policyFindingResponseCategoryEnum_faceLock =
    const PolicyFindingResponseCategoryEnum._('faceLock');

PolicyFindingResponseCategoryEnum _$policyFindingResponseCategoryEnumValueOf(
    String name) {
  switch (name) {
    case 'musicLicence':
      return _$policyFindingResponseCategoryEnum_musicLicence;
    case 'riskyClaim':
      return _$policyFindingResponseCategoryEnum_riskyClaim;
    case 'customerBlame':
      return _$policyFindingResponseCategoryEnum_customerBlame;
    case 'faceLock':
      return _$policyFindingResponseCategoryEnum_faceLock;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PolicyFindingResponseCategoryEnum>
    _$policyFindingResponseCategoryEnumValues = BuiltSet<
        PolicyFindingResponseCategoryEnum>(const <PolicyFindingResponseCategoryEnum>[
  _$policyFindingResponseCategoryEnum_musicLicence,
  _$policyFindingResponseCategoryEnum_riskyClaim,
  _$policyFindingResponseCategoryEnum_customerBlame,
  _$policyFindingResponseCategoryEnum_faceLock,
]);

const PolicyFindingResponseSeverityEnum
    _$policyFindingResponseSeverityEnum_warn =
    const PolicyFindingResponseSeverityEnum._('warn');
const PolicyFindingResponseSeverityEnum
    _$policyFindingResponseSeverityEnum_block =
    const PolicyFindingResponseSeverityEnum._('block');

PolicyFindingResponseSeverityEnum _$policyFindingResponseSeverityEnumValueOf(
    String name) {
  switch (name) {
    case 'warn':
      return _$policyFindingResponseSeverityEnum_warn;
    case 'block':
      return _$policyFindingResponseSeverityEnum_block;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PolicyFindingResponseSeverityEnum>
    _$policyFindingResponseSeverityEnumValues = BuiltSet<
        PolicyFindingResponseSeverityEnum>(const <PolicyFindingResponseSeverityEnum>[
  _$policyFindingResponseSeverityEnum_warn,
  _$policyFindingResponseSeverityEnum_block,
]);

Serializer<PolicyFindingResponseCategoryEnum>
    _$policyFindingResponseCategoryEnumSerializer =
    _$PolicyFindingResponseCategoryEnumSerializer();
Serializer<PolicyFindingResponseSeverityEnum>
    _$policyFindingResponseSeverityEnumSerializer =
    _$PolicyFindingResponseSeverityEnumSerializer();

class _$PolicyFindingResponseCategoryEnumSerializer
    implements PrimitiveSerializer<PolicyFindingResponseCategoryEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'musicLicence': 'music_licence',
    'riskyClaim': 'risky_claim',
    'customerBlame': 'customer_blame',
    'faceLock': 'face_lock',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'music_licence': 'musicLicence',
    'risky_claim': 'riskyClaim',
    'customer_blame': 'customerBlame',
    'face_lock': 'faceLock',
  };

  @override
  final Iterable<Type> types = const <Type>[PolicyFindingResponseCategoryEnum];
  @override
  final String wireName = 'PolicyFindingResponseCategoryEnum';

  @override
  Object serialize(
          Serializers serializers, PolicyFindingResponseCategoryEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PolicyFindingResponseCategoryEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PolicyFindingResponseCategoryEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PolicyFindingResponseSeverityEnumSerializer
    implements PrimitiveSerializer<PolicyFindingResponseSeverityEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'warn': 'warn',
    'block': 'block',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'warn': 'warn',
    'block': 'block',
  };

  @override
  final Iterable<Type> types = const <Type>[PolicyFindingResponseSeverityEnum];
  @override
  final String wireName = 'PolicyFindingResponseSeverityEnum';

  @override
  Object serialize(
          Serializers serializers, PolicyFindingResponseSeverityEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PolicyFindingResponseSeverityEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PolicyFindingResponseSeverityEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PolicyFindingResponse extends PolicyFindingResponse {
  @override
  final PolicyFindingResponseCategoryEnum category;
  @override
  final String code;
  @override
  final String? matchedText;
  @override
  final String message;
  @override
  final PolicyFindingResponseSeverityEnum severity;
  @override
  final String suggestion;
  @override
  final String title;

  factory _$PolicyFindingResponse(
          [void Function(PolicyFindingResponseBuilder)? updates]) =>
      (PolicyFindingResponseBuilder()..update(updates))._build();

  _$PolicyFindingResponse._(
      {required this.category,
      required this.code,
      this.matchedText,
      required this.message,
      required this.severity,
      required this.suggestion,
      required this.title})
      : super._();
  @override
  PolicyFindingResponse rebuild(
          void Function(PolicyFindingResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PolicyFindingResponseBuilder toBuilder() =>
      PolicyFindingResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PolicyFindingResponse &&
        category == other.category &&
        code == other.code &&
        matchedText == other.matchedText &&
        message == other.message &&
        severity == other.severity &&
        suggestion == other.suggestion &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, matchedText.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, severity.hashCode);
    _$hash = $jc(_$hash, suggestion.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PolicyFindingResponse')
          ..add('category', category)
          ..add('code', code)
          ..add('matchedText', matchedText)
          ..add('message', message)
          ..add('severity', severity)
          ..add('suggestion', suggestion)
          ..add('title', title))
        .toString();
  }
}

class PolicyFindingResponseBuilder
    implements Builder<PolicyFindingResponse, PolicyFindingResponseBuilder> {
  _$PolicyFindingResponse? _$v;

  PolicyFindingResponseCategoryEnum? _category;
  PolicyFindingResponseCategoryEnum? get category => _$this._category;
  set category(PolicyFindingResponseCategoryEnum? category) =>
      _$this._category = category;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _matchedText;
  String? get matchedText => _$this._matchedText;
  set matchedText(String? matchedText) => _$this._matchedText = matchedText;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  PolicyFindingResponseSeverityEnum? _severity;
  PolicyFindingResponseSeverityEnum? get severity => _$this._severity;
  set severity(PolicyFindingResponseSeverityEnum? severity) =>
      _$this._severity = severity;

  String? _suggestion;
  String? get suggestion => _$this._suggestion;
  set suggestion(String? suggestion) => _$this._suggestion = suggestion;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  PolicyFindingResponseBuilder() {
    PolicyFindingResponse._defaults(this);
  }

  PolicyFindingResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category;
      _code = $v.code;
      _matchedText = $v.matchedText;
      _message = $v.message;
      _severity = $v.severity;
      _suggestion = $v.suggestion;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PolicyFindingResponse other) {
    _$v = other as _$PolicyFindingResponse;
  }

  @override
  void update(void Function(PolicyFindingResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PolicyFindingResponse build() => _build();

  _$PolicyFindingResponse _build() {
    final _$result = _$v ??
        _$PolicyFindingResponse._(
          category: BuiltValueNullFieldError.checkNotNull(
              category, r'PolicyFindingResponse', 'category'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'PolicyFindingResponse', 'code'),
          matchedText: matchedText,
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'PolicyFindingResponse', 'message'),
          severity: BuiltValueNullFieldError.checkNotNull(
              severity, r'PolicyFindingResponse', 'severity'),
          suggestion: BuiltValueNullFieldError.checkNotNull(
              suggestion, r'PolicyFindingResponse', 'suggestion'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'PolicyFindingResponse', 'title'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
