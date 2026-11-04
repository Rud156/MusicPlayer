import 'package:json_annotation/json_annotation.dart';

part 'spotify_context_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class SpotifyContextDef {
  @JsonKey(name: "type", required: true)
  final String type;

  @JsonKey(name: "href", required: true)
  final String href;

  @JsonKey(name: "external_urls", required: true)
  final Map<String, String> externalUrls;

  @JsonKey(name: "uri", required: true)
  final String uri;

  SpotifyContextDef({required this.type, required this.href, required this.externalUrls, required this.uri});

  factory SpotifyContextDef.fromJson(Map<String, dynamic> json) => _$SpotifyContextDefFromJson(json);

  Map<String, dynamic> toJson() => _$SpotifyContextDefToJson(this);

  static const Map<String, Object> jsonSchema = _$SpotifyContextDefJsonSchema;
}
