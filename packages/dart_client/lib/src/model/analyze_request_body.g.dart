// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyze_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AnalyzeRequestBodyLanguageEnum _$analyzeRequestBodyLanguageEnum_gu =
    const AnalyzeRequestBodyLanguageEnum._('gu');
const AnalyzeRequestBodyLanguageEnum _$analyzeRequestBodyLanguageEnum_hi =
    const AnalyzeRequestBodyLanguageEnum._('hi');
const AnalyzeRequestBodyLanguageEnum _$analyzeRequestBodyLanguageEnum_mr =
    const AnalyzeRequestBodyLanguageEnum._('mr');
const AnalyzeRequestBodyLanguageEnum _$analyzeRequestBodyLanguageEnum_en =
    const AnalyzeRequestBodyLanguageEnum._('en');

AnalyzeRequestBodyLanguageEnum _$analyzeRequestBodyLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'gu':
      return _$analyzeRequestBodyLanguageEnum_gu;
    case 'hi':
      return _$analyzeRequestBodyLanguageEnum_hi;
    case 'mr':
      return _$analyzeRequestBodyLanguageEnum_mr;
    case 'en':
      return _$analyzeRequestBodyLanguageEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AnalyzeRequestBodyLanguageEnum>
    _$analyzeRequestBodyLanguageEnumValues = BuiltSet<
        AnalyzeRequestBodyLanguageEnum>(const <AnalyzeRequestBodyLanguageEnum>[
  _$analyzeRequestBodyLanguageEnum_gu,
  _$analyzeRequestBodyLanguageEnum_hi,
  _$analyzeRequestBodyLanguageEnum_mr,
  _$analyzeRequestBodyLanguageEnum_en,
]);

Serializer<AnalyzeRequestBodyLanguageEnum>
    _$analyzeRequestBodyLanguageEnumSerializer =
    _$AnalyzeRequestBodyLanguageEnumSerializer();

class _$AnalyzeRequestBodyLanguageEnumSerializer
    implements PrimitiveSerializer<AnalyzeRequestBodyLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
    'en': 'en',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
    'en': 'en',
  };

  @override
  final Iterable<Type> types = const <Type>[AnalyzeRequestBodyLanguageEnum];
  @override
  final String wireName = 'AnalyzeRequestBodyLanguageEnum';

  @override
  Object serialize(
          Serializers serializers, AnalyzeRequestBodyLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AnalyzeRequestBodyLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AnalyzeRequestBodyLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AnalyzeRequestBody extends AnalyzeRequestBody {
  @override
  final bool? includeHookCheck;
  @override
  final AnalyzeRequestBodyLanguageEnum? language;

  factory _$AnalyzeRequestBody(
          [void Function(AnalyzeRequestBodyBuilder)? updates]) =>
      (AnalyzeRequestBodyBuilder()..update(updates))._build();

  _$AnalyzeRequestBody._({this.includeHookCheck, this.language}) : super._();
  @override
  AnalyzeRequestBody rebuild(
          void Function(AnalyzeRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnalyzeRequestBodyBuilder toBuilder() =>
      AnalyzeRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnalyzeRequestBody &&
        includeHookCheck == other.includeHookCheck &&
        language == other.language;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, includeHookCheck.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnalyzeRequestBody')
          ..add('includeHookCheck', includeHookCheck)
          ..add('language', language))
        .toString();
  }
}

class AnalyzeRequestBodyBuilder
    implements Builder<AnalyzeRequestBody, AnalyzeRequestBodyBuilder> {
  _$AnalyzeRequestBody? _$v;

  bool? _includeHookCheck;
  bool? get includeHookCheck => _$this._includeHookCheck;
  set includeHookCheck(bool? includeHookCheck) =>
      _$this._includeHookCheck = includeHookCheck;

  AnalyzeRequestBodyLanguageEnum? _language;
  AnalyzeRequestBodyLanguageEnum? get language => _$this._language;
  set language(AnalyzeRequestBodyLanguageEnum? language) =>
      _$this._language = language;

  AnalyzeRequestBodyBuilder() {
    AnalyzeRequestBody._defaults(this);
  }

  AnalyzeRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _includeHookCheck = $v.includeHookCheck;
      _language = $v.language;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnalyzeRequestBody other) {
    _$v = other as _$AnalyzeRequestBody;
  }

  @override
  void update(void Function(AnalyzeRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnalyzeRequestBody build() => _build();

  _$AnalyzeRequestBody _build() {
    final _$result = _$v ??
        _$AnalyzeRequestBody._(
          includeHookCheck: includeHookCheck,
          language: language,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
