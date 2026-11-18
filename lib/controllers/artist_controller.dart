import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/artist/artist_album_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:material_ui/material_ui.dart';

class ArtistController {
  // Constants
  static const String _ArtistControllerRpcKey = "ArtistControllerRpc";

  // Services
  late final ArtistService _artistService;
  late final UserService _userService;

  // Main Data
  ValueNotifier<ArtistDef?> artistDef = ValueNotifier<ArtistDef?>(null);
  ValueNotifier<bool> isFollowingArtist = ValueNotifier<bool>(false);
  ValueNotifier<List<ArtistAlbumDef>> artistAlbums = ValueNotifier<List<ArtistAlbumDef>>([]);

  // Additional Data
  ValueNotifier<List<ArtistDef>> additionalArtistsDef = ValueNotifier<List<ArtistDef>>([]);

  void initialize() {
    _artistService = ArtistService();
    _userService = UserService();
  }

  void deinitialize() {
    artistDef.dispose();
    additionalArtistsDef.dispose();
  }

  void fetchArtistDetails(String artistId) {
    _artistService.getArtistDetails(_ArtistControllerRpcKey, artistId, _handleArtistDetailsFetched);
  }

  void fetchMultipleArtists(List<String> artistIds) {
    for (final artistId in artistIds) {
      _artistService.getArtistDetails(_ArtistControllerRpcKey, artistId, _handleMultipleArtistsFetched);
    }
  }

  void fetchArtistFavorite(String artistUri) {
    _userService.checkItemsInLibrary(_ArtistControllerRpcKey, [artistUri], _handleArtistFavoriteFetched);
  }

  void toggleArtistSaveToLibrary(String artistUri) {
    isFollowingArtist.value = !isFollowingArtist.value;

    if (isFollowingArtist.value) {
      _userService.saveItemsToLibrary(_ArtistControllerRpcKey, [artistUri], null);
    } else {
      _userService.removeItemsFromLibrary(_ArtistControllerRpcKey, [artistUri], null);
    }
  }

  void recursivelyFetchAllArtistAlbums(String artistId) {
    _artistService.getArtistAlbums(_ArtistControllerRpcKey, artistId, _handleArtistAlbumsFetched);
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
    additionalArtistsDef.value = [...additionalArtistsDef.value, artist];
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

    final ArtistAlbumDef artistAlbums = ArtistAlbumDef.fromJson(response!.data);

  }
}
