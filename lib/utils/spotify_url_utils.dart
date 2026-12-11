class SpotifyUrlService {
  static const String ApiBase = "https://api.spotify.com/v1";

  static Uri getAccessCodeUrl(String clientId, String scope, String redirectUri, String state) {
    return Uri.https("accounts.spotify.com", "/authorize", {
      "response_type": "code",
      "client_id": clientId,
      "scope": scope,
      "redirect_uri": redirectUri,
      "state": state,
    });
  }

  static const String LoginPath = "/spotify_login";
  static const String AccessCodeParam = "code";
  static const String StateParam = "state";
  static const String ErrorParam = "error";

  static const String AccessTokenUrl = "https://accounts.spotify.com/api/token";

  static const String SpotifyWebPlaybackSdk = "https://sdk.scdn.co/spotify-player.js";
}
