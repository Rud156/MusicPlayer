import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:material_ui/material_ui.dart';

class AlbumController {
  // Services
  late final AlbumService _albumService;
  late final UserService _userService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);
  FavoritesUpdated trackFavoritesUpdated = FavoritesUpdated();
  List<bool> albumTrackFavorites = [];

  void initialize({required AlbumService albumService, required UserService userService}) {
    _albumService = albumService;
    _userService = userService;
  }

  void deinitialize() {
    trackFavoritesUpdated.dispose();
    albumDef.dispose();
  }

  bool isTrackFavorited(int trackIndex) {
    if (trackIndex < 0 || trackIndex >= albumTrackFavorites.length) {
      return false;
    }

    return albumTrackFavorites[trackIndex];
  }

  void fetchAlbumDetails(String albumId) {
    _albumService.getAlbumDetails(albumId, _handleAlbumDetailsFetched);
  }

  void toggleFavorite(int trackIndex) {
    if (albumDef.value == null) {
      return;
    }

    final String trackUri = albumDef.value!.tracks.tracks[trackIndex].uri;
    albumTrackFavorites[trackIndex] = !albumTrackFavorites[trackIndex];
    trackFavoritesUpdated.notify();

    if (albumTrackFavorites[trackIndex]) {
      _userService.saveItemsToLibrary(SpotifyItemTypesDef.Track, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(SpotifyItemTypesDef.Track, [trackUri], null);
    }
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;

    final List<String> trackUris = album.tracks.tracks.map((track) => track.uri).toList();
    _userService.checkItemsInLibrary(SpotifyItemTypesDef.Track, trackUris, _handleCheckItemsInLibrary);
  }

  void _handleCheckItemsInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    albumTrackFavorites = isFavorite.map((item) => item as bool).toList();
    trackFavoritesUpdated.notify();
  }
}

class FavoritesUpdated extends ChangeNotifier {
  void notify() {
    // This is terribly wrong but it is fine in this case...
    notifyListeners();
  }
}
