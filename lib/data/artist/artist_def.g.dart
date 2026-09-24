// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artist_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtistDef _$ArtistDefFromJson(Map<String, dynamic> json) =>
    ArtistDef(
        id: json['id'] as String,
        name: json['name'] as String,
        images: (json['images'] as List<dynamic>)
            .map((e) => ImageDef.fromJson(e as Map<String, dynamic>))
            .toList(),
      )
      ..detailsUrl = json['href'] as String? ?? ''
      ..uri = json['uri'] as String? ?? ''
      ..externalUrls =
          (json['external_urls'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          {};

Map<String, dynamic> _$ArtistDefToJson(ArtistDef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'images': instance.images,
  'href': instance.detailsUrl,
  'uri': instance.uri,
  'external_urls': instance.externalUrls,
};

const _$ArtistDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
  },
};
