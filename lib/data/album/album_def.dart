import 'package:idk_some_flutter_app/data/album/album_tracks_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';

class AlbumDef {
  final int id;

  // Album Details
  final String name;
  String albumType = "";
  final List<ImageDef> images;
  final int trackCount;
  final DateTime releaseDate;
  final List<ArtistLiteDef> artists;
  String restrictedReason = "";
  String uri = "";

  // Tracks
  final AlbumTracksDef tracks;

  // Copyright
  String copyright = "";
  String copyrightType = "";

  // External Music IDs
  String isrc = "";
  String ean = "";
  String upc = "";

  // Additional Details
  String detailsUrl = "";
  List<String> externalUrls = [];

  AlbumDef({
    required this.id,
    required this.name,
    required this.images,
    required this.trackCount,
    required this.releaseDate,
    required this.artists,
    required this.tracks,
  });

  factory AlbumDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "album_type": final String jAlbumType,
      "total_tracks": final int jTrackCount,
      "available_markets": final List<String> jAvailableMarkets,
      "external_urls": final Map<String, Object>? jExternalUrls,
      "href": final String jHref,
      "id": final String jId,
      "images": final List<Map<String, Object>> jImages,
      "name": final String jName,
      "release_date": final String jReleaseDate,
      "release_date_precision": final String jReleaseDatePrecision,
      "restrictions": final Map<String, Object>? jRestrictions,
      "uri": final String jUri,
      "artists": final List<Map<String, Object>> jArtists,
      "tracks": final Map<String, Object> jTracks,
      "copyrights": final List<Map<String, Object>> jCopyrights,
      "external_ids": final Map<String, Object> jExternalIds,
    }) {
      throw Exception("Implement this...");
    } else {
      throw FormatException("Invalid JSON format for AlbumDef");
    }
  }
}
