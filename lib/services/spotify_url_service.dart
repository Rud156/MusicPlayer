class SpotifyUrlService {
  static const String _ApiBase = "https://api.spotify.com/v1/";

  static String getAccessCodeUrl(String clientId, String scope, String redirectUri, String state) {
    return "https://accounts.spotify.com/authorize?response_type=code&"
        "client_id=$clientId"
        "&scope=$scope"
        "&redirect_uri=$redirectUri"
        "&state=$state";
  }

  static const String loginPath = "/spotify_login";
  static const String accessCodeParam = "code";
  static const String stateParam = "state";
  static const String errorParam = "error";

  static const String accessTokenUrl = "https://accounts.spotify.com/api/token";
}
