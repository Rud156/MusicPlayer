import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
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
  @JsonKey(name: "items", required: true, fromJson: _playlistTracksFromJson)
  final List<PlaylistTrackDef> tracks;

  PlaylistTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});

  factory PlaylistTracksDef.fromJson(Map<String, dynamic> json) => _$PlaylistTracksDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistTracksDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistTracksDefJsonSchema;

  static List<PlaylistTrackDef> _playlistTracksFromJson(List<dynamic> items) {
    final List<PlaylistTrackDef> playlistTracks = [];

    for (final dynamic item in items) {
      if (item == null) {
        continue;
      }

      Map<String, dynamic> itemMap = item as Map<String, dynamic>;
      final Map<String, dynamic>? trackJson = itemMap["item"] as Map<String, dynamic>?;
      if (trackJson == null) {
        continue;
      }

      if (trackJson["type"] == SpotifyItemTypesDef.Track && trackJson["id"] != null) {
        playlistTracks.add(PlaylistTrackDef.fromJson(item));
      }
    }

    return playlistTracks;
  }
}

@JsonSerializable(createJsonSchema: true)
class PlaylistTrackDef {
  @JsonKey(name: "item", required: true)
  TrackDef track;

  // Track Addition Details
  @JsonKey(
    name: "added_at",
    defaultValue: null,
    fromJson: _addedAtDateStringToDateTime,
    toJson: _addedAtDateDateTimeToString,
  )
  DateTime? addedAt;
  @JsonKey(name: "added_by", defaultValue: "", fromJson: _addedByIdFromJson)
  String addedById = "";
  @JsonKey(name: "is_local", defaultValue: false)
  bool isLocal = false;

  PlaylistTrackDef({required this.track});

  factory PlaylistTrackDef.fromJson(Map<String, dynamic> json) => _$PlaylistTrackDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlaylistTrackDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlaylistTrackDefJsonSchema;

  static DateTime? _addedAtDateStringToDateTime(String? releaseDateString) {
    if (releaseDateString == null) {
      return null;
    }

    return DateUtils.parsePartialDate(releaseDateString);
  }

  static String? _addedAtDateDateTimeToString(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }

    return dateTime.toIso8601String();
  }

  static String _addedByIdFromJson(Map<String, dynamic>? addedByJson) {
    if (addedByJson == null) {
      return "";
    }

    return addedByJson["id"] ?? "";
  }
}
