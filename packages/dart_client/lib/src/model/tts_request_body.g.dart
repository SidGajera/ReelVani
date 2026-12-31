// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tts_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TtsRequestBodyLanguageEnum _$ttsRequestBodyLanguageEnum_gu =
    const TtsRequestBodyLanguageEnum._('gu');
const TtsRequestBodyLanguageEnum _$ttsRequestBodyLanguageEnum_hi =
    const TtsRequestBodyLanguageEnum._('hi');
const TtsRequestBodyLanguageEnum _$ttsRequestBodyLanguageEnum_mr =
    const TtsRequestBodyLanguageEnum._('mr');
const TtsRequestBodyLanguageEnum _$ttsRequestBodyLanguageEnum_en =
    const TtsRequestBodyLanguageEnum._('en');

TtsRequestBodyLanguageEnum _$ttsRequestBodyLanguageEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$ttsRequestBodyLanguageEnum_gu;
    case 'hi':
      return _$ttsRequestBodyLanguageEnum_hi;
    case 'mr':
      return _$ttsRequestBodyLanguageEnum_mr;
    case 'en':
      return _$ttsRequestBodyLanguageEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TtsRequestBodyLanguageEnum> _$ttsRequestBodyLanguageEnumValues =
    BuiltSet<TtsRequestBodyLanguageEnum>(const <TtsRequestBodyLanguageEnum>[
  _$ttsRequestBodyLanguageEnum_gu,
  _$ttsRequestBodyLanguageEnum_hi,
  _$ttsRequestBodyLanguageEnum_mr,
  _$ttsRequestBodyLanguageEnum_en,
]);

Serializer<TtsRequestBodyLanguageEnum> _$ttsRequestBodyLanguageEnumSerializer =
    _$TtsRequestBodyLanguageEnumSerializer();

class _$TtsRequestBodyLanguageEnumSerializer
    implements PrimitiveSerializer<TtsRequestBodyLanguageEnum> {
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
  final Iterable<Type> types = const <Type>[TtsRequestBodyLanguageEnum];
  @override
  final String wireName = 'TtsRequestBodyLanguageEnum';

  @override
  Object serialize(Serializers serializers, TtsRequestBodyLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TtsRequestBodyLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TtsRequestBodyLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TtsRequestBody extends TtsRequestBody {
  @override
  final TtsRequestBodyLanguageEnum? language;
  @override
  final String text;
  @override
  final bool? userConfirmedNarration;
  @override
  final bool? voiceCloneRequested;

  factory _$TtsRequestBody([void Function(TtsRequestBodyBuilder)? updates]) =>
      (TtsRequestBodyBuilder()..update(updates))._build();

  _$TtsRequestBody._(
      {this.language,
      required this.text,
      this.userConfirmedNarration,
      this.voiceCloneRequested})
      : super._();
  @override
  TtsRequestBody rebuild(void Function(TtsRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TtsRequestBodyBuilder toBuilder() => TtsRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TtsRequestBody &&
        language == other.language &&
        text == other.text &&
        userConfirmedNarration == other.userConfirmedNarration &&
        voiceCloneRequested == other.voiceCloneRequested;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, userConfirmedNarration.hashCode);
    _$hash = $jc(_$hash, voiceCloneRequested.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TtsRequestBody')
          ..add('language', language)
          ..add('text', text)
          ..add('userConfirmedNarration', userConfirmedNarration)
          ..add('voiceCloneRequested', voiceCloneRequested))
        .toString();
  }
}

class TtsRequestBodyBuilder
    implements Builder<TtsRequestBody, TtsRequestBodyBuilder> {
  _$TtsRequestBody? _$v;

  TtsRequestBodyLanguageEnum? _language;
  TtsRequestBodyLanguageEnum? get language => _$this._language;
  set language(TtsRequestBodyLanguageEnum? language) =>
      _$this._language = language;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  bool? _userConfirmedNarration;
  bool? get userConfirmedNarration => _$this._userConfirmedNarration;
  set userConfirmedNarration(bool? userConfirmedNarration) =>
      _$this._userConfirmedNarration = userConfirmedNarration;

  bool? _voiceCloneRequested;
  bool? get voiceCloneRequested => _$this._voiceCloneRequested;
  set voiceCloneRequested(bool? voiceCloneRequested) =>
      _$this._voiceCloneRequested = voiceCloneRequested;

  TtsRequestBodyBuilder() {
    TtsRequestBody._defaults(this);
  }

  TtsRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _language = $v.language;
      _text = $v.text;
      _userConfirmedNarration = $v.userConfirmedNarration;
      _voiceCloneRequested = $v.voiceCloneRequested;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TtsRequestBody other) {
    _$v = other as _$TtsRequestBody;
  }

  @override
  void update(void Function(TtsRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TtsRequestBody build() => _build();

  _$TtsRequestBody _build() {
    final _$result = _$v ??
        _$TtsRequestBody._(
          language: language,
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'TtsRequestBody', 'text'),
          userConfirmedNarration: userConfirmedNarration,
          voiceCloneRequested: voiceCloneRequested,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
