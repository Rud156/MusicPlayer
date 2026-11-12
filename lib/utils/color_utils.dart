import 'package:material_ui/material_ui.dart';

sealed class ColorUtils {
  static Future<ColorScheme> getColorSchemeFromImage(String imageUrl) async {
    final NetworkImage networkImage = NetworkImage(imageUrl);
    return await ColorScheme.fromImageProvider(provider: networkImage);
  }

  static Color getContrastingTextColor(Color backgroundColor) {
    final double luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
