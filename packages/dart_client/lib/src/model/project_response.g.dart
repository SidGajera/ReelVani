// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProjectResponse extends ProjectResponse {
  @override
  final String businessId;
  @override
  final EdlDocument edl;
  @override
  final int edlVersion;
  @override
  final String projectId;
  @override
  final String status;
  @override
  final String title;

  factory _$ProjectResponse([void Function(ProjectResponseBuilder)? updates]) =>
      (ProjectResponseBuilder()..update(updates))._build();

  _$ProjectResponse._(
      {required this.businessId,
      required this.edl,
      required this.edlVersion,
      required this.projectId,
      required this.status,
      required this.title})
      : super._();
  @override
  ProjectResponse rebuild(void Function(ProjectResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProjectResponseBuilder toBuilder() => ProjectResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProjectResponse &&
        businessId == other.businessId &&
        edl == other.edl &&
        edlVersion == other.edlVersion &&
        projectId == other.projectId &&
        status == other.status &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, edl.hashCode);
    _$hash = $jc(_$hash, edlVersion.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProjectResponse')
          ..add('businessId', businessId)
          ..add('edl', edl)
          ..add('edlVersion', edlVersion)
          ..add('projectId', projectId)
          ..add('status', status)
          ..add('title', title))
        .toString();
  }
}

class ProjectResponseBuilder
    implements Builder<ProjectResponse, ProjectResponseBuilder> {
  _$ProjectResponse? _$v;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  EdlDocumentBuilder? _edl;
  EdlDocumentBuilder get edl => _$this._edl ??= EdlDocumentBuilder();
  set edl(EdlDocumentBuilder? edl) => _$this._edl = edl;

  int? _edlVersion;
  int? get edlVersion => _$this._edlVersion;
  set edlVersion(int? edlVersion) => _$this._edlVersion = edlVersion;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ProjectResponseBuilder() {
    ProjectResponse._defaults(this);
  }

  ProjectResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessId = $v.businessId;
      _edl = $v.edl.toBuilder();
      _edlVersion = $v.edlVersion;
      _projectId = $v.projectId;
      _status = $v.status;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProjectResponse other) {
    _$v = other as _$ProjectResponse;
  }

  @override
  void update(void Function(ProjectResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProjectResponse build() => _build();

  _$ProjectResponse _build() {
    _$ProjectResponse _$result;
    try {
      _$result = _$v ??
          _$ProjectResponse._(
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'ProjectResponse', 'businessId'),
            edl: edl.build(),
            edlVersion: BuiltValueNullFieldError.checkNotNull(
                edlVersion, r'ProjectResponse', 'edlVersion'),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'ProjectResponse', 'projectId'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'ProjectResponse', 'status'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ProjectResponse', 'title'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'edl';
        edl.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProjectResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
