import 'package:json_annotation/json_annotation.dart';

part 'user_lite_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class UserLiteDef {
  @JsonKey(name: "id", required: true)
  final String id;
  @JsonKey(name: "display_name", defaultValue: "", required: false)
  final String displayName;

  // Additional Details

  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  UserLiteDef({required this.id, required this.displayName});

  factory UserLiteDef.fromSpotifyJson(Map<String, dynamic> json) => _$UserLiteDefFromJson(json);

  Map<String, dynamic> toSpotifyJson() => _$UserLiteDefToJson(this);

  static const Map<String, Object> spotifyJsonSchema = _$UserLiteDefJsonSchema;
}
