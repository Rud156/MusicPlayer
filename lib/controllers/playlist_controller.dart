import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistController {
  // Services
  late final AlbumService _albumService;
  late final PlaylistService _playlistService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);
  ValueNotifier<PlaylistDef?> playlistDef = ValueNotifier<PlaylistDef?>(null);

  void initialize({required AlbumService albumService, required PlaylistService playlistService}) {
    _albumService = albumService;
    _playlistService = playlistService;
  }

  void fetchPlaylistDetails(String playlistId) {
    _playlistService.getPlaylistDetails(playlistId, _handlePlaylistDetailsFetched);
  }

  void fetchAlbumDetails(String albumId) {
    _albumService.getAlbumDetails(albumId, _handleAlbumDetailsFetched);
  }

  void _handlePlaylistDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final PlaylistDef playlist = PlaylistDef.fromJson(response!.data);
    playlistDef.value = playlist;
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;
  }
}
