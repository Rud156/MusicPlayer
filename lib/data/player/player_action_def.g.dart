// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_action_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerActionDef _$PlayerActionDefFromJson(Map<String, dynamic> json) =>
    PlayerActionDef()
      ..canInterruptPlayback = json['interrupting_playback'] as bool? ?? true
      ..canPause = json['pausing'] as bool? ?? true
      ..canResume = json['resuming'] as bool? ?? true
      ..canSeek = json['seeking'] as bool? ?? true
      ..canSkipPrevious = json['skipping_prev'] as bool? ?? true
      ..canSkipNext = json['skipping_next'] as bool? ?? true
      ..canShuffle = json['toggling_shuffle'] as bool? ?? true
      ..canRepeatTrack = json['toggling_repeat_track'] as bool? ?? true
      ..canRepeatContext = json['toggling_repeat_context'] as bool? ?? true
      ..canTransferPlayback = json['transferring_playback'] as bool? ?? true;

Map<String, dynamic> _$PlayerActionDefToJson(PlayerActionDef instance) =>
    <String, dynamic>{
      'interrupting_playback': instance.canInterruptPlayback,
      'pausing': instance.canPause,
      'resuming': instance.canResume,
      'seeking': instance.canSeek,
      'skipping_prev': instance.canSkipPrevious,
      'skipping_next': instance.canSkipNext,
      'toggling_shuffle': instance.canShuffle,
      'toggling_repeat_track': instance.canRepeatTrack,
      'toggling_repeat_context': instance.canRepeatContext,
      'transferring_playback': instance.canTransferPlayback,
    };

const _$PlayerActionDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'interrupting_playback': {'type': 'boolean', 'default': true},
    'pausing': {'type': 'boolean', 'default': true},
    'resuming': {'type': 'boolean', 'default': true},
    'seeking': {'type': 'boolean', 'default': true},
    'skipping_prev': {'type': 'boolean', 'default': true},
    'skipping_next': {'type': 'boolean', 'default': true},
    'toggling_shuffle': {'type': 'boolean', 'default': true},
    'toggling_repeat_track': {'type': 'boolean', 'default': true},
    'toggling_repeat_context': {'type': 'boolean', 'default': true},
    'transferring_playback': {'type': 'boolean', 'default': true},
  },
};
