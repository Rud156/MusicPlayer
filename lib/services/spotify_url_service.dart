class SpotifyUrlService {
  static const String _SpotifyApiBase = "https://api.spotify.com/v1/";

  static String getAccessCodeUrl(String clientId, String scope, String redirectUri) {
    return "https://accounts.spotify.com/authorize?response_type=code&client_id=$clientId&scope=$scope&redirect_uri=$redirectUri";
  }

  static const String accessTokenUrl = "https://accounts.spotify.com/api/token";
}
