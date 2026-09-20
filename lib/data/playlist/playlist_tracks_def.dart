import 'package:idk_some_flutter_app/data/track/track_def.dart';

class PlaylistTracksDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<PlaylistTrackDef> tracks;

  PlaylistTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});
}

class PlaylistTrackDef {
  final TrackDef track;

  // Track Addition Details
  DateTime? addedAt;
  String addedById = "";
  bool isLocal = false;

  PlaylistTrackDef({required this.track});
}
