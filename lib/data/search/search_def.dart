import 'package:idk_some_flutter_app/data/search/album_search_def.dart';
import 'package:idk_some_flutter_app/data/search/artist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/playlist_search_def.dart';
import 'package:idk_some_flutter_app/data/search/track_search_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class SearchDef {
  @JsonKey(name: "tracks")
  TrackSearchDef? tracks;
  @JsonKey(name: "albums")
  AlbumSearchDef? albums;
  @JsonKey(name: "artists")
  ArtistSearchDef? artists;
  @JsonKey(name: "playlists")
  PlaylistSearchDef? playlists;

  SearchDef();

  factory SearchDef.fromJson(Map<String, dynamic> json) => _$SearchDefFromJson(json);

  Map<String, dynamic> toJson() => _$SearchDefToJson(this);

  static const Map<String, dynamic> jsonSchema = _$SearchDefJsonSchema;
}
