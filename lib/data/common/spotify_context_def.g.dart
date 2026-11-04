// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spotify_context_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpotifyContextDef _$SpotifyContextDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['type', 'href', 'external_urls', 'uri']);
  return SpotifyContextDef(
    type: json['type'] as String,
    href: json['href'] as String,
    externalUrls: Map<String, String>.from(json['external_urls'] as Map),
    uri: json['uri'] as String,
  );
}

Map<String, dynamic> _$SpotifyContextDefToJson(SpotifyContextDef instance) => <String, dynamic>{
  'type': instance.type,
  'href': instance.href,
  'external_urls': instance.externalUrls,
  'uri': instance.uri,
};

const _$SpotifyContextDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'type': {'type': 'string'},
    'href': {'type': 'string'},
    'external_urls': {
      'type': 'object',
      'additionalProperties': {'type': 'string'},
    },
    'uri': {'type': 'string'},
  },
  'required': ['type', 'href', 'external_urls', 'uri'],
};
