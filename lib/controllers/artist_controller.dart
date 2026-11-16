import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:material_ui/material_ui.dart';

class ArtistController {
  // Services
  late final ArtistService _artistService;

  // Data
  ValueNotifier<ArtistDef?> artistDef = ValueNotifier<ArtistDef?>(null);
  ValueNotifier<List<ArtistDef>> additionalArtistsDef = ValueNotifier<List<ArtistDef>>([]);

  void initialize() {
    _artistService = ArtistService();
  }

  void deinitialize() {
    artistDef.dispose();
    additionalArtistsDef.dispose();
  }

  void fetchArtistDetails(String artistId) {
    _artistService.getArtistDetails(artistId, _handleArtistDetailsFetched);
  }

  void fetchMultipleArtists(List<String> artistIds) {
    for (final artistId in artistIds) {
      _artistService.getArtistDetails(artistId, _handleMultipleArtistsFetched);
    }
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
}
