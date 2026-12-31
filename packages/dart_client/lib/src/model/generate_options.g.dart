// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_options.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GenerateOptionsReel916Enum _$generateOptionsReel916Enum_true_ =
    const GenerateOptionsReel916Enum._('true_');

GenerateOptionsReel916Enum _$generateOptionsReel916EnumValueOf(String name) {
  switch (name) {
    case 'true_':
      return _$generateOptionsReel916Enum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GenerateOptionsReel916Enum> _$generateOptionsReel916EnumValues =
    BuiltSet<GenerateOptionsReel916Enum>(const <GenerateOptionsReel916Enum>[
  _$generateOptionsReel916Enum_true_,
]);

Serializer<GenerateOptionsReel916Enum> _$generateOptionsReel916EnumSerializer =
    _$GenerateOptionsReel916EnumSerializer();

class _$GenerateOptionsReel916EnumSerializer
    implements PrimitiveSerializer<GenerateOptionsReel916Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[GenerateOptionsReel916Enum];
  @override
  final String wireName = 'GenerateOptionsReel916Enum';

  @override
  Object serialize(Serializers serializers, GenerateOptionsReel916Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GenerateOptionsReel916Enum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GenerateOptionsReel916Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GenerateOptions extends GenerateOptions {
  @override
  final bool? coverWithLogo;
  @override
  final bool? englishVersion;
  @override
  final bool? hindiVersion;
  @override
  final bool? hookVariants;
  @override
  final bool? mp3;
  @override
  final GenerateOptionsReel916Enum? reel916;
  @override
  final bool? square11;
  @override
  final bool? srt;

  factory _$GenerateOptions([void Function(GenerateOptionsBuilder)? updates]) =>
      (GenerateOptionsBuilder()..update(updates))._build();

  _$GenerateOptions._(
      {this.coverWithLogo,
      this.englishVersion,
      this.hindiVersion,
      this.hookVariants,
      this.mp3,
      this.reel916,
      this.square11,
      this.srt})
      : super._();
  @override
  GenerateOptions rebuild(void Function(GenerateOptionsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GenerateOptionsBuilder toBuilder() => GenerateOptionsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GenerateOptions &&
        coverWithLogo == other.coverWithLogo &&
        englishVersion == other.englishVersion &&
        hindiVersion == other.hindiVersion &&
        hookVariants == other.hookVariants &&
        mp3 == other.mp3 &&
        reel916 == other.reel916 &&
        square11 == other.square11 &&
        srt == other.srt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, coverWithLogo.hashCode);
    _$hash = $jc(_$hash, englishVersion.hashCode);
    _$hash = $jc(_$hash, hindiVersion.hashCode);
    _$hash = $jc(_$hash, hookVariants.hashCode);
    _$hash = $jc(_$hash, mp3.hashCode);
    _$hash = $jc(_$hash, reel916.hashCode);
    _$hash = $jc(_$hash, square11.hashCode);
    _$hash = $jc(_$hash, srt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GenerateOptions')
          ..add('coverWithLogo', coverWithLogo)
          ..add('englishVersion', englishVersion)
          ..add('hindiVersion', hindiVersion)
          ..add('hookVariants', hookVariants)
          ..add('mp3', mp3)
          ..add('reel916', reel916)
          ..add('square11', square11)
          ..add('srt', srt))
        .toString();
  }
}

class GenerateOptionsBuilder
    implements Builder<GenerateOptions, GenerateOptionsBuilder> {
  _$GenerateOptions? _$v;

  bool? _coverWithLogo;
  bool? get coverWithLogo => _$this._coverWithLogo;
  set coverWithLogo(bool? coverWithLogo) =>
      _$this._coverWithLogo = coverWithLogo;

  bool? _englishVersion;
  bool? get englishVersion => _$this._englishVersion;
  set englishVersion(bool? englishVersion) =>
      _$this._englishVersion = englishVersion;

  bool? _hindiVersion;
  bool? get hindiVersion => _$this._hindiVersion;
  set hindiVersion(bool? hindiVersion) => _$this._hindiVersion = hindiVersion;

  bool? _hookVariants;
  bool? get hookVariants => _$this._hookVariants;
  set hookVariants(bool? hookVariants) => _$this._hookVariants = hookVariants;

  bool? _mp3;
  bool? get mp3 => _$this._mp3;
  set mp3(bool? mp3) => _$this._mp3 = mp3;

  GenerateOptionsReel916Enum? _reel916;
  GenerateOptionsReel916Enum? get reel916 => _$this._reel916;
  set reel916(GenerateOptionsReel916Enum? reel916) => _$this._reel916 = reel916;

  bool? _square11;
  bool? get square11 => _$this._square11;
  set square11(bool? square11) => _$this._square11 = square11;

  bool? _srt;
  bool? get srt => _$this._srt;
  set srt(bool? srt) => _$this._srt = srt;

  GenerateOptionsBuilder() {
    GenerateOptions._defaults(this);
  }

  GenerateOptionsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _coverWithLogo = $v.coverWithLogo;
      _englishVersion = $v.englishVersion;
      _hindiVersion = $v.hindiVersion;
      _hookVariants = $v.hookVariants;
      _mp3 = $v.mp3;
      _reel916 = $v.reel916;
      _square11 = $v.square11;
      _srt = $v.srt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GenerateOptions other) {
    _$v = other as _$GenerateOptions;
  }

  @override
  void update(void Function(GenerateOptionsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GenerateOptions build() => _build();

  _$GenerateOptions _build() {
    final _$result = _$v ??
        _$GenerateOptions._(
          coverWithLogo: coverWithLogo,
          englishVersion: englishVersion,
          hindiVersion: hindiVersion,
          hookVariants: hookVariants,
          mp3: mp3,
          reel916: reel916,
          square11: square11,
          srt: srt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
