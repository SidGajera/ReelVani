// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_list_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProjectListItem extends ProjectListItem {
  @override
  final int edlVersion;
  @override
  final String projectId;
  @override
  final String status;
  @override
  final String title;
  @override
  final String updatedAt;

  factory _$ProjectListItem([void Function(ProjectListItemBuilder)? updates]) =>
      (ProjectListItemBuilder()..update(updates))._build();

  _$ProjectListItem._(
      {required this.edlVersion,
      required this.projectId,
      required this.status,
      required this.title,
      required this.updatedAt})
      : super._();
  @override
  ProjectListItem rebuild(void Function(ProjectListItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProjectListItemBuilder toBuilder() => ProjectListItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProjectListItem &&
        edlVersion == other.edlVersion &&
        projectId == other.projectId &&
        status == other.status &&
        title == other.title &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, edlVersion.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProjectListItem')
          ..add('edlVersion', edlVersion)
          ..add('projectId', projectId)
          ..add('status', status)
          ..add('title', title)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class ProjectListItemBuilder
    implements Builder<ProjectListItem, ProjectListItemBuilder> {
  _$ProjectListItem? _$v;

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

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  ProjectListItemBuilder() {
    ProjectListItem._defaults(this);
  }

  ProjectListItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _edlVersion = $v.edlVersion;
      _projectId = $v.projectId;
      _status = $v.status;
      _title = $v.title;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProjectListItem other) {
    _$v = other as _$ProjectListItem;
  }

  @override
  void update(void Function(ProjectListItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProjectListItem build() => _build();

  _$ProjectListItem _build() {
    final _$result = _$v ??
        _$ProjectListItem._(
          edlVersion: BuiltValueNullFieldError.checkNotNull(
              edlVersion, r'ProjectListItem', 'edlVersion'),
          projectId: BuiltValueNullFieldError.checkNotNull(
              projectId, r'ProjectListItem', 'projectId'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'ProjectListItem', 'status'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'ProjectListItem', 'title'),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt, r'ProjectListItem', 'updatedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
