// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'typed_instruction_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TypedInstructionBody extends TypedInstructionBody {
  @override
  final String instruction;

  factory _$TypedInstructionBody(
          [void Function(TypedInstructionBodyBuilder)? updates]) =>
      (TypedInstructionBodyBuilder()..update(updates))._build();

  _$TypedInstructionBody._({required this.instruction}) : super._();
  @override
  TypedInstructionBody rebuild(
          void Function(TypedInstructionBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TypedInstructionBodyBuilder toBuilder() =>
      TypedInstructionBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TypedInstructionBody && instruction == other.instruction;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, instruction.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TypedInstructionBody')
          ..add('instruction', instruction))
        .toString();
  }
}

class TypedInstructionBodyBuilder
    implements Builder<TypedInstructionBody, TypedInstructionBodyBuilder> {
  _$TypedInstructionBody? _$v;

  String? _instruction;
  String? get instruction => _$this._instruction;
  set instruction(String? instruction) => _$this._instruction = instruction;

  TypedInstructionBodyBuilder() {
    TypedInstructionBody._defaults(this);
  }

  TypedInstructionBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _instruction = $v.instruction;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TypedInstructionBody other) {
    _$v = other as _$TypedInstructionBody;
  }

  @override
  void update(void Function(TypedInstructionBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TypedInstructionBody build() => _build();

  _$TypedInstructionBody _build() {
    final _$result = _$v ??
        _$TypedInstructionBody._(
          instruction: BuiltValueNullFieldError.checkNotNull(
              instruction, r'TypedInstructionBody', 'instruction'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
