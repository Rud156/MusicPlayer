import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';

class ArtistAlbumDef {
  final String additionalAlbumDetailsUrl;
  String nextPageAdditionalAlbumDetailsUrl = "";
  String previousPageAdditionalAlbumDetailsUrl = "";
  final List<AlbumLiteDef> albums;

  ArtistAlbumDef({required this.additionalAlbumDetailsUrl, required this.albums});

  factory ArtistAlbumDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalAlbumDetailsUrl,
      "next": final String jNextPageAdditionalAlbumDetailsUrl,
      "previous": final String jPreviousPageAdditionalAlbumDetailsUrl,
      "albums": final List<Map<String, Object>> jAlbums,
    }) {
      final ArtistAlbumDef artistAlbumDef = ArtistAlbumDef(
        additionalAlbumDetailsUrl: jAdditionalAlbumDetailsUrl,
        albums: jAlbums.map((album) => AlbumLiteDef.fromSpotifyJson(album)).toList(),
      );

      artistAlbumDef.nextPageAdditionalAlbumDetailsUrl = jNextPageAdditionalAlbumDetailsUrl;
      artistAlbumDef.previousPageAdditionalAlbumDetailsUrl = jPreviousPageAdditionalAlbumDetailsUrl;

      return artistAlbumDef;
    } else {
      throw FormatException("Invalid JSON format for ArtistAlbumDef");
    }
  }
}
