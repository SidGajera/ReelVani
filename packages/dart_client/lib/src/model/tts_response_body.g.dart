// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tts_response_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TtsResponseBody extends TtsResponseBody {
  @override
  final String audioStorageKey;
  @override
  final int durationMs;
  @override
  final String label;
  @override
  final String provider;

  factory _$TtsResponseBody([void Function(TtsResponseBodyBuilder)? updates]) =>
      (TtsResponseBodyBuilder()..update(updates))._build();

  _$TtsResponseBody._(
      {required this.audioStorageKey,
      required this.durationMs,
      required this.label,
      required this.provider})
      : super._();
  @override
  TtsResponseBody rebuild(void Function(TtsResponseBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TtsResponseBodyBuilder toBuilder() => TtsResponseBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TtsResponseBody &&
        audioStorageKey == other.audioStorageKey &&
        durationMs == other.durationMs &&
        label == other.label &&
        provider == other.provider;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, audioStorageKey.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TtsResponseBody')
          ..add('audioStorageKey', audioStorageKey)
          ..add('durationMs', durationMs)
          ..add('label', label)
          ..add('provider', provider))
        .toString();
  }
}

class TtsResponseBodyBuilder
    implements Builder<TtsResponseBody, TtsResponseBodyBuilder> {
  _$TtsResponseBody? _$v;

  String? _audioStorageKey;
  String? get audioStorageKey => _$this._audioStorageKey;
  set audioStorageKey(String? audioStorageKey) =>
      _$this._audioStorageKey = audioStorageKey;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _provider;
  String? get provider => _$this._provider;
  set provider(String? provider) => _$this._provider = provider;

  TtsResponseBodyBuilder() {
    TtsResponseBody._defaults(this);
  }

  TtsResponseBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _audioStorageKey = $v.audioStorageKey;
      _durationMs = $v.durationMs;
      _label = $v.label;
      _provider = $v.provider;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TtsResponseBody other) {
    _$v = other as _$TtsResponseBody;
  }

  @override
  void update(void Function(TtsResponseBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TtsResponseBody build() => _build();

  _$TtsResponseBody _build() {
    final _$result = _$v ??
        _$TtsResponseBody._(
          audioStorageKey: BuiltValueNullFieldError.checkNotNull(
              audioStorageKey, r'TtsResponseBody', 'audioStorageKey'),
          durationMs: BuiltValueNullFieldError.checkNotNull(
              durationMs, r'TtsResponseBody', 'durationMs'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'TtsResponseBody', 'label'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'TtsResponseBody', 'provider'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
