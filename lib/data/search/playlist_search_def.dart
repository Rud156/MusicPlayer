import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';

class PlaylistSearchDef {
  final String additionalPlaylistDetailsUrl;
  String nextPageAdditionalPlaylistDetailsUrl = "";
  String previousPageAdditionalPlaylistDetailsUrl = "";
  final List<PlaylistDef> playlist;

  PlaylistSearchDef({required this.additionalPlaylistDetailsUrl, required this.playlist});

  factory PlaylistSearchDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalPlaylistDetailsUrl,
      "next": final String? jNextPageAdditionalPlaylistDetailsUrl,
      "previous": final String? jPreviousPageAdditionalPlaylistDetailsUrl,
      "items": final List<Map<String, Object>> jPlaylist,
    }) {
      final PlaylistSearchDef playlistSearchDef = PlaylistSearchDef(
        additionalPlaylistDetailsUrl: jAdditionalPlaylistDetailsUrl,
        playlist: jPlaylist
            .map((playlistJson) => PlaylistDef.fromSpotifyJson(playlistJson))
            .toList(),
      );

      playlistSearchDef.nextPageAdditionalPlaylistDetailsUrl =
          jNextPageAdditionalPlaylistDetailsUrl ?? "";
      playlistSearchDef.previousPageAdditionalPlaylistDetailsUrl =
          jPreviousPageAdditionalPlaylistDetailsUrl ?? "";

      return playlistSearchDef;
    } else {
      throw FormatException("Invalid JSON format for PlaylistSearchDef");
    }
  }
}
