import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class UserService {
  static const String _SpotifyUserUrl = "${SpotifyUrlService.ApiBase}/me";
  static const String _SpotifyUserPlaylistsUrl = "${SpotifyUrlService.ApiBase}/users";

  // Services
  late final RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void getProfile(void Function(Response<dynamic>)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifyUserUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getTopItems(String type, void Function(Response<dynamic>)? finishedCallback) {
    final String userTopItemsUrl = "$_SpotifyUserUrl/top/$type";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: userTopItemsUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getFollowedArtists(void Function(Response<dynamic>)? finishedCallback) {
    final String followedArtistUrl =
        "$_SpotifyUserUrl/following?type=${SpotifyItemTypesDef.Artist}";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: followedArtistUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getSavedTracks(void Function(Response<dynamic>)? finishedCallback) {
    final String savedTracksUrl = "$_SpotifyUserUrl/tracks";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedTracksUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylists(void Function(Response<dynamic>)? finishedCallback) {
    final String savedPlaylistsUrl = "$_SpotifyUserUrl/playlists";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedPlaylistsUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylistsWithUserId(String userId, void Function(Response<dynamic>)? finishedCallback) {
    final String savedPlaylistsUrl = "$_SpotifyUserPlaylistsUrl/$userId/playlists";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedPlaylistsUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
