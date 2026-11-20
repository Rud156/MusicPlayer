import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/search/search_def.dart';

class SSearchController {
  // Data
  ValueNotifier<SearchDef?> searchData = ValueNotifier<SearchDef?>(null);

  void initialize() {}

  void deinitialize() {
    searchData.dispose();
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
