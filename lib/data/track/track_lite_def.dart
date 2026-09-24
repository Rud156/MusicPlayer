import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/restrictions_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'track_lite_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class TrackLiteDef {
  @JsonKey(name: "id", required: true)
  final String id;

  // Track Display Details
  @JsonKey(name: "name", required: true)
  final String name;
  @JsonKey(name: "disc_number", defaultValue: 0)
  int discNumber = 0;
  @JsonKey(name: "track_number", required: true)
  final int trackNumber;
  @JsonKey(name: "artists", required: true)
  final List<ArtistLiteDef> artists;

  // Track Data
  @JsonKey(name: "duration_ms", required: true)
  final int durationMs;
  @JsonKey(name: "explicit", defaultValue: false)
  bool explicit = false;
  @JsonKey(name: "is_playable", defaultValue: true)
  bool isPlayable = true;
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "restrictions")
  RestrictionsDef? restrictions;
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";

  TrackLiteDef({
    required this.id,
    required this.name,
    required this.trackNumber,
    required this.artists,
    required this.durationMs,
  });

  factory TrackLiteDef.fromJson(Map<String, dynamic> json) => _$TrackLiteDefFromJson(json);

  Map<String, dynamic> toJson() => _$TrackLiteDefToJson(this);

  static const Map<String, Object> jsonSchema = _$TrackLiteDefJsonSchema;
}
