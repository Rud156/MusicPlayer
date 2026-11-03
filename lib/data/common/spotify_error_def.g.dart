// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spotify_error_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpotifyErrorDef _$SpotifyErrorDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['error']);
  return SpotifyErrorDef(error: SpotifyErrorDetailsDef.fromJson(json['error'] as Map<String, dynamic>));
}

Map<String, dynamic> _$SpotifyErrorDefToJson(SpotifyErrorDef instance) => <String, dynamic>{'error': instance.error};

const _$SpotifyErrorDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'error': {r'$ref': r'#/$defs/SpotifyErrorDetailsDef'},
  },
  'required': ['error'],
  r'$defs': {
    'SpotifyErrorDetailsDef': {
      'type': 'object',
      'properties': {
        'status': {'type': 'integer'},
        'message': {'type': 'string'},
      },
      'required': ['status', 'message'],
    },
  },
};

SpotifyErrorDetailsDef _$SpotifyErrorDetailsDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['status', 'message']);
  return SpotifyErrorDetailsDef(status: (json['status'] as num).toInt(), message: json['message'] as String);
}

Map<String, dynamic> _$SpotifyErrorDetailsDefToJson(SpotifyErrorDetailsDef instance) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
};

const _$SpotifyErrorDetailsDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'status': {'type': 'integer'},
    'message': {'type': 'string'},
  },
  'required': ['status', 'message'],
};
