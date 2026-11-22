import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/search/search_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';

class SSearchController {
  // Constants
  static const String _SearchControllerRpcKey = "SearchControllerRpc";

  // Services
  late final RpcService _rpcService;

  // Data
  ValueNotifier<SearchDef?> searchData = ValueNotifier<SearchDef?>(null);

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_SearchControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    _rpcService = RpcService();

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    searchData.dispose();
    _rpcService.cancelRequests(_SearchControllerRpcKey);
  }

  void search(String query) {
    final String jsonData = File(AssetValues.SearchAsset).readAsStringSync();
    final SearchDef searchData = SearchDef.fromJson(jsonDecode(jsonData));
    this.searchData.value = searchData;
  }

  void clearSearchData() {
    searchData.value = null;
  }
}
