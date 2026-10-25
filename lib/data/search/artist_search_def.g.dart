// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artist_search_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtistSearchDef _$ArtistSearchDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return ArtistSearchDef(
      additionalArtistDetailsUrl: json['href'] as String,
      artists: (json['items'] as List<dynamic>)
          .map((e) => ArtistDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..nextPageAdditionalArtistDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalArtistDetailsUrl =
        json['previous'] as String? ?? '';
}

Map<String, dynamic> _$ArtistSearchDefToJson(ArtistSearchDef instance) =>
    <String, dynamic>{
      'href': instance.additionalArtistDetailsUrl,
      'next': instance.nextPageAdditionalArtistDetailsUrl,
      'previous': instance.previousPageAdditionalArtistDetailsUrl,
      'items': instance.artists,
    };

const _$ArtistSearchDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'next': {'type': 'string', 'default': ''},
    'previous': {'type': 'string', 'default': ''},
    'items': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/ArtistDef'},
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
    'ArtistDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'href': {'type': 'string', 'default': ''},
        'uri': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
      },
      'required': ['id', 'name', 'images'],
    },
  },
};
