import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';

extension ListImageDefExtensions on List<ImageDef> {
  ImageDef getBestImage() {
    if (isEmpty) {
      return ImageDef(
        url: AssetValues.DefaultUnknownNetworkImage640,
        width: StyleValues.SpotifyImageSizeLarge.toInt(),
        height: StyleValues.SpotifyImageSizeLarge.toInt(),
      );
    }

    ImageDef imageDef = this[0];
    // Basically if there was a null width or height, we don't care just return whichever...
    if (imageDef.width == null || imageDef.height == null) {
      return imageDef;
    }

    for (int i = 1; i < length; i++) {
      // Basically if there was a null width or height, we don't care just return whichever...
      if (this[i].width == null || this[i].height == null) {
        break;
      }

      if (this[i].width! > imageDef.width! || this[i].height! > imageDef.height!) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }

  ImageDef getSmallestImage() {
    if (isEmpty) {
      return ImageDef(
        url: AssetValues.DefaultUnknownNetworkImage64,
        width: StyleValues.SpotifyImageSizeSmall.toInt(),
        height: StyleValues.SpotifyImageSizeSmall.toInt(),
      );
    }

    ImageDef imageDef = this[0];
    // Basically if there was a null width or height, we don't care just return whichever...
    if (imageDef.width == null || imageDef.height == null) {
      return imageDef;
    }

    for (int i = 1; i < length; i++) {
      // Basically if there was a null width or height, we don't care just return whichever...
      if (this[i].width == null || this[i].height == null) {
        break;
      }

      if (this[i].width! < imageDef.width! || this[i].height! < imageDef.height!) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }

  ImageDef getMiddleImage() {
    if (isEmpty) {
      return ImageDef(
        url: AssetValues.DefaultUnknownNetworkImage300,
        width: StyleValues.SpotifyImageSizeDefault.toInt(),
        height: StyleValues.SpotifyImageSizeDefault.toInt(),
      );
    }

    ImageDef imageDef = this[0];
    // Basically if there was a null width or height, we don't care just return whichever...
    if (imageDef.width == null || imageDef.height == null) {
      return imageDef;
    }

    for (int i = 1; i < length; i++) {
      // Basically if there was a null width or height, we don't care just return whichever...
      if (this[i].width == null || this[i].height == null) {
        break;
      }

      if (this[i].width! == StyleValues.SpotifyImageSizeDefault.toInt() &&
          this[i].height! == StyleValues.SpotifyImageSizeDefault.toInt()) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }
}
