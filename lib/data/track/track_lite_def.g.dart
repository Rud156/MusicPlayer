// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_lite_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackLiteDef _$TrackLiteDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'track_number',
      'artists',
      'duration_ms',
    ],
  );
  return TrackLiteDef(
      id: json['id'] as String,
      name: json['name'] as String,
      trackNumber: (json['track_number'] as num).toInt(),
      artists: (json['artists'] as List<dynamic>)
          .map((e) => ArtistLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      durationMs: (json['duration_ms'] as num).toInt(),
    )
    ..discNumber = (json['disc_number'] as num?)?.toInt() ?? 0
    ..explicit = json['explicit'] as bool? ?? false
    ..isPlayable = json['is_playable'] as bool? ?? true
    ..uri = json['uri'] as String? ?? ''
    ..restrictions = json['restrictions'] == null
        ? null
        : RestrictionsDef.fromJson(json['restrictions'] as Map<String, dynamic>)
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {}
    ..detailsUrl = json['href'] as String? ?? '';
}

Map<String, dynamic> _$TrackLiteDefToJson(TrackLiteDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'disc_number': instance.discNumber,
      'track_number': instance.trackNumber,
      'artists': instance.artists,
      'duration_ms': instance.durationMs,
      'explicit': instance.explicit,
      'is_playable': instance.isPlayable,
      'uri': instance.uri,
      'restrictions': instance.restrictions,
      'external_urls': instance.externalUrls,
      'href': instance.detailsUrl,
    };

const _$TrackLiteDefJsonSchema = {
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
          'enum': ['none', 'market', 'product', 'explicit'],
          'default': 'none',
        },
      },
      'required': ['reason'],
    },
  },
};
