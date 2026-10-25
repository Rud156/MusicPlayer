// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_lite_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserLiteDef _$UserLiteDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id']);
  return UserLiteDef(
      id: json['id'] as String,
      displayName: json['display_name'] as String? ?? '',
    )
    ..uri = json['uri'] as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {};
}

Map<String, dynamic> _$UserLiteDefToJson(UserLiteDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'display_name': instance.displayName,
      'uri': instance.uri,
      'external_urls': instance.externalUrls,
    };

const _$UserLiteDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'id': {'type': 'string'},
    'display_name': {'type': 'string', 'default': ''},
    'uri': {'type': 'string', 'default': ''},
    'external_urls': {
      'type': 'object',
      'additionalProperties': {'type': 'string'},
      'default': {},
    },
  },
  'required': ['id'],
};
