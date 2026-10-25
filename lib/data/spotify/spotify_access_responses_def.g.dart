// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spotify_access_responses_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpotifyAccessTokenResponse _$SpotifyAccessTokenResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'access_token',
      'token_type',
      'scope',
      'expires_in',
      'refresh_token',
    ],
  );
  return SpotifyAccessTokenResponse(
    accessToken: json['access_token'] as String,
    tokenType: json['token_type'] as String,
    scope: json['scope'] as String,
    expiresIn: (json['expires_in'] as num).toInt(),
    refreshToken: json['refresh_token'] as String,
  );
}

Map<String, dynamic> _$SpotifyAccessTokenResponseToJson(
  SpotifyAccessTokenResponse instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'token_type': instance.tokenType,
  'scope': instance.scope,
  'expires_in': instance.expiresIn,
  'refresh_token': instance.refreshToken,
};

const _$SpotifyAccessTokenResponseJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'access_token': {'type': 'string'},
    'token_type': {'type': 'string'},
    'scope': {'type': 'string'},
    'expires_in': {'type': 'integer'},
    'refresh_token': {'type': 'string'},
  },
  'required': [
    'access_token',
    'token_type',
    'scope',
    'expires_in',
    'refresh_token',
  ],
};
