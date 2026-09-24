class UserLiteDef {
  final String id;
  final String displayName;

  // Additional Details
  String uri = "";
  Map<String, String> externalUrls = {};

  UserLiteDef({required this.id, required this.displayName});

  factory UserLiteDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "external_urls": final Map<String, String> jExternalUrls,
      "id": final String jId,
      "display_name": final String jDisplayName,
      "uri": final String jUri,
    }) {
      final UserLiteDef userLiteDef = UserLiteDef(id: jId, displayName: jDisplayName);

      userLiteDef.uri = jUri;
      userLiteDef.externalUrls = jExternalUrls;

      return userLiteDef;
    } else {
      throw FormatException("Invalid JSON format for UserLiteDef");
    }
  }
}
