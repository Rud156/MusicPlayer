import 'package:json_annotation/json_annotation.dart';

part 'artist_lite_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class ArtistLiteDef {
  @JsonKey(name: "id", required: true)
  final String id;
  @JsonKey(name: "name", required: true)
  final String name;

  // Additional Details
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";

  ArtistLiteDef({required this.id, required this.name});

  factory ArtistLiteDef.fromSpotifyJson(Map<String, Object> json) => _$ArtistLiteDefFromJson(json);

  Map<String, dynamic> toJson() => _$ArtistLiteDefToJson(this);

  static const Map<String, Object> jsonSchema = _$ArtistLiteDefJsonSchema;
}
