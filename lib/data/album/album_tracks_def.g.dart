// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_tracks_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlbumTracksDef _$AlbumTracksDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return AlbumTracksDef(
      additionalTrackDetailsUrl: json['href'] as String,
      tracks: (json['items'] as List<dynamic>).map((e) => TrackLiteDef.fromJson(e as Map<String, dynamic>)).toList(),
    )
    ..nextPageAdditionalTrackDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalTrackDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$AlbumTracksDefToJson(AlbumTracksDef instance) => <String, dynamic>{
  'href': instance.additionalTrackDetailsUrl,
  'next': instance.nextPageAdditionalTrackDetailsUrl,
  'previous': instance.previousPageAdditionalTrackDetailsUrl,
  'items': instance.tracks,
};

const _$AlbumTracksDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'next': {'type': 'string', 'default': ''},
    'previous': {'type': 'string', 'default': ''},
    'items': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/TrackLiteDef'},
    },
  },
  'required': ['href', 'items'],
  r'$defs': {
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
    'TrackLiteDef': {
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
        'duration_ms': {'type': 'integer'},
        'explicit': {'type': 'boolean', 'default': false},
        'is_playable': {'type': 'boolean', 'default': true},
        'uri': {'type': 'string', 'default': ''},
        'restrictions': {r'$ref': r'#/$defs/RestrictionsDef'},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
        'href': {'type': 'string', 'default': ''},
      },
      'required': ['id', 'name', 'track_number', 'artists', 'duration_ms'],
    },
  },
};
