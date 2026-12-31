// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggestions_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SuggestionsResponse extends SuggestionsResponse {
  @override
  final String? hookFix;
  @override
  final int? hookScore;
  @override
  final BuiltList<SuggestionItem>? items;
  @override
  final String projectId;

  factory _$SuggestionsResponse(
          [void Function(SuggestionsResponseBuilder)? updates]) =>
      (SuggestionsResponseBuilder()..update(updates))._build();

  _$SuggestionsResponse._(
      {this.hookFix, this.hookScore, this.items, required this.projectId})
      : super._();
  @override
  SuggestionsResponse rebuild(
          void Function(SuggestionsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SuggestionsResponseBuilder toBuilder() =>
      SuggestionsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SuggestionsResponse &&
        hookFix == other.hookFix &&
        hookScore == other.hookScore &&
        items == other.items &&
        projectId == other.projectId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, hookFix.hashCode);
    _$hash = $jc(_$hash, hookScore.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SuggestionsResponse')
          ..add('hookFix', hookFix)
          ..add('hookScore', hookScore)
          ..add('items', items)
          ..add('projectId', projectId))
        .toString();
  }
}

class SuggestionsResponseBuilder
    implements Builder<SuggestionsResponse, SuggestionsResponseBuilder> {
  _$SuggestionsResponse? _$v;

  String? _hookFix;
  String? get hookFix => _$this._hookFix;
  set hookFix(String? hookFix) => _$this._hookFix = hookFix;

  int? _hookScore;
  int? get hookScore => _$this._hookScore;
  set hookScore(int? hookScore) => _$this._hookScore = hookScore;

  ListBuilder<SuggestionItem>? _items;
  ListBuilder<SuggestionItem> get items =>
      _$this._items ??= ListBuilder<SuggestionItem>();
  set items(ListBuilder<SuggestionItem>? items) => _$this._items = items;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  SuggestionsResponseBuilder() {
    SuggestionsResponse._defaults(this);
  }

  SuggestionsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _hookFix = $v.hookFix;
      _hookScore = $v.hookScore;
      _items = $v.items?.toBuilder();
      _projectId = $v.projectId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SuggestionsResponse other) {
    _$v = other as _$SuggestionsResponse;
  }

  @override
  void update(void Function(SuggestionsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SuggestionsResponse build() => _build();

  _$SuggestionsResponse _build() {
    _$SuggestionsResponse _$result;
    try {
      _$result = _$v ??
          _$SuggestionsResponse._(
            hookFix: hookFix,
            hookScore: hookScore,
            items: _items?.build(),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'SuggestionsResponse', 'projectId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        _items?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SuggestionsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
