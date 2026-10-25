// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_search_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackSearchDef _$TrackSearchDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return TrackSearchDef(
      additionalTrackDetailsUrl: json['href'] as String,
      tracks: (json['items'] as List<dynamic>)
          .map((e) => TrackDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..nextPageAdditionalTrackDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalTrackDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$TrackSearchDefToJson(TrackSearchDef instance) =>
    <String, dynamic>{
      'href': instance.additionalTrackDetailsUrl,
      'next': instance.nextPageAdditionalTrackDetailsUrl,
      'previous': instance.previousPageAdditionalTrackDetailsUrl,
      'items': instance.tracks,
    };

const _$TrackSearchDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'next': {'type': 'string', 'default': ''},
    'previous': {'type': 'string', 'default': ''},
    'items': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/TrackDef'},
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
          'enum': ['none', 'market', 'product', 'explicit'],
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
      'required': [
        'id',
        'name',
        'album_type',
        'images',
        'total_tracks',
        'release_date',
        'artists',
      ],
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
      'required': [
        'id',
        'name',
        'track_number',
        'artists',
        'album',
        'duration_ms',
      ],
    },
  },
};
