import 'dart:io';

class SpotifyItemTypesDef {
  static const String Track = "track";
  static const String Album = "album";
  static const String Artist = "artist";
  static const String Show = "show";

  static const String Spotify = "spotify";

  static String get AppName => "Flutter Music: ${Platform.localHostname}";
}
