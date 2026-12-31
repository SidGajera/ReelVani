// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_test_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProviderTestResponseProviderEnum
    _$providerTestResponseProviderEnum_openai =
    const ProviderTestResponseProviderEnum._('openai');
const ProviderTestResponseProviderEnum
    _$providerTestResponseProviderEnum_gemini =
    const ProviderTestResponseProviderEnum._('gemini');
const ProviderTestResponseProviderEnum
    _$providerTestResponseProviderEnum_claude =
    const ProviderTestResponseProviderEnum._('claude');

ProviderTestResponseProviderEnum _$providerTestResponseProviderEnumValueOf(
    String name) {
  switch (name) {
    case 'openai':
      return _$providerTestResponseProviderEnum_openai;
    case 'gemini':
      return _$providerTestResponseProviderEnum_gemini;
    case 'claude':
      return _$providerTestResponseProviderEnum_claude;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProviderTestResponseProviderEnum>
    _$providerTestResponseProviderEnumValues = BuiltSet<
        ProviderTestResponseProviderEnum>(const <ProviderTestResponseProviderEnum>[
  _$providerTestResponseProviderEnum_openai,
  _$providerTestResponseProviderEnum_gemini,
  _$providerTestResponseProviderEnum_claude,
]);

Serializer<ProviderTestResponseProviderEnum>
    _$providerTestResponseProviderEnumSerializer =
    _$ProviderTestResponseProviderEnumSerializer();

class _$ProviderTestResponseProviderEnumSerializer
    implements PrimitiveSerializer<ProviderTestResponseProviderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'openai': 'openai',
    'gemini': 'gemini',
    'claude': 'claude',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'openai': 'openai',
    'gemini': 'gemini',
    'claude': 'claude',
  };

  @override
  final Iterable<Type> types = const <Type>[ProviderTestResponseProviderEnum];
  @override
  final String wireName = 'ProviderTestResponseProviderEnum';

  @override
  Object serialize(
          Serializers serializers, ProviderTestResponseProviderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProviderTestResponseProviderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProviderTestResponseProviderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProviderTestResponse extends ProviderTestResponse {
  @override
  final String detail;
  @override
  final bool ok;
  @override
  final ProviderTestResponseProviderEnum provider;

  factory _$ProviderTestResponse(
          [void Function(ProviderTestResponseBuilder)? updates]) =>
      (ProviderTestResponseBuilder()..update(updates))._build();

  _$ProviderTestResponse._(
      {required this.detail, required this.ok, required this.provider})
      : super._();
  @override
  ProviderTestResponse rebuild(
          void Function(ProviderTestResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderTestResponseBuilder toBuilder() =>
      ProviderTestResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderTestResponse &&
        detail == other.detail &&
        ok == other.ok &&
        provider == other.provider;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, detail.hashCode);
    _$hash = $jc(_$hash, ok.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProviderTestResponse')
          ..add('detail', detail)
          ..add('ok', ok)
          ..add('provider', provider))
        .toString();
  }
}

class ProviderTestResponseBuilder
    implements Builder<ProviderTestResponse, ProviderTestResponseBuilder> {
  _$ProviderTestResponse? _$v;

  String? _detail;
  String? get detail => _$this._detail;
  set detail(String? detail) => _$this._detail = detail;

  bool? _ok;
  bool? get ok => _$this._ok;
  set ok(bool? ok) => _$this._ok = ok;

  ProviderTestResponseProviderEnum? _provider;
  ProviderTestResponseProviderEnum? get provider => _$this._provider;
  set provider(ProviderTestResponseProviderEnum? provider) =>
      _$this._provider = provider;

  ProviderTestResponseBuilder() {
    ProviderTestResponse._defaults(this);
  }

  ProviderTestResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _detail = $v.detail;
      _ok = $v.ok;
      _provider = $v.provider;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderTestResponse other) {
    _$v = other as _$ProviderTestResponse;
  }

  @override
  void update(void Function(ProviderTestResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderTestResponse build() => _build();

  _$ProviderTestResponse _build() {
    final _$result = _$v ??
        _$ProviderTestResponse._(
          detail: BuiltValueNullFieldError.checkNotNull(
              detail, r'ProviderTestResponse', 'detail'),
          ok: BuiltValueNullFieldError.checkNotNull(
              ok, r'ProviderTestResponse', 'ok'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'ProviderTestResponse', 'provider'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
