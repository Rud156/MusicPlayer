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
}
