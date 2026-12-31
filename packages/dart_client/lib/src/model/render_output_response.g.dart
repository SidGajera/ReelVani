// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'render_output_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_reelMp4 =
    const RenderOutputResponseKindEnum._('reelMp4');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_squareMp4 =
    const RenderOutputResponseKindEnum._('squareMp4');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_coverJpg =
    const RenderOutputResponseKindEnum._('coverJpg');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_captionsSrt =
    const RenderOutputResponseKindEnum._('captionsSrt');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_audioMp3 =
    const RenderOutputResponseKindEnum._('audioMp3');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_langVariant =
    const RenderOutputResponseKindEnum._('langVariant');
const RenderOutputResponseKindEnum _$renderOutputResponseKindEnum_hookVariant =
    const RenderOutputResponseKindEnum._('hookVariant');

RenderOutputResponseKindEnum _$renderOutputResponseKindEnumValueOf(
    String name) {
  switch (name) {
    case 'reelMp4':
      return _$renderOutputResponseKindEnum_reelMp4;
    case 'squareMp4':
      return _$renderOutputResponseKindEnum_squareMp4;
    case 'coverJpg':
      return _$renderOutputResponseKindEnum_coverJpg;
    case 'captionsSrt':
      return _$renderOutputResponseKindEnum_captionsSrt;
    case 'audioMp3':
      return _$renderOutputResponseKindEnum_audioMp3;
    case 'langVariant':
      return _$renderOutputResponseKindEnum_langVariant;
    case 'hookVariant':
      return _$renderOutputResponseKindEnum_hookVariant;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RenderOutputResponseKindEnum>
    _$renderOutputResponseKindEnumValues =
    BuiltSet<RenderOutputResponseKindEnum>(const <RenderOutputResponseKindEnum>[
  _$renderOutputResponseKindEnum_reelMp4,
  _$renderOutputResponseKindEnum_squareMp4,
  _$renderOutputResponseKindEnum_coverJpg,
  _$renderOutputResponseKindEnum_captionsSrt,
  _$renderOutputResponseKindEnum_audioMp3,
  _$renderOutputResponseKindEnum_langVariant,
  _$renderOutputResponseKindEnum_hookVariant,
]);

const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_queued =
    const RenderOutputResponseStateEnum._('queued');
const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_running =
    const RenderOutputResponseStateEnum._('running');
const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_partial =
    const RenderOutputResponseStateEnum._('partial');
const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_done =
    const RenderOutputResponseStateEnum._('done');
const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_failed =
    const RenderOutputResponseStateEnum._('failed');
const RenderOutputResponseStateEnum _$renderOutputResponseStateEnum_cancelled =
    const RenderOutputResponseStateEnum._('cancelled');

RenderOutputResponseStateEnum _$renderOutputResponseStateEnumValueOf(
    String name) {
  switch (name) {
    case 'queued':
      return _$renderOutputResponseStateEnum_queued;
    case 'running':
      return _$renderOutputResponseStateEnum_running;
    case 'partial':
      return _$renderOutputResponseStateEnum_partial;
    case 'done':
      return _$renderOutputResponseStateEnum_done;
    case 'failed':
      return _$renderOutputResponseStateEnum_failed;
    case 'cancelled':
      return _$renderOutputResponseStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RenderOutputResponseStateEnum>
    _$renderOutputResponseStateEnumValues = BuiltSet<
        RenderOutputResponseStateEnum>(const <RenderOutputResponseStateEnum>[
  _$renderOutputResponseStateEnum_queued,
  _$renderOutputResponseStateEnum_running,
  _$renderOutputResponseStateEnum_partial,
  _$renderOutputResponseStateEnum_done,
  _$renderOutputResponseStateEnum_failed,
  _$renderOutputResponseStateEnum_cancelled,
]);

Serializer<RenderOutputResponseKindEnum>
    _$renderOutputResponseKindEnumSerializer =
    _$RenderOutputResponseKindEnumSerializer();
Serializer<RenderOutputResponseStateEnum>
    _$renderOutputResponseStateEnumSerializer =
    _$RenderOutputResponseStateEnumSerializer();

class _$RenderOutputResponseKindEnumSerializer
    implements PrimitiveSerializer<RenderOutputResponseKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'reelMp4': 'reel_mp4',
    'squareMp4': 'square_mp4',
    'coverJpg': 'cover_jpg',
    'captionsSrt': 'captions_srt',
    'audioMp3': 'audio_mp3',
    'langVariant': 'lang_variant',
    'hookVariant': 'hook_variant',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'reel_mp4': 'reelMp4',
    'square_mp4': 'squareMp4',
    'cover_jpg': 'coverJpg',
    'captions_srt': 'captionsSrt',
    'audio_mp3': 'audioMp3',
    'lang_variant': 'langVariant',
    'hook_variant': 'hookVariant',
  };

  @override
  final Iterable<Type> types = const <Type>[RenderOutputResponseKindEnum];
  @override
  final String wireName = 'RenderOutputResponseKindEnum';

  @override
  Object serialize(Serializers serializers, RenderOutputResponseKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RenderOutputResponseKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RenderOutputResponseKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RenderOutputResponseStateEnumSerializer
    implements PrimitiveSerializer<RenderOutputResponseStateEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
    'running': 'running',
    'partial': 'partial',
    'done': 'done',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
    'running': 'running',
    'partial': 'partial',
    'done': 'done',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };

  @override
  final Iterable<Type> types = const <Type>[RenderOutputResponseStateEnum];
  @override
  final String wireName = 'RenderOutputResponseStateEnum';

  @override
  Object serialize(
          Serializers serializers, RenderOutputResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RenderOutputResponseStateEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RenderOutputResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RenderOutputResponse extends RenderOutputResponse {
  @override
  final String? assetId;
  @override
  final String? errorCode;
  @override
  final String id;
  @override
  final RenderOutputResponseKindEnum kind;
  @override
  final RenderOutputResponseStateEnum state;
  @override
  final String? variant;

  factory _$RenderOutputResponse(
          [void Function(RenderOutputResponseBuilder)? updates]) =>
      (RenderOutputResponseBuilder()..update(updates))._build();

  _$RenderOutputResponse._(
      {this.assetId,
      this.errorCode,
      required this.id,
      required this.kind,
      required this.state,
      this.variant})
      : super._();
  @override
  RenderOutputResponse rebuild(
          void Function(RenderOutputResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RenderOutputResponseBuilder toBuilder() =>
      RenderOutputResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RenderOutputResponse &&
        assetId == other.assetId &&
        errorCode == other.errorCode &&
        id == other.id &&
        kind == other.kind &&
        state == other.state &&
        variant == other.variant;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, errorCode.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, variant.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RenderOutputResponse')
          ..add('assetId', assetId)
          ..add('errorCode', errorCode)
          ..add('id', id)
          ..add('kind', kind)
          ..add('state', state)
          ..add('variant', variant))
        .toString();
  }
}

class RenderOutputResponseBuilder
    implements Builder<RenderOutputResponse, RenderOutputResponseBuilder> {
  _$RenderOutputResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  String? _errorCode;
  String? get errorCode => _$this._errorCode;
  set errorCode(String? errorCode) => _$this._errorCode = errorCode;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  RenderOutputResponseKindEnum? _kind;
  RenderOutputResponseKindEnum? get kind => _$this._kind;
  set kind(RenderOutputResponseKindEnum? kind) => _$this._kind = kind;

  RenderOutputResponseStateEnum? _state;
  RenderOutputResponseStateEnum? get state => _$this._state;
  set state(RenderOutputResponseStateEnum? state) => _$this._state = state;

  String? _variant;
  String? get variant => _$this._variant;
  set variant(String? variant) => _$this._variant = variant;

  RenderOutputResponseBuilder() {
    RenderOutputResponse._defaults(this);
  }

  RenderOutputResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _errorCode = $v.errorCode;
      _id = $v.id;
      _kind = $v.kind;
      _state = $v.state;
      _variant = $v.variant;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RenderOutputResponse other) {
    _$v = other as _$RenderOutputResponse;
  }

  @override
  void update(void Function(RenderOutputResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RenderOutputResponse build() => _build();

  _$RenderOutputResponse _build() {
    final _$result = _$v ??
        _$RenderOutputResponse._(
          assetId: assetId,
          errorCode: errorCode,
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'RenderOutputResponse', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'RenderOutputResponse', 'kind'),
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'RenderOutputResponse', 'state'),
          variant: variant,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
