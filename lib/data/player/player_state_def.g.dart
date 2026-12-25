// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_state_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerStateDef _$PlayerStateDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['device', 'repeat_state', 'shuffle_state', 'is_playing', 'actions']);
  return PlayerStateDef(
      device: DeviceDef.fromJson(json['device'] as Map<String, dynamic>),
      repeatState: $enumDecode(_$RepeatStateEnumMap, json['repeat_state']),
      shuffle: json['shuffle_state'] as bool,
      progressMs: (json['progress_ms'] as num?)?.toInt() ?? 0,
      isPlaying: json['is_playing'] as bool,
      actions: PlayerStateDef._playerStateActionsFromJson(json['actions'] as Map<String, dynamic>),
    )
    ..track = PlayerStateDef._playerStateTrackFromJson(json['item'] as Map<String, dynamic>?)
    ..context = json['context'] == null ? null : SpotifyContextDef.fromJson(json['context'] as Map<String, dynamic>);
}

Map<String, dynamic> _$PlayerStateDefToJson(PlayerStateDef instance) => <String, dynamic>{
  'device': instance.device,
  'repeat_state': _$RepeatStateEnumMap[instance.repeatState]!,
  'shuffle_state': instance.shuffle,
  'progress_ms': instance.progressMs,
  'is_playing': instance.isPlaying,
  'item': PlayerStateDef._playerStateTrackToJson(instance.track),
  'context': instance.context,
  'actions': instance.actions,
};

const _$PlayerStateDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'device': {r'$ref': r'#/$defs/DeviceDef'},
    'repeat_state': {
      'enum': ['off', 'context', 'track'],
    },
    'shuffle_state': {'type': 'boolean'},
    'progress_ms': {'type': 'integer', 'default': 0},
    'is_playing': {'type': 'boolean'},
    'item': {r'$ref': r'#/$defs/TrackDef'},
    'context': {r'$ref': r'#/$defs/SpotifyContextDef'},
    'actions': {r'$ref': r'#/$defs/PlayerActionDef'},
  },
  'required': ['device', 'repeat_state', 'shuffle_state', 'is_playing', 'actions'],
  r'$defs': {
    'DeviceDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string', 'default': ''},
        'name': {'type': 'string', 'default': ''},
        'type': {
          'enum': [
            'Computer',
            'Smartphone',
            'Speaker',
            'TV',
            'AudioDongle',
            'GameConsole',
            'Automobile',
            'Tablet',
            'CastAudio',
            'Unknown',
          ],
          'default': 'Computer',
        },
        'is_active': {'type': 'boolean', 'default': true},
        'supports_volume': {'type': 'boolean', 'default': true},
        'volume_percent': {'type': 'integer', 'default': 100},
        'is_private_session': {'type': 'boolean', 'default': false},
        'is_restricted': {'type': 'boolean', 'default': false},
      },
    },
    'ArtistLiteDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'uri': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
        'href': {'type': 'string', 'default': ''},
      },
      'required': ['id', 'name'],
    },
    'ImageDef': {
      'type': 'object',
      'properties': {
        'url': {'type': 'string'},
        'width': {'type': 'integer'},
        'height': {'type': 'integer'},
      },
      'required': ['url', 'width', 'height'],
    },
    'RestrictionsDef': {
      'type': 'object',
      'properties': {
        'reason': {
          'enum': ['none', 'market', 'product', 'explicit', 'age_verification_required', 'payment_required'],
          'default': 'none',
        },
      },
      'required': ['reason'],
    },
    'AlbumLiteDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'album_type': {
          'enum': ['album', 'single', 'compilation'],
        },
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'total_tracks': {'type': 'integer'},
        'release_date': {'type': 'string', 'format': 'date-time'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'restrictions': {r'$ref': r'#/$defs/RestrictionsDef'},
        'href': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
        'uri': {'type': 'string', 'default': ''},
      },
      'required': ['id', 'name', 'album_type', 'images', 'total_tracks', 'release_date', 'artists'],
    },
    'TrackDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'disc_number': {'type': 'integer', 'default': 0},
        'track_number': {'type': 'integer'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'album': {r'$ref': r'#/$defs/AlbumLiteDef'},
        'duration_ms': {'type': 'integer'},
        'explicit': {'type': 'boolean', 'default': false},
        'is_playable': {'type': 'boolean', 'default': true},
        'uri': {'type': 'string', 'default': ''},
        'restrictions': {r'$ref': r'#/$defs/RestrictionsDef'},
        'isrc': {'type': 'string', 'default': ''},
        'ean': {'type': 'string', 'default': ''},
        'upc': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
      },
      'required': ['id', 'name', 'track_number', 'artists', 'album', 'duration_ms'],
    },
    'SpotifyContextDef': {
      'type': 'object',
      'properties': {
        'type': {'type': 'string'},
        'href': {'type': 'string'},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
        },
        'uri': {'type': 'string'},
      },
      'required': ['type', 'href', 'external_urls', 'uri'],
    },
    'PlayerActionDef': {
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
    },
  },
};

const _$RepeatStateEnumMap = {RepeatState.Off: 'off', RepeatState.Context: 'context', RepeatState.Track: 'track'};
