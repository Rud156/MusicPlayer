import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:json_annotation/json_annotation.dart';

@JsonSerializable(createJsonSchema: true)
class UserItemsDef {

  @JsonKey(name: "href", required: true)
  final String additionalItemDetailsUrl;

  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalItemDetailsUrl = "";

  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalItemDetailsUrl = "";

  List<ArtistDef> artists = [];
  List<TrackDef> tracks = [];

  UserItemsDef({required this.additionalItemDetailsUrl});

  factory UserItemsDef.fromSpotifyJson({required Map<String, Object> json, required bool isTrack}) {
    if (json case {
      "href": final String jAdditionalItemDetailsUrl,
      "next": final String jNextPageAdditionalItemDetailsUrl,
      "previous": final String jPreviousPageAdditionalItemDetailsUrl,
      "items": final List<Map<String, Object>> jItems,
    }) {
      final UserItemsDef userItemsDef = UserItemsDef(
        additionalItemDetailsUrl: jAdditionalItemDetailsUrl,
      );

      userItemsDef.nextPageAdditionalItemDetailsUrl = jNextPageAdditionalItemDetailsUrl;
      userItemsDef.previousPageAdditionalItemDetailsUrl = jPreviousPageAdditionalItemDetailsUrl;

      if (isTrack) {
        userItemsDef.tracks = jItems.map((item) => TrackDef.fromSpotifyJson(item)).toList();
      } else {
        userItemsDef.artists = jItems.map((item) => ArtistDef.fromSpotifyJson(item)).toList();
      }

      return userItemsDef;
    } else {
      throw FormatException("Invalid JSON format for UserItemsDef");
    }
  }
}
