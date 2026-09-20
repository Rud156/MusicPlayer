import 'package:idk_some_flutter_app/data/search/album_search_def.dart';
import 'package:idk_some_flutter_app/data/search/artist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/playlist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/track_search_def.dart';

class SearchDef {
  TrackSearchDef? tracks;
  AlbumSearchDef? albums;
  ArtistSearchDef? artists;
  PlaylistSearchDef? playlists;
}
