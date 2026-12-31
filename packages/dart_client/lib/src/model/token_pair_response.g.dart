// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_pair_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TokenPairResponseTokenTypeEnum _$tokenPairResponseTokenTypeEnum_bearer =
    const TokenPairResponseTokenTypeEnum._('bearer');

TokenPairResponseTokenTypeEnum _$tokenPairResponseTokenTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'bearer':
      return _$tokenPairResponseTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TokenPairResponseTokenTypeEnum>
    _$tokenPairResponseTokenTypeEnumValues = BuiltSet<
        TokenPairResponseTokenTypeEnum>(const <TokenPairResponseTokenTypeEnum>[
  _$tokenPairResponseTokenTypeEnum_bearer,
]);

Serializer<TokenPairResponseTokenTypeEnum>
    _$tokenPairResponseTokenTypeEnumSerializer =
    _$TokenPairResponseTokenTypeEnumSerializer();

class _$TokenPairResponseTokenTypeEnumSerializer
    implements PrimitiveSerializer<TokenPairResponseTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[TokenPairResponseTokenTypeEnum];
  @override
  final String wireName = 'TokenPairResponseTokenTypeEnum';

  @override
  Object serialize(
          Serializers serializers, TokenPairResponseTokenTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TokenPairResponseTokenTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TokenPairResponseTokenTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TokenPairResponse extends TokenPairResponse {
  @override
  final String accessToken;
  @override
  final int expiresInSeconds;
  @override
  final bool? isNewUser;
  @override
  final String refreshToken;
  @override
  final TokenPairResponseTokenTypeEnum? tokenType;

  factory _$TokenPairResponse(
          [void Function(TokenPairResponseBuilder)? updates]) =>
      (TokenPairResponseBuilder()..update(updates))._build();

  _$TokenPairResponse._(
      {required this.accessToken,
      required this.expiresInSeconds,
      this.isNewUser,
      required this.refreshToken,
      this.tokenType})
      : super._();
  @override
  TokenPairResponse rebuild(void Function(TokenPairResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenPairResponseBuilder toBuilder() =>
      TokenPairResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenPairResponse &&
        accessToken == other.accessToken &&
        expiresInSeconds == other.expiresInSeconds &&
        isNewUser == other.isNewUser &&
        refreshToken == other.refreshToken &&
        tokenType == other.tokenType;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, isNewUser.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenPairResponse')
          ..add('accessToken', accessToken)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('isNewUser', isNewUser)
          ..add('refreshToken', refreshToken)
          ..add('tokenType', tokenType))
        .toString();
  }
}

class TokenPairResponseBuilder
    implements Builder<TokenPairResponse, TokenPairResponseBuilder> {
  _$TokenPairResponse? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  bool? _isNewUser;
  bool? get isNewUser => _$this._isNewUser;
  set isNewUser(bool? isNewUser) => _$this._isNewUser = isNewUser;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  TokenPairResponseTokenTypeEnum? _tokenType;
  TokenPairResponseTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(TokenPairResponseTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  TokenPairResponseBuilder() {
    TokenPairResponse._defaults(this);
  }

  TokenPairResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _expiresInSeconds = $v.expiresInSeconds;
      _isNewUser = $v.isNewUser;
      _refreshToken = $v.refreshToken;
      _tokenType = $v.tokenType;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenPairResponse other) {
    _$v = other as _$TokenPairResponse;
  }

  @override
  void update(void Function(TokenPairResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenPairResponse build() => _build();

  _$TokenPairResponse _build() {
    final _$result = _$v ??
        _$TokenPairResponse._(
          accessToken: BuiltValueNullFieldError.checkNotNull(
              accessToken, r'TokenPairResponse', 'accessToken'),
          expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
              expiresInSeconds, r'TokenPairResponse', 'expiresInSeconds'),
          isNewUser: isNewUser,
          refreshToken: BuiltValueNullFieldError.checkNotNull(
              refreshToken, r'TokenPairResponse', 'refreshToken'),
          tokenType: tokenType,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
