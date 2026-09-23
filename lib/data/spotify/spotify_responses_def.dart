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
    if (json case {
      'access_token': final String accessToken,
      'token_type': final String tokenType,
      'scope': final String scope,
      'expires_in': final int expiresIn,
      'refresh_token': final String refreshToken,
    }) {
      return SpotifyAccessTokenResponse(
        accessToken: accessToken,
        tokenType: tokenType,
        scope: scope,
        expiresIn: expiresIn,
        refreshToken: refreshToken,
      );
    } else {
      throw FormatException(
        "Invalid JSON format for SpotifyAccessTokenResponse",
      );
    }
  }
}
