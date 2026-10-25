// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackDef _$TrackDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'track_number',
      'artists',
      'album',
      'duration_ms',
    ],
  );
  return TrackDef(
      id: json['id'] as String,
      name: json['name'] as String,
      trackNumber: (json['track_number'] as num).toInt(),
      artists: (json['artists'] as List<dynamic>)
          .map((e) => ArtistLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      album: AlbumLiteDef.fromJson(json['album'] as Map<String, dynamic>),
      durationMs: (json['duration_ms'] as num).toInt(),
    )
    ..discNumber = (json['disc_number'] as num?)?.toInt() ?? 0
    ..explicit = json['explicit'] as bool? ?? false
    ..isPlayable = json['is_playable'] as bool? ?? true
    ..uri = json['uri'] as String? ?? ''
    ..restrictions = json['restrictions'] == null
        ? null
        : RestrictionsDef.fromJson(json['restrictions'] as Map<String, dynamic>)
    ..isrc = TrackDef._readExternalId(json, 'isrc') as String? ?? ''
    ..ean = TrackDef._readExternalId(json, 'ean') as String? ?? ''
    ..upc = TrackDef._readExternalId(json, 'upc') as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {};
}

Map<String, dynamic> _$TrackDefToJson(TrackDef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'disc_number': instance.discNumber,
  'track_number': instance.trackNumber,
  'artists': instance.artists,
  'album': instance.album,
  'duration_ms': instance.durationMs,
  'explicit': instance.explicit,
  'is_playable': instance.isPlayable,
  'uri': instance.uri,
  'restrictions': instance.restrictions,
  'isrc': instance.isrc,
  'ean': instance.ean,
  'upc': instance.upc,
  'external_urls': instance.externalUrls,
};

const _$TrackDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
  },
};
