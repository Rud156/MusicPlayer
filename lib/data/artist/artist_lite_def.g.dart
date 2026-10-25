// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artist_lite_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtistLiteDef _$ArtistLiteDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'name']);
  return ArtistLiteDef(id: json['id'] as String, name: json['name'] as String)
    ..uri = json['uri'] as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {}
    ..detailsUrl = json['href'] as String? ?? '';
}

Map<String, dynamic> _$ArtistLiteDefToJson(ArtistLiteDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'uri': instance.uri,
      'external_urls': instance.externalUrls,
      'href': instance.detailsUrl,
    };

const _$ArtistLiteDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
};
