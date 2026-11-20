import 'package:json_annotation/json_annotation.dart';

part 'image_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class ImageDef {
  @JsonKey(name: "url", required: true)
  final String url;
  @JsonKey(name: "width")
  int? width;
  @JsonKey(name: "height")
  int? height;

  ImageDef({required this.url, required this.width, required this.height});

  factory ImageDef.fromJson(Map<String, dynamic> json) => _$ImageDefFromJson(json);

  Map<String, dynamic> toJson() => _$ImageDefToJson(this);

  static const Map<String, Object> jsonSchema = _$ImageDefJsonSchema;
}
