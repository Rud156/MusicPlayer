import 'package:idk_some_flutter_app/data/common/image_def.dart';

extension ListImageDefExtensions on List<ImageDef> {
  ImageDef getBestImage() {
    ImageDef imageDef = this[0];

    for (int i = 1; i < length; i++) {
      if (this[i].width > imageDef.width || this[i].height > imageDef.height) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }

  ImageDef getSmallestImage() {
    ImageDef imageDef = this[0];

    for (int i = 1; i < length; i++) {
      if (this[i].width < imageDef.width || this[i].height < imageDef.height) {
        imageDef = this[i];
      }
    }

    return imageDef;
  }
}
