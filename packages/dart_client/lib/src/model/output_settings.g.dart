// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'output_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OutputSettingsAspectRatioEnum _$outputSettingsAspectRatioEnum_n9colon16 =
    const OutputSettingsAspectRatioEnum._('n9colon16');
const OutputSettingsAspectRatioEnum _$outputSettingsAspectRatioEnum_n1colon1 =
    const OutputSettingsAspectRatioEnum._('n1colon1');

OutputSettingsAspectRatioEnum _$outputSettingsAspectRatioEnumValueOf(
    String name) {
  switch (name) {
    case 'n9colon16':
      return _$outputSettingsAspectRatioEnum_n9colon16;
    case 'n1colon1':
      return _$outputSettingsAspectRatioEnum_n1colon1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OutputSettingsAspectRatioEnum>
    _$outputSettingsAspectRatioEnumValues = BuiltSet<
        OutputSettingsAspectRatioEnum>(const <OutputSettingsAspectRatioEnum>[
  _$outputSettingsAspectRatioEnum_n9colon16,
  _$outputSettingsAspectRatioEnum_n1colon1,
]);

const OutputSettingsFpsEnum _$outputSettingsFpsEnum_number24 =
    const OutputSettingsFpsEnum._('number24');
const OutputSettingsFpsEnum _$outputSettingsFpsEnum_number30 =
    const OutputSettingsFpsEnum._('number30');
const OutputSettingsFpsEnum _$outputSettingsFpsEnum_number60 =
    const OutputSettingsFpsEnum._('number60');

OutputSettingsFpsEnum _$outputSettingsFpsEnumValueOf(String name) {
  switch (name) {
    case 'number24':
      return _$outputSettingsFpsEnum_number24;
    case 'number30':
      return _$outputSettingsFpsEnum_number30;
    case 'number60':
      return _$outputSettingsFpsEnum_number60;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OutputSettingsFpsEnum> _$outputSettingsFpsEnumValues =
    BuiltSet<OutputSettingsFpsEnum>(const <OutputSettingsFpsEnum>[
  _$outputSettingsFpsEnum_number24,
  _$outputSettingsFpsEnum_number30,
  _$outputSettingsFpsEnum_number60,
]);

Serializer<OutputSettingsAspectRatioEnum>
    _$outputSettingsAspectRatioEnumSerializer =
    _$OutputSettingsAspectRatioEnumSerializer();
Serializer<OutputSettingsFpsEnum> _$outputSettingsFpsEnumSerializer =
    _$OutputSettingsFpsEnumSerializer();

class _$OutputSettingsAspectRatioEnumSerializer
    implements PrimitiveSerializer<OutputSettingsAspectRatioEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'n9colon16': '9:16',
    'n1colon1': '1:1',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    '9:16': 'n9colon16',
    '1:1': 'n1colon1',
  };

  @override
  final Iterable<Type> types = const <Type>[OutputSettingsAspectRatioEnum];
  @override
  final String wireName = 'OutputSettingsAspectRatioEnum';

  @override
  Object serialize(
          Serializers serializers, OutputSettingsAspectRatioEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OutputSettingsAspectRatioEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OutputSettingsAspectRatioEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OutputSettingsFpsEnumSerializer
    implements PrimitiveSerializer<OutputSettingsFpsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number24': 24,
    'number30': 30,
    'number60': 60,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    24: 'number24',
    30: 'number30',
    60: 'number60',
  };

  @override
  final Iterable<Type> types = const <Type>[OutputSettingsFpsEnum];
  @override
  final String wireName = 'OutputSettingsFpsEnum';

  @override
  Object serialize(Serializers serializers, OutputSettingsFpsEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OutputSettingsFpsEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OutputSettingsFpsEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OutputSettings extends OutputSettings {
  @override
  final OutputSettingsAspectRatioEnum? aspectRatio;
  @override
  final OutputSettingsFpsEnum? fps;
  @override
  final int? height;
  @override
  final bool? watermarkFree;
  @override
  final int? width;

  factory _$OutputSettings([void Function(OutputSettingsBuilder)? updates]) =>
      (OutputSettingsBuilder()..update(updates))._build();

  _$OutputSettings._(
      {this.aspectRatio, this.fps, this.height, this.watermarkFree, this.width})
      : super._();
  @override
  OutputSettings rebuild(void Function(OutputSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OutputSettingsBuilder toBuilder() => OutputSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OutputSettings &&
        aspectRatio == other.aspectRatio &&
        fps == other.fps &&
        height == other.height &&
        watermarkFree == other.watermarkFree &&
        width == other.width;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aspectRatio.hashCode);
    _$hash = $jc(_$hash, fps.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, watermarkFree.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OutputSettings')
          ..add('aspectRatio', aspectRatio)
          ..add('fps', fps)
          ..add('height', height)
          ..add('watermarkFree', watermarkFree)
          ..add('width', width))
        .toString();
  }
}

class OutputSettingsBuilder
    implements Builder<OutputSettings, OutputSettingsBuilder> {
  _$OutputSettings? _$v;

  OutputSettingsAspectRatioEnum? _aspectRatio;
  OutputSettingsAspectRatioEnum? get aspectRatio => _$this._aspectRatio;
  set aspectRatio(OutputSettingsAspectRatioEnum? aspectRatio) =>
      _$this._aspectRatio = aspectRatio;

  OutputSettingsFpsEnum? _fps;
  OutputSettingsFpsEnum? get fps => _$this._fps;
  set fps(OutputSettingsFpsEnum? fps) => _$this._fps = fps;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  bool? _watermarkFree;
  bool? get watermarkFree => _$this._watermarkFree;
  set watermarkFree(bool? watermarkFree) =>
      _$this._watermarkFree = watermarkFree;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  OutputSettingsBuilder() {
    OutputSettings._defaults(this);
  }

  OutputSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aspectRatio = $v.aspectRatio;
      _fps = $v.fps;
      _height = $v.height;
      _watermarkFree = $v.watermarkFree;
      _width = $v.width;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OutputSettings other) {
    _$v = other as _$OutputSettings;
  }

  @override
  void update(void Function(OutputSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OutputSettings build() => _build();

  _$OutputSettings _build() {
    final _$result = _$v ??
        _$OutputSettings._(
          aspectRatio: aspectRatio,
          fps: fps,
          height: height,
          watermarkFree: watermarkFree,
          width: width,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
