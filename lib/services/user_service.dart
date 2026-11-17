import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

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
  static const int MaxFavoritesInBatch = 40;
  static const String _SpotifyUserUrl = "${SpotifyUrlService.ApiBase}/me";
  static const String _SpotifyLibraryUrl = "$_SpotifyUserUrl/library";
  static const String _SpotifyUsersUrl = "${SpotifyUrlService.ApiBase}/users";
  static const String _SpotifyUserPlaylistsUrl = "$_SpotifyUserUrl/playlists";

  // Services
  late final RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {}

  void getProfile(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: _SpotifyUserUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  //=======================================================
  // Common Library Actions
  //=======================================================

  void getTopItems(String rpcKey, String type, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String userTopItemsUrl = "$_SpotifyUserUrl/top/$type";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: userTopItemsUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void checkItemsInLibrary(
    String rpcKey,
    List<String> itemUris,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemUris.join(','));

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: "$_SpotifyLibraryUrl/contains?${queryParams.toString()}",

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void saveItemsToLibrary(
    String rpcKey,
    List<String> itemUris,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemUris.join(","));

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url: "$_SpotifyLibraryUrl?${queryParams.toString()}",

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void removeItemsFromLibrary(
    String rpcKey,
    List<String> itemUris,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    // Setup Query Params here...
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("uris=");
    queryParams.write(itemUris.join(","));

    // Final URL String...
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.DELETE,
      url: "$_SpotifyLibraryUrl?${queryParams.toString()}",

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  //=======================================================
  // Albums
  //=======================================================

  void getUserSavedAlbums(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String savedAlbumsUrl = "$_SpotifyUserUrl/albums";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: savedAlbumsUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  //=======================================================
  // Artists
  //=======================================================

  void getFollowedArtists(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String followedArtistUrl = "$_SpotifyUserUrl/following?type=${SpotifyItemTypesDef.Artist}";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: followedArtistUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  //=======================================================
  // Tracks
  //=======================================================

  void getSavedTracks(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String savedTracksUrl = "$_SpotifyUserUrl/tracks";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: savedTracksUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  //=======================================================
  // Playlists
  //=======================================================

  void createPlaylist(
    String rpcKey,
    String name,
    String description,
    bool isPublic,
    bool isCollaborative,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.POST,
      url: _SpotifyUserPlaylistsUrl,

      jsonData: {"name": name, "description": description, "public": isPublic, "collaborative": isCollaborative},
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylists(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: _SpotifyUserPlaylistsUrl,

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylistsWithUserId(
    String rpcKey,
    String userId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String savedPlaylistsUrl = "$_SpotifyUsersUrl/$userId/playlists";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: savedPlaylistsUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
