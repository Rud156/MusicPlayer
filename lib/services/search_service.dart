import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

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
  static const Duration _DefaultSearchCacheDuration = Duration(minutes: ClockUtils.MinutesInHour);
  static const int _DefaultSearchLimit = 10;

  // Services
  late final RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {}

  void search(
    String rpcKey,
    String query,
    List<String> itemFilters,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback, {
    int limit = _DefaultSearchLimit,
  }) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifySearchUrl,
      rpcKey: rpcKey,
      finishedCallback: finishedCallback,
      cacheDuration: _DefaultSearchCacheDuration,
      queryParameters: {"q": query, "type": itemFilters.join(","), "limit": limit},
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
