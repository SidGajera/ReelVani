// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_create_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProjectCreateBody extends ProjectCreateBody {
  @override
  final EdlDocument? edl;
  @override
  final String title;

  factory _$ProjectCreateBody(
          [void Function(ProjectCreateBodyBuilder)? updates]) =>
      (ProjectCreateBodyBuilder()..update(updates))._build();

  _$ProjectCreateBody._({this.edl, required this.title}) : super._();
  @override
  ProjectCreateBody rebuild(void Function(ProjectCreateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProjectCreateBodyBuilder toBuilder() =>
      ProjectCreateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProjectCreateBody &&
        edl == other.edl &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, edl.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProjectCreateBody')
          ..add('edl', edl)
          ..add('title', title))
        .toString();
  }
}

class ProjectCreateBodyBuilder
    implements Builder<ProjectCreateBody, ProjectCreateBodyBuilder> {
  _$ProjectCreateBody? _$v;

  EdlDocumentBuilder? _edl;
  EdlDocumentBuilder get edl => _$this._edl ??= EdlDocumentBuilder();
  set edl(EdlDocumentBuilder? edl) => _$this._edl = edl;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ProjectCreateBodyBuilder() {
    ProjectCreateBody._defaults(this);
  }

  ProjectCreateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _edl = $v.edl?.toBuilder();
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProjectCreateBody other) {
    _$v = other as _$ProjectCreateBody;
  }

  @override
  void update(void Function(ProjectCreateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProjectCreateBody build() => _build();

  _$ProjectCreateBody _build() {
    _$ProjectCreateBody _$result;
    try {
      _$result = _$v ??
          _$ProjectCreateBody._(
            edl: _edl?.build(),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ProjectCreateBody', 'title'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'edl';
        _edl?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProjectCreateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
