// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_tracks_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaylistTracksDef _$PlaylistTracksDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return PlaylistTracksDef(
      additionalTrackDetailsUrl: json['href'] as String,
      tracks: (json['items'] as List<dynamic>)
          .map((e) => PlaylistTrackDef.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
    ..nextPageAdditionalTrackDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalTrackDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$PlaylistTracksDefToJson(PlaylistTracksDef instance) => <String, dynamic>{
  'href': instance.additionalTrackDetailsUrl,
  'next': instance.nextPageAdditionalTrackDetailsUrl,
  'previous': instance.previousPageAdditionalTrackDetailsUrl,
  'items': instance.tracks,
};

const _$PlaylistTracksDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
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
  r'$defs': {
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
    'ImageDef': {
      'type': 'object',
      'properties': {
        'url': {'type': 'string'},
        'width': {'type': 'integer'},
        'height': {'type': 'integer'},
      },
      'required': ['url', 'width', 'height'],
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
      'required': ['id', 'name', 'album_type', 'images', 'total_tracks', 'release_date', 'artists'],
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
      'required': ['id', 'name', 'track_number', 'artists', 'album', 'duration_ms'],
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
    'PlaylistTrackDef': {
      'type': 'object',
      'properties': {
        'item': {r'$ref': r'#/$defs/TrackDef'},
        'added_at': {'type': 'string', 'format': 'date-time'},
        'added_by': {r'$ref': r'#/$defs/UserLiteDef'},
        'is_local': {'type': 'boolean', 'default': false},
      },
      'required': ['item'],
    },
  },
};

PlaylistTrackDef _$PlaylistTrackDefFromJson(Map<String, dynamic> json) =>
    PlaylistTrackDef(track: PlaylistTrackDef.playlistItemFromJson(json['item'] as Map<String, dynamic>))
      ..addedAt = json['added_at'] == null ? null : DateTime.parse(json['added_at'] as String)
      ..addedBy = json['added_by'] == null ? null : UserLiteDef.fromJson(json['added_by'] as Map<String, dynamic>)
      ..isLocal = json['is_local'] as bool? ?? false;

Map<String, dynamic> _$PlaylistTrackDefToJson(PlaylistTrackDef instance) => <String, dynamic>{
  'item': PlaylistTrackDef.playlistItemToJson(instance.track),
  'added_at': instance.addedAt?.toIso8601String(),
  'added_by': instance.addedBy,
  'is_local': instance.isLocal,
};

const _$PlaylistTrackDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'item': {r'$ref': r'#/$defs/TrackDef'},
    'added_at': {'type': 'string', 'format': 'date-time'},
    'added_by': {r'$ref': r'#/$defs/UserLiteDef'},
    'is_local': {'type': 'boolean', 'default': false},
  },
  'required': ['item'],
  r'$defs': {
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
    'ImageDef': {
      'type': 'object',
      'properties': {
        'url': {'type': 'string'},
        'width': {'type': 'integer'},
        'height': {'type': 'integer'},
      },
      'required': ['url', 'width', 'height'],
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
      'required': ['id', 'name', 'album_type', 'images', 'total_tracks', 'release_date', 'artists'],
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
      'required': ['id', 'name', 'track_number', 'artists', 'album', 'duration_ms'],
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
  },
};
