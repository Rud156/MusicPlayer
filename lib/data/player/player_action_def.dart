import 'package:json_annotation/json_annotation.dart';

part 'player_action_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlayerActionDef {
  @JsonKey(name: "interrupting_playback", defaultValue: true)
  bool canInterruptPlayback = true;
  @JsonKey(name: "pausing", defaultValue: true)
  bool canPause = true;
  @JsonKey(name: "resuming", defaultValue: true)
  bool canResume = true;
  @JsonKey(name: "seeking", defaultValue: true)
  bool canSeek = true;
  @JsonKey(name: "skipping_prev", defaultValue: true)
  bool canSkipPrevious = true;
  @JsonKey(name: "skipping_next", defaultValue: true)
  bool canSkipNext = true;
  @JsonKey(name: "toggling_shuffle", defaultValue: true)
  bool canShuffle = true;
  @JsonKey(name: "toggling_repeat_track", defaultValue: true)
  bool canRepeatTrack = true;
  @JsonKey(name: "toggling_repeat_context", defaultValue: true)
  bool canRepeatContext = true;
  @JsonKey(name: "transferring_playback", defaultValue: true)
  bool canTransferPlayback = true;

  PlayerActionDef();

  factory PlayerActionDef.fromJson(Map<String, dynamic> json) => _$PlayerActionDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerActionDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlayerActionDefJsonSchema;
}
