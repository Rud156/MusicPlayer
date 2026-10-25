// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_lite_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlbumLiteDef _$AlbumLiteDefFromJson(Map<String, dynamic> json) {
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
    ],
  );
  return AlbumLiteDef(
      id: json['id'] as String,
      name: json['name'] as String,
      albumType: $enumDecode(_$AlbumTypeEnumMap, json['album_type']),
      images: (json['images'] as List<dynamic>)
          .map((e) => ImageDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      trackCount: (json['total_tracks'] as num).toInt(),
      releaseDate: DateTime.parse(json['release_date'] as String),
      artists: (json['artists'] as List<dynamic>)
          .map((e) => ArtistLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..restrictions = json['restrictions'] == null
        ? null
        : RestrictionsDef.fromJson(json['restrictions'] as Map<String, dynamic>)
    ..detailsUrl = json['href'] as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {}
    ..uri = json['uri'] as String? ?? '';
}

Map<String, dynamic> _$AlbumLiteDefToJson(AlbumLiteDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'album_type': _$AlbumTypeEnumMap[instance.albumType]!,
      'images': instance.images,
      'total_tracks': instance.trackCount,
      'release_date': instance.releaseDate.toIso8601String(),
      'artists': instance.artists,
      'restrictions': instance.restrictions,
      'href': instance.detailsUrl,
      'external_urls': instance.externalUrls,
      'uri': instance.uri,
    };

const _$AlbumLiteDefJsonSchema = {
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
  },
};

const _$AlbumTypeEnumMap = {
  AlbumType.Album: 'album',
  AlbumType.Single: 'single',
  AlbumType.Compilation: 'compilation',
};
