import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';

class AlbumLiteDef {
  final String id;

  // Album Details
  final String name;
  String albumType = "";
  final List<String> images;
  final int trackCount;
  final String releaseDate;
  final List<ArtistLiteDef> artists;

  // Additional Details
  String restrictedReason = "";
  String detailsUrl = "";
  List<String> externalUrls = [];
  String uri = "";

  AlbumLiteDef({
    required this.id,
    required this.name,
    required this.images,
    required this.trackCount,
    required this.releaseDate,
    required this.artists,
  });
}
