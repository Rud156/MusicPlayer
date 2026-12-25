// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_disallowed_action_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerDisallowedActionDef _$PlayerDisallowedActionDefFromJson(Map<String, dynamic> json) => PlayerDisallowedActionDef()
  ..interruptPlayback = json['interrupting_playback'] as bool?
  ..pause = json['pausing'] as bool?
  ..resume = json['resuming'] as bool?
  ..seek = json['seeking'] as bool?
  ..skipPrevious = json['skipping_prev'] as bool?
  ..skipNext = json['skipping_next'] as bool?
  ..shuffle = json['toggling_shuffle'] as bool?
  ..repeatTrack = json['toggling_repeat_track'] as bool?
  ..repeatContext = json['toggling_repeat_context'] as bool?
  ..transferPlayback = json['transferring_playback'] as bool?;

Map<String, dynamic> _$PlayerDisallowedActionDefToJson(PlayerDisallowedActionDef instance) => <String, dynamic>{
  'interrupting_playback': instance.interruptPlayback,
  'pausing': instance.pause,
  'resuming': instance.resume,
  'seeking': instance.seek,
  'skipping_prev': instance.skipPrevious,
  'skipping_next': instance.skipNext,
  'toggling_shuffle': instance.shuffle,
  'toggling_repeat_track': instance.repeatTrack,
  'toggling_repeat_context': instance.repeatContext,
  'transferring_playback': instance.transferPlayback,
};

const _$PlayerDisallowedActionDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'interrupting_playback': {'type': 'boolean'},
    'pausing': {'type': 'boolean'},
    'resuming': {'type': 'boolean'},
    'seeking': {'type': 'boolean'},
    'skipping_prev': {'type': 'boolean'},
    'skipping_next': {'type': 'boolean'},
    'toggling_shuffle': {'type': 'boolean'},
    'toggling_repeat_track': {'type': 'boolean'},
    'toggling_repeat_context': {'type': 'boolean'},
    'transferring_playback': {'type': 'boolean'},
  },
};
