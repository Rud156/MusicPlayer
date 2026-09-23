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
      "external_urls": final Map<String, Object> jExternalUrls,
      "href": final String jHref,
    }) {
      final ArtistLiteDef artist = ArtistLiteDef(id: jId, name: jName);

      artist.uri = jUri;
      artist.detailsUrl = jHref;
      artist.externalUrls = jExternalUrls.map(
        (key, value) => MapEntry(key, value.toString()),
      );

      return artist;
    } else {
      throw FormatException("Invalid JSON format for ArtistLiteDef");
    }
  }
}
