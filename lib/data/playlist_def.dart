import 'package:idk_some_flutter_app/data/image_def.dart';
import 'package:idk_some_flutter_app/data/playlist_owner_def.dart';
import 'package:idk_some_flutter_app/data/track_def.dart';

class PlaylistDef {
  final String id;

  // Playlist Display Details
  final String name;
  String description = "";
  final List<ImageDef> images;

  // Playlist Settings
  bool isCollaborative = false;
  bool isPublic = false;

  // Owner
  final PlaylistOwnerDef owner;

  // Tracks
  final PlaylistTracksDef tracks;

  // Additional Details
  String versionId = "";
  String uri = "";
  String detailsUrl = "";
  List<String> externalUrls = [];

  PlaylistDef({
    required this.id,
    required this.name,
    required this.images,
    required this.owner,
    required this.tracks,
  });
}



class PlaylistTracksDef {
  final String additionalTrackDetailsUrl;
  int total = 0;
  int limit = 0;
  int offset = 0;
  String nextPageAdditionalTrackDetailsUrl = "";
  String previousPageAdditionalTrackDetailsUrl = "";
  final List<PlaylistTrackDef> tracks;

  PlaylistTracksDef({required this.additionalTrackDetailsUrl, required this.tracks});
}

class PlaylistTrackDef {
  final TrackDef track;

  // Track Addition Details
  DateTime? addedAt;
  String addedById = "";
  bool isLocal = false;

  PlaylistTrackDef({required this.track});
}