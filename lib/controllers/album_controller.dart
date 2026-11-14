import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_tracks_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:material_ui/material_ui.dart';

class AlbumController {
  // Services
  late final AlbumService _albumService;
  late final UserService _userService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);
  AlbumFavoritesUpdated albumFavoritesUpdated = AlbumFavoritesUpdated();
  List<bool> albumTrackFavorites = [];

  void initialize({required AlbumService albumService, required UserService userService}) {
    _albumService = albumService;
    _userService = userService;
  }

  void deinitialize() {
    albumFavoritesUpdated.dispose();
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

  void toggleTrackFavorite(int trackIndex) {
    if (albumDef.value == null) {
      return;
    }

    final String trackUri = albumDef.value!.tracks.tracks[trackIndex].uri;
    albumTrackFavorites[trackIndex] = !albumTrackFavorites[trackIndex];
    albumFavoritesUpdated.notify();

    if (albumTrackFavorites[trackIndex]) {
      _userService.saveItemsToLibrary([trackUri], null);
    } else {
      _userService.removeItemsFromLibrary([trackUri], null);
    }
  }

  void togglePlayPauseAlbum() {}

  void toggleAlbumSaveToLibrary() {
    if (albumDef.value == null) {
      return;
    }

    final int albumFavIndex = albumDef.value!.trackCount;
    albumTrackFavorites[albumFavIndex] = !albumTrackFavorites[albumFavIndex];
    albumFavoritesUpdated.notify();

    if (albumTrackFavorites[albumFavIndex]) {
      _userService.saveItemsToLibrary([albumDef.value!.uri], null);
    } else {
      _userService.removeItemsFromLibrary([albumDef.value!.uri], null);
    }
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;
    albumTrackFavorites = [];

    _recursivelyFetchAllAlbumFavorites();
    _recursivelyFetchAllAlbumTracks();
  }

  void _recursivelyFetchAllAlbumFavorites() {
    final AlbumDef album = albumDef.value!;
    final List<String> uris = [];
    int startIndex = 0;

    // This means we are doing this for the first time
    // So we need to add the Album URI in it too
    if (albumTrackFavorites.isEmpty) {
      uris.add(album.uri);
      startIndex = 0;
    } else {
      startIndex = albumTrackFavorites.length - 1;
    }

    for (int i = startIndex; i < album.tracks.tracks.length; i++) {
      final track = album.tracks.tracks[i];
      uris.add(track.uri);

      if (uris.length >= UserService.MaxFavoritesInBatch) {
        break;
      }
    }

    // This means we reached the end of the current batch of URIs to check...
    if (uris.isEmpty) {
      return;
    }

    _userService.checkItemsInLibrary(uris, _handleCheckItemsInLibrary);
  }

  void _handleCheckItemsInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    for (var item in isFavorite) {
      albumTrackFavorites.add(item as bool);
    }
    albumFavoritesUpdated.notify();

    _recursivelyFetchAllAlbumFavorites();
  }

  void _recursivelyFetchAllAlbumTracks() {
    final AlbumDef album = albumDef.value!;
    final String nextPageUrl = album.tracks.nextPageAdditionalTrackDetailsUrl;
    if (nextPageUrl.isEmpty) {
      return;
    }

    _albumService.getAlbumTracksFromUrl(nextPageUrl, _handleAlbumTracksFetched);
  }

  void _handleAlbumTracksFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumTracksDef albumTracks = AlbumTracksDef.fromJson(response!.data);
    albumDef.value!.tracks.tracks.addAll(albumTracks.tracks);

    albumDef.value!.tracks.previousPageAdditionalTrackDetailsUrl = albumTracks.previousPageAdditionalTrackDetailsUrl;
    albumDef.value!.tracks.nextPageAdditionalTrackDetailsUrl = albumTracks.nextPageAdditionalTrackDetailsUrl;
    _recursivelyFetchAllAlbumTracks();
  }
}

class AlbumFavoritesUpdated extends ChangeNotifier {
  void notify() {
    // This is terribly wrong but it is fine in this case...
    notifyListeners();
  }
}
