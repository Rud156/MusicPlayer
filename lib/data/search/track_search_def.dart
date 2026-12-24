import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'track_search_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class TrackSearchDef {
  @JsonKey(name: "href", required: true)
  final String additionalTrackDetailsUrl;
  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalTrackDetailsUrl = "";
  @JsonKey(name: "items", required: true, fromJson: _tracksFromJson)
  final List<TrackDef> tracks;

  TrackSearchDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory TrackSearchDef.fromJson(Map<String, dynamic> json) => _$TrackSearchDefFromJson(json);

  Map<String, dynamic> toJson() => _$TrackSearchDefToJson(this);

  static const Map<String, dynamic> jsonSchema = _$TrackSearchDefJsonSchema;

  static List<TrackDef> _tracksFromJson(List<dynamic> json) {
    List<TrackDef> tracks = [];

    for (var item in json) {
      if (item != null) {
        tracks.add(TrackDef.fromJson(item as Map<String, dynamic>));
      }
    }
    return tracks;
  }
}
