import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistController {
  // Constants
  static const String _PlaylistControllerRpcKey = "PlaylistControllerRpc";

  // Services
  late final PlaylistService _playlistService;
  late final RpcService _rpcService;
  late final UserService _userService;

  // Main Data
  ValueNotifier<bool> isFollowingPlaylist = ValueNotifier<bool>(false);

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_PlaylistControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    _playlistService = PlaylistService();
    _rpcService = RpcService();
    _userService = UserService();

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    isFollowingPlaylist.dispose();

    _rpcService.cancelRequests(rpcKey);
  }
}
