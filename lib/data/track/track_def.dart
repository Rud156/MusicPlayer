import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';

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
  String restrictedReason = "";

  // External Music IDs
  String isrc = "";
  String ean = "";
  String upc = "";

  TrackDef({
    required this.id,
    required this.name,
    required this.trackNumber,
    required this.artists,
    required this.album,
    required this.durationMs,
  });
}
