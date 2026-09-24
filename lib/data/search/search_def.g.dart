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
    'AlbumLiteDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'albumType': {'type': 'object'},
        'images': {
          'type': 'array',
          'items': {'type': 'string'},
        },
        'trackCount': {'type': 'integer'},
        'releaseDate': {'type': 'string', 'format': 'date-time'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'restrictedReason': {'type': 'object'},
        'detailsUrl': {'type': 'string'},
        'externalUrls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
        },
        'uri': {'type': 'string'},
      },
      'required': [
        'id',
        'name',
        'albumType',
        'images',
        'trackCount',
        'releaseDate',
        'artists',
      ],
    },
    'TrackDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'discNumber': {'type': 'integer'},
        'trackNumber': {'type': 'integer'},
        'artists': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ArtistLiteDef'},
        },
        'album': {r'$ref': r'#/$defs/AlbumLiteDef'},
        'durationMs': {'type': 'integer'},
        'explicit': {'type': 'boolean'},
        'isPlayable': {'type': 'boolean'},
        'uri': {'type': 'string'},
        'restrictedReason': {'type': 'object'},
        'isrc': {'type': 'string'},
        'ean': {'type': 'string'},
        'upc': {'type': 'string'},
        'externalUrls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
        },
      },
      'required': [
        'id',
        'name',
        'trackNumber',
        'artists',
        'album',
        'durationMs',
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
    'ImageDef': {
      'type': 'object',
      'properties': {
        'url': {'type': 'string'},
        'width': {'type': 'integer'},
        'height': {'type': 'integer'},
      },
      'required': ['url', 'width', 'height'],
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
        'track': {r'$ref': r'#/$defs/TrackDef'},
        'addedAt': {'type': 'string', 'format': 'date-time'},
        'addedById': {'type': 'string'},
        'isLocal': {'type': 'boolean'},
      },
    },
    'PlaylistTracksDef': {
      'type': 'object',
      'properties': {
        'additionalTrackDetailsUrl': {'type': 'string'},
        'nextPageAdditionalTrackDetailsUrl': {'type': 'string'},
        'previousPageAdditionalTrackDetailsUrl': {'type': 'string'},
        'tracks': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/PlaylistTrackDef'},
        },
      },
      'required': ['additionalTrackDetailsUrl', 'tracks'],
    },
    'PlaylistDef': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'name': {'type': 'string'},
        'description': {'type': 'string'},
        'images': {
          'type': 'array',
          'items': {r'$ref': r'#/$defs/ImageDef'},
        },
        'isCollaborative': {'type': 'boolean'},
        'isPublic': {'type': 'boolean'},
        'owner': {r'$ref': r'#/$defs/UserLiteDef'},
        'tracks': {r'$ref': r'#/$defs/PlaylistTracksDef'},
        'versionId': {'type': 'string'},
        'uri': {'type': 'string'},
        'detailsUrl': {'type': 'string'},
        'externalUrls': {
          'type': 'object',
          'additionalProperties': {'type': 'string'},
        },
      },
      'required': ['id', 'name', 'images', 'owner', 'tracks'],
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
