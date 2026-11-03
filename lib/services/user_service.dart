import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class UserService {
  // Singleton
  static UserService? _instance;

  // Private Constructor
  UserService._();

  // Factory Constructor
  factory UserService() {
    _instance ??= UserService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyUserUrl = "${SpotifyUrlService.ApiBase}/me";
  static const String _SpotifyLibraryUrl = "$_SpotifyUserUrl/library";
  static const String _SpotifyUsersUrl = "${SpotifyUrlService.ApiBase}/users";
  static const String _SpotifyUserPlaylistsUrl = "${SpotifyUrlService.ApiBase}/playlists";

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void getProfile(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifyUserUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  //=======================================================
  // Common Library Actions
  //=======================================================

  void getTopItems(String type, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String userTopItemsUrl = "$_SpotifyUserUrl/top/$type";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: userTopItemsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // Note: This does not allow different types just for sanity sake
  // The Spotify URL does allow multiple types in one request but here I have restricted it...
  void checkItemsInLibrary(
    String type,
    List<String> itemIds,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemIds.map((itemId) => "spotify:$type:$itemId").join(','));

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: "$_SpotifyLibraryUrl/contains?${queryParams.toString()}",
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // Note: This does not allow different types just for sanity sake
  // The Spotify URL does allow multiple types in one request but here I have restricted it...
  void saveItemsToLibrary(
    String type,
    List<String> itemIds,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemIds.map((itemId) => "spotify:$type:$itemId").join(","));

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url: "$_SpotifyLibraryUrl?${queryParams.toString()}",
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // Note: This does not allow different types just for sanity sake
  // The Spotify URL does allow multiple types in one request but here I have restricted it...
  void removeItemsFromLibrary(
    String type,
    List<String> itemIds,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemIds.map((itemId) => "spotify:$type:$itemId").join(","));

    // Final URL String...
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.DELETE,
      url: "$_SpotifyLibraryUrl?${queryParams.toString()}",
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  //=======================================================
  // Albums
  //=======================================================

  void getUserSavedAlbums(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String savedAlbumsUrl = "$_SpotifyUserUrl/albums";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedAlbumsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  //=======================================================
  // Artists
  //=======================================================

  void getFollowedArtists(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String followedArtistUrl = "$_SpotifyUserUrl/following?type=${SpotifyItemTypesDef.Artist}";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: followedArtistUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  //=======================================================
  // Tracks
  //=======================================================

  void getSavedTracks(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String savedTracksUrl = "$_SpotifyUserUrl/tracks";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedTracksUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  //=======================================================
  // Playlists
  //=======================================================

  void createPlaylist(
    String name,
    String description,
    bool isPublic,
    bool isCollaborative,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: _SpotifyUserPlaylistsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      jsonData: {"name": name, "description": description, "public": isPublic, "collaborative": isCollaborative},
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getPlaylists(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifyUserPlaylistsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getPlaylistsWithUserId(String userId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String savedPlaylistsUrl = "$_SpotifyUsersUrl/$userId/playlists";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: savedPlaylistsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
