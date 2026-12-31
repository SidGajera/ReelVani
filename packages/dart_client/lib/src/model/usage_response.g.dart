// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UsageResponse extends UsageResponse {
  @override
  final bool billingEnabled;
  @override
  final String businessId;
  @override
  final int? limit;
  @override
  final int maxMinutesPerVideo;
  @override
  final String planCode;
  @override
  final DateTime resetsOn;
  @override
  final int used;
  @override
  final bool watermarkFree;

  factory _$UsageResponse([void Function(UsageResponseBuilder)? updates]) =>
      (UsageResponseBuilder()..update(updates))._build();

  _$UsageResponse._(
      {required this.billingEnabled,
      required this.businessId,
      this.limit,
      required this.maxMinutesPerVideo,
      required this.planCode,
      required this.resetsOn,
      required this.used,
      required this.watermarkFree})
      : super._();
  @override
  UsageResponse rebuild(void Function(UsageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UsageResponseBuilder toBuilder() => UsageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UsageResponse &&
        billingEnabled == other.billingEnabled &&
        businessId == other.businessId &&
        limit == other.limit &&
        maxMinutesPerVideo == other.maxMinutesPerVideo &&
        planCode == other.planCode &&
        resetsOn == other.resetsOn &&
        used == other.used &&
        watermarkFree == other.watermarkFree;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, billingEnabled.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, limit.hashCode);
    _$hash = $jc(_$hash, maxMinutesPerVideo.hashCode);
    _$hash = $jc(_$hash, planCode.hashCode);
    _$hash = $jc(_$hash, resetsOn.hashCode);
    _$hash = $jc(_$hash, used.hashCode);
    _$hash = $jc(_$hash, watermarkFree.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UsageResponse')
          ..add('billingEnabled', billingEnabled)
          ..add('businessId', businessId)
          ..add('limit', limit)
          ..add('maxMinutesPerVideo', maxMinutesPerVideo)
          ..add('planCode', planCode)
          ..add('resetsOn', resetsOn)
          ..add('used', used)
          ..add('watermarkFree', watermarkFree))
        .toString();
  }
}

class UsageResponseBuilder
    implements Builder<UsageResponse, UsageResponseBuilder> {
  _$UsageResponse? _$v;

  bool? _billingEnabled;
  bool? get billingEnabled => _$this._billingEnabled;
  set billingEnabled(bool? billingEnabled) =>
      _$this._billingEnabled = billingEnabled;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  int? _limit;
  int? get limit => _$this._limit;
  set limit(int? limit) => _$this._limit = limit;

  int? _maxMinutesPerVideo;
  int? get maxMinutesPerVideo => _$this._maxMinutesPerVideo;
  set maxMinutesPerVideo(int? maxMinutesPerVideo) =>
      _$this._maxMinutesPerVideo = maxMinutesPerVideo;

  String? _planCode;
  String? get planCode => _$this._planCode;
  set planCode(String? planCode) => _$this._planCode = planCode;

  DateTime? _resetsOn;
  DateTime? get resetsOn => _$this._resetsOn;
  set resetsOn(DateTime? resetsOn) => _$this._resetsOn = resetsOn;

  int? _used;
  int? get used => _$this._used;
  set used(int? used) => _$this._used = used;

  bool? _watermarkFree;
  bool? get watermarkFree => _$this._watermarkFree;
  set watermarkFree(bool? watermarkFree) =>
      _$this._watermarkFree = watermarkFree;

  UsageResponseBuilder() {
    UsageResponse._defaults(this);
  }

  UsageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _billingEnabled = $v.billingEnabled;
      _businessId = $v.businessId;
      _limit = $v.limit;
      _maxMinutesPerVideo = $v.maxMinutesPerVideo;
      _planCode = $v.planCode;
      _resetsOn = $v.resetsOn;
      _used = $v.used;
      _watermarkFree = $v.watermarkFree;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UsageResponse other) {
    _$v = other as _$UsageResponse;
  }

  @override
  void update(void Function(UsageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UsageResponse build() => _build();

  _$UsageResponse _build() {
    final _$result = _$v ??
        _$UsageResponse._(
          billingEnabled: BuiltValueNullFieldError.checkNotNull(
              billingEnabled, r'UsageResponse', 'billingEnabled'),
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'UsageResponse', 'businessId'),
          limit: limit,
          maxMinutesPerVideo: BuiltValueNullFieldError.checkNotNull(
              maxMinutesPerVideo, r'UsageResponse', 'maxMinutesPerVideo'),
          planCode: BuiltValueNullFieldError.checkNotNull(
              planCode, r'UsageResponse', 'planCode'),
          resetsOn: BuiltValueNullFieldError.checkNotNull(
              resetsOn, r'UsageResponse', 'resetsOn'),
          used: BuiltValueNullFieldError.checkNotNull(
              used, r'UsageResponse', 'used'),
          watermarkFree: BuiltValueNullFieldError.checkNotNull(
              watermarkFree, r'UsageResponse', 'watermarkFree'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
