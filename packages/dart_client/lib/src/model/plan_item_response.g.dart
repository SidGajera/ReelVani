// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_item_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlanItemResponse extends PlanItemResponse {
  @override
  final String code;
  @override
  final String? currency;
  @override
  final int maxMinutesPerVideo;
  @override
  final int? monthlyVideos;
  @override
  final int pricePaisePlaceholder;
  @override
  final bool watermarkFree;

  factory _$PlanItemResponse(
          [void Function(PlanItemResponseBuilder)? updates]) =>
      (PlanItemResponseBuilder()..update(updates))._build();

  _$PlanItemResponse._(
      {required this.code,
      this.currency,
      required this.maxMinutesPerVideo,
      this.monthlyVideos,
      required this.pricePaisePlaceholder,
      required this.watermarkFree})
      : super._();
  @override
  PlanItemResponse rebuild(void Function(PlanItemResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlanItemResponseBuilder toBuilder() =>
      PlanItemResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlanItemResponse &&
        code == other.code &&
        currency == other.currency &&
        maxMinutesPerVideo == other.maxMinutesPerVideo &&
        monthlyVideos == other.monthlyVideos &&
        pricePaisePlaceholder == other.pricePaisePlaceholder &&
        watermarkFree == other.watermarkFree;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, maxMinutesPerVideo.hashCode);
    _$hash = $jc(_$hash, monthlyVideos.hashCode);
    _$hash = $jc(_$hash, pricePaisePlaceholder.hashCode);
    _$hash = $jc(_$hash, watermarkFree.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlanItemResponse')
          ..add('code', code)
          ..add('currency', currency)
          ..add('maxMinutesPerVideo', maxMinutesPerVideo)
          ..add('monthlyVideos', monthlyVideos)
          ..add('pricePaisePlaceholder', pricePaisePlaceholder)
          ..add('watermarkFree', watermarkFree))
        .toString();
  }
}

class PlanItemResponseBuilder
    implements Builder<PlanItemResponse, PlanItemResponseBuilder> {
  _$PlanItemResponse? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  int? _maxMinutesPerVideo;
  int? get maxMinutesPerVideo => _$this._maxMinutesPerVideo;
  set maxMinutesPerVideo(int? maxMinutesPerVideo) =>
      _$this._maxMinutesPerVideo = maxMinutesPerVideo;

  int? _monthlyVideos;
  int? get monthlyVideos => _$this._monthlyVideos;
  set monthlyVideos(int? monthlyVideos) =>
      _$this._monthlyVideos = monthlyVideos;

  int? _pricePaisePlaceholder;
  int? get pricePaisePlaceholder => _$this._pricePaisePlaceholder;
  set pricePaisePlaceholder(int? pricePaisePlaceholder) =>
      _$this._pricePaisePlaceholder = pricePaisePlaceholder;

  bool? _watermarkFree;
  bool? get watermarkFree => _$this._watermarkFree;
  set watermarkFree(bool? watermarkFree) =>
      _$this._watermarkFree = watermarkFree;

  PlanItemResponseBuilder() {
    PlanItemResponse._defaults(this);
  }

  PlanItemResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _currency = $v.currency;
      _maxMinutesPerVideo = $v.maxMinutesPerVideo;
      _monthlyVideos = $v.monthlyVideos;
      _pricePaisePlaceholder = $v.pricePaisePlaceholder;
      _watermarkFree = $v.watermarkFree;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlanItemResponse other) {
    _$v = other as _$PlanItemResponse;
  }

  @override
  void update(void Function(PlanItemResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlanItemResponse build() => _build();

  _$PlanItemResponse _build() {
    final _$result = _$v ??
        _$PlanItemResponse._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'PlanItemResponse', 'code'),
          currency: currency,
          maxMinutesPerVideo: BuiltValueNullFieldError.checkNotNull(
              maxMinutesPerVideo, r'PlanItemResponse', 'maxMinutesPerVideo'),
          monthlyVideos: monthlyVideos,
          pricePaisePlaceholder: BuiltValueNullFieldError.checkNotNull(
              pricePaisePlaceholder,
              r'PlanItemResponse',
              'pricePaisePlaceholder'),
          watermarkFree: BuiltValueNullFieldError.checkNotNull(
              watermarkFree, r'PlanItemResponse', 'watermarkFree'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
