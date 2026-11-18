import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';

extension ListImageDefExtensions on List<ImageDef> {
  ImageDef getBestImage() {
    if (isEmpty) {
      return ImageDef(url: AssetValues.DefaultUnknownNetworkImage640, width: 640, height: 640);
    }

    ImageDef imageDef = this[0];

    for (int i = 1; i < length; i++) {
      if (this[i].width > imageDef.width || this[i].height > imageDef.height) {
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

    for (int i = 1; i < length; i++) {
      if (this[i].width < imageDef.width || this[i].height < imageDef.height) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }
}
