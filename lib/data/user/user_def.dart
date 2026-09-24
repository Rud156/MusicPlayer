import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class UserDef {
  @JsonKey(name: "account_id", required: true)
  final String id;
  @JsonKey(name: "display_name", defaultValue: "")
  final String displayName;
  @JsonKey(name: "images", defaultValue: [])
  final List<ImageDef> profileImage;

  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "id", defaultValue: "")
  String uid = "";

  UserDef({required this.id, required this.displayName, required this.profileImage});

  factory UserDef.fromSpotifyJson(Map<String, Object> json) => _$UserDefFromJson(json);

  Map<String, dynamic> toJson() => _$UserDefToJson(this);

  static const Map<String, Object> jsonSchema = _$UserDefJsonSchema;
}
