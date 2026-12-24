import 'dart:io';

class SpotifyItemTypesDef {
  static const String Track = "track";
  static const String Album = "album";
  static const String Artist = "artist";
  static const String Playlist = "playlist";

  static const String Spotify = "spotify";

  static const String AppId = "com.rud156.flutter_music";
  // ignore: non_constant_identifier_names
  static String get AppName => "Flutter Music: ${Platform.localHostname}";
}
