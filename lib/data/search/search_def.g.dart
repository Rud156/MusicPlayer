// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchDef _$SearchDefFromJson(Map<String, dynamic> json) => SearchDef()
  ..tracks = json['tracks'] == null
      ? null
      : TrackSearchDef.fromJson(json['tracks'] as Map<String, dynamic>)
  ..albums = json['albums'] == null
      ? null
      : AlbumSearchDef.fromJson(json['albums'] as Map<String, dynamic>)
  ..artists = json['artists'] == null
      ? null
      : ArtistSearchDef.fromJson(json['artists'] as Map<String, dynamic>)
  ..playlists = json['playlists'] == null
      ? null
      : PlaylistSearchDef.fromJson(json['playlists'] as Map<String, dynamic>);

Map<String, dynamic> _$SearchDefToJson(SearchDef instance) => <String, dynamic>{
  'tracks': instance.tracks,
  'albums': instance.albums,
  'artists': instance.artists,
  'playlists': instance.playlists,
};

const _$SearchDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'tracks': {r'$ref': r'#/$defs/TrackSearchDef'},
    'albums': {r'$ref': r'#/$defs/AlbumSearchDef'},
    'artists': {r'$ref': r'#/$defs/ArtistSearchDef'},
    'playlists': {r'$ref': r'#/$defs/PlaylistSearchDef'},
  },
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
    'TrackSearchDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'next': {'type': 'string', 'default': ''},
        'previous': {'type': 'string', 'default': ''},
        'items': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/TrackDef'},
        },
      },
      'required': ['href', 'items'],
    },
    'AlbumSearchDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'next': {'type': 'string', 'default': ''},
        'previous': {'type': 'string', 'default': ''},
        'items': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/AlbumLiteDef'},
        },
      },
      'required': ['href', 'items'],
    },
    'ArtistDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'href': {'type': 'string', 'default': ''},
        'uri': {'type': 'string', 'default': ''},
        'external_urls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
          'default': {},
        },
      },
      'required': ['id', 'name', 'images'],
    },
    'ArtistSearchDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'next': {'type': 'string', 'default': ''},
        'previous': {'type': 'string', 'default': ''},
        'items': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistDef'},
        },
      },
      'required': ['href', 'items'],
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
    'PlaylistDef': {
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
    },
    'PlaylistSearchDef': {
      'type': 'object',
      'properties': {
        'href': {'type': 'string'},
        'next': {'type': 'string', 'default': ''},
        'previous': {'type': 'string', 'default': ''},
        'items': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/PlaylistDef'},
        },
      },
      'required': ['href', 'items'],
    },
  },
};
