import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/restrictions_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'track_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class TrackDef {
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
  @JsonKey(name: "album", required: true)
  final AlbumLiteDef album;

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

  // External Music IDs
  @JsonKey(name: "isrc", readValue: _readExternalId, defaultValue: "")
  String isrc = "";
  @JsonKey(name: "ean", readValue: _readExternalId, defaultValue: "")
  String ean = "";
  @JsonKey(name: "upc", readValue: _readExternalId, defaultValue: "")
  String upc = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  TrackDef({
    required this.id,
    required this.name,
    required this.trackNumber,
    required this.artists,
    required this.album,
    required this.durationMs,
  });

  factory TrackDef.fromJson(Map<String, dynamic> json) => _$TrackDefFromJson(json);

  Map<String, dynamic> toJson() => _$TrackDefToJson(this);

  static const Map<String, Object> jsonSchema = _$TrackDefJsonSchema;

  static Object? _readExternalId(Map json, String key) {
    final externalIds = json['external_ids'];

    return externalIds is Map ? externalIds[key] : null;
  }
}
