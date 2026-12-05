// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_search_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaylistSearchDef _$PlaylistSearchDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return PlaylistSearchDef(
      additionalPlaylistDetailsUrl: json['href'] as String,
      playlists: (json['items'] as List<dynamic>)
          .map((e) => e == null ? null : PlaylistLiteDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..nextPageAdditionalPlaylistDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalPlaylistDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$PlaylistSearchDefToJson(PlaylistSearchDef instance) => <String, dynamic>{
  'href': instance.additionalPlaylistDetailsUrl,
  'next': instance.nextPageAdditionalPlaylistDetailsUrl,
  'previous': instance.previousPageAdditionalPlaylistDetailsUrl,
  'items': instance.playlists,
};

const _$PlaylistSearchDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'next': {'type': 'string', 'default': ''},
    'previous': {'type': 'string', 'default': ''},
    'items': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/PlaylistLiteDef'},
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
    'UserLiteDef': {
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
    },
    'PlaylistLiteTracksDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'total': {'type': 'integer', 'default': 0},
      },
      'required': ['href'],
    },
    'PlaylistLiteDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'description': {'type': 'string', 'default': ''},
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'collaborative': {'type': 'boolean', 'default': false},
        'public': {'type': 'boolean', 'default': false},
        'owner': {r'$ref': r'#/$defs/UserLiteDef'},
        'items': {r'$ref': r'#/$defs/PlaylistLiteTracksDef'},
        'snapshot_id': {'type': 'string', 'default': ''},
        'uri': {'type': 'string', 'default': ''},
        'href': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
      },
      'required': ['id', 'name', 'images', 'owner', 'items'],
    },
  },
};
