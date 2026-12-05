import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'playlist_search_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlaylistSearchDef {
  @JsonKey(name: "href", required: true)
  final String additionalPlaylistDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalPlaylistDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalPlaylistDetailsUrl = "";
  @JsonKey(name: "items", required: true)
  final List<PlaylistLiteDef?> playlists;

  PlaylistSearchDef({required this.additionalPlaylistDetailsUrl, required this.playlists});

  factory PlaylistSearchDef.fromJson(Map<String, dynamic> json) => _$PlaylistSearchDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistSearchDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistSearchDefJsonSchema;
}
