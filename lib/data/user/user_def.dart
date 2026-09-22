import 'package:idk_some_flutter_app/data/common/image_def.dart';

class UserDef {
  final String id;
  final String displayName;
  final String email;
  final ImageDef profileImage;

  String uri = "";
  String uid = "";

  UserDef({
    required this.id,
    required this.displayName,
    required this.email,
    required this.profileImage,
  });
}
