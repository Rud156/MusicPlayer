import 'package:idk_some_flutter_app/data/common/image_def.dart';

class UserDef {
  final String id;
  final String displayName;
  final List<ImageDef> profileImage;

  String uri = "";
  String uid = "";

  UserDef({required this.id, required this.displayName, required this.profileImage});

  factory UserDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "account_id": final String jId,
      "display_name": final String jDisplayName,
      "images": final List<Map<String, Object>> jImages,
      "uri": final String jUri,
      "id": final String jUid,
    }) {
      final UserDef userDef = UserDef(
        id: jId,
        displayName: jDisplayName,
        profileImage: jImages.map((imageJson) => ImageDef.fromSpotifyJson(imageJson)).toList(),
      );

      userDef.uri = jUri;
      userDef.uid = jUid;

      return userDef;
    } else {
      throw FormatException("Invalid JSON format for UserDef");
    }
  }
}
