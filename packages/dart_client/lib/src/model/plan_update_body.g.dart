// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_update_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlanUpdateBody extends PlanUpdateBody {
  @override
  final int maxMinutesPerVideo;
  @override
  final int? monthlyVideos;
  @override
  final String reason;
  @override
  final bool watermarkFree;

  factory _$PlanUpdateBody([void Function(PlanUpdateBodyBuilder)? updates]) =>
      (PlanUpdateBodyBuilder()..update(updates))._build();

  _$PlanUpdateBody._(
      {required this.maxMinutesPerVideo,
      this.monthlyVideos,
      required this.reason,
      required this.watermarkFree})
      : super._();
  @override
  PlanUpdateBody rebuild(void Function(PlanUpdateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlanUpdateBodyBuilder toBuilder() => PlanUpdateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlanUpdateBody &&
        maxMinutesPerVideo == other.maxMinutesPerVideo &&
        monthlyVideos == other.monthlyVideos &&
        reason == other.reason &&
        watermarkFree == other.watermarkFree;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, maxMinutesPerVideo.hashCode);
    _$hash = $jc(_$hash, monthlyVideos.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, watermarkFree.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlanUpdateBody')
          ..add('maxMinutesPerVideo', maxMinutesPerVideo)
          ..add('monthlyVideos', monthlyVideos)
          ..add('reason', reason)
          ..add('watermarkFree', watermarkFree))
        .toString();
  }
}

class PlanUpdateBodyBuilder
    implements Builder<PlanUpdateBody, PlanUpdateBodyBuilder> {
  _$PlanUpdateBody? _$v;

  int? _maxMinutesPerVideo;
  int? get maxMinutesPerVideo => _$this._maxMinutesPerVideo;
  set maxMinutesPerVideo(int? maxMinutesPerVideo) =>
      _$this._maxMinutesPerVideo = maxMinutesPerVideo;

  int? _monthlyVideos;
  int? get monthlyVideos => _$this._monthlyVideos;
  set monthlyVideos(int? monthlyVideos) =>
      _$this._monthlyVideos = monthlyVideos;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  bool? _watermarkFree;
  bool? get watermarkFree => _$this._watermarkFree;
  set watermarkFree(bool? watermarkFree) =>
      _$this._watermarkFree = watermarkFree;

  PlanUpdateBodyBuilder() {
    PlanUpdateBody._defaults(this);
  }

  PlanUpdateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _maxMinutesPerVideo = $v.maxMinutesPerVideo;
      _monthlyVideos = $v.monthlyVideos;
      _reason = $v.reason;
      _watermarkFree = $v.watermarkFree;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlanUpdateBody other) {
    _$v = other as _$PlanUpdateBody;
  }

  @override
  void update(void Function(PlanUpdateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlanUpdateBody build() => _build();

  _$PlanUpdateBody _build() {
    final _$result = _$v ??
        _$PlanUpdateBody._(
          maxMinutesPerVideo: BuiltValueNullFieldError.checkNotNull(
              maxMinutesPerVideo, r'PlanUpdateBody', 'maxMinutesPerVideo'),
          monthlyVideos: monthlyVideos,
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'PlanUpdateBody', 'reason'),
          watermarkFree: BuiltValueNullFieldError.checkNotNull(
              watermarkFree, r'PlanUpdateBody', 'watermarkFree'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
