// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caption_word.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CaptionWord extends CaptionWord {
  @override
  final int endMs;
  @override
  final int startMs;
  @override
  final String text;

  factory _$CaptionWord([void Function(CaptionWordBuilder)? updates]) =>
      (CaptionWordBuilder()..update(updates))._build();

  _$CaptionWord._(
      {required this.endMs, required this.startMs, required this.text})
      : super._();
  @override
  CaptionWord rebuild(void Function(CaptionWordBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CaptionWordBuilder toBuilder() => CaptionWordBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CaptionWord &&
        endMs == other.endMs &&
        startMs == other.startMs &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, endMs.hashCode);
    _$hash = $jc(_$hash, startMs.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CaptionWord')
          ..add('endMs', endMs)
          ..add('startMs', startMs)
          ..add('text', text))
        .toString();
  }
}

class CaptionWordBuilder implements Builder<CaptionWord, CaptionWordBuilder> {
  _$CaptionWord? _$v;

  int? _endMs;
  int? get endMs => _$this._endMs;
  set endMs(int? endMs) => _$this._endMs = endMs;

  int? _startMs;
  int? get startMs => _$this._startMs;
  set startMs(int? startMs) => _$this._startMs = startMs;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  CaptionWordBuilder() {
    CaptionWord._defaults(this);
  }

  CaptionWordBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _endMs = $v.endMs;
      _startMs = $v.startMs;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CaptionWord other) {
    _$v = other as _$CaptionWord;
  }

  @override
  void update(void Function(CaptionWordBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CaptionWord build() => _build();

  _$CaptionWord _build() {
    final _$result = _$v ??
        _$CaptionWord._(
          endMs: BuiltValueNullFieldError.checkNotNull(
              endMs, r'CaptionWord', 'endMs'),
          startMs: BuiltValueNullFieldError.checkNotNull(
              startMs, r'CaptionWord', 'startMs'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'CaptionWord', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
