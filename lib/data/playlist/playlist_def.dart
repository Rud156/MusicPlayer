import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_tracks_def.dart';
import 'package:idk_some_flutter_app/data/user/user_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'playlist_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlaylistDef {
  @JsonKey(name: "id", required: true)
  final String id;

  // Playlist Display Details
  @JsonKey(name: "name", required: true)
  final String name;
  @JsonKey(name: "description", defaultValue: "")
  String description = "";
  @JsonKey(name: "images", required: true)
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
  final PlaylistTracksDef tracks;

  // Additional Details
  @JsonKey(name: "snapshot_id", defaultValue: "")
  String versionId = "";
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  PlaylistDef({required this.id, required this.name, required this.images, required this.owner, required this.tracks});

  factory PlaylistDef.fromJson(Map<String, dynamic> json) => _$PlaylistDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistDefJsonSchema;
}
