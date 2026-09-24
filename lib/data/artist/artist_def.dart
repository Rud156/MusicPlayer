import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'artist_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class ArtistDef {
  @JsonKey(name: "id")
  final String id;
  @JsonKey(name: "name")
  final String name;
  @JsonKey(name: "images")
  final List<ImageDef> images;

  // Additional Details
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  ArtistDef({required this.id, required this.name, required this.images});

  factory ArtistDef.fromJson(Map<String, dynamic> json) => _$ArtistDefFromJson(json);

  Map<String, dynamic> toJson() => _$ArtistDefToJson(this);

  static const Map<String, Object> jsonSchema = _$ArtistDefJsonSchema;
}
