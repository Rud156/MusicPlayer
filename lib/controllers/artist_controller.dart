import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_album_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_context_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:material_ui/material_ui.dart';

class ArtistController {
  // Constants
  static const Duration LatestAlbumThreshold = Duration(days: ClockUtils.DaysInMonth * 6);
  static const String _ArtistControllerRpcKey = "ArtistControllerRpc";
  static const int _ArtistAlbumRedirectFollowCount = 4;

  // Services
  late final ArtistService _artistService;
  late final RpcService _rpcService;
  late final UserService _userService;

  // Controllers
  late final PlayerController _playerController;

  // Main Data
  ValueNotifier<ArtistDef?> artistDef = ValueNotifier<ArtistDef?>(null);
  ValueNotifier<bool> isFollowingArtist = ValueNotifier<bool>(false);
  ValueNotifier<bool> artistAlbumsUpdated = ValueNotifier<bool>(false);
  ValueNotifier<bool> isFetchingArtistAlbums = ValueNotifier<bool>(false);
  List<AlbumLiteDef> artistAlbums = [];
  String artistAlbumNextPageUrl = "";
  int _artistAlbumsRedirectFollowCount = 0;

  // Additional Data
  ValueNotifier<int> additionalArtistsCount = ValueNotifier<int>(0);
  List<ArtistDef> additionalArtists = [];

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_ArtistControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    _artistService = ArtistService();
    _rpcService = RpcService();
    _userService = UserService();

    _playerController = PlayerService().playerController;

    _rpcKeyUid = CommonUtils.generateUid();
  }

  void deinitialize() {
    artistDef.dispose();
    isFollowingArtist.dispose();
    artistAlbumsUpdated.dispose();
    isFetchingArtistAlbums.dispose();

    additionalArtistsCount.dispose();

    _rpcService.cancelRequests(rpcKey);
  }

  void fetchArtistDetails(String artistId) {
    _artistService.getArtistDetails(rpcKey, artistId, _handleArtistDetailsFetched);
  }

  void fetchMultipleArtists(List<String> artistIds) {
    additionalArtists.clear();
    additionalArtistsCount.value = 0;

    for (final artistId in artistIds) {
      _artistService.getArtistDetails(rpcKey, artistId, _handleMultipleArtistsFetched);
    }
  }

  void fetchArtistFavorite(String artistUri) {
    _userService.checkItemsInLibrary(rpcKey, [artistUri], _handleArtistFavoriteFetched);
  }

  void toggleArtistSaveToLibrary(String artistUri) {
    isFollowingArtist.value = !isFollowingArtist.value;

    if (isFollowingArtist.value) {
      _userService.saveItemsToLibrary(rpcKey, [artistUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [artistUri], null);
    }
  }

  void fetchArtistAlbums(String artistId) {
    artistAlbumsUpdated.value = !artistAlbumsUpdated.value;
    artistAlbums.clear();

    _artistAlbumsRedirectFollowCount = 0;
    artistAlbumNextPageUrl = _artistService.getSpotifyArtistAlbumsUrl(artistId);

    // for (int i = 0; i < AssetValues.TemporaryAssets.length; i++) {
    //   final String jsonData = File(AssetValues.TemporaryAssets[i]).readAsStringSync();
    //   final ArtistAlbumDef artistAlbumsData = ArtistAlbumDef.fromJson(jsonDecode(jsonData));
    //   artistAlbums.addAll(artistAlbumsData.albums);
    //   _sortArtistAlbums();
    //   artistAlbumsUpdated.value = !artistAlbumsUpdated.value;
    // }

    _recursivelyFetchAllArtistAlbums();
  }

  void resumeFetchingArtistAlbums() {
    _recursivelyFetchAllArtistAlbums();
  }

  void toggleFollowArtist() {
    isFollowingArtist.value = !isFollowingArtist.value;

    if (isFollowingArtist.value) {
      _userService.saveItemsToLibrary(rpcKey, [artistDef.value!.uri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [artistDef.value!.uri], null);
    }
  }

  void togglePlayPauseArtist() {}

  bool isNowPlayingCurrentArtist(String artistUri) {
    final PlayerStateDef? playerStateDef = _playerController.playerStateModel.playerStateDef;
    if (playerStateDef == null) {
      return false;
    }

    final SpotifyContextDef? contextDef = playerStateDef.context;
    if (contextDef == null) {
      return false;
    }

    return contextDef.uri == artistUri;
  }

  void _sortArtistAlbums() {
    artistAlbums.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
  }

  void _recursivelyFetchAllArtistAlbums() {
    if (artistAlbumNextPageUrl.isEmpty || _artistAlbumsRedirectFollowCount == _ArtistAlbumRedirectFollowCount) {
      _artistAlbumsRedirectFollowCount = 0;
      return;
    }

    _artistAlbumsRedirectFollowCount += 1;
    isFetchingArtistAlbums.value = true;
    _artistService.getArtistAlbumsFromUrl(rpcKey, artistAlbumNextPageUrl, _handleArtistAlbumsFetched);
  }

  void _handleArtistDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      // Handle error
      return;
    }

    final ArtistDef artist = ArtistDef.fromJson(response!.data);
    artistDef.value = artist;
  }

  void _handleMultipleArtistsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      // Handle error
      return;
    }

    final ArtistDef artist = ArtistDef.fromJson(response!.data);
    additionalArtists.add(artist);
    additionalArtistsCount.value = additionalArtists.length;
  }

  void _handleArtistFavoriteFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final bool isFavorite = response!.data[0] as bool;
    isFollowingArtist.value = isFavorite;
  }

  void _handleArtistAlbumsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final ArtistAlbumDef artistAlbumsData = ArtistAlbumDef.fromJson(response!.data);
    artistAlbums.addAll(artistAlbumsData.albums);

    _sortArtistAlbums();

    artistAlbumsUpdated.value = !artistAlbumsUpdated.value;
    artistAlbumNextPageUrl = artistAlbumsData.nextPageAdditionalAlbumDetailsUrl;
    isFetchingArtistAlbums.value = false;

    _recursivelyFetchAllArtistAlbums();
  }
}
