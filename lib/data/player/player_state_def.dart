import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_action_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'player_state_def.g.dart';

@JsonSerializable(explicitToJson: true)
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
  @JsonKey(name: "item")
  TrackDef? track;

  // Allowed Actions
  @JsonKey(name: "actions", required: true)
  final PlayerActionDef actions;

  PlayerStateDef({
    required this.device,
    required this.repeatState,
    required this.shuffle,
    required this.progressMs,
    required this.isPlaying,
    required this.actions,
  });

  factory PlayerStateDef.fromJson(Map<String, dynamic> json) => _$PlayerStateDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerStateDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlayerStateDefJsonSchema;
}

@JsonEnum(valueField: "repeatState")
enum RepeatState {
  Off("off"),
  Track("track"),
  Context("context");

  final String repeatState;

  const RepeatState(this.repeatState);
}
