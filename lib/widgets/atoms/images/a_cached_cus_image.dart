import 'package:cached_network_image/cached_network_image.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/services/custom_cache_service.dart';
import 'package:material_ui/material_ui.dart';

class ACachedCusImage extends StatelessWidget {
  final String _imageUrl;

  final double _imageWidth;
  final double _imageHeight;
  final BoxFit _fit;

  const ACachedCusImage({
    super.key,

    required this._imageUrl,

    required this._imageWidth,
    required this._imageHeight,
    this._fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: _imageUrl,
      cacheManager: CustomCacheService(),
      fit: _fit,
      placeholder: (BuildContext context, String url) {
        return Container(
          width: _imageWidth,
          height: _imageHeight,
          color: ColorValues.SpotifyMainGray,
          child: const Center(child: CircularProgressIndicator(color: ColorValues.SpotifyMainColor)),
        );
      },
      errorWidget: (context, url, error) => Container(
        width: _imageWidth,
        height: _imageHeight,
        color: ColorValues.SpotifyMainGray,
        child: const Icon(Icons.error, color: ColorValues.ErrorColor),
      ),
    );
  }
}
