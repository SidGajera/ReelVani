// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edl_state_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EdlStateResponse extends EdlStateResponse {
  @override
  final EdlDocument edl;
  @override
  final int edlVersion;
  @override
  final String projectId;

  factory _$EdlStateResponse(
          [void Function(EdlStateResponseBuilder)? updates]) =>
      (EdlStateResponseBuilder()..update(updates))._build();

  _$EdlStateResponse._(
      {required this.edl, required this.edlVersion, required this.projectId})
      : super._();
  @override
  EdlStateResponse rebuild(void Function(EdlStateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EdlStateResponseBuilder toBuilder() =>
      EdlStateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EdlStateResponse &&
        edl == other.edl &&
        edlVersion == other.edlVersion &&
        projectId == other.projectId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, edl.hashCode);
    _$hash = $jc(_$hash, edlVersion.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EdlStateResponse')
          ..add('edl', edl)
          ..add('edlVersion', edlVersion)
          ..add('projectId', projectId))
        .toString();
  }
}

class EdlStateResponseBuilder
    implements Builder<EdlStateResponse, EdlStateResponseBuilder> {
  _$EdlStateResponse? _$v;

  EdlDocumentBuilder? _edl;
  EdlDocumentBuilder get edl => _$this._edl ??= EdlDocumentBuilder();
  set edl(EdlDocumentBuilder? edl) => _$this._edl = edl;

  int? _edlVersion;
  int? get edlVersion => _$this._edlVersion;
  set edlVersion(int? edlVersion) => _$this._edlVersion = edlVersion;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  EdlStateResponseBuilder() {
    EdlStateResponse._defaults(this);
  }

  EdlStateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _edl = $v.edl.toBuilder();
      _edlVersion = $v.edlVersion;
      _projectId = $v.projectId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EdlStateResponse other) {
    _$v = other as _$EdlStateResponse;
  }

  @override
  void update(void Function(EdlStateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EdlStateResponse build() => _build();

  _$EdlStateResponse _build() {
    _$EdlStateResponse _$result;
    try {
      _$result = _$v ??
          _$EdlStateResponse._(
            edl: edl.build(),
            edlVersion: BuiltValueNullFieldError.checkNotNull(
                edlVersion, r'EdlStateResponse', 'edlVersion'),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'EdlStateResponse', 'projectId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'edl';
        edl.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EdlStateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
