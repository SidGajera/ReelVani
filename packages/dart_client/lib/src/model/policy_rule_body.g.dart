// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'policy_rule_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PolicyRuleBodySeverityEnum _$policyRuleBodySeverityEnum_warn =
    const PolicyRuleBodySeverityEnum._('warn');
const PolicyRuleBodySeverityEnum _$policyRuleBodySeverityEnum_block =
    const PolicyRuleBodySeverityEnum._('block');

PolicyRuleBodySeverityEnum _$policyRuleBodySeverityEnumValueOf(String name) {
  switch (name) {
    case 'warn':
      return _$policyRuleBodySeverityEnum_warn;
    case 'block':
      return _$policyRuleBodySeverityEnum_block;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PolicyRuleBodySeverityEnum> _$policyRuleBodySeverityEnumValues =
    BuiltSet<PolicyRuleBodySeverityEnum>(const <PolicyRuleBodySeverityEnum>[
  _$policyRuleBodySeverityEnum_warn,
  _$policyRuleBodySeverityEnum_block,
]);

Serializer<PolicyRuleBodySeverityEnum> _$policyRuleBodySeverityEnumSerializer =
    _$PolicyRuleBodySeverityEnumSerializer();

class _$PolicyRuleBodySeverityEnumSerializer
    implements PrimitiveSerializer<PolicyRuleBodySeverityEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'warn': 'warn',
    'block': 'block',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'warn': 'warn',
    'block': 'block',
  };

  @override
  final Iterable<Type> types = const <Type>[PolicyRuleBodySeverityEnum];
  @override
  final String wireName = 'PolicyRuleBodySeverityEnum';

  @override
  Object serialize(Serializers serializers, PolicyRuleBodySeverityEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PolicyRuleBodySeverityEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PolicyRuleBodySeverityEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PolicyRuleBody extends PolicyRuleBody {
  @override
  final bool? active;
  @override
  final String category;
  @override
  final String code;
  @override
  final String message;
  @override
  final String pattern;
  @override
  final PolicyRuleBodySeverityEnum severity;
  @override
  final String suggestion;
  @override
  final String title;

  factory _$PolicyRuleBody([void Function(PolicyRuleBodyBuilder)? updates]) =>
      (PolicyRuleBodyBuilder()..update(updates))._build();

  _$PolicyRuleBody._(
      {this.active,
      required this.category,
      required this.code,
      required this.message,
      required this.pattern,
      required this.severity,
      required this.suggestion,
      required this.title})
      : super._();
  @override
  PolicyRuleBody rebuild(void Function(PolicyRuleBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PolicyRuleBodyBuilder toBuilder() => PolicyRuleBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PolicyRuleBody &&
        active == other.active &&
        category == other.category &&
        code == other.code &&
        message == other.message &&
        pattern == other.pattern &&
        severity == other.severity &&
        suggestion == other.suggestion &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, pattern.hashCode);
    _$hash = $jc(_$hash, severity.hashCode);
    _$hash = $jc(_$hash, suggestion.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PolicyRuleBody')
          ..add('active', active)
          ..add('category', category)
          ..add('code', code)
          ..add('message', message)
          ..add('pattern', pattern)
          ..add('severity', severity)
          ..add('suggestion', suggestion)
          ..add('title', title))
        .toString();
  }
}

class PolicyRuleBodyBuilder
    implements Builder<PolicyRuleBody, PolicyRuleBodyBuilder> {
  _$PolicyRuleBody? _$v;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _pattern;
  String? get pattern => _$this._pattern;
  set pattern(String? pattern) => _$this._pattern = pattern;

  PolicyRuleBodySeverityEnum? _severity;
  PolicyRuleBodySeverityEnum? get severity => _$this._severity;
  set severity(PolicyRuleBodySeverityEnum? severity) =>
      _$this._severity = severity;

  String? _suggestion;
  String? get suggestion => _$this._suggestion;
  set suggestion(String? suggestion) => _$this._suggestion = suggestion;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  PolicyRuleBodyBuilder() {
    PolicyRuleBody._defaults(this);
  }

  PolicyRuleBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _active = $v.active;
      _category = $v.category;
      _code = $v.code;
      _message = $v.message;
      _pattern = $v.pattern;
      _severity = $v.severity;
      _suggestion = $v.suggestion;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PolicyRuleBody other) {
    _$v = other as _$PolicyRuleBody;
  }

  @override
  void update(void Function(PolicyRuleBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PolicyRuleBody build() => _build();

  _$PolicyRuleBody _build() {
    final _$result = _$v ??
        _$PolicyRuleBody._(
          active: active,
          category: BuiltValueNullFieldError.checkNotNull(
              category, r'PolicyRuleBody', 'category'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'PolicyRuleBody', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'PolicyRuleBody', 'message'),
          pattern: BuiltValueNullFieldError.checkNotNull(
              pattern, r'PolicyRuleBody', 'pattern'),
          severity: BuiltValueNullFieldError.checkNotNull(
              severity, r'PolicyRuleBody', 'severity'),
          suggestion: BuiltValueNullFieldError.checkNotNull(
              suggestion, r'PolicyRuleBody', 'suggestion'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'PolicyRuleBody', 'title'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
