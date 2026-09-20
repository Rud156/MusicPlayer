class PlaylistOwnerDef {
  final String id;
  final String displayName;

  // Additional Details
  int followers = 0;
  String uri = "";
  String detailsUrl = "";
  List<String> externalUrls = [];

  PlaylistOwnerDef({required this.id, required this.displayName});
}
