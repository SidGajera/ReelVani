// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music_track_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MusicTrackItem extends MusicTrackItem {
  @override
  final int? bpm;
  @override
  final int durationMs;
  @override
  final String id;
  @override
  final String licenceId;
  @override
  final String mood;
  @override
  final String storageKey;
  @override
  final String title;

  factory _$MusicTrackItem([void Function(MusicTrackItemBuilder)? updates]) =>
      (MusicTrackItemBuilder()..update(updates))._build();

  _$MusicTrackItem._(
      {this.bpm,
      required this.durationMs,
      required this.id,
      required this.licenceId,
      required this.mood,
      required this.storageKey,
      required this.title})
      : super._();
  @override
  MusicTrackItem rebuild(void Function(MusicTrackItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MusicTrackItemBuilder toBuilder() => MusicTrackItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MusicTrackItem &&
        bpm == other.bpm &&
        durationMs == other.durationMs &&
        id == other.id &&
        licenceId == other.licenceId &&
        mood == other.mood &&
        storageKey == other.storageKey &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, bpm.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, licenceId.hashCode);
    _$hash = $jc(_$hash, mood.hashCode);
    _$hash = $jc(_$hash, storageKey.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MusicTrackItem')
          ..add('bpm', bpm)
          ..add('durationMs', durationMs)
          ..add('id', id)
          ..add('licenceId', licenceId)
          ..add('mood', mood)
          ..add('storageKey', storageKey)
          ..add('title', title))
        .toString();
  }
}

class MusicTrackItemBuilder
    implements Builder<MusicTrackItem, MusicTrackItemBuilder> {
  _$MusicTrackItem? _$v;

  int? _bpm;
  int? get bpm => _$this._bpm;
  set bpm(int? bpm) => _$this._bpm = bpm;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _licenceId;
  String? get licenceId => _$this._licenceId;
  set licenceId(String? licenceId) => _$this._licenceId = licenceId;

  String? _mood;
  String? get mood => _$this._mood;
  set mood(String? mood) => _$this._mood = mood;

  String? _storageKey;
  String? get storageKey => _$this._storageKey;
  set storageKey(String? storageKey) => _$this._storageKey = storageKey;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  MusicTrackItemBuilder() {
    MusicTrackItem._defaults(this);
  }

  MusicTrackItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _bpm = $v.bpm;
      _durationMs = $v.durationMs;
      _id = $v.id;
      _licenceId = $v.licenceId;
      _mood = $v.mood;
      _storageKey = $v.storageKey;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MusicTrackItem other) {
    _$v = other as _$MusicTrackItem;
  }

  @override
  void update(void Function(MusicTrackItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MusicTrackItem build() => _build();

  _$MusicTrackItem _build() {
    final _$result = _$v ??
        _$MusicTrackItem._(
          bpm: bpm,
          durationMs: BuiltValueNullFieldError.checkNotNull(
              durationMs, r'MusicTrackItem', 'durationMs'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'MusicTrackItem', 'id'),
          licenceId: BuiltValueNullFieldError.checkNotNull(
              licenceId, r'MusicTrackItem', 'licenceId'),
          mood: BuiltValueNullFieldError.checkNotNull(
              mood, r'MusicTrackItem', 'mood'),
          storageKey: BuiltValueNullFieldError.checkNotNull(
              storageKey, r'MusicTrackItem', 'storageKey'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'MusicTrackItem', 'title'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
