class ArtistLiteDef {
  final String id;
  final String name;

  // Additional Details
  String uri = "";
  Map<String, String> externalUrls = {};
  String detailsUrl = "";

  ArtistLiteDef({required this.id, required this.name});

  factory ArtistLiteDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String jId,
      "name": final String jName,
      "uri": final String jUri,
      "external_urls": final Map<String, String> jExternalUrls,
      "href": final String jHref,
    }) {
      final ArtistLiteDef artistLiteDef = ArtistLiteDef(id: jId, name: jName);

      artistLiteDef.uri = jUri;
      artistLiteDef.detailsUrl = jHref;
      artistLiteDef.externalUrls = jExternalUrls;

      return artistLiteDef;
    } else {
      throw FormatException("Invalid JSON format for ArtistLiteDef");
    }
  }
}
