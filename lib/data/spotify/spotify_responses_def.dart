class SpotifyAccessTokenResponse {
  final String accessToken;
  final String tokenType;
  final String scope;
  final int expiresIn;
  final String refreshToken;

  SpotifyAccessTokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.scope,
    required this.expiresIn,
    required this.refreshToken,
  });

  factory SpotifyAccessTokenResponse.fromJson(Map<String, dynamic> json) {
    return SpotifyAccessTokenResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      scope: json['scope'] as String,
      expiresIn: json['expires_in'] as int,
      refreshToken: json['refresh_token'] as String,
    );
  }
}
