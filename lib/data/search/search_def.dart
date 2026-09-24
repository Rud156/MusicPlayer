import 'package:idk_some_flutter_app/data/search/album_search_def.dart';
import 'package:idk_some_flutter_app/data/search/artist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/playlist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/track_search_def.dart';

class SearchDef {
  TrackSearchDef? tracks;
  AlbumSearchDef? albums;
  ArtistSearchDef? artists;
  PlaylistSearchDef? playlists;

  SearchDef();

  factory SearchDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "tracks": final Map<String, Object> jTracks,
      "albums": final Map<String, Object> jAlbums,
      "artists": final Map<String, Object> jArtists,
      "playlists": final Map<String, Object> jPlaylists,
    }) {
      final SearchDef searchDef = SearchDef();

      searchDef.tracks = TrackSearchDef.fromSpotifyJson(jTracks);
      searchDef.albums = AlbumSearchDef.fromSpotifyJson(jAlbums);
      searchDef.artists = ArtistSearchDef.fromSpotifyJson(jArtists);
      searchDef.playlists = PlaylistSearchDef.fromSpotifyJson(jPlaylists);

      return searchDef;
    } else {
      throw FormatException("Invalid JSON format for SearchDef");
    }
  }
}
