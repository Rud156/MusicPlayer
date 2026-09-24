import 'package:idk_some_flutter_app/data/album/album_type.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/restriction_reason_type.dart';

class AlbumLiteDef {
  final String id;

  // Album Details
  final String name;
  final AlbumType albumType;
  final List<String> images;
  final int trackCount;
  final DateTime releaseDate;
  final List<ArtistLiteDef> artists;

  // Additional Details
  RestrictionReasonType restrictedReason = RestrictionReasonType.None;
  String detailsUrl = "";
  Map<String, String> externalUrls = {};
  String uri = "";

  AlbumLiteDef({
    required this.id,
    required this.name,
    required this.albumType,
    required this.images,
    required this.trackCount,
    required this.releaseDate,
    required this.artists,
  });

  factory AlbumLiteDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String jId,
      "name": final String jName,
      "album_type": final String jAlbumType,
      "images": final List<Map<String, Object>> jImages,
      "total_tracks": final int jTotalTracks,
      "release_date": final String jReleaseDate,
      "artists": final List<Map<String, Object>> jArtists,
      "uri": final String jUri,
      "external_urls": final Map<String, String> jExternalUrls,
      "href": final String jHref,
      "restrictions": final Map<String, String>? jRestrictions,
    }) {
      final AlbumLiteDef albumLiteDef = AlbumLiteDef(
        id: jId,
        name: jName,
        albumType: AlbumType.fromSpotifyJson(jAlbumType),
        images: jImages.map((e) => e.toString()).toList(),
        trackCount: jTotalTracks,
        releaseDate: DateTime.parse(jReleaseDate),
        artists: jArtists.map((artist) => ArtistLiteDef.fromSpotifyJson(artist)).toList(),
      );

      albumLiteDef.uri = jUri;
      albumLiteDef.detailsUrl = jHref;
      albumLiteDef.externalUrls = jExternalUrls;
      albumLiteDef.restrictedReason = RestrictionReasonType.fromSpotifyJson(jRestrictions);

      return albumLiteDef;
    } else {
      throw FormatException("Invalid JSON format for AlbumLiteDef");
    }
  }
}
