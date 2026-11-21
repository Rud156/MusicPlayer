import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'artist_search_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class ArtistSearchDef {
  @JsonKey(name: "href", required: true)
  final String additionalArtistDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalArtistDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalArtistDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<ArtistDef?> artists;

  ArtistSearchDef({required this.additionalArtistDetailsUrl, required this.artists});

  factory ArtistSearchDef.fromJson(Map<String, dynamic> json) => _$ArtistSearchDefFromJson(json);

  Map<String, dynamic> toJson() => _$ArtistSearchDefToJson(this);

  static const Map<String, dynamic> jsonSchema = _$ArtistSearchDefJsonSchema;
}
