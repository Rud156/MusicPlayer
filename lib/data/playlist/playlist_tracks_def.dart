import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/data/user/user_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'playlist_tracks_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlaylistTracksDef {
  @JsonKey(name: "href", required: true)
  final String additionalTrackDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<PlaylistTrackDef> tracks;

  PlaylistTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory PlaylistTracksDef.fromJson(Map<String, dynamic> json) => _$PlaylistTracksDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistTracksDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistTracksDefJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class PlaylistTrackDef {
  @JsonKey(name: "item", fromJson: playlistItemFromJson, toJson: playlistItemToJson)
  TrackDef track;

  // Track Addition Details
  @JsonKey(name: "added_at")
  DateTime? addedAt;
  @JsonKey(name: "added_by")
  UserLiteDef? addedBy;
  @JsonKey(name: "is_local", defaultValue: false)
  bool isLocal = false;

  PlaylistTrackDef({required this.track});

  factory PlaylistTrackDef.fromJson(Map<String, dynamic> json) => _$PlaylistTrackDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistTrackDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistTrackDefJsonSchema;

  // Custom Json Parsers
  static TrackDef playlistItemFromJson(Map<String, dynamic> json) {
    if (json["type"] == SpotifyItemTypesDef.Track) {
      return TrackDef.fromJson(json);
    }

    throw FormatException("Invalid JSON format for PlaylistTrackDef");
  }

  static Map<String, dynamic>? playlistItemToJson(TrackDef item) => item.toJson();
}
