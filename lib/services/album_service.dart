import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class AlbumService {
  // Singleton
  static AlbumService? _instance;

  // Private Constructor
  AlbumService._();

  // Factory Constructor
  factory AlbumService() {
    _instance ??= AlbumService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyAlbumUrl = "${SpotifyUrlService.ApiBase}/albums";
  static const String _SpotifyNewReleasesUrl = "${SpotifyUrlService.ApiBase}/browse/new-releases";

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void getAlbumDetails(String albumId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String albumDetailsUrl = "$_SpotifyAlbumUrl/$albumId";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: albumDetailsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getMultipleAlbums(List<String> albumIds, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String multipleAlbumsUrl = "$_SpotifyAlbumUrl?ids=${albumIds.join(',')}";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: multipleAlbumsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getAlbumTracks(String albumId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String albumTracksUrl = "$_SpotifyAlbumUrl/$albumId/tracks";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: albumTracksUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // NOTE: This is deprecated but still works for now...
  void getNewReleases(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifyNewReleasesUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
