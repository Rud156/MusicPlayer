import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class TrackService {
  // Singleton
  static TrackService? _instance;

  // Private Constructor
  TrackService._();

  // Factory Constructor
  factory TrackService() {
    _instance ??= TrackService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyTrackUrl = "${SpotifyUrlService.ApiBase}/tracks";

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void getTrackDetails(String trackId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String trackDetailsUrl = "$_SpotifyTrackUrl/$trackId";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: trackDetailsUrl,
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }

  // NOTE: This is deprecated but still works for now...
  void getTrackRecommendations(
    List<String> seedArtists,
    List<String> seedGenres,
    List<String> seedTracks,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final String trackRecommendationsUrl = "${SpotifyUrlService.ApiBase}/recommendations";

    final StringBuffer queryParams = StringBuffer();
    queryParams.write("seed_artists=${seedArtists.join(',')}&");
    queryParams.write("seed_genres=${seedGenres.join(',')}&");
    queryParams.write("seed_tracks=${seedTracks.join(',')}&");

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: "$trackRecommendationsUrl?${queryParams.toString()}",
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
