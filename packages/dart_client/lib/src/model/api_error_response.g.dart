// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_error_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ApiErrorResponse extends ApiErrorResponse {
  @override
  final ErrorCode code;
  @override
  final BuiltList<FieldError>? fieldErrors;
  @override
  final String message;
  @override
  final String requestId;

  factory _$ApiErrorResponse(
          [void Function(ApiErrorResponseBuilder)? updates]) =>
      (ApiErrorResponseBuilder()..update(updates))._build();

  _$ApiErrorResponse._(
      {required this.code,
      this.fieldErrors,
      required this.message,
      required this.requestId})
      : super._();
  @override
  ApiErrorResponse rebuild(void Function(ApiErrorResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ApiErrorResponseBuilder toBuilder() =>
      ApiErrorResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ApiErrorResponse &&
        code == other.code &&
        fieldErrors == other.fieldErrors &&
        message == other.message &&
        requestId == other.requestId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, fieldErrors.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, requestId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ApiErrorResponse')
          ..add('code', code)
          ..add('fieldErrors', fieldErrors)
          ..add('message', message)
          ..add('requestId', requestId))
        .toString();
  }
}

class ApiErrorResponseBuilder
    implements Builder<ApiErrorResponse, ApiErrorResponseBuilder> {
  _$ApiErrorResponse? _$v;

  ErrorCode? _code;
  ErrorCode? get code => _$this._code;
  set code(ErrorCode? code) => _$this._code = code;

  ListBuilder<FieldError>? _fieldErrors;
  ListBuilder<FieldError> get fieldErrors =>
      _$this._fieldErrors ??= ListBuilder<FieldError>();
  set fieldErrors(ListBuilder<FieldError>? fieldErrors) =>
      _$this._fieldErrors = fieldErrors;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _requestId;
  String? get requestId => _$this._requestId;
  set requestId(String? requestId) => _$this._requestId = requestId;

  ApiErrorResponseBuilder() {
    ApiErrorResponse._defaults(this);
  }

  ApiErrorResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _fieldErrors = $v.fieldErrors?.toBuilder();
      _message = $v.message;
      _requestId = $v.requestId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ApiErrorResponse other) {
    _$v = other as _$ApiErrorResponse;
  }

  @override
  void update(void Function(ApiErrorResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ApiErrorResponse build() => _build();

  _$ApiErrorResponse _build() {
    _$ApiErrorResponse _$result;
    try {
      _$result = _$v ??
          _$ApiErrorResponse._(
            code: BuiltValueNullFieldError.checkNotNull(
                code, r'ApiErrorResponse', 'code'),
            fieldErrors: _fieldErrors?.build(),
            message: BuiltValueNullFieldError.checkNotNull(
                message, r'ApiErrorResponse', 'message'),
            requestId: BuiltValueNullFieldError.checkNotNull(
                requestId, r'ApiErrorResponse', 'requestId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'fieldErrors';
        _fieldErrors?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ApiErrorResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
