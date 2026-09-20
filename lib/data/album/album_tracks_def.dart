import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';

class AlbumTracksDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<TrackLiteDef> tracks;

  AlbumTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});
}
