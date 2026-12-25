import 'package:json_annotation/json_annotation.dart';

part 'player_disallowed_action_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class PlayerDisallowedActionDef {
  @JsonKey(name: "interrupting_playback", defaultValue: null)
  bool? interruptPlayback;
  @JsonKey(name: "pausing", defaultValue: null)
  bool? pause;
  @JsonKey(name: "resuming", defaultValue: null)
  bool? resume;
  @JsonKey(name: "seeking", defaultValue: null)
  bool? seek;
  @JsonKey(name: "skipping_prev", defaultValue: null)
  bool? skipPrevious;
  @JsonKey(name: "skipping_next", defaultValue: null)
  bool? skipNext;
  @JsonKey(name: "toggling_shuffle", defaultValue: null)
  bool? shuffle;
  @JsonKey(name: "toggling_repeat_track", defaultValue: null)
  bool? repeatTrack;
  @JsonKey(name: "toggling_repeat_context", defaultValue: null)
  bool? repeatContext;
  @JsonKey(name: "transferring_playback", defaultValue: null)
  bool? transferPlayback;

  PlayerDisallowedActionDef();

  factory PlayerDisallowedActionDef.fromJson(Map<String, dynamic> json) => _$PlayerDisallowedActionDefFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerDisallowedActionDefToJson(this);

  static const Map<String, Object> jsonSchema = _$PlayerDisallowedActionDefJsonSchema;
}
