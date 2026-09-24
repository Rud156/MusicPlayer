import 'package:json_annotation/json_annotation.dart';

part 'spotify_access_responses_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class SpotifyAccessTokenResponse {
  @JsonKey(name: "access_token", required: true)
  final String accessToken;
  @JsonKey(name: "token_type", required: true)
  final String tokenType;
  @JsonKey(name: "scope", required: true)
  final String scope;
  @JsonKey(name: "expires_in", required: true)
  final int expiresIn;
  @JsonKey(name: "refresh_token", required: true)
  final String refreshToken;

  SpotifyAccessTokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.scope,
    required this.expiresIn,
    required this.refreshToken,
  });

  factory SpotifyAccessTokenResponse.fromJson(Map<String, dynamic> json) =>
      _$SpotifyAccessTokenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SpotifyAccessTokenResponseToJson(this);

  static const Map<String, Object> jsonSchema = _$SpotifyAccessTokenResponseJsonSchema;
}
