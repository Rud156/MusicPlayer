import 'package:idk_some_flutter_app/data/track/track_def.dart';

class PlaylistTracksDef {
  final String additionalTrackDetailsUrl;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<PlaylistTrackDef> tracks;

  PlaylistTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory PlaylistTracksDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalTrackDetailsUrl,
      "next": final String jNextPageAdditionalTrackDetailsUrl,
      "previous": final String jPreviousPageAdditionalTracakDetailsUrl,
      "items": final List<Map<String, Object>> jItems,
    }) {
      final List<PlaylistTrackDef> tracks = jItems
          .map((item) => PlaylistTrackDef.jsonSpotifyJson(item))
          .toList();

      final PlaylistTracksDef playlistTracksDef = PlaylistTracksDef(
        additionalTrackDetailsUrl: jAdditionalTrackDetailsUrl,
        tracks: tracks,
      );

      playlistTracksDef.nextPageAdditionalTrackDetailsUrl = jNextPageAdditionalTrackDetailsUrl;
      playlistTracksDef.previousPageAdditionalTrackDetailsUrl =
          jPreviousPageAdditionalTracakDetailsUrl;

      return playlistTracksDef;
    } else {
      throw FormatException("Invalid JSON format for PlaylistTracksDef");
    }
  }
}

class PlaylistTrackDef {
  TrackDef? track;

  // Track Addition Details
  DateTime? addedAt;
  String addedById = "";
  bool isLocal = false;

  PlaylistTrackDef();

  factory PlaylistTrackDef.jsonSpotifyJson(Map<String, Object> json) {
    if (json case {
      "item": final Map<String, Object> jTrack,
      "added_at": final String? jAddedAt,
      "added_by": final Map<String, Object> jAddedBy,
      "is_local": final bool jIsLocal,
    }) {
      TrackDef? trackDef;
      try {
        trackDef = TrackDef.fromSpotifyJson(jTrack);
      } on FormatException catch (_) {
        // This means this is an episode...
      }

      final PlaylistTrackDef playlistTrackDef = PlaylistTrackDef();
      playlistTrackDef.track = trackDef;
      playlistTrackDef.addedAt = jAddedAt != null ? DateTime.parse(jAddedAt) : null;
      playlistTrackDef.addedById = jAddedBy["id"] as String? ?? "";
      playlistTrackDef.isLocal = jIsLocal;

      return playlistTrackDef;
    } else {
      throw FormatException("Invalid JSON format for PlaylistTrackDef");
    }
  }
}
