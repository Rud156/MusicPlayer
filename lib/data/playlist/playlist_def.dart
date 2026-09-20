import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/common/owner_lite_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_tracks_def.dart';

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
  final OwnerLiteDef owner;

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
