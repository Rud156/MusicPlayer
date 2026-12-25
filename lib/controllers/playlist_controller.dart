import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistController {
  // Constants
  static const String _PlaylistControllerRpcKey = "PlaylistControllerRpc";

  // Controllers
  late final PlayerController _playerController;

  // Services
  late final PlaylistService _playlistService;
  late final RpcService _rpcService;

  // Data
  ValueNotifier<PlaylistDef?> playlist = ValueNotifier<PlaylistDef?>(null);
  ValueNotifier<bool> isPlaylistSavedToLibrary = ValueNotifier<bool>(false);

  // Playlist Tracks
  ValueNotifier<int> playlistTracksCount = ValueNotifier<int>(0);
  String playlistNextPageUrl = "";
  ValueNotifier<bool> isFetchingTracks = ValueNotifier<bool>(false);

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

    _playerController = PlayerService().playerController;

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    _rpcService.cancelRequests(rpcKey);
  }

  void fetchPlaylistDetails(String playlistId) {}
}
