import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_tracks_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_context_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:material_ui/material_ui.dart';

class AlbumController {
  // Constants
  static const String _AlbumControllerRpcKey = "AlbumControllerRpc";

  // Controllers
  late final PlayerController _playerController;

  // Services
  late final AlbumService _albumService;
  late final RpcService _rpcService;
  late final UserService _userService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);
  ValueNotifier<bool> isAlbumFavorite = ValueNotifier<bool>(false);
  ValueNotifier<int> albumTracksCount = ValueNotifier<int>(0);
  ValueNotifier<bool> albumFavoritesUpdated = ValueNotifier<bool>(false);
  List<bool> albumTrackFavorites = [];

  void initialize() {
    _albumService = AlbumService();
    _rpcService = RpcService();
    _userService = UserService();

    _playerController = PlayerService().playerController;
  }

  void deinitialize() {
    albumDef.dispose();
    isAlbumFavorite.dispose();
    albumFavoritesUpdated.dispose();
    albumTracksCount.dispose();

    _rpcService.cancelRequests(_AlbumControllerRpcKey);
  }

  bool isTrackFavorited(int trackIndex) {
    if (trackIndex < 0 || trackIndex >= albumTrackFavorites.length) {
      return false;
    }

    return albumTrackFavorites[trackIndex];
  }

  void fetchAlbumDetails(String albumId) {
    _albumService.getAlbumDetails(_AlbumControllerRpcKey, albumId, _handleAlbumDetailsFetched);
  }

  void toggleTrackFavorite(int trackIndex) {
    if (albumDef.value == null) {
      return;
    }

    final String trackUri = albumDef.value!.tracks.tracks[trackIndex].uri;
    albumTrackFavorites[trackIndex] = !albumTrackFavorites[trackIndex];
    albumFavoritesUpdated.value = !albumFavoritesUpdated.value;

    if (albumTrackFavorites[trackIndex]) {
      _userService.saveItemsToLibrary(_AlbumControllerRpcKey, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(_AlbumControllerRpcKey, [trackUri], null);
    }
  }

  void togglePlayPauseAlbum() {
    if (albumDef.value == null) {
      return;
    }

    final bool isAlbumContext = isNowPlayingContextCurrentAlbum(albumDef.value!.uri);
    if (isAlbumContext) {
      _playerController.togglePlayback();
    } else {
      final String albumUri = albumDef.value!.uri;
      final String trackUri = albumDef.value!.tracks.tracks[0].uri;
      _playerController.startAlbumPlayback(albumUri, trackUri);
    }
  }

  void toggleAlbumSaveToLibrary() {
    if (albumDef.value == null) {
      return;
    }

    isAlbumFavorite.value = !isAlbumFavorite.value;

    if (isAlbumFavorite.value) {
      _userService.saveItemsToLibrary(_AlbumControllerRpcKey, [albumDef.value!.uri], null);
    } else {
      _userService.removeItemsFromLibrary(_AlbumControllerRpcKey, [albumDef.value!.uri], null);
    }
  }

  void playAlbumFromTrack(String trackUri) {
    final bool isAlbumContext = isNowPlayingContextCurrentAlbum(albumDef.value!.uri);

    if (isAlbumContext) {
      // This means this is the currently playing track...
      // So we only want to toggle playback in this case...
      if (_playerController.playerStateModel.trackUri.value == trackUri) {
        _playerController.togglePlayback();
      } else {
        _playerController.startAlbumPlayback(albumDef.value!.uri, trackUri);
      }
    } else {
      _playerController.startAlbumPlayback(albumDef.value!.uri, trackUri);
    }
  }

  bool isNowPlayingContextCurrentAlbum(String albumUri) {
    final PlayerStateDef? playerStateDef = _playerController.playerStateModel.playerStateDef;
    if (playerStateDef == null) {
      return false;
    }

    final SpotifyContextDef? contextDef = playerStateDef.context;
    if (contextDef == null) {
      return false;
    }

    return contextDef.uri == albumUri;
  }

  void addAlbumToQueue() {
    if (albumDef.value == null) {
      return;
    }

    for (final track in albumDef.value!.tracks.tracks) {
      _playerController.addItemToQueue(trackUri: track.uri);
    }
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;
    albumTracksCount.value = 0;
    albumTrackFavorites = [];
    albumFavoritesUpdated.value = !albumFavoritesUpdated.value;

    _userService.checkItemsInLibrary(_AlbumControllerRpcKey, [albumDef.value!.uri], _handleIsAlbumInLibrary);

    _recursivelyFetchAllAlbumFavorites();
    _recursivelyFetchAllAlbumTracks();
  }

  void _handleIsAlbumInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    if (isFavorite.isNotEmpty) {
      isAlbumFavorite.value = isFavorite[0] as bool;
    }
  }

  void _recursivelyFetchAllAlbumFavorites() {
    final AlbumDef album = albumDef.value!;
    final List<String> uris = [];
    int startIndex = 0;

    // This means we are doing this for the first time
    // So we need to add the Album URI in it too
    if (albumTrackFavorites.isEmpty) {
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

    _userService.checkItemsInLibrary(_AlbumControllerRpcKey, uris, _handleCheckItemsInLibrary);
  }

  void _handleCheckItemsInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    for (var item in isFavorite) {
      albumTrackFavorites.add(item as bool);
    }
    albumFavoritesUpdated.value = !albumFavoritesUpdated.value;

    _recursivelyFetchAllAlbumFavorites();
  }

  void _recursivelyFetchAllAlbumTracks() {
    final AlbumDef album = albumDef.value!;
    final String nextPageUrl = album.tracks.nextPageAdditionalTrackDetailsUrl;
    if (nextPageUrl.isEmpty) {
      return;
    }

    _albumService.getAlbumTracksFromUrl(_AlbumControllerRpcKey, nextPageUrl, _handleAlbumTracksFetched);
  }

  void _handleAlbumTracksFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumTracksDef albumTracks = AlbumTracksDef.fromJson(response!.data);
    albumDef.value!.tracks.tracks.addAll(albumTracks.tracks);
    albumTracksCount.value = albumDef.value!.tracks.tracks.length;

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
