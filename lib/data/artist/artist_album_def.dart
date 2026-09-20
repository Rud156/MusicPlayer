import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';

class ArtistAlbumDef {
  final String additionalAlbumDetailsUrl;
  String nextPageAdditionalAlbumDetailsUrl = "";
  String previousPageAdditionalAlbumDetailsUrl = "";
  final List<AlbumLiteDef> albums;

  ArtistAlbumDef({required this.additionalAlbumDetailsUrl, required this.albums});
}
