import 'dart:ui' as ui;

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

  const ABlurImage({
    super.key,

    required this._backgroundBlurX,
    required this._backgroundBlurY,
    required this._backgroundOverlayColor,

    required this._imageUrl,
    required this._imageWidth,
    required this._imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: _backgroundBlurX, sigmaY: _backgroundBlurY),
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(_backgroundOverlayColor, ui.BlendMode.multiply),
        child: Image.network(_imageUrl, width: _imageWidth, height: _imageHeight, fit: BoxFit.cover),
      ),
    );
  }
}
