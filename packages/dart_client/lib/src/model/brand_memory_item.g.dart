// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_memory_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BrandMemoryItemSource_Enum _$brandMemoryItemSourceEnum_user =
    const BrandMemoryItemSource_Enum._('user');
const BrandMemoryItemSource_Enum _$brandMemoryItemSourceEnum_lastApprovedEdit =
    const BrandMemoryItemSource_Enum._('lastApprovedEdit');

BrandMemoryItemSource_Enum _$brandMemoryItemSourceEnumValueOf(String name) {
  switch (name) {
    case 'user':
      return _$brandMemoryItemSourceEnum_user;
    case 'lastApprovedEdit':
      return _$brandMemoryItemSourceEnum_lastApprovedEdit;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BrandMemoryItemSource_Enum> _$brandMemoryItemSourceEnumValues =
    BuiltSet<BrandMemoryItemSource_Enum>(const <BrandMemoryItemSource_Enum>[
  _$brandMemoryItemSourceEnum_user,
  _$brandMemoryItemSourceEnum_lastApprovedEdit,
]);

Serializer<BrandMemoryItemSource_Enum> _$brandMemoryItemSourceEnumSerializer =
    _$BrandMemoryItemSource_EnumSerializer();

class _$BrandMemoryItemSource_EnumSerializer
    implements PrimitiveSerializer<BrandMemoryItemSource_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'user': 'user',
    'lastApprovedEdit': 'last_approved_edit',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'user': 'user',
    'last_approved_edit': 'lastApprovedEdit',
  };

  @override
  final Iterable<Type> types = const <Type>[BrandMemoryItemSource_Enum];
  @override
  final String wireName = 'BrandMemoryItemSource_Enum';

  @override
  Object serialize(Serializers serializers, BrandMemoryItemSource_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BrandMemoryItemSource_Enum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BrandMemoryItemSource_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BrandMemoryItem extends BrandMemoryItem {
  @override
  final String key;
  @override
  final bool? locked;
  @override
  final BrandMemoryItemSource_Enum? source_;
  @override
  final BuiltMap<String, JsonObject?> valueJson;

  factory _$BrandMemoryItem([void Function(BrandMemoryItemBuilder)? updates]) =>
      (BrandMemoryItemBuilder()..update(updates))._build();

  _$BrandMemoryItem._(
      {required this.key, this.locked, this.source_, required this.valueJson})
      : super._();
  @override
  BrandMemoryItem rebuild(void Function(BrandMemoryItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BrandMemoryItemBuilder toBuilder() => BrandMemoryItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BrandMemoryItem &&
        key == other.key &&
        locked == other.locked &&
        source_ == other.source_ &&
        valueJson == other.valueJson;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, key.hashCode);
    _$hash = $jc(_$hash, locked.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, valueJson.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BrandMemoryItem')
          ..add('key', key)
          ..add('locked', locked)
          ..add('source_', source_)
          ..add('valueJson', valueJson))
        .toString();
  }
}

class BrandMemoryItemBuilder
    implements Builder<BrandMemoryItem, BrandMemoryItemBuilder> {
  _$BrandMemoryItem? _$v;

  String? _key;
  String? get key => _$this._key;
  set key(String? key) => _$this._key = key;

  bool? _locked;
  bool? get locked => _$this._locked;
  set locked(bool? locked) => _$this._locked = locked;

  BrandMemoryItemSource_Enum? _source_;
  BrandMemoryItemSource_Enum? get source_ => _$this._source_;
  set source_(BrandMemoryItemSource_Enum? source_) => _$this._source_ = source_;

  MapBuilder<String, JsonObject?>? _valueJson;
  MapBuilder<String, JsonObject?> get valueJson =>
      _$this._valueJson ??= MapBuilder<String, JsonObject?>();
  set valueJson(MapBuilder<String, JsonObject?>? valueJson) =>
      _$this._valueJson = valueJson;

  BrandMemoryItemBuilder() {
    BrandMemoryItem._defaults(this);
  }

  BrandMemoryItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _key = $v.key;
      _locked = $v.locked;
      _source_ = $v.source_;
      _valueJson = $v.valueJson.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BrandMemoryItem other) {
    _$v = other as _$BrandMemoryItem;
  }

  @override
  void update(void Function(BrandMemoryItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BrandMemoryItem build() => _build();

  _$BrandMemoryItem _build() {
    _$BrandMemoryItem _$result;
    try {
      _$result = _$v ??
          _$BrandMemoryItem._(
            key: BuiltValueNullFieldError.checkNotNull(
                key, r'BrandMemoryItem', 'key'),
            locked: locked,
            source_: source_,
            valueJson: valueJson.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'valueJson';
        valueJson.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BrandMemoryItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
