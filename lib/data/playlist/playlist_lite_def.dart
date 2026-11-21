import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/user/user_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'playlist_lite_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlaylistLiteDef {
  @JsonKey(name: "id", required: true)
  final String id;

  // Playlist Display Details
  @JsonKey(name: "name", required: true)
  final String name;
  @JsonKey(name: "description", defaultValue: "")
  String description = "";
  final List<ImageDef> images;

  // Playlist Settings
  @JsonKey(name: "collaborative", defaultValue: false)
  bool isCollaborative = false;
  @JsonKey(name: "public", defaultValue: false)
  bool isPublic = false;

  // Owner
  @JsonKey(name: "owner", required: true)
  final UserLiteDef owner;

  // Tracks
  @JsonKey(name: "items", required: true)
  final PlaylistLiteTracksDef tracks;

  // Additional Details
  @JsonKey(name: "snapshot_id", defaultValue: "")
  String versionId = "";
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  PlaylistLiteDef({
    required this.id,
    required this.name,
    required this.images,
    required this.owner,
    required this.tracks,
  });

  factory PlaylistLiteDef.fromJson(Map<String, dynamic> json) => _$PlaylistLiteDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistLiteDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistLiteDefJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class PlaylistLiteTracksDef {
  @JsonKey(name: "href", required: true)
  final String additionalTrackDetailsUrl;

  @JsonKey(name: "total", defaultValue: 0)
  final int totalTracks;

  PlaylistLiteTracksDef({required this.additionalTrackDetailsUrl, required this.totalTracks});

  factory PlaylistLiteTracksDef.fromJson(Map<String, dynamic> json) => _$PlaylistLiteTracksDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistLiteTracksDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistLiteTracksDefJsonSchema;
}
