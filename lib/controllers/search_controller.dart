import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/search/search_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/search_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';

class SSearchController {
  // Constants
  static const String _SearchControllerRpcKey = "SearchControllerRpc";

  // Services
  late final RpcService _rpcService;
  late final SearchService _searchService;
  late final UserService _userService;

  // Data
  ValueNotifier<SearchDef?> searchData = ValueNotifier<SearchDef?>(null);
  ValueNotifier<bool> isSearching = ValueNotifier<bool>(false);

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_SearchControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    _rpcService = RpcService();
    _searchService = SearchService();
    _userService = UserService();

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    searchData.dispose();
    isSearching.dispose();

    _rpcService.cancelRequests(rpcKey);
  }

  void search(String query, List<String> itemFilters) {
    if (query.isEmpty) {
      return;
    }

    searchData.value = null;
    isSearching.value = true;

    _searchService.search(rpcKey, query, itemFilters, _handleSearchResponse);
  }

  void clearSearchData() {
    searchData.value = null;
  }

  void _handleSearchResponse(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final SearchDef searchResult = SearchDef.fromJson(response!.data);
    searchData.value = searchResult;
    isSearching.value = false;
  }

  void toggleArtistFollow(String artistUri, bool isFollowing) {
    if (isFollowing) {
      _userService.saveItemsToLibrary(rpcKey, [artistUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [artistUri], null);
    }
  }

  void toggleFavoriteTrack(String trackUri, bool isFavorite) {
    if (isFavorite) {
      _userService.saveItemsToLibrary(rpcKey, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [trackUri], null);
    }
  }
}
