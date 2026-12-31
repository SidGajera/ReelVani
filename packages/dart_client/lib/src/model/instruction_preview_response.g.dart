// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instruction_preview_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InstructionPreviewResponseRequiresApprovalEnum
    _$instructionPreviewResponseRequiresApprovalEnum_true_ =
    const InstructionPreviewResponseRequiresApprovalEnum._('true_');

InstructionPreviewResponseRequiresApprovalEnum
    _$instructionPreviewResponseRequiresApprovalEnumValueOf(String name) {
  switch (name) {
    case 'true_':
      return _$instructionPreviewResponseRequiresApprovalEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstructionPreviewResponseRequiresApprovalEnum>
    _$instructionPreviewResponseRequiresApprovalEnumValues = BuiltSet<
        InstructionPreviewResponseRequiresApprovalEnum>(const <InstructionPreviewResponseRequiresApprovalEnum>[
  _$instructionPreviewResponseRequiresApprovalEnum_true_,
]);

Serializer<InstructionPreviewResponseRequiresApprovalEnum>
    _$instructionPreviewResponseRequiresApprovalEnumSerializer =
    _$InstructionPreviewResponseRequiresApprovalEnumSerializer();

class _$InstructionPreviewResponseRequiresApprovalEnumSerializer
    implements
        PrimitiveSerializer<InstructionPreviewResponseRequiresApprovalEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[
    InstructionPreviewResponseRequiresApprovalEnum
  ];
  @override
  final String wireName = 'InstructionPreviewResponseRequiresApprovalEnum';

  @override
  Object serialize(Serializers serializers,
          InstructionPreviewResponseRequiresApprovalEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstructionPreviewResponseRequiresApprovalEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstructionPreviewResponseRequiresApprovalEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstructionPreviewResponse extends InstructionPreviewResponse {
  @override
  final bool? degraded;
  @override
  final String? degradedReason;
  @override
  final InstructionPreviewResponseRequiresApprovalEnum? requiresApproval;
  @override
  final SuggestionItem suggestion;

  factory _$InstructionPreviewResponse(
          [void Function(InstructionPreviewResponseBuilder)? updates]) =>
      (InstructionPreviewResponseBuilder()..update(updates))._build();

  _$InstructionPreviewResponse._(
      {this.degraded,
      this.degradedReason,
      this.requiresApproval,
      required this.suggestion})
      : super._();
  @override
  InstructionPreviewResponse rebuild(
          void Function(InstructionPreviewResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstructionPreviewResponseBuilder toBuilder() =>
      InstructionPreviewResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstructionPreviewResponse &&
        degraded == other.degraded &&
        degradedReason == other.degradedReason &&
        requiresApproval == other.requiresApproval &&
        suggestion == other.suggestion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, degraded.hashCode);
    _$hash = $jc(_$hash, degradedReason.hashCode);
    _$hash = $jc(_$hash, requiresApproval.hashCode);
    _$hash = $jc(_$hash, suggestion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstructionPreviewResponse')
          ..add('degraded', degraded)
          ..add('degradedReason', degradedReason)
          ..add('requiresApproval', requiresApproval)
          ..add('suggestion', suggestion))
        .toString();
  }
}

class InstructionPreviewResponseBuilder
    implements
        Builder<InstructionPreviewResponse, InstructionPreviewResponseBuilder> {
  _$InstructionPreviewResponse? _$v;

  bool? _degraded;
  bool? get degraded => _$this._degraded;
  set degraded(bool? degraded) => _$this._degraded = degraded;

  String? _degradedReason;
  String? get degradedReason => _$this._degradedReason;
  set degradedReason(String? degradedReason) =>
      _$this._degradedReason = degradedReason;

  InstructionPreviewResponseRequiresApprovalEnum? _requiresApproval;
  InstructionPreviewResponseRequiresApprovalEnum? get requiresApproval =>
      _$this._requiresApproval;
  set requiresApproval(
          InstructionPreviewResponseRequiresApprovalEnum? requiresApproval) =>
      _$this._requiresApproval = requiresApproval;

  SuggestionItemBuilder? _suggestion;
  SuggestionItemBuilder get suggestion =>
      _$this._suggestion ??= SuggestionItemBuilder();
  set suggestion(SuggestionItemBuilder? suggestion) =>
      _$this._suggestion = suggestion;

  InstructionPreviewResponseBuilder() {
    InstructionPreviewResponse._defaults(this);
  }

  InstructionPreviewResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _degraded = $v.degraded;
      _degradedReason = $v.degradedReason;
      _requiresApproval = $v.requiresApproval;
      _suggestion = $v.suggestion.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstructionPreviewResponse other) {
    _$v = other as _$InstructionPreviewResponse;
  }

  @override
  void update(void Function(InstructionPreviewResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstructionPreviewResponse build() => _build();

  _$InstructionPreviewResponse _build() {
    _$InstructionPreviewResponse _$result;
    try {
      _$result = _$v ??
          _$InstructionPreviewResponse._(
            degraded: degraded,
            degradedReason: degradedReason,
            requiresApproval: requiresApproval,
            suggestion: suggestion.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'suggestion';
        suggestion.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InstructionPreviewResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
