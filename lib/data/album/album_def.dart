import 'package:idk_some_flutter_app/data/album/album_tracks_def.dart';
import 'package:idk_some_flutter_app/data/album/album_type.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/copyright_def.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/common/restriction_reason_type.dart';

class AlbumDef {
  final String id;

  // Album Details
  final String name;
  final AlbumType albumType;
  final List<ImageDef> images;
  final int trackCount;
  final DateTime releaseDate;
  final List<ArtistLiteDef> artists;
  RestrictionReasonType restrictionReason = RestrictionReasonType.None;
  String uri = "";

  // Tracks
  final AlbumTracksDef tracks;

  // Copyright
  List<CopyrightDef> copyrights = [];

  // External Music IDs
  String isrc = "";
  String ean = "";
  String upc = "";

  // Additional Details
  String detailsUrl = "";
  Map<String, String> externalUrls = {};

  AlbumDef({
    required this.id,
    required this.albumType,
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
      "external_urls": final Map<String, String> jExternalUrls,
      "href": final String jHref,
      "id": final String jId,
      "images": final List<Map<String, Object>> jImages,
      "name": final String jName,
      "release_date": final String jReleaseDate,
      "restrictions": final Map<String, String>? jRestrictions,
      "uri": final String jUri,
      "artists": final List<Map<String, Object>> jArtists,
      "tracks": final Map<String, Object> jTracks,
      "copyrights": final List<Map<String, String>> jCopyrights,
      "external_ids": {
        "isrc": final String? jIsrc,
        "ean": final String? jEan,
        "upc": final String? jUpc,
      },
    }) {
      final AlbumDef albumDef = AlbumDef(
        id: jId,
        albumType: AlbumType.fromSpotifyJson(jAlbumType),
        name: jName,
        images: jImages.map((imageJson) => ImageDef.fromSpotifyJson(imageJson)).toList(),
        trackCount: jTrackCount,
        releaseDate: DateTime.parse(jReleaseDate),
        artists: jArtists.map((artistJson) => ArtistLiteDef.fromSpotifyJson(artistJson)).toList(),
        tracks: AlbumTracksDef.fromSpotifyJson(jTracks),
      );

      albumDef.restrictionReason = RestrictionReasonType.fromSpotifyJson(jRestrictions);
      albumDef.uri = jUri;
      albumDef.copyrights = jCopyrights
          .map((copyright) => CopyrightDef.fromSpotifyJson(copyright))
          .toList();
      albumDef.externalUrls = jExternalUrls;

      albumDef.isrc = jIsrc ?? "";
      albumDef.ean = jEan ?? "";
      albumDef.upc = jUpc ?? "";

      return albumDef;
    } else {
      throw FormatException("Invalid JSON format for AlbumDef");
    }
  }
}
