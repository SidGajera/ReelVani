// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edl_update_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EdlUpdateBody extends EdlUpdateBody {
  @override
  final EdlDocument edl;
  @override
  final int expectedEdlVersion;

  factory _$EdlUpdateBody([void Function(EdlUpdateBodyBuilder)? updates]) =>
      (EdlUpdateBodyBuilder()..update(updates))._build();

  _$EdlUpdateBody._({required this.edl, required this.expectedEdlVersion})
      : super._();
  @override
  EdlUpdateBody rebuild(void Function(EdlUpdateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EdlUpdateBodyBuilder toBuilder() => EdlUpdateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EdlUpdateBody &&
        edl == other.edl &&
        expectedEdlVersion == other.expectedEdlVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, edl.hashCode);
    _$hash = $jc(_$hash, expectedEdlVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EdlUpdateBody')
          ..add('edl', edl)
          ..add('expectedEdlVersion', expectedEdlVersion))
        .toString();
  }
}

class EdlUpdateBodyBuilder
    implements Builder<EdlUpdateBody, EdlUpdateBodyBuilder> {
  _$EdlUpdateBody? _$v;

  EdlDocumentBuilder? _edl;
  EdlDocumentBuilder get edl => _$this._edl ??= EdlDocumentBuilder();
  set edl(EdlDocumentBuilder? edl) => _$this._edl = edl;

  int? _expectedEdlVersion;
  int? get expectedEdlVersion => _$this._expectedEdlVersion;
  set expectedEdlVersion(int? expectedEdlVersion) =>
      _$this._expectedEdlVersion = expectedEdlVersion;

  EdlUpdateBodyBuilder() {
    EdlUpdateBody._defaults(this);
  }

  EdlUpdateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _edl = $v.edl.toBuilder();
      _expectedEdlVersion = $v.expectedEdlVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EdlUpdateBody other) {
    _$v = other as _$EdlUpdateBody;
  }

  @override
  void update(void Function(EdlUpdateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EdlUpdateBody build() => _build();

  _$EdlUpdateBody _build() {
    _$EdlUpdateBody _$result;
    try {
      _$result = _$v ??
          _$EdlUpdateBody._(
            edl: edl.build(),
            expectedEdlVersion: BuiltValueNullFieldError.checkNotNull(
                expectedEdlVersion, r'EdlUpdateBody', 'expectedEdlVersion'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'edl';
        edl.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EdlUpdateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
