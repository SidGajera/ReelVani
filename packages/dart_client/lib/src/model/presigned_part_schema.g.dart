// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presigned_part_schema.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PresignedPartSchema extends PresignedPartSchema {
  @override
  final int partNumber;
  @override
  final String url;

  factory _$PresignedPartSchema(
          [void Function(PresignedPartSchemaBuilder)? updates]) =>
      (PresignedPartSchemaBuilder()..update(updates))._build();

  _$PresignedPartSchema._({required this.partNumber, required this.url})
      : super._();
  @override
  PresignedPartSchema rebuild(
          void Function(PresignedPartSchemaBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PresignedPartSchemaBuilder toBuilder() =>
      PresignedPartSchemaBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PresignedPartSchema &&
        partNumber == other.partNumber &&
        url == other.url;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, partNumber.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PresignedPartSchema')
          ..add('partNumber', partNumber)
          ..add('url', url))
        .toString();
  }
}

class PresignedPartSchemaBuilder
    implements Builder<PresignedPartSchema, PresignedPartSchemaBuilder> {
  _$PresignedPartSchema? _$v;

  int? _partNumber;
  int? get partNumber => _$this._partNumber;
  set partNumber(int? partNumber) => _$this._partNumber = partNumber;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  PresignedPartSchemaBuilder() {
    PresignedPartSchema._defaults(this);
  }

  PresignedPartSchemaBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _partNumber = $v.partNumber;
      _url = $v.url;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PresignedPartSchema other) {
    _$v = other as _$PresignedPartSchema;
  }

  @override
  void update(void Function(PresignedPartSchemaBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PresignedPartSchema build() => _build();

  _$PresignedPartSchema _build() {
    final _$result = _$v ??
        _$PresignedPartSchema._(
          partNumber: BuiltValueNullFieldError.checkNotNull(
              partNumber, r'PresignedPartSchema', 'partNumber'),
          url: BuiltValueNullFieldError.checkNotNull(
              url, r'PresignedPartSchema', 'url'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
