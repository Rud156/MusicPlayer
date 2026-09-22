class ApplicationService {
  static const String spotifyUrlBase = "https://api.spotify.com/v1";

  final ApplicationType applicationType;
  String accessToken = "";

  ApplicationService({required this.applicationType});

  void updateAccessToken(String newAccessToken) {
    accessToken = newAccessToken;
  }
}

enum ApplicationType { spotify }
