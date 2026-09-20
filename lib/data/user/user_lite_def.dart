class UserLiteDef {
  final String id;
  final String displayName;

  // Additional Details
  int followers = 0;
  String uri = "";
  String detailsUrl = "";
  List<String> externalUrls = [];

  UserLiteDef({required this.id, required this.displayName});
}
