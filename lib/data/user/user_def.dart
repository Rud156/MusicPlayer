import 'package:idk_some_flutter_app/data/common/image_def.dart';

class UserDef {
  final String accountId;
  final String displayName;
  final String email;
  final ImageDef profileImage;

  String uri = "";
  String uid = "";

  UserDef({
    required this.accountId,
    required this.displayName,
    required this.email,
    required this.profileImage,
  });
}
