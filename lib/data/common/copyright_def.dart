import 'package:json_annotation/json_annotation.dart';

part 'copyright_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class CopyrightDef {
  @JsonKey(name: "text", required: true)
  final String copyrightDetails;
  @JsonKey(name: "type", required: true)
  final CopyRightType copyrightType;

  CopyrightDef({required this.copyrightDetails, required this.copyrightType});

  factory CopyrightDef.fromSpotifyJson(Map<String, dynamic> json) => _$CopyrightDefFromJson(json);

  Map<String, dynamic> toJson() => _$CopyrightDefToJson(this);

  static final Map<String, Object> jsonSchema = _$CopyrightDefJsonSchema;
}

@JsonEnum(valueField: "copyrightType")
enum CopyRightType {
  CopyRight("C"),
  Performance("P");

  final String copyrightType;

  const CopyRightType(this.copyrightType);
}
