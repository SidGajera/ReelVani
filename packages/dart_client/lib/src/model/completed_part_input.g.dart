// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'completed_part_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CompletedPartInput extends CompletedPartInput {
  @override
  final String etag;
  @override
  final int partNumber;

  factory _$CompletedPartInput(
          [void Function(CompletedPartInputBuilder)? updates]) =>
      (CompletedPartInputBuilder()..update(updates))._build();

  _$CompletedPartInput._({required this.etag, required this.partNumber})
      : super._();
  @override
  CompletedPartInput rebuild(
          void Function(CompletedPartInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CompletedPartInputBuilder toBuilder() =>
      CompletedPartInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CompletedPartInput &&
        etag == other.etag &&
        partNumber == other.partNumber;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, etag.hashCode);
    _$hash = $jc(_$hash, partNumber.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CompletedPartInput')
          ..add('etag', etag)
          ..add('partNumber', partNumber))
        .toString();
  }
}

class CompletedPartInputBuilder
    implements Builder<CompletedPartInput, CompletedPartInputBuilder> {
  _$CompletedPartInput? _$v;

  String? _etag;
  String? get etag => _$this._etag;
  set etag(String? etag) => _$this._etag = etag;

  int? _partNumber;
  int? get partNumber => _$this._partNumber;
  set partNumber(int? partNumber) => _$this._partNumber = partNumber;

  CompletedPartInputBuilder() {
    CompletedPartInput._defaults(this);
  }

  CompletedPartInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _etag = $v.etag;
      _partNumber = $v.partNumber;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CompletedPartInput other) {
    _$v = other as _$CompletedPartInput;
  }

  @override
  void update(void Function(CompletedPartInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CompletedPartInput build() => _build();

  _$CompletedPartInput _build() {
    final _$result = _$v ??
        _$CompletedPartInput._(
          etag: BuiltValueNullFieldError.checkNotNull(
              etag, r'CompletedPartInput', 'etag'),
          partNumber: BuiltValueNullFieldError.checkNotNull(
              partNumber, r'CompletedPartInput', 'partNumber'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
