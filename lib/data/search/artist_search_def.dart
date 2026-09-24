import 'package:idk_some_flutter_app/data/artist/artist_def.dart';

class ArtistSearchDef {
  final String additionalArtistDetailsUrl;
  String nextPageAdditionalArtistDetailsUrl = "";
  String previousPageAdditionalArtistDetailsUrl = "";
  final List<ArtistDef> artists;

  ArtistSearchDef({required this.additionalArtistDetailsUrl, required this.artists});

  factory ArtistSearchDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalArtistDetailsUrl,
      "next": final String? jNextPageAdditionalArtistDetailsUrl,
      "previous": final String? jPreviousPageAdditionalArtistDetailsUrl,
      "items": final List<Map<String, Object>> jArtists,
    }) {
      final ArtistSearchDef artistSearchDef = ArtistSearchDef(
        additionalArtistDetailsUrl: jAdditionalArtistDetailsUrl,
        artists: jArtists.map((artistJson) => ArtistDef.fromSpotifyJson(artistJson)).toList(),
      );

      artistSearchDef.nextPageAdditionalArtistDetailsUrl =
          jNextPageAdditionalArtistDetailsUrl ?? "";
      artistSearchDef.previousPageAdditionalArtistDetailsUrl =
          jPreviousPageAdditionalArtistDetailsUrl ?? "";

      return artistSearchDef;
    } else {
      throw FormatException("Invalid JSON format for ArtistSearchDef");
    }
  }
}
