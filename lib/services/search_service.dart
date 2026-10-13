import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';

class SearchService {
  static const String _SpotifySearchUrl = "${SpotifyUrlService.ApiBase}/search";

  // Services
  late final RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void search(String query, void Function(Response<dynamic>)? finishedCallback) {
    final StringBuffer queryParams = StringBuffer();
    queryParams.write("q=$query&");
    queryParams.write(
      "type=${SpotifyItemTypesDef.Track},${SpotifyItemTypesDef.Album},${SpotifyItemTypesDef.Artist},${SpotifyItemTypesDef.Playlist}",
    );

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: "$_SpotifySearchUrl?${queryParams.toString()}",
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
