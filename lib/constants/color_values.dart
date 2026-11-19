import 'dart:ui';

sealed class ColorValues {
  static const Color SpotifyMainColor = Color(0xFF1DB954);
  static const Color SpotifyMainGray = Color(0xFF212121);
  static const Color SpotifyGray_1 = Color(0xFF121212);
  static const Color SpotifyGray_2 = Color(0xFF535353);
  static const Color SpotifyGray_3 = Color(0xFFB3B3B3);

  static const Color SuccessColor = SpotifyMainColor;
  static const Color ErrorColor = Color(0xFFD92442);
  static const Color WarningColor = Color(0xFFDC9D29);

  static const Color DarkGrey = Color(0xFFD1D1D1);
  static const Color Grey = Color(0xFFE1DBD6);
  static const Color LightGrey = Color(0xFFE2E2E2);
  static const Color OffWhite = Color(0xFFF9F6F2);

  static const Color FavoriteColor = Color(0xFFE0245E);

  static const double DefaultHoverAlpha = 0.25;
}
