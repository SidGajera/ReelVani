// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'policy_check_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PolicyCheckResponseResultEnum _$policyCheckResponseResultEnum_clear =
    const PolicyCheckResponseResultEnum._('clear');
const PolicyCheckResponseResultEnum _$policyCheckResponseResultEnum_warn =
    const PolicyCheckResponseResultEnum._('warn');
const PolicyCheckResponseResultEnum _$policyCheckResponseResultEnum_block =
    const PolicyCheckResponseResultEnum._('block');

PolicyCheckResponseResultEnum _$policyCheckResponseResultEnumValueOf(
    String name) {
  switch (name) {
    case 'clear':
      return _$policyCheckResponseResultEnum_clear;
    case 'warn':
      return _$policyCheckResponseResultEnum_warn;
    case 'block':
      return _$policyCheckResponseResultEnum_block;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PolicyCheckResponseResultEnum>
    _$policyCheckResponseResultEnumValues = BuiltSet<
        PolicyCheckResponseResultEnum>(const <PolicyCheckResponseResultEnum>[
  _$policyCheckResponseResultEnum_clear,
  _$policyCheckResponseResultEnum_warn,
  _$policyCheckResponseResultEnum_block,
]);

Serializer<PolicyCheckResponseResultEnum>
    _$policyCheckResponseResultEnumSerializer =
    _$PolicyCheckResponseResultEnumSerializer();

class _$PolicyCheckResponseResultEnumSerializer
    implements PrimitiveSerializer<PolicyCheckResponseResultEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'clear': 'clear',
    'warn': 'warn',
    'block': 'block',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'clear': 'clear',
    'warn': 'warn',
    'block': 'block',
  };

  @override
  final Iterable<Type> types = const <Type>[PolicyCheckResponseResultEnum];
  @override
  final String wireName = 'PolicyCheckResponseResultEnum';

  @override
  Object serialize(
          Serializers serializers, PolicyCheckResponseResultEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PolicyCheckResponseResultEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PolicyCheckResponseResultEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PolicyCheckResponse extends PolicyCheckResponse {
  @override
  final bool blocksExport;
  @override
  final DateTime checkedAt;
  @override
  final BuiltList<PolicyFindingResponse> findings;
  @override
  final String id;
  @override
  final String projectId;
  @override
  final String? reassurance;
  @override
  final PolicyCheckResponseResultEnum result;

  factory _$PolicyCheckResponse(
          [void Function(PolicyCheckResponseBuilder)? updates]) =>
      (PolicyCheckResponseBuilder()..update(updates))._build();

  _$PolicyCheckResponse._(
      {required this.blocksExport,
      required this.checkedAt,
      required this.findings,
      required this.id,
      required this.projectId,
      this.reassurance,
      required this.result})
      : super._();
  @override
  PolicyCheckResponse rebuild(
          void Function(PolicyCheckResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PolicyCheckResponseBuilder toBuilder() =>
      PolicyCheckResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PolicyCheckResponse &&
        blocksExport == other.blocksExport &&
        checkedAt == other.checkedAt &&
        findings == other.findings &&
        id == other.id &&
        projectId == other.projectId &&
        reassurance == other.reassurance &&
        result == other.result;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, blocksExport.hashCode);
    _$hash = $jc(_$hash, checkedAt.hashCode);
    _$hash = $jc(_$hash, findings.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, reassurance.hashCode);
    _$hash = $jc(_$hash, result.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PolicyCheckResponse')
          ..add('blocksExport', blocksExport)
          ..add('checkedAt', checkedAt)
          ..add('findings', findings)
          ..add('id', id)
          ..add('projectId', projectId)
          ..add('reassurance', reassurance)
          ..add('result', result))
        .toString();
  }
}

class PolicyCheckResponseBuilder
    implements Builder<PolicyCheckResponse, PolicyCheckResponseBuilder> {
  _$PolicyCheckResponse? _$v;

  bool? _blocksExport;
  bool? get blocksExport => _$this._blocksExport;
  set blocksExport(bool? blocksExport) => _$this._blocksExport = blocksExport;

  DateTime? _checkedAt;
  DateTime? get checkedAt => _$this._checkedAt;
  set checkedAt(DateTime? checkedAt) => _$this._checkedAt = checkedAt;

  ListBuilder<PolicyFindingResponse>? _findings;
  ListBuilder<PolicyFindingResponse> get findings =>
      _$this._findings ??= ListBuilder<PolicyFindingResponse>();
  set findings(ListBuilder<PolicyFindingResponse>? findings) =>
      _$this._findings = findings;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  String? _reassurance;
  String? get reassurance => _$this._reassurance;
  set reassurance(String? reassurance) => _$this._reassurance = reassurance;

  PolicyCheckResponseResultEnum? _result;
  PolicyCheckResponseResultEnum? get result => _$this._result;
  set result(PolicyCheckResponseResultEnum? result) => _$this._result = result;

  PolicyCheckResponseBuilder() {
    PolicyCheckResponse._defaults(this);
  }

  PolicyCheckResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _blocksExport = $v.blocksExport;
      _checkedAt = $v.checkedAt;
      _findings = $v.findings.toBuilder();
      _id = $v.id;
      _projectId = $v.projectId;
      _reassurance = $v.reassurance;
      _result = $v.result;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PolicyCheckResponse other) {
    _$v = other as _$PolicyCheckResponse;
  }

  @override
  void update(void Function(PolicyCheckResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PolicyCheckResponse build() => _build();

  _$PolicyCheckResponse _build() {
    _$PolicyCheckResponse _$result;
    try {
      _$result = _$v ??
          _$PolicyCheckResponse._(
            blocksExport: BuiltValueNullFieldError.checkNotNull(
                blocksExport, r'PolicyCheckResponse', 'blocksExport'),
            checkedAt: BuiltValueNullFieldError.checkNotNull(
                checkedAt, r'PolicyCheckResponse', 'checkedAt'),
            findings: findings.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'PolicyCheckResponse', 'id'),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'PolicyCheckResponse', 'projectId'),
            reassurance: reassurance,
            result: BuiltValueNullFieldError.checkNotNull(
                result, r'PolicyCheckResponse', 'result'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'findings';
        findings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PolicyCheckResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
