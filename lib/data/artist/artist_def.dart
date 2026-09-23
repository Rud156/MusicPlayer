import 'package:idk_some_flutter_app/data/common/image_def.dart';

class ArtistDef {
  final int id;
  final String name;
  final List<ImageDef> images;

  // Additional Details
  String detailsUrl = "";
  String uri = "";
  Map<String, String> externalUrls = {};

  ArtistDef({required this.id, required this.name, required this.images});

  factory ArtistDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String jId,
      "name": final String jName,
      "images": final List<Map<String, Object>> jImages,
      "external_urls": final Map<String, Object> jExternalUrls,
      "href": final String jHref,
      "uri": final String jUri,
    }) {
      final ArtistDef artistDef = ArtistDef(
        id: int.parse(jId),
        name: jName,
        images: jImages
            .map((imageJson) => ImageDef.fromJson(imageJson))
            .toList(),
      );

      artistDef.detailsUrl = jHref;
      artistDef.uri = jUri;
      artistDef.externalUrls = jExternalUrls.map(
        (key, value) => MapEntry(key, value.toString()),
      );

      return artistDef;
    } else {
      throw FormatException("Invalid JSON format for ArtistDef");
    }
  }
}
