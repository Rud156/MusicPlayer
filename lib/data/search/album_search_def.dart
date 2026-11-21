import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'album_search_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class AlbumSearchDef {
  @JsonKey(name: "href", required: true)
  final String additionalAlbumDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalAlbumDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalAlbumDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<AlbumLiteDef?> albums;

  AlbumSearchDef({required this.additionalAlbumDetailsUrl, required this.albums});

  factory AlbumSearchDef.fromJson(Map<String, dynamic> json) => _$AlbumSearchDefFromJson(json);

  Map<String, dynamic> toJson() => _$AlbumSearchDefToJson(this);

  static const Map<String, Object> jsonSchema = _$AlbumSearchDefJsonSchema;
}
