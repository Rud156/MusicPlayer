import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/restriction_reason_type.dart';

class TrackDef {
  final String id;

  // Track Display Details
  final String name;
  int discNumber = 0;
  final int trackNumber;
  final List<ArtistLiteDef> artists;
  final AlbumLiteDef album;

  // Track Data
  final int durationMs;
  bool explicit = false;
  bool isPlayable = true;
  String uri = "";
  RestrictionReasonType restrictedReason = RestrictionReasonType.None;

  // External Music IDs
  String isrc = "";
  String ean = "";
  String upc = "";
  Map<String, String> externalUrls = {};

  TrackDef({
    required this.id,
    required this.name,
    required this.trackNumber,
    required this.artists,
    required this.album,
    required this.durationMs,
  });

  factory TrackDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "album": final Map<String, Object> jAlbum,
      "artists": final List<Map<String, Object>> jArtists,
      "disc_number": final int jDiscNumber,
      "duration_ms": final int jDurationMs,
      "explicit": final bool jExplicit,
      "external_ids": {
        "isrc": final String jIsrc,
        "ean": final String jEan,
        "upc": final String jUpc,
      },
      "external_urls": final Map<String, String> jExternalUrls,
      "href": final String jHref,
      "id": final String jId,
      "is_playable": final bool jIsPlayable,
      "restrictions": final Map<String, String>? jRestrictions,
      "name": final String jName,
      "track_number": final int jTrackNumber,
      "uri": final String jUri,
    }) {
      final TrackDef trackDef = TrackDef(
        id: jId,
        name: jName,
        trackNumber: jTrackNumber,
        artists: jArtists.map((artist) => ArtistLiteDef.fromSpotifyJson(artist)).toList(),
        album: AlbumLiteDef.fromSpotifyJson(jAlbum),
        durationMs: jDurationMs,
      );

      trackDef.discNumber = jDiscNumber;
      trackDef.explicit = jExplicit;
      trackDef.isPlayable = jIsPlayable;
      trackDef.uri = jUri;
      trackDef.isrc = jIsrc;
      trackDef.ean = jEan;
      trackDef.upc = jUpc;
      trackDef.externalUrls = jExternalUrls;
      trackDef.restrictedReason = RestrictionReasonType.fromSpotifyJson(jRestrictions);

      return trackDef;
    } else {
      throw FormatException("Invalid JSON format for TrackDef");
    }
  }
}
