import 'dart:ui' as ui;

import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:material_ui/material_ui.dart';

class ABlurImage extends StatelessWidget {
  // Image Background
  final double _backgroundBlurX;
  final double _backgroundBlurY;
  final Color _backgroundOverlayColor;

  // Image
  final String _imageUrl;
  final double _imageWidth;
  final double _imageHeight;

  final bool _isNetworkImage;

  const ABlurImage({
    super.key,

    required this._backgroundBlurX,
    required this._backgroundBlurY,
    required this._backgroundOverlayColor,

    required this._imageUrl,
    required this._imageWidth,
    required this._imageHeight,

    this._isNetworkImage = true,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: _backgroundBlurX, sigmaY: _backgroundBlurY),
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(_backgroundOverlayColor, ui.BlendMode.multiply),
        child: _isNetworkImage
            ? ACachedCusImage(
                imageUrl: _imageUrl,
                imageWidth: _imageWidth,
                imageHeight: _imageHeight,
                memCacheWidth: StyleValues.SpotifyImageSizeDefault,
                memCacheHeight: StyleValues.SpotifyImageSizeDefault,
              )
            : Image.asset(_imageUrl, width: _imageWidth, height: _imageHeight, fit: BoxFit.cover),
      ),
    );
  }
}
