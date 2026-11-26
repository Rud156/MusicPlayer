import 'package:cached_network_image/cached_network_image.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/custom_image_cache_service.dart';
import 'package:material_ui/material_ui.dart';

sealed class ColorUtils {
  static Future<ColorScheme> getColorSchemeFromImage(String imageUrl) async {
    final imageProvider = ResizeImage.resizeIfNeeded(
      StyleValues.SpotifyImageSizeDefault.toInt(),
      StyleValues.SpotifyImageSizeDefault.toInt(),
      CachedNetworkImageProvider(imageUrl, cacheManager: CustomImageCacheService()),
    );
    return await ColorScheme.fromImageProvider(provider: imageProvider);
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
