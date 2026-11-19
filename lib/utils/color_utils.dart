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

  static Color getComplementaryColor(Color color) {
    final HSLColor hslColor = HSLColor.fromColor(color);
    final double complementaryHue = (hslColor.hue + 180.0) % 360.0;
    return hslColor.withHue(complementaryHue).toColor();
  }
}
