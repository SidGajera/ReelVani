// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GenerateRequestBody extends GenerateRequestBody {
  @override
  final String idempotencyKey;
  @override
  final GenerateOptions? options;

  factory _$GenerateRequestBody(
          [void Function(GenerateRequestBodyBuilder)? updates]) =>
      (GenerateRequestBodyBuilder()..update(updates))._build();

  _$GenerateRequestBody._({required this.idempotencyKey, this.options})
      : super._();
  @override
  GenerateRequestBody rebuild(
          void Function(GenerateRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GenerateRequestBodyBuilder toBuilder() =>
      GenerateRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GenerateRequestBody &&
        idempotencyKey == other.idempotencyKey &&
        options == other.options;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, options.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GenerateRequestBody')
          ..add('idempotencyKey', idempotencyKey)
          ..add('options', options))
        .toString();
  }
}

class GenerateRequestBodyBuilder
    implements Builder<GenerateRequestBody, GenerateRequestBodyBuilder> {
  _$GenerateRequestBody? _$v;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  GenerateOptionsBuilder? _options;
  GenerateOptionsBuilder get options =>
      _$this._options ??= GenerateOptionsBuilder();
  set options(GenerateOptionsBuilder? options) => _$this._options = options;

  GenerateRequestBodyBuilder() {
    GenerateRequestBody._defaults(this);
  }

  GenerateRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idempotencyKey = $v.idempotencyKey;
      _options = $v.options?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GenerateRequestBody other) {
    _$v = other as _$GenerateRequestBody;
  }

  @override
  void update(void Function(GenerateRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GenerateRequestBody build() => _build();

  _$GenerateRequestBody _build() {
    _$GenerateRequestBody _$result;
    try {
      _$result = _$v ??
          _$GenerateRequestBody._(
            idempotencyKey: BuiltValueNullFieldError.checkNotNull(
                idempotencyKey, r'GenerateRequestBody', 'idempotencyKey'),
            options: _options?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'options';
        _options?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GenerateRequestBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
