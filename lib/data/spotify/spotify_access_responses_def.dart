import 'package:json_annotation/json_annotation.dart';

part 'spotify_access_responses_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class SpotifyAccessTokenResponse {
  @JsonKey(name: "access_token")
  final String accessToken;

  @JsonKey(name: "token_type")
  final String tokenType;

  @JsonKey(name: "scope")
  final String scope;

  @JsonKey(name: "expires_in")
  final int expiresIn;

  @JsonKey(name: "refresh_token")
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
}
