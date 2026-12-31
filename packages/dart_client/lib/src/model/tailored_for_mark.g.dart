// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tailored_for_mark.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TailoredForMarkPreviewOnlyEnum _$tailoredForMarkPreviewOnlyEnum_true_ =
    const TailoredForMarkPreviewOnlyEnum._('true_');

TailoredForMarkPreviewOnlyEnum _$tailoredForMarkPreviewOnlyEnumValueOf(
    String name) {
  switch (name) {
    case 'true_':
      return _$tailoredForMarkPreviewOnlyEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TailoredForMarkPreviewOnlyEnum>
    _$tailoredForMarkPreviewOnlyEnumValues = BuiltSet<
        TailoredForMarkPreviewOnlyEnum>(const <TailoredForMarkPreviewOnlyEnum>[
  _$tailoredForMarkPreviewOnlyEnum_true_,
]);

Serializer<TailoredForMarkPreviewOnlyEnum>
    _$tailoredForMarkPreviewOnlyEnumSerializer =
    _$TailoredForMarkPreviewOnlyEnumSerializer();

class _$TailoredForMarkPreviewOnlyEnumSerializer
    implements PrimitiveSerializer<TailoredForMarkPreviewOnlyEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[TailoredForMarkPreviewOnlyEnum];
  @override
  final String wireName = 'TailoredForMarkPreviewOnlyEnum';

  @override
  Object serialize(
          Serializers serializers, TailoredForMarkPreviewOnlyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TailoredForMarkPreviewOnlyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TailoredForMarkPreviewOnlyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TailoredForMark extends TailoredForMark {
  @override
  final bool? enabled;
  @override
  final TailoredForMarkPreviewOnlyEnum? previewOnly;
  @override
  final String? text;

  factory _$TailoredForMark([void Function(TailoredForMarkBuilder)? updates]) =>
      (TailoredForMarkBuilder()..update(updates))._build();

  _$TailoredForMark._({this.enabled, this.previewOnly, this.text}) : super._();
  @override
  TailoredForMark rebuild(void Function(TailoredForMarkBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TailoredForMarkBuilder toBuilder() => TailoredForMarkBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TailoredForMark &&
        enabled == other.enabled &&
        previewOnly == other.previewOnly &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, previewOnly.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TailoredForMark')
          ..add('enabled', enabled)
          ..add('previewOnly', previewOnly)
          ..add('text', text))
        .toString();
  }
}

class TailoredForMarkBuilder
    implements Builder<TailoredForMark, TailoredForMarkBuilder> {
  _$TailoredForMark? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  TailoredForMarkPreviewOnlyEnum? _previewOnly;
  TailoredForMarkPreviewOnlyEnum? get previewOnly => _$this._previewOnly;
  set previewOnly(TailoredForMarkPreviewOnlyEnum? previewOnly) =>
      _$this._previewOnly = previewOnly;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  TailoredForMarkBuilder() {
    TailoredForMark._defaults(this);
  }

  TailoredForMarkBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _previewOnly = $v.previewOnly;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TailoredForMark other) {
    _$v = other as _$TailoredForMark;
  }

  @override
  void update(void Function(TailoredForMarkBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TailoredForMark build() => _build();

  _$TailoredForMark _build() {
    final _$result = _$v ??
        _$TailoredForMark._(
          enabled: enabled,
          previewOnly: previewOnly,
          text: text,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
