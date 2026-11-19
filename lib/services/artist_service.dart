import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

class ArtistService {
  // Singleton
  static ArtistService? _instance;

  // Private Constructor
  ArtistService._();

  // Factory Constructor
  factory ArtistService() {
    _instance ??= ArtistService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyArtistUrl = "${SpotifyUrlService.ApiBase}/artists";
  static const Duration _DefaultArtistCacheDuration = Duration(minutes: ClockUtils.MinutesInHour);

  // Services
  late final RpcService _rpcService;

  String getSpotifyArtistAlbumsUrl(String artistId) {
    return "$_SpotifyArtistUrl/$artistId/albums";
  }

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {}

  void getArtistDetails(
    String rpcKey,
    String artistId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String artistDetailsUrl = "$_SpotifyArtistUrl/$artistId";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: artistDetailsUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultArtistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getArtistAlbums(
    String rpcKey,
    String artistId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String artistAlbumsUrl = "$_SpotifyArtistUrl/$artistId/albums";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: artistAlbumsUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultArtistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getArtistAlbumsFromUrl(
    String rpcKey,
    String artistAlbumsUrl,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: artistAlbumsUrl,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultArtistCacheDuration,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
