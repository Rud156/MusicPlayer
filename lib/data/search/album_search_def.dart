import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';

class AlbumSearchDef {
  final String additionalAlbumDetailsUrl;
  String nextPageAdditionalAlbumDetailsUrl = "";
  String previousPageAdditionalAlbumDetailsUrl = "";
  final List<AlbumLiteDef> albums;

  AlbumSearchDef({required this.additionalAlbumDetailsUrl, required this.albums});

  factory AlbumSearchDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "href": final String jAdditionalAlbumDetailsUrl,
      "next": final String? jNextPageAdditionalAlbumDetailsUrl,
      "previous": final String? jPreviousPageAdditionalAlbumDetailsUrl,
      "items": final List<Map<String, Object>> jAlbums,
    }) {
      final AlbumSearchDef albumSearchDef = AlbumSearchDef(
        additionalAlbumDetailsUrl: jAdditionalAlbumDetailsUrl,
        albums: jAlbums.map((albumJson) => AlbumLiteDef.fromSpotifyJson(albumJson)).toList(),
      );

      albumSearchDef.nextPageAdditionalAlbumDetailsUrl = jNextPageAdditionalAlbumDetailsUrl ?? "";
      albumSearchDef.previousPageAdditionalAlbumDetailsUrl =
          jPreviousPageAdditionalAlbumDetailsUrl ?? "";

      return albumSearchDef;
    } else {
      throw FormatException("Invalid JSON format for AlbumSearchDef");
    }
  }
}
