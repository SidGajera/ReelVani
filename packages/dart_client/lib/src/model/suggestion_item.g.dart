// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggestion_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SuggestionItemKindEnum _$suggestionItemKindEnum_deadAir =
    const SuggestionItemKindEnum._('deadAir');
const SuggestionItemKindEnum _$suggestionItemKindEnum_jumpCut =
    const SuggestionItemKindEnum._('jumpCut');
const SuggestionItemKindEnum _$suggestionItemKindEnum_punchIn =
    const SuggestionItemKindEnum._('punchIn');
const SuggestionItemKindEnum _$suggestionItemKindEnum_hookFix =
    const SuggestionItemKindEnum._('hookFix');
const SuggestionItemKindEnum _$suggestionItemKindEnum_typedInstruction =
    const SuggestionItemKindEnum._('typedInstruction');

SuggestionItemKindEnum _$suggestionItemKindEnumValueOf(String name) {
  switch (name) {
    case 'deadAir':
      return _$suggestionItemKindEnum_deadAir;
    case 'jumpCut':
      return _$suggestionItemKindEnum_jumpCut;
    case 'punchIn':
      return _$suggestionItemKindEnum_punchIn;
    case 'hookFix':
      return _$suggestionItemKindEnum_hookFix;
    case 'typedInstruction':
      return _$suggestionItemKindEnum_typedInstruction;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SuggestionItemKindEnum> _$suggestionItemKindEnumValues =
    BuiltSet<SuggestionItemKindEnum>(const <SuggestionItemKindEnum>[
  _$suggestionItemKindEnum_deadAir,
  _$suggestionItemKindEnum_jumpCut,
  _$suggestionItemKindEnum_punchIn,
  _$suggestionItemKindEnum_hookFix,
  _$suggestionItemKindEnum_typedInstruction,
]);

Serializer<SuggestionItemKindEnum> _$suggestionItemKindEnumSerializer =
    _$SuggestionItemKindEnumSerializer();

class _$SuggestionItemKindEnumSerializer
    implements PrimitiveSerializer<SuggestionItemKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'deadAir': 'dead_air',
    'jumpCut': 'jump_cut',
    'punchIn': 'punch_in',
    'hookFix': 'hook_fix',
    'typedInstruction': 'typed_instruction',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'dead_air': 'deadAir',
    'jump_cut': 'jumpCut',
    'punch_in': 'punchIn',
    'hook_fix': 'hookFix',
    'typed_instruction': 'typedInstruction',
  };

  @override
  final Iterable<Type> types = const <Type>[SuggestionItemKindEnum];
  @override
  final String wireName = 'SuggestionItemKindEnum';

  @override
  Object serialize(Serializers serializers, SuggestionItemKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SuggestionItemKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SuggestionItemKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SuggestionItem extends SuggestionItem {
  @override
  final bool? applied;
  @override
  final String description;
  @override
  final String id;
  @override
  final SuggestionItemKindEnum kind;
  @override
  final BuiltMap<String, JsonObject?>? payload;
  @override
  final int? score;
  @override
  final String title;

  factory _$SuggestionItem([void Function(SuggestionItemBuilder)? updates]) =>
      (SuggestionItemBuilder()..update(updates))._build();

  _$SuggestionItem._(
      {this.applied,
      required this.description,
      required this.id,
      required this.kind,
      this.payload,
      this.score,
      required this.title})
      : super._();
  @override
  SuggestionItem rebuild(void Function(SuggestionItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SuggestionItemBuilder toBuilder() => SuggestionItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SuggestionItem &&
        applied == other.applied &&
        description == other.description &&
        id == other.id &&
        kind == other.kind &&
        payload == other.payload &&
        score == other.score &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, applied.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, payload.hashCode);
    _$hash = $jc(_$hash, score.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SuggestionItem')
          ..add('applied', applied)
          ..add('description', description)
          ..add('id', id)
          ..add('kind', kind)
          ..add('payload', payload)
          ..add('score', score)
          ..add('title', title))
        .toString();
  }
}

class SuggestionItemBuilder
    implements Builder<SuggestionItem, SuggestionItemBuilder> {
  _$SuggestionItem? _$v;

  bool? _applied;
  bool? get applied => _$this._applied;
  set applied(bool? applied) => _$this._applied = applied;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  SuggestionItemKindEnum? _kind;
  SuggestionItemKindEnum? get kind => _$this._kind;
  set kind(SuggestionItemKindEnum? kind) => _$this._kind = kind;

  MapBuilder<String, JsonObject?>? _payload;
  MapBuilder<String, JsonObject?> get payload =>
      _$this._payload ??= MapBuilder<String, JsonObject?>();
  set payload(MapBuilder<String, JsonObject?>? payload) =>
      _$this._payload = payload;

  int? _score;
  int? get score => _$this._score;
  set score(int? score) => _$this._score = score;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  SuggestionItemBuilder() {
    SuggestionItem._defaults(this);
  }

  SuggestionItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _applied = $v.applied;
      _description = $v.description;
      _id = $v.id;
      _kind = $v.kind;
      _payload = $v.payload?.toBuilder();
      _score = $v.score;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SuggestionItem other) {
    _$v = other as _$SuggestionItem;
  }

  @override
  void update(void Function(SuggestionItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SuggestionItem build() => _build();

  _$SuggestionItem _build() {
    _$SuggestionItem _$result;
    try {
      _$result = _$v ??
          _$SuggestionItem._(
            applied: applied,
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'SuggestionItem', 'description'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'SuggestionItem', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'SuggestionItem', 'kind'),
            payload: _payload?.build(),
            score: score,
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'SuggestionItem', 'title'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'payload';
        _payload?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SuggestionItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
