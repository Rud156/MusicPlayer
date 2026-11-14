import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:material_ui/material_ui.dart';

class AlbumController {
  // Services
  late final AlbumService _albumService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);

  void initialize({required AlbumService albumService}) {
    _albumService = albumService;
  }

  void deinitialize() {
    albumDef.dispose();
  }

  void fetchAlbumDetails(String albumId) {
    _albumService.getAlbumDetails(albumId, _handleAlbumDetailsFetched);
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;
  }
}
