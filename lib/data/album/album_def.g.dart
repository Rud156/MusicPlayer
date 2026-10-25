//dart run build_runner build  GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlbumDef _$AlbumDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'album_type',
      'images',
      'total_tracks',
      'release_date',
      'artists',
      'tracks',
    ],
  );
  return AlbumDef(
      id: json['id'] as String,
      albumType: $enumDecode(_$AlbumTypeEnumMap, json['album_type']),
      name: json['name'] as String,
      images: (json['images'] as List<dynamic>)
          .map((e) => ImageDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      trackCount: (json['total_tracks'] as num).toInt(),
      releaseDate: DateTime.parse(json['release_date'] as String),
      artists: (json['artists'] as List<dynamic>)
          .map((e) => ArtistLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      tracks: AlbumTracksDef.fromJson(json['tracks'] as Map<String, dynamic>),
    )
    ..restrictions = json['restrictions'] == null
        ? null
        : RestrictionsDef.fromJson(json['restrictions'] as Map<String, dynamic>)
    ..uri = json['uri'] as String? ?? ''
    ..copyrights =
        (json['copyrights'] as List<dynamic>?)
            ?.map((e) => CopyrightDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        []
    ..isrc = AlbumDef._readExternalId(json, 'isrc') as String? ?? ''
    ..ean = AlbumDef._readExternalId(json, 'ean') as String? ?? ''
    ..upc = AlbumDef._readExternalId(json, 'upc') as String? ?? ''
    ..detailsUrl = json['href'] as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {};
}

Map<String, dynamic> _$AlbumDefToJson(AlbumDef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'album_type': _$AlbumTypeEnumMap[instance.albumType]!,
  'images': instance.images,
  'total_tracks': instance.trackCount,
  'release_date': instance.releaseDate.toIso8601String(),
  'artists': instance.artists,
  'restrictions': instance.restrictions,
  'uri': instance.uri,
  'tracks': instance.tracks,
  'copyrights': instance.copyrights,
  'isrc': instance.isrc,
  'ean': instance.ean,
  'upc': instance.upc,
  'href': instance.detailsUrl,
  'external_urls': instance.externalUrls,
};

const _$AlbumDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
    'uri': {'type': 'string', 'default': ''},
    'tracks': {r'$ref': r'#/$defs/AlbumTracksDef'},
    'copyrights': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/CopyrightDef'},
      'default': [],
    },
    'isrc': {'type': 'string', 'default': ''},
    'ean': {'type': 'string', 'default': ''},
    'upc': {'type': 'string', 'default': ''},
    'href': {'type': 'string', 'default': ''},
    'external_urls': {
      'type': 'object',
      'additionalProperties': {'type': 'string'},
      'default': {},
    },
  },
  'required': [
    'id',
    'name',
    'album_type',
    'images',
    'total_tracks',
    'release_date',
    'artists',
    'tracks',
  ],
  r'$defs': {
    'ImageDef': {
      'type': 'object',
      'properties': {
        'url': {'type': 'string'},
        'width': {'type': 'integer'},
        'height': {'type': 'integer'},
      },
      'required': ['url', 'width', 'height'],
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
    'AlbumTracksDef': {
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
    },
    'CopyrightDef': {
      'type': 'object',
      'properties': {
        'text': {'type': 'string'},
        'type': {
          'enum': ['C', 'P'],
        },
      },
      'required': ['text', 'type'],
    },
  },
};

const _$AlbumTypeEnumMap = {
  AlbumType.Album: 'album',
  AlbumType.Single: 'single',
  AlbumType.Compilation: 'compilation',
};
