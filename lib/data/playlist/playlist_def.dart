import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_tracks_def.dart';
import 'package:idk_some_flutter_app/data/user/user_lite_def.dart';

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
  final UserLiteDef owner;

  // Tracks
  final PlaylistTracksDef tracks;

  // Additional Details
  String versionId = "";
  String uri = "";
  String detailsUrl = "";
  Map<String, String> externalUrls = {};

  PlaylistDef({
    required this.id,
    required this.name,
    required this.images,
    required this.owner,
    required this.tracks,
  });

  factory PlaylistDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String jId,
      "name": final String jName,
      "description": final String? jDescription,
      "images": final List<Map<String, Object>> jImages,
      "owner": final Map<String, Object> jOwner,
      "collaborative": final bool jIsCollaborative,
      "public": final bool jIsPublic,
      "version_id": final String jVersionId,
      "uri": final String jUri,
      "href": final String jHref,
      "external_urls": final Map<String, String> jExternalUrls,
      "items": final Map<String, Object> jItems,
    }) {
      final PlaylistDef playlistDef = PlaylistDef(
        id: jId,
        name: jName,
        images: jImages.map((imageJson) => ImageDef.fromSpotifyJson(imageJson)).toList(),
        owner: UserLiteDef.fromSpotifyJson(jOwner),
        tracks: PlaylistTracksDef.fromSpotifyJson(jItems),
      );

      playlistDef.description = jDescription ?? "";
      playlistDef.isCollaborative = jIsCollaborative;
      playlistDef.isPublic = jIsPublic;
      playlistDef.versionId = jVersionId;
      playlistDef.uri = jUri;
      playlistDef.detailsUrl = jHref;
      playlistDef.externalUrls = jExternalUrls;

      return playlistDef;
    } else {
      throw FormatException("Invalid JSON format for PlaylistDef");
    }
  }
}
