import 'package:dio/src/response.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_tracks_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistController {
  // Constants
  static const String _PlaylistControllerRpcKey = "PlaylistControllerRpc";
  static const int _MaxPlaylistTrackRedirects = 4;

  // Controllers
  late final PlayerController _playerController;

  // Services
  late final PlaylistService _playlistService;
  late final RpcService _rpcService;
  late final UserService _userService;

  // Data
  ValueNotifier<PlaylistDef?> playlistDef = ValueNotifier<PlaylistDef?>(null);
  ValueNotifier<bool> isPlaylistSavedToLibrary = ValueNotifier<bool>(false);

  // Playlist Tracks
  ValueNotifier<int> playlistTracksCount = ValueNotifier<int>(0);
  int _playlistTrackRedirects = 0;
  String playlistNextPageUrl = "";
  ValueNotifier<bool> isFetchingPlaylistTracks = ValueNotifier<bool>(false);

  // Playlist Favorites
  ValueNotifier<bool> playlistFavoriteUpdated = ValueNotifier<bool>(false);
  List<bool> playlistFavorites = [];
  bool _isFetchingFavorites = false;

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_PlaylistControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    _playlistService = PlaylistService();
    _rpcService = RpcService();
    _userService = UserService();

    _playerController = PlayerService().playerController;

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    _rpcService.cancelRequests(rpcKey);
  }

  bool isTrackFavorited(int trackIndex) {
    if (trackIndex < 0 || trackIndex >= playlistFavorites.length) {
      return false;
    }

    return playlistFavorites[trackIndex];
  }

  void fetchPlaylistDetails(String playlistId) {
    _playlistService.getPlaylistDetails(rpcKey, playlistId, _handlePlaylistDetailsFetched);
  }

  void togglePlayPausePlaylist() {
    if (playlistDef.value == null) {
      return;
    }

    final bool isPLaylistContext = _playerController.isPlaylistContext(playlistDef.value!.uri);
    if (isPLaylistContext) {
      _playerController.togglePlayback();
    } else {
      final String playlistUri = playlistDef.value!.uri;
      final String trackUri = playlistDef.value!.tracks.tracks.first.track.uri;
      _playerController.startPlaylistPlayback(playlistUri, trackUri);
    }
  }

  void togglePlaylistSaveToLibrary() {
    if (playlistDef.value == null) {
      return;
    }

    isPlaylistSavedToLibrary.value = !isPlaylistSavedToLibrary.value;
    if (isPlaylistSavedToLibrary.value) {
      _userService.saveItemsToLibrary(rpcKey, [playlistDef.value!.uri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [playlistDef.value!.uri], null);
    }
  }

  void togglePlaylistTrackFavorite(int trackIndex) {
    if (playlistDef.value == null || trackIndex < 0 || trackIndex >= playlistDef.value!.tracks.tracks.length) {
      return;
    }

    final String trackUri = playlistDef.value!.tracks.tracks[trackIndex].track.uri;
    playlistFavorites[trackIndex] = !playlistFavorites[trackIndex];
    playlistFavoriteUpdated.value = !playlistFavoriteUpdated.value;

    if (playlistFavorites[trackIndex]) {
      _userService.saveItemsToLibrary(rpcKey, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [trackUri], null);
    }
  }

  void playPlaylistFromTrack(String trackUri) {
    final bool isPlaylistContext = _playerController.isPlaylistContext(playlistDef.value!.uri);

    if (isPlaylistContext) {
      // This means this is the currently playing track...
      // So we only want to toggle playback in this case...
      if (_playerController.playerStateModel.trackUri.value == trackUri) {
        _playerController.togglePlayback();
      } else {
        _playerController.startPlaylistPlayback(playlistDef.value!.uri, trackUri);
      }
    } else {
      _playerController.startPlaylistPlayback(playlistDef.value!.uri, trackUri);
    }
  }

  void addPlaylistToQueue() {
    if (playlistDef.value == null) {
      return;
    }

    for (final track in playlistDef.value!.tracks.tracks) {
      _playerController.addItemToQueue(itemUri: track.track.uri);
    }
  }

  void resumeFetchingPlaylistTracks() {
    _recursivelyFetchAllPlaylistTracks();
  }

  void _handlePlaylistDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final PlaylistDef playlist = PlaylistDef.fromJson(response!.data);
    playlistDef.value = playlist;
    playlistTracksCount.value = playlist.tracks.tracks.length;
    playlistFavorites = [];
    playlistFavoriteUpdated.value = !playlistFavoriteUpdated.value;

    _userService.checkItemsInLibrary(rpcKey, [playlist.uri], _handleIsPlaylistInLibrary);

    playlistNextPageUrl = playlist.tracks.nextPageAdditionalTrackDetailsUrl;
    _recursivelyFetchAllPlaylistTracks();
    _recursivelyFetchAllPlaylistFavorites();
  }

  void _handleIsPlaylistInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isInLibrary = response!.data;
    if (isInLibrary.isNotEmpty) {
      isPlaylistSavedToLibrary.value = isInLibrary[0] as bool;
    }
  }

  void _recursivelyFetchAllPlaylistTracks() {
    if (playlistNextPageUrl.isEmpty || _playlistTrackRedirects == _MaxPlaylistTrackRedirects) {
      _playlistTrackRedirects = 0;
      return;
    }

    _playlistTrackRedirects += 1;
    isFetchingPlaylistTracks.value = true;
    _playlistService.getPlaylistItemsFromUrl(rpcKey, playlistNextPageUrl, _handlePlaylistTracksFetched);
  }

  void _recursivelyFetchAllPlaylistFavorites() {
    if (_isFetchingFavorites) {
      return;
    }

    final PlaylistDef playlistDef = this.playlistDef.value!;
    final List<String> uris = [];
    int startIndex = 0;

    // This means we are doing this for the first time...
    if (playlistFavorites.isEmpty) {
      startIndex = 0;
    } else {
      startIndex = playlistFavorites.length;
    }

    for (int i = startIndex; i < playlistDef.tracks.tracks.length; i++) {
      final track = playlistDef.tracks.tracks[i];
      uris.add(track.track.uri);

      if (uris.length >= UserService.MaxFavoritesInBatch) {
        break;
      }
    }

    // This means we reached the end of the current batch of URIs to check...
    if (uris.isEmpty) {
      return;
    }

    _isFetchingFavorites = true;
    _userService.checkItemsInLibrary(rpcKey, uris, _handleCheckItemsInLibrary);
  }

  void _handlePlaylistTracksFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final PlaylistTracksDef albumTracks = PlaylistTracksDef.fromJson(response!.data);
    playlistDef.value!.tracks.tracks.addAll(albumTracks.tracks);
    playlistTracksCount.value = playlistDef.value!.tracks.tracks.length;

    playlistNextPageUrl = albumTracks.nextPageAdditionalTrackDetailsUrl;
    isFetchingPlaylistTracks.value = false;

    _recursivelyFetchAllPlaylistTracks();
    _recursivelyFetchAllPlaylistFavorites();
  }

  void _handleCheckItemsInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    for (var item in isFavorite) {
      playlistFavorites.add(item as bool);
    }
    playlistFavoriteUpdated.value = !playlistFavoriteUpdated.value;

    _isFetchingFavorites = false;
    _recursivelyFetchAllPlaylistFavorites();
  }
}
