// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caption_track.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CaptionTrackLanguageEnum _$captionTrackLanguageEnum_gu =
    const CaptionTrackLanguageEnum._('gu');
const CaptionTrackLanguageEnum _$captionTrackLanguageEnum_hi =
    const CaptionTrackLanguageEnum._('hi');
const CaptionTrackLanguageEnum _$captionTrackLanguageEnum_mr =
    const CaptionTrackLanguageEnum._('mr');
const CaptionTrackLanguageEnum _$captionTrackLanguageEnum_en =
    const CaptionTrackLanguageEnum._('en');

CaptionTrackLanguageEnum _$captionTrackLanguageEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$captionTrackLanguageEnum_gu;
    case 'hi':
      return _$captionTrackLanguageEnum_hi;
    case 'mr':
      return _$captionTrackLanguageEnum_mr;
    case 'en':
      return _$captionTrackLanguageEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CaptionTrackLanguageEnum> _$captionTrackLanguageEnumValues =
    BuiltSet<CaptionTrackLanguageEnum>(const <CaptionTrackLanguageEnum>[
  _$captionTrackLanguageEnum_gu,
  _$captionTrackLanguageEnum_hi,
  _$captionTrackLanguageEnum_mr,
  _$captionTrackLanguageEnum_en,
]);

const CaptionTrackStylePresetEnum _$captionTrackStylePresetEnum_cleanBottom =
    const CaptionTrackStylePresetEnum._('cleanBottom');
const CaptionTrackStylePresetEnum _$captionTrackStylePresetEnum_warmPill =
    const CaptionTrackStylePresetEnum._('warmPill');
const CaptionTrackStylePresetEnum _$captionTrackStylePresetEnum_crispCard =
    const CaptionTrackStylePresetEnum._('crispCard');
const CaptionTrackStylePresetEnum _$captionTrackStylePresetEnum_kesar =
    const CaptionTrackStylePresetEnum._('kesar');

CaptionTrackStylePresetEnum _$captionTrackStylePresetEnumValueOf(String name) {
  switch (name) {
    case 'cleanBottom':
      return _$captionTrackStylePresetEnum_cleanBottom;
    case 'warmPill':
      return _$captionTrackStylePresetEnum_warmPill;
    case 'crispCard':
      return _$captionTrackStylePresetEnum_crispCard;
    case 'kesar':
      return _$captionTrackStylePresetEnum_kesar;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CaptionTrackStylePresetEnum>
    _$captionTrackStylePresetEnumValues =
    BuiltSet<CaptionTrackStylePresetEnum>(const <CaptionTrackStylePresetEnum>[
  _$captionTrackStylePresetEnum_cleanBottom,
  _$captionTrackStylePresetEnum_warmPill,
  _$captionTrackStylePresetEnum_crispCard,
  _$captionTrackStylePresetEnum_kesar,
]);

Serializer<CaptionTrackLanguageEnum> _$captionTrackLanguageEnumSerializer =
    _$CaptionTrackLanguageEnumSerializer();
Serializer<CaptionTrackStylePresetEnum>
    _$captionTrackStylePresetEnumSerializer =
    _$CaptionTrackStylePresetEnumSerializer();

class _$CaptionTrackLanguageEnumSerializer
    implements PrimitiveSerializer<CaptionTrackLanguageEnum> {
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
  final Iterable<Type> types = const <Type>[CaptionTrackLanguageEnum];
  @override
  final String wireName = 'CaptionTrackLanguageEnum';

  @override
  Object serialize(Serializers serializers, CaptionTrackLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CaptionTrackLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CaptionTrackLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CaptionTrackStylePresetEnumSerializer
    implements PrimitiveSerializer<CaptionTrackStylePresetEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'cleanBottom': 'clean_bottom',
    'warmPill': 'warm_pill',
    'crispCard': 'crisp_card',
    'kesar': 'kesar',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'clean_bottom': 'cleanBottom',
    'warm_pill': 'warmPill',
    'crisp_card': 'crispCard',
    'kesar': 'kesar',
  };

  @override
  final Iterable<Type> types = const <Type>[CaptionTrackStylePresetEnum];
  @override
  final String wireName = 'CaptionTrackStylePresetEnum';

  @override
  Object serialize(Serializers serializers, CaptionTrackStylePresetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CaptionTrackStylePresetEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CaptionTrackStylePresetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CaptionTrack extends CaptionTrack {
  @override
  final String? highlightHex;
  @override
  final CaptionTrackLanguageEnum? language;
  @override
  final CaptionTrackStylePresetEnum? stylePreset;
  @override
  final BuiltList<CaptionWord>? words;

  factory _$CaptionTrack([void Function(CaptionTrackBuilder)? updates]) =>
      (CaptionTrackBuilder()..update(updates))._build();

  _$CaptionTrack._(
      {this.highlightHex, this.language, this.stylePreset, this.words})
      : super._();
  @override
  CaptionTrack rebuild(void Function(CaptionTrackBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CaptionTrackBuilder toBuilder() => CaptionTrackBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CaptionTrack &&
        highlightHex == other.highlightHex &&
        language == other.language &&
        stylePreset == other.stylePreset &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, highlightHex.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, stylePreset.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CaptionTrack')
          ..add('highlightHex', highlightHex)
          ..add('language', language)
          ..add('stylePreset', stylePreset)
          ..add('words', words))
        .toString();
  }
}

class CaptionTrackBuilder
    implements Builder<CaptionTrack, CaptionTrackBuilder> {
  _$CaptionTrack? _$v;

  String? _highlightHex;
  String? get highlightHex => _$this._highlightHex;
  set highlightHex(String? highlightHex) => _$this._highlightHex = highlightHex;

  CaptionTrackLanguageEnum? _language;
  CaptionTrackLanguageEnum? get language => _$this._language;
  set language(CaptionTrackLanguageEnum? language) =>
      _$this._language = language;

  CaptionTrackStylePresetEnum? _stylePreset;
  CaptionTrackStylePresetEnum? get stylePreset => _$this._stylePreset;
  set stylePreset(CaptionTrackStylePresetEnum? stylePreset) =>
      _$this._stylePreset = stylePreset;

  ListBuilder<CaptionWord>? _words;
  ListBuilder<CaptionWord> get words =>
      _$this._words ??= ListBuilder<CaptionWord>();
  set words(ListBuilder<CaptionWord>? words) => _$this._words = words;

  CaptionTrackBuilder() {
    CaptionTrack._defaults(this);
  }

  CaptionTrackBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _highlightHex = $v.highlightHex;
      _language = $v.language;
      _stylePreset = $v.stylePreset;
      _words = $v.words?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CaptionTrack other) {
    _$v = other as _$CaptionTrack;
  }

  @override
  void update(void Function(CaptionTrackBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CaptionTrack build() => _build();

  _$CaptionTrack _build() {
    _$CaptionTrack _$result;
    try {
      _$result = _$v ??
          _$CaptionTrack._(
            highlightHex: highlightHex,
            language: language,
            stylePreset: stylePreset,
            words: _words?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'words';
        _words?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CaptionTrack', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
