import 'package:idk_some_flutter_app/data/artist/artist_def.dart';

class ArtistSearchDef {
  final String additionalArtistDetailsUrl;
  String nextPageAdditionalArtistDetailsUrl = "";
  String previousPageAdditionalArtistDetailsUrl = "";
  final List<ArtistDef> artists;

  ArtistSearchDef({required this.additionalArtistDetailsUrl, required this.artists});
}
