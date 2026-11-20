import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';

extension ListImageDefExtensions on List<ImageDef> {
  ImageDef getBestImage() {
    if (isEmpty) {
      return ImageDef(url: AssetValues.DefaultUnknownNetworkImage640, width: 640, height: 640);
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
      return ImageDef(url: AssetValues.DefaultUnknownNetworkImage64, width: 64, height: 64);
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
}
