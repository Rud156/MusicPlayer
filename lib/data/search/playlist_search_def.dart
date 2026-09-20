import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';

class PlaylistSearchDef {
  final String additionalPlaylistDetailsUrl;
  String nextPageAdditionalPlaylistDetailsUrl = "";
  String previousPageAdditionalPlaylistDetailsUrl = "";
  final List<PlaylistDef> playlist;

  PlaylistSearchDef({required this.additionalPlaylistDetailsUrl, required this.playlist});
}
