import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class PlaylistService {
  // Singleton
  static PlaylistService? _instance;

  // Private Constructor
  PlaylistService._();

  // Factory Constructor
  factory PlaylistService() {
    _instance ??= PlaylistService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyPlaylistUrl = "${SpotifyUrlService.ApiBase}/playlists";

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void getPlaylistDetails(String playlistId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String playlistDetailsUrl = "$_SpotifyPlaylistUrl/$playlistId";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: playlistDetailsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void changePlaylistDetails(
    String playlistId,
    String name,
    String description,
    bool isPublic,
    bool isCollaborative,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistDetailsUrl = "$_SpotifyPlaylistUrl/$playlistId";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url: playlistDetailsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      jsonData: {"name": name, "description": description, "public": isPublic, "collaborative": isCollaborative},
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getPlaylistItems(String playlistId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: playlistItemsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void addPlaylistItems(
    String playlistId,
    List<String> trackIds,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: playlistItemsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      jsonData: {"uris": trackIds.map((id) => "spotify:track:$id").toList()},
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void addPlaylistCustomImages(
    String playlistId,
    String base64Image,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistCustomImageUrl = "$_SpotifyPlaylistUrl/$playlistId/images";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url: playlistCustomImageUrl,
      urlOptions: _rpcService!.getCustomSpotifyHeader(contentType: "image/jpeg"),
      data: base64Image,
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void updatePlaylistItems(
    String playlistId,
    int rangeStart,
    int insertBefore,
    int rangeLength,
    String snapshotId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url: playlistItemsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      jsonData: {
        "range_start": rangeStart,
        "insert_before": insertBefore,
        "range_length": rangeLength,
        "snapshot_id": snapshotId,
      },
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void removePlaylistItems(
    String playlistId,
    List<String> trackIds,
    String snapshotId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";

    final List<Object> itemsList = trackIds.map((id) => {"uri": "spotify:track:$id"}).toList();

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.DELETE,
      url: playlistItemsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      jsonData: {"items": itemsList, "snapshot_id": snapshotId},
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // NOTE: This is deprecated but still works for now...
  void getFeaturedPlaylists(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String featuredPlaylistsUrl = "${SpotifyUrlService.ApiBase}/browse/featured-playlists";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: featuredPlaylistsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
