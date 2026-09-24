import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'album_tracks_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class AlbumTracksDef {
  @JsonKey(name: "href", required: true)
  final String additionalTrackDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<TrackLiteDef> tracks;

  AlbumTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory AlbumTracksDef.fromJson(Map<String, dynamic> json) => _$AlbumTracksDefFromJson(json);

  Map<String, dynamic> toJson() => _$AlbumTracksDefToJson(this);

  static const Map<String, Object> jsonSchema = _$AlbumTracksDefJsonSchema;
}
