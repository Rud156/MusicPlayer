// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_lite_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaylistLiteDef _$PlaylistLiteDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'owner', 'items']);
  return PlaylistLiteDef(
      id: json['id'] as String,
      name: json['name'] as String,
      images: (json['images'] as List<dynamic>).map((e) => ImageDef.fromJson(e as Map<String, dynamic>)).toList(),
      owner: UserLiteDef.fromJson(json['owner'] as Map<String, dynamic>),
      tracks: PlaylistLiteTracksDef.fromJson(json['items'] as Map<String, dynamic>),
    )
    ..description = json['description'] as String? ?? ''
    ..isCollaborative = json['collaborative'] as bool? ?? false
    ..isPublic = json['public'] as bool? ?? false
    ..versionId = json['snapshot_id'] as String? ?? ''
    ..uri = json['uri'] as String? ?? ''
    ..detailsUrl = json['href'] as String? ?? ''
    ..externalUrls = (json['external_urls'] as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as String)) ?? {};
}

Map<String, dynamic> _$PlaylistLiteDefToJson(PlaylistLiteDef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'images': instance.images,
  'collaborative': instance.isCollaborative,
  'public': instance.isPublic,
  'owner': instance.owner,
  'items': instance.tracks,
  'snapshot_id': instance.versionId,
  'uri': instance.uri,
  'href': instance.detailsUrl,
  'external_urls': instance.externalUrls,
};

const _$PlaylistLiteDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
  },
};

PlaylistLiteTracksDef _$PlaylistLiteTracksDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href']);
  return PlaylistLiteTracksDef(
    additionalTrackDetailsUrl: json['href'] as String,
    totalTracks: (json['total'] as num?)?.toInt() ?? 0,
  );
}

Map<String, dynamic> _$PlaylistLiteTracksDefToJson(PlaylistLiteTracksDef instance) => <String, dynamic>{
  'href': instance.additionalTrackDetailsUrl,
  'total': instance.totalTracks,
};

const _$PlaylistLiteTracksDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'href': {'type': 'string'},
    'total': {'type': 'integer', 'default': 0},
  },
  'required': ['href'],
};
