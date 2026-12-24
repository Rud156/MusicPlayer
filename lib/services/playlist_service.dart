import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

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
  static const Duration _DefaultPlaylistCacheDuration = Duration(minutes: ClockUtils.MinutesInHour);

  // Services
  late final RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {}

  void getPlaylistDetails(
    String rpcKey,
    String playlistId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistDetailsUrl = "$_SpotifyPlaylistUrl/$playlistId";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: playlistDetailsUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultPlaylistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void changePlaylistDetails(
    String rpcKey,
    String playlistId,
    String name,
    String description,
    bool isPublic,
    bool isCollaborative,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistDetailsUrl = "$_SpotifyPlaylistUrl/$playlistId";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url: playlistDetailsUrl,

      jsonData: {"name": name, "description": description, "public": isPublic, "collaborative": isCollaborative},
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylistItems(
    String rpcKey,
    String playlistId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: playlistItemsUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultPlaylistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getPlaylistItemsFromUrl(
    String rpcKey,
    String playlistTrackUrl,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: playlistTrackUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultPlaylistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void addPlaylistItems(
    String rpcKey,
    String playlistId,
    List<String> trackIds,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.POST,
      url: playlistItemsUrl,

      jsonData: {"uris": trackIds.map((id) => "spotify:track:$id").toList()},
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void addPlaylistCustomImages(
    String rpcKey,
    String playlistId,
    String base64Image,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistCustomImageUrl = "$_SpotifyPlaylistUrl/$playlistId/images";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url: playlistCustomImageUrl,
      contentType: "image/jpeg",
      data: base64Image,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void updatePlaylistItems(
    String rpcKey,
    String playlistId,
    int rangeStart,
    int insertBefore,
    int rangeLength,
    String snapshotId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url: playlistItemsUrl,

      jsonData: {
        "range_start": rangeStart,
        "insert_before": insertBefore,
        "range_length": rangeLength,
        "snapshot_id": snapshotId,
      },
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void removePlaylistItems(
    String rpcKey,
    String playlistId,
    List<String> trackIds,
    String snapshotId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String playlistItemsUrl = "$_SpotifyPlaylistUrl/$playlistId/items";

    final List<Object> itemsList = trackIds.map((id) => {"uri": "spotify:track:$id"}).toList();

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.DELETE,
      url: playlistItemsUrl,
      cacheDuration: _DefaultPlaylistCacheDuration,

      jsonData: {"items": itemsList, "snapshot_id": snapshotId},
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
