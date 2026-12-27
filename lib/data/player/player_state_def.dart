import 'package:flutter_media_session/flutter_media_session.dart';
import 'package:idk_some_flutter_app/data/common/spotify_context_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_disallowed_action_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'player_state_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlayerStateDef {
  @JsonKey(name: "device", required: true)
  DeviceDef device;

  // Track Data
  @JsonKey(name: "repeat_state", required: true)
  RepeatState repeatState;
  @JsonKey(name: "shuffle_state", required: true)
  bool shuffle;
  @JsonKey(name: "progress_ms", defaultValue: 0)
  int progressMs;
  @JsonKey(name: "is_playing", required: true)
  bool isPlaying;
  @JsonKey(name: "item", fromJson: _playerStateTrackFromJson, toJson: _playerStateTrackToJson)
  TrackDef? track;

  @JsonKey(name: "context")
  SpotifyContextDef? context;

  // Dis-Allowed Actions
  @JsonKey(name: "actions", required: true, fromJson: _playerStateActionsFromJson)
  final PlayerDisallowedActionDef disallowedActions;

  PlayerStateDef({
    required this.device,
    required this.repeatState,
    required this.shuffle,
    required this.progressMs,
    required this.isPlaying,
    required this.disallowedActions,
  });

  factory PlayerStateDef.fromJson(Map<String, dynamic> json) => _$PlayerStateDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerStateDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlayerStateDefJsonSchema;

  // Custom Json Parsers
  static TrackDef? _playerStateTrackFromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return null;
    }

    // Cuz Spotify is a bitch... Docs have been updated but the API has not been...
    if (json["currently_playing_type"] == SpotifyItemTypesDef.Track) {
      return TrackDef.fromJson(json);
    } else if (json["type"] == SpotifyItemTypesDef.Track) {
      return TrackDef.fromJson(json);
    }

    return null;
  }

  static Map<String, dynamic>? _playerStateTrackToJson(TrackDef? item) => item?.toJson();

  static PlayerDisallowedActionDef _playerStateActionsFromJson(Map<String, dynamic> json) {
    Map<String, dynamic> actionsJson = json["disallows"];
    return PlayerDisallowedActionDef.fromJson(actionsJson);
  }
}

@JsonEnum(valueField: "repeatState")
enum RepeatState {
  Off("off"),
  Context("context"),
  Track("track");

  final String repeatState;

  const RepeatState(this.repeatState);

  static MediaRepeatMode toMediaRepeatMode(RepeatState repeatState) {
    switch (repeatState) {
      case RepeatState.Off:
        return MediaRepeatMode.none;
      case RepeatState.Context:
        return MediaRepeatMode.all;
      case RepeatState.Track:
        return MediaRepeatMode.one;
    }
  }
}
