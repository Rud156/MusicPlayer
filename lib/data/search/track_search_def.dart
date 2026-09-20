import 'package:idk_some_flutter_app/data/track/track_def.dart';

class TrackSearchDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<TrackDef> tracks;

  TrackSearchDef({required this.additionalTrackDetailsUrl, required this.tracks});
}
