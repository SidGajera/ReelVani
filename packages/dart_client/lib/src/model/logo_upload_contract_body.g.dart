// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logo_upload_contract_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LogoUploadContractBodyMimeEnum
    _$logoUploadContractBodyMimeEnum_imageSlashPng =
    const LogoUploadContractBodyMimeEnum._('imageSlashPng');
const LogoUploadContractBodyMimeEnum
    _$logoUploadContractBodyMimeEnum_imageSlashJpeg =
    const LogoUploadContractBodyMimeEnum._('imageSlashJpeg');
const LogoUploadContractBodyMimeEnum
    _$logoUploadContractBodyMimeEnum_imageSlashWebp =
    const LogoUploadContractBodyMimeEnum._('imageSlashWebp');

LogoUploadContractBodyMimeEnum _$logoUploadContractBodyMimeEnumValueOf(
    String name) {
  switch (name) {
    case 'imageSlashPng':
      return _$logoUploadContractBodyMimeEnum_imageSlashPng;
    case 'imageSlashJpeg':
      return _$logoUploadContractBodyMimeEnum_imageSlashJpeg;
    case 'imageSlashWebp':
      return _$logoUploadContractBodyMimeEnum_imageSlashWebp;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LogoUploadContractBodyMimeEnum>
    _$logoUploadContractBodyMimeEnumValues = BuiltSet<
        LogoUploadContractBodyMimeEnum>(const <LogoUploadContractBodyMimeEnum>[
  _$logoUploadContractBodyMimeEnum_imageSlashPng,
  _$logoUploadContractBodyMimeEnum_imageSlashJpeg,
  _$logoUploadContractBodyMimeEnum_imageSlashWebp,
]);

Serializer<LogoUploadContractBodyMimeEnum>
    _$logoUploadContractBodyMimeEnumSerializer =
    _$LogoUploadContractBodyMimeEnumSerializer();

class _$LogoUploadContractBodyMimeEnumSerializer
    implements PrimitiveSerializer<LogoUploadContractBodyMimeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'imageSlashPng': 'image/png',
    'imageSlashJpeg': 'image/jpeg',
    'imageSlashWebp': 'image/webp',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image/png': 'imageSlashPng',
    'image/jpeg': 'imageSlashJpeg',
    'image/webp': 'imageSlashWebp',
  };

  @override
  final Iterable<Type> types = const <Type>[LogoUploadContractBodyMimeEnum];
  @override
  final String wireName = 'LogoUploadContractBodyMimeEnum';

  @override
  Object serialize(
          Serializers serializers, LogoUploadContractBodyMimeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  LogoUploadContractBodyMimeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      LogoUploadContractBodyMimeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$LogoUploadContractBody extends LogoUploadContractBody {
  @override
  final int bytes;
  @override
  final String? dominantHex;
  @override
  final LogoUploadContractBodyMimeEnum mime;
  @override
  final String sha256;

  factory _$LogoUploadContractBody(
          [void Function(LogoUploadContractBodyBuilder)? updates]) =>
      (LogoUploadContractBodyBuilder()..update(updates))._build();

  _$LogoUploadContractBody._(
      {required this.bytes,
      this.dominantHex,
      required this.mime,
      required this.sha256})
      : super._();
  @override
  LogoUploadContractBody rebuild(
          void Function(LogoUploadContractBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LogoUploadContractBodyBuilder toBuilder() =>
      LogoUploadContractBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LogoUploadContractBody &&
        bytes == other.bytes &&
        dominantHex == other.dominantHex &&
        mime == other.mime &&
        sha256 == other.sha256;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, bytes.hashCode);
    _$hash = $jc(_$hash, dominantHex.hashCode);
    _$hash = $jc(_$hash, mime.hashCode);
    _$hash = $jc(_$hash, sha256.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LogoUploadContractBody')
          ..add('bytes', bytes)
          ..add('dominantHex', dominantHex)
          ..add('mime', mime)
          ..add('sha256', sha256))
        .toString();
  }
}

class LogoUploadContractBodyBuilder
    implements Builder<LogoUploadContractBody, LogoUploadContractBodyBuilder> {
  _$LogoUploadContractBody? _$v;

  int? _bytes;
  int? get bytes => _$this._bytes;
  set bytes(int? bytes) => _$this._bytes = bytes;

  String? _dominantHex;
  String? get dominantHex => _$this._dominantHex;
  set dominantHex(String? dominantHex) => _$this._dominantHex = dominantHex;

  LogoUploadContractBodyMimeEnum? _mime;
  LogoUploadContractBodyMimeEnum? get mime => _$this._mime;
  set mime(LogoUploadContractBodyMimeEnum? mime) => _$this._mime = mime;

  String? _sha256;
  String? get sha256 => _$this._sha256;
  set sha256(String? sha256) => _$this._sha256 = sha256;

  LogoUploadContractBodyBuilder() {
    LogoUploadContractBody._defaults(this);
  }

  LogoUploadContractBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _bytes = $v.bytes;
      _dominantHex = $v.dominantHex;
      _mime = $v.mime;
      _sha256 = $v.sha256;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LogoUploadContractBody other) {
    _$v = other as _$LogoUploadContractBody;
  }

  @override
  void update(void Function(LogoUploadContractBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LogoUploadContractBody build() => _build();

  _$LogoUploadContractBody _build() {
    final _$result = _$v ??
        _$LogoUploadContractBody._(
          bytes: BuiltValueNullFieldError.checkNotNull(
              bytes, r'LogoUploadContractBody', 'bytes'),
          dominantHex: dominantHex,
          mime: BuiltValueNullFieldError.checkNotNull(
              mime, r'LogoUploadContractBody', 'mime'),
          sha256: BuiltValueNullFieldError.checkNotNull(
              sha256, r'LogoUploadContractBody', 'sha256'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
