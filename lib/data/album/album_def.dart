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
}
