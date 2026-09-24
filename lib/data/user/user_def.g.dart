// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDef _$UserDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['account_id']);
  return UserDef(
      id: json['account_id'] as String,
      displayName: json['display_name'] as String? ?? '',
      profileImage:
          (json['images'] as List<dynamic>?)
              ?.map((e) => ImageDef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    )
    ..uri = json['uri'] as String? ?? ''
    ..uid = json['id'] as String? ?? '';
}

Map<String, dynamic> _$UserDefToJson(UserDef instance) => <String, dynamic>{
  'account_id': instance.id,
  'display_name': instance.displayName,
  'images': instance.profileImage,
  'uri': instance.uri,
  'id': instance.uid,
};

const _$UserDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'account_id': {'type': 'string'},
    'display_name': {'type': 'string', 'default': ''},
    'images': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/ImageDef'},
      'default': [],
    },
    'uri': {'type': 'string', 'default': ''},
    'id': {'type': 'string', 'default': ''},
  },
  'required': ['account_id'],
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
