// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaylistDef _$PlaylistDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'owner', 'items']);
  return PlaylistDef(
      id: json['id'] as String,
      name: json['name'] as String,
      images: (json['images'] as List<dynamic>)
          .map((e) => ImageDef.fromJson(e as Map<String, dynamic>))
          .toList(),
      owner: UserLiteDef.fromJson(json['owner'] as Map<String, dynamic>),
      tracks: PlaylistTracksDef.fromJson(json['items'] as Map<String, dynamic>),
    )
    ..description = json['description'] as String? ?? ''
    ..isCollaborative = json['collaborative'] as bool? ?? false
    ..isPublic = json['public'] as bool? ?? false
    ..versionId = json['snapshot_id'] as String? ?? ''
    ..uri = json['uri'] as String? ?? ''
    ..detailsUrl = json['href'] as String? ?? ''
    ..externalUrls =
        (json['external_urls'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(k, e as String),
        ) ??
        {};
}

Map<String, dynamic> _$PlaylistDefToJson(PlaylistDef instance) =>
    <String, dynamic>{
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

const _$PlaylistDefJsonSchema = {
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
    'items': {r'$ref': r'#/$defs/PlaylistTracksDef'},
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
    'ArtistLiteDef': {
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
    },
    'RestrictionsDef': {
      'type': 'object',
      'properties': {
        'reason': {
          'enum': ['none', 'market', 'product', 'explicit'],
          'default': 'none',
        },
      },
      'required': ['reason'],
    },
    'AlbumLiteDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'album_type': {
          'enum': ['album', 'single', 'compilation'],
        },
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'total_tracks': {'type': 'integer'},
        'release_date': {'type': 'string', 'format': 'date-time'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'restrictions': {r'$ref': r'#/$defs/RestrictionsDef'},
        'href': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
        'uri': {'type': 'string', 'default': ''},
      },
      'required': [
        'id',
        'name',
        'album_type',
        'images',
        'total_tracks',
        'release_date',
        'artists',
      ],
    },
    'TrackDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'disc_number': {'type': 'integer', 'default': 0},
        'track_number': {'type': 'integer'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'album': {r'$ref': r'#/$defs/AlbumLiteDef'},
        'duration_ms': {'type': 'integer'},
        'explicit': {'type': 'boolean', 'default': false},
        'is_playable': {'type': 'boolean', 'default': true},
        'uri': {'type': 'string', 'default': ''},
        'restrictions': {r'$ref': r'#/$defs/RestrictionsDef'},
        'isrc': {'type': 'string', 'default': ''},
        'ean': {'type': 'string', 'default': ''},
        'upc': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
      },
      'required': [
        'id',
        'name',
        'track_number',
        'artists',
        'album',
        'duration_ms',
      ],
    },
    'PlaylistTrackDef': {
      'type': 'object',
      'properties': {
        'item': {r'$ref': r'#/$defs/TrackDef'},
        'added_at': {'type': 'string', 'format': 'date-time'},
        'added_by': {'type': 'string', 'default': ''},
        'is_local': {'type': 'boolean', 'default': false},
      },
      'required': ['item'],
    },
    'PlaylistTracksDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'next': {'type': 'string', 'default': ''},
        'previous': {'type': 'string', 'default': ''},
        'items': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/PlaylistTrackDef'},
        },
      },
      'required': ['href', 'items'],
    },
  },
};
