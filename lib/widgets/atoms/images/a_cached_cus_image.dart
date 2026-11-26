import 'package:cached_network_image/cached_network_image.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/custom_image_cache_service.dart';
import 'package:material_ui/material_ui.dart';

class ACachedCusImage extends StatelessWidget {
  final String _imageUrl;

  final double _imageWidth;
  final double _imageHeight;
  final BoxFit _fit;

  final double memCacheWidth;
  final double memCacheHeight;

  const ACachedCusImage({
    super.key,

    required this._imageUrl,

    required this._imageWidth,
    required this._imageHeight,
    this._fit = BoxFit.cover,

    this.memCacheWidth = StyleValues.SpotifyImageSizeLarge,
    this.memCacheHeight = StyleValues.SpotifyImageSizeLarge,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      width: _imageWidth,
      height: _imageHeight,
      memCacheWidth: memCacheWidth.toInt(),
      memCacheHeight: memCacheHeight.toInt(),
      imageUrl: _imageUrl,
      cacheManager: CustomImageCacheService(),
      fit: _fit,
      fadeInDuration: const Duration(milliseconds: StyleValues.AnimDurationShort),
      fadeOutDuration: const Duration(milliseconds: StyleValues.AnimDurationShort),
      placeholder: (BuildContext context, String url) {
        return Center(
          child: SizedBox(
            width: _imageWidth,
            height: _imageHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  color: ColorValues.SpotifyMainColor,
                  backgroundColor: ColorValues.SpotifyMainGray,
                  strokeWidth: StyleValues.StrokeWidth,
                  semanticsLabel: "Loading Infinitely",
                ),

                Padding(
                  padding: EdgeInsets.all(StyleValues.Space100),
                  child: Image(image: AssetImage(AssetValues.SpotifyLogoPath), semanticLabel: "Spotify Icon"),
                ),
              ],
            ),
          ),
        );
      },
      errorWidget: (BuildContext context, String url, Object error) {
        return Container(
          width: _imageWidth,
          height: _imageHeight,
          color: ColorValues.SpotifyMainGray,
          child: const Icon(Icons.error, color: ColorValues.ErrorColor, size: StyleValues.IconSizeLarge),
        );
      },
    );
  }
}
