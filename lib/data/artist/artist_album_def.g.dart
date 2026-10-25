// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artist_album_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtistAlbumDef _$ArtistAlbumDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return ArtistAlbumDef(
      additionalAlbumDetailsUrl: json['href'] as String,
      albums: (json['items'] as List<dynamic>)
          .map((e) => AlbumLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..nextPageAdditionalAlbumDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalAlbumDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$ArtistAlbumDefToJson(ArtistAlbumDef instance) =>
    <String, dynamic>{
      'href': instance.additionalAlbumDetailsUrl,
      'next': instance.nextPageAdditionalAlbumDetailsUrl,
      'previous': instance.previousPageAdditionalAlbumDetailsUrl,
      'items': instance.albums,
    };

const _$ArtistAlbumDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'next': {'type': 'string', 'default': ''},
    'previous': {'type': 'string', 'default': ''},
    'items': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/AlbumLiteDef'},
    },
  },
  'required': ['href', 'items'],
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
