import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';

class AlbumTracksDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<TrackLiteDef> tracks;

  AlbumTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory AlbumTracksDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalTrackDetailsUrl,
      "next": final String jNextPageAdditionalTrackDetailsUrl,
      "previous": final String jPreviousPageAdditionalTrackDetailsUrl,
      "items": final List<Map<String, Object>> jTracks,
    }) {
      final AlbumTracksDef albumTracksDef = AlbumTracksDef(
        additionalTrackDetailsUrl: jAdditionalTrackDetailsUrl,
        tracks: jTracks.map((trackJson) => TrackLiteDef.fromSpotifyJson(trackJson)).toList(),
      );

      albumTracksDef.nextPageAdditionalTrackDetailsUrl = jNextPageAdditionalTrackDetailsUrl;
      albumTracksDef.previousPageAdditionalTrackDetailsUrl = jPreviousPageAdditionalTrackDetailsUrl;

      return albumTracksDef;
    } else {
      throw FormatException("Invalid JSON format for AlbumTracksDef");
    }
  }
}
