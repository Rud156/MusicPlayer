import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'artist_album_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class ArtistAlbumDef {
  @JsonKey(name: "href", required: true)
  final String additionalAlbumDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalAlbumDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalAlbumDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<AlbumLiteDef> albums;

  ArtistAlbumDef({required this.additionalAlbumDetailsUrl, required this.albums});

  factory ArtistAlbumDef.fromJson(Map<String, dynamic> json) => _$ArtistAlbumDefFromJson(json);

  Map<String, dynamic> toJson() => _$ArtistAlbumDefToJson(this);

  static const Map<String, Object> jsonSchema = _$ArtistAlbumDefJsonSchema;
}
