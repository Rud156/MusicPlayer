import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class SearchService {
  // Singleton
  static SearchService? _instance;

  // Private Constructor
  SearchService._();

  // Factory Constructor
  factory SearchService() {
    _instance ??= SearchService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifySearchUrl = "${SpotifyUrlService.ApiBase}/search";

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }

  void search(String query, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("q=$query&");
    queryParams.write(
      "type=${SpotifyItemTypesDef.Track},${SpotifyItemTypesDef.Album},${SpotifyItemTypesDef.Artist},${SpotifyItemTypesDef.Playlist}",
    );

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: "$_SpotifySearchUrl?${queryParams.toString()}",
      urlOptions: _rpcService!.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService!.queue(rpcData: rpcData);
  }
}
