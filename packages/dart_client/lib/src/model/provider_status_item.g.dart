// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_status_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProviderStatusItemProviderEnum _$providerStatusItemProviderEnum_openai =
    const ProviderStatusItemProviderEnum._('openai');
const ProviderStatusItemProviderEnum _$providerStatusItemProviderEnum_gemini =
    const ProviderStatusItemProviderEnum._('gemini');
const ProviderStatusItemProviderEnum _$providerStatusItemProviderEnum_claude =
    const ProviderStatusItemProviderEnum._('claude');

ProviderStatusItemProviderEnum _$providerStatusItemProviderEnumValueOf(
    String name) {
  switch (name) {
    case 'openai':
      return _$providerStatusItemProviderEnum_openai;
    case 'gemini':
      return _$providerStatusItemProviderEnum_gemini;
    case 'claude':
      return _$providerStatusItemProviderEnum_claude;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProviderStatusItemProviderEnum>
    _$providerStatusItemProviderEnumValues = BuiltSet<
        ProviderStatusItemProviderEnum>(const <ProviderStatusItemProviderEnum>[
  _$providerStatusItemProviderEnum_openai,
  _$providerStatusItemProviderEnum_gemini,
  _$providerStatusItemProviderEnum_claude,
]);

Serializer<ProviderStatusItemProviderEnum>
    _$providerStatusItemProviderEnumSerializer =
    _$ProviderStatusItemProviderEnumSerializer();

class _$ProviderStatusItemProviderEnumSerializer
    implements PrimitiveSerializer<ProviderStatusItemProviderEnum> {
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
  final Iterable<Type> types = const <Type>[ProviderStatusItemProviderEnum];
  @override
  final String wireName = 'ProviderStatusItemProviderEnum';

  @override
  Object serialize(
          Serializers serializers, ProviderStatusItemProviderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProviderStatusItemProviderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProviderStatusItemProviderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProviderStatusItem extends ProviderStatusItem {
  @override
  final bool enabled;
  @override
  final String? keyLast4;
  @override
  final bool keySet;
  @override
  final ProviderStatusItemProviderEnum provider;

  factory _$ProviderStatusItem(
          [void Function(ProviderStatusItemBuilder)? updates]) =>
      (ProviderStatusItemBuilder()..update(updates))._build();

  _$ProviderStatusItem._(
      {required this.enabled,
      this.keyLast4,
      required this.keySet,
      required this.provider})
      : super._();
  @override
  ProviderStatusItem rebuild(
          void Function(ProviderStatusItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderStatusItemBuilder toBuilder() =>
      ProviderStatusItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderStatusItem &&
        enabled == other.enabled &&
        keyLast4 == other.keyLast4 &&
        keySet == other.keySet &&
        provider == other.provider;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, keyLast4.hashCode);
    _$hash = $jc(_$hash, keySet.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProviderStatusItem')
          ..add('enabled', enabled)
          ..add('keyLast4', keyLast4)
          ..add('keySet', keySet)
          ..add('provider', provider))
        .toString();
  }
}

class ProviderStatusItemBuilder
    implements Builder<ProviderStatusItem, ProviderStatusItemBuilder> {
  _$ProviderStatusItem? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  String? _keyLast4;
  String? get keyLast4 => _$this._keyLast4;
  set keyLast4(String? keyLast4) => _$this._keyLast4 = keyLast4;

  bool? _keySet;
  bool? get keySet => _$this._keySet;
  set keySet(bool? keySet) => _$this._keySet = keySet;

  ProviderStatusItemProviderEnum? _provider;
  ProviderStatusItemProviderEnum? get provider => _$this._provider;
  set provider(ProviderStatusItemProviderEnum? provider) =>
      _$this._provider = provider;

  ProviderStatusItemBuilder() {
    ProviderStatusItem._defaults(this);
  }

  ProviderStatusItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _keyLast4 = $v.keyLast4;
      _keySet = $v.keySet;
      _provider = $v.provider;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderStatusItem other) {
    _$v = other as _$ProviderStatusItem;
  }

  @override
  void update(void Function(ProviderStatusItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderStatusItem build() => _build();

  _$ProviderStatusItem _build() {
    final _$result = _$v ??
        _$ProviderStatusItem._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'ProviderStatusItem', 'enabled'),
          keyLast4: keyLast4,
          keySet: BuiltValueNullFieldError.checkNotNull(
              keySet, r'ProviderStatusItem', 'keySet'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'ProviderStatusItem', 'provider'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
