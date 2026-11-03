import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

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

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void getArtistDetails(String artistId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String artistDetailsUrl = "$_SpotifyArtistUrl/$artistId";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: artistDetailsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  void getArtistAlbums(String artistId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String artistAlbumsUrl = "$_SpotifyArtistUrl/$artistId/albums";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: artistAlbumsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // NOTE: This is deprecated but still works for now...
  void getArtistTopTracks(
    String artistId,
    String countryCode,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String artistTopTracksUrl = "$_SpotifyArtistUrl/$artistId/top-tracks";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: artistTopTracksUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // NOTE: This is deprecated but still works for now...
  void getArtistRelatedArtists(String artistId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String artistRelatedArtistsUrl = "$_SpotifyArtistUrl/$artistId/related-artists";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: artistRelatedArtistsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
