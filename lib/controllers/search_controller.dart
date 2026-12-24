import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/data/search/search_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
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

  // Search Favorites
  ValueNotifier<bool> searchFavoritesUpdated = ValueNotifier<bool>(false);
  Map<String, bool> searchItemFavorites = {};
  bool _isFetchingFavorites = false;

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

    searchFavoritesUpdated.dispose();

    _rpcService.cancelRequests(rpcKey);
  }

  void search(String query, List<String> itemFilters) {
    if (query.isEmpty || itemFilters.isEmpty) {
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

    _fetchAllSearchItemFavorites();
  }

  bool isSearchItemFavorited(String itemUri) {
    return searchItemFavorites[itemUri] ?? false;
  }

  void toggleSearchItemFavorite(String itemUri) {
    searchItemFavorites[itemUri] = !searchItemFavorites[itemUri]!;
    searchFavoritesUpdated.value = !searchFavoritesUpdated.value;

    if (searchItemFavorites[itemUri]!) {
      _userService.saveItemsToLibrary(rpcKey, [itemUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [itemUri], null);
    }
  }

  void _fetchAllSearchItemFavorites() {
    if (_isFetchingFavorites) {
      return;
    }

    final int totalTracks = searchData.value!.tracks != null ? searchData.value!.tracks!.tracks.length : 0;
    final int totalArtists = searchData.value!.artists != null ? searchData.value!.artists!.artists.length : 0;
    final int totalAlbums = searchData.value!.albums != null ? searchData.value!.albums!.albums.length : 0;
    final int totalPlaylists = searchData.value!.playlists != null ? searchData.value!.playlists!.playlist.length : 0;
    final int totalItems = totalTracks + totalArtists + totalAlbums + totalPlaylists;
    assert(
      totalItems <= UserService.MaxFavoritesInBatch,
      "Total items exceed the maximum allowed favorites in a batch...",
    );

    final List<String> uris = [];
    if (searchData.value!.tracks != null) {
      for (int i = 0; i < searchData.value!.tracks!.tracks.length; i++) {
        final TrackDef track = searchData.value!.tracks!.tracks[i];
        uris.add(track.uri);
      }
    }

    if (searchData.value!.artists != null) {
      for (int i = 0; i < searchData.value!.artists!.artists.length; i++) {
        final ArtistDef artist = searchData.value!.artists!.artists[i];
        uris.add(artist.uri);
      }
    }

    if (searchData.value!.albums != null) {
      for (int i = 0; i < searchData.value!.albums!.albums.length; i++) {
        final AlbumLiteDef album = searchData.value!.albums!.albums[i];
        uris.add(album.uri);
      }
    }

    if (searchData.value!.playlists != null) {
      for (int i = 0; i < searchData.value!.playlists!.playlist.length; i++) {
        final PlaylistLiteDef playlist = searchData.value!.playlists!.playlist[i];
        uris.add(playlist.uri);
      }
    }

    _isFetchingFavorites = true;
    _userService.checkItemsInLibrary(rpcKey, uris, _handleCheckItemsInLibrary);
  }

  void _handleCheckItemsInLibrary(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    int index = 0;

    if (searchData.value!.tracks != null) {
      for (int i = 0; i < searchData.value!.tracks!.tracks.length; i++) {
        final TrackDef track = searchData.value!.tracks!.tracks[i];
        searchItemFavorites[track.uri] = isFavorite[index++] as bool;
      }
    }

    if (searchData.value!.albums != null) {
      for (int i = 0; i < searchData.value!.albums!.albums.length; i++) {
        final AlbumLiteDef album = searchData.value!.albums!.albums[i];
        searchItemFavorites[album.uri] = isFavorite[index++] as bool;
      }
    }

    if (searchData.value!.artists != null) {
      for (int i = 0; i < searchData.value!.artists!.artists.length; i++) {
        final ArtistDef artist = searchData.value!.artists!.artists[i];
        searchItemFavorites[artist.uri] = isFavorite[index++] as bool;
      }
    }

    if (searchData.value!.playlists != null) {
      for (int i = 0; i < searchData.value!.playlists!.playlist.length; i++) {
        final PlaylistLiteDef playlist = searchData.value!.playlists!.playlist[i];
        searchItemFavorites[playlist.uri] = isFavorite[index++] as bool;
      }
    }

    searchFavoritesUpdated.value = !searchFavoritesUpdated.value;
    _isFetchingFavorites = false;
  }
}
