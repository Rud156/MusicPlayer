import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';

class UserItemsDef {
  final String additionalItemDetailsUrl;
  String nextPageAdditionalItemDetailsUrl = "";
  String previousPageAdditionalItemDetailsUrl = "";
  final List<ArtistLiteDef> artists;
  final List<TrackDef> tracks;

  UserItemsDef({
    required this.additionalItemDetailsUrl,
    required this.artists,
    required this.tracks,
  });
}
