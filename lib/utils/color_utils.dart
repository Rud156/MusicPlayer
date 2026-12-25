import 'package:cached_network_image/cached_network_image.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/custom_image_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palette_generator_master/palette_generator_master.dart';

sealed class ColorUtils {
  static Future<ColorScheme> getColorSchemeFromImage(String imageUrl) async {
    final imageProvider = ResizeImage.resizeIfNeeded(
      StyleValues.SpotifyImageSizeDefault.toInt(),
      StyleValues.SpotifyImageSizeDefault.toInt(),
      CachedNetworkImageProvider(imageUrl, cacheManager: CustomImageCacheService()),
    );
    return await ColorScheme.fromImageProvider(provider: imageProvider);
  }

  static Future<PaletteGeneratorMaster> getPaletteFromImage(String imageUrl) async {
    final imageProvider = ResizeImage.resizeIfNeeded(
      StyleValues.SpotifyImageSizeDefault.toInt(),
      StyleValues.SpotifyImageSizeDefault.toInt(),
      CachedNetworkImageProvider(imageUrl, cacheManager: CustomImageCacheService()),
    );
    return await PaletteGeneratorMaster.fromImageProvider(imageProvider, maximumColorCount: 16, generateHarmony: true);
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

extension PalletGeneratorMasterExtension on PaletteGeneratorMaster {
  Color getLightColor() {
    Color finalColor =
        lightVibrantColor?.color ??
        lightMutedColor?.color ??
        vibrantColor?.color ??
        dominantColor?.color ??
        ColorValues.OffWhite;

    if (finalColor.computeLuminance() < 0.179) {
      return ColorValues.OffWhite;
    }

    return finalColor;
  }
}
