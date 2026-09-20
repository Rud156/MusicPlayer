import 'package:idk_some_flutter_app/data/common/image_def.dart';

class ArtistDef {
  final int id;
  final String name;
  final List<ImageDef> images;

  // Additional Details
  String detailsUrl = "";
  String uri = "";
  List<String> externalUrls = [];

  ArtistDef({required this.id, required this.name, required this.images});
}
