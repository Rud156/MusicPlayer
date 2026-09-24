import 'package:idk_some_flutter_app/data/track/track_def.dart';

class TrackSearchDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<TrackDef> tracks;

  TrackSearchDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory TrackSearchDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalTrackDetailsUrl,
      "next": final String? jNextPageAdditionalTrackDetailsUrl,
      "previous": final String? jPreviousPageAdditionalTrackDetailsUrl,
      "items": final List<Map<String, Object>> jTracks,
    }) {
      final TrackSearchDef trackSearchDef = TrackSearchDef(
        additionalTrackDetailsUrl: jAdditionalTrackDetailsUrl,
        tracks: jTracks.map((trackJson) => TrackDef.fromSpotifyJson(trackJson)).toList(),
      );

      trackSearchDef.nextPageAdditionalTrackDetailsUrl = jNextPageAdditionalTrackDetailsUrl ?? "";
      trackSearchDef.previousPageAdditionalTrackDetailsUrl =
          jPreviousPageAdditionalTrackDetailsUrl ?? "";

      return trackSearchDef;
    } else {
      throw FormatException("Invalid JSON format for TrackSearchDef");
    }
  }
}
