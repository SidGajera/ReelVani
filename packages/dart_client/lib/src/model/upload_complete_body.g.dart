// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_complete_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UploadCompleteBody extends UploadCompleteBody {
  @override
  final int? durationMs;
  @override
  final int? height;
  @override
  final BuiltList<CompletedPartInput> parts;
  @override
  final String uploadId;
  @override
  final int? width;

  factory _$UploadCompleteBody(
          [void Function(UploadCompleteBodyBuilder)? updates]) =>
      (UploadCompleteBodyBuilder()..update(updates))._build();

  _$UploadCompleteBody._(
      {this.durationMs,
      this.height,
      required this.parts,
      required this.uploadId,
      this.width})
      : super._();
  @override
  UploadCompleteBody rebuild(
          void Function(UploadCompleteBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadCompleteBodyBuilder toBuilder() =>
      UploadCompleteBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadCompleteBody &&
        durationMs == other.durationMs &&
        height == other.height &&
        parts == other.parts &&
        uploadId == other.uploadId &&
        width == other.width;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, parts.hashCode);
    _$hash = $jc(_$hash, uploadId.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadCompleteBody')
          ..add('durationMs', durationMs)
          ..add('height', height)
          ..add('parts', parts)
          ..add('uploadId', uploadId)
          ..add('width', width))
        .toString();
  }
}

class UploadCompleteBodyBuilder
    implements Builder<UploadCompleteBody, UploadCompleteBodyBuilder> {
  _$UploadCompleteBody? _$v;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  ListBuilder<CompletedPartInput>? _parts;
  ListBuilder<CompletedPartInput> get parts =>
      _$this._parts ??= ListBuilder<CompletedPartInput>();
  set parts(ListBuilder<CompletedPartInput>? parts) => _$this._parts = parts;

  String? _uploadId;
  String? get uploadId => _$this._uploadId;
  set uploadId(String? uploadId) => _$this._uploadId = uploadId;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  UploadCompleteBodyBuilder() {
    UploadCompleteBody._defaults(this);
  }

  UploadCompleteBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _durationMs = $v.durationMs;
      _height = $v.height;
      _parts = $v.parts.toBuilder();
      _uploadId = $v.uploadId;
      _width = $v.width;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadCompleteBody other) {
    _$v = other as _$UploadCompleteBody;
  }

  @override
  void update(void Function(UploadCompleteBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadCompleteBody build() => _build();

  _$UploadCompleteBody _build() {
    _$UploadCompleteBody _$result;
    try {
      _$result = _$v ??
          _$UploadCompleteBody._(
            durationMs: durationMs,
            height: height,
            parts: parts.build(),
            uploadId: BuiltValueNullFieldError.checkNotNull(
                uploadId, r'UploadCompleteBody', 'uploadId'),
            width: width,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'parts';
        parts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UploadCompleteBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
