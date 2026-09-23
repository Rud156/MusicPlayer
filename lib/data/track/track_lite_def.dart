import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';

class TrackLiteDef {
  final String id;

  // Track Display Details
  final String name;
  int discNumber = 0;
  final int trackNumber;
  final List<ArtistLiteDef> artists;

  // Track Data
  final int durationMs;
  bool explicit = false;
  bool isPlayable = true;
  String uri = "";
  String restrictedReason = "";
  List<String> externalUrls = [];
  String detailsUrl = "";

  TrackLiteDef({
    required this.id,
    required this.name,
    required this.trackNumber,
    required this.artists,
    required this.durationMs,
  });

  factory TrackLiteDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String jId,
      "name": final String jName,
      "disc_number": final int jDiscNumber,
      "track_number": final int jTrackNumber,
      "artists": final List<Map<String, Object>> jArtists,
      "duration_ms": final int jDurationMs,
      "explicit": final bool jExplicit,
      "is_playable": final bool jIsPlayable,
      "uri": final String jUri,
      "restrictions": final Map<String, Object>? jRestrictions,
      "external_urls": final Map<String, Object> jExternalUrls,
      "href": final String jHref,
    }) {
      final TrackLiteDef trackLiteDef = TrackLiteDef(
        id: jId,
        name: jName,
        trackNumber: jTrackNumber,
        artists: jArtists
            .map((artistJson) => ArtistLiteDef.fromSpotifyJson(artistJson))
            .toList(),
        durationMs: jDurationMs,
      );

      trackLiteDef.discNumber = jDiscNumber;
      trackLiteDef.explicit = jExplicit;
      trackLiteDef.isPlayable = jIsPlayable;
      trackLiteDef.uri = jUri;
      trackLiteDef.detailsUrl = jHref;

      trackLiteDef.restrictedReason =
          jRestrictions?["reason"]?.toString() ?? "";

      trackLiteDef.externalUrls = jExternalUrls.values
          .map((value) => value.toString())
          .toList();

      return trackLiteDef;
    } else {
      throw FormatException("Invalid JSON format for TrackLiteDef");
    }
  }
}
