import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';

class AlbumSearchDef {
  final String additionalAlbumDetailsUrl;
  String nextPageAdditionalAlbumDetailsUrl = "";
  String previousPageAdditionalAlbumDetailsUrl = "";
  final List<AlbumLiteDef> albums;

  AlbumSearchDef({required this.additionalAlbumDetailsUrl, required this.albums});
}
