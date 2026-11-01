import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

sealed class MVolumeSliderState {
  static OverlayEntry getVolumeSliderPopup() {
    return OverlayEntry(
      builder: (BuildContext context) {
        return Positioned(
          child: Container(
            width: StyleValues.SizeColumn4,
            height: StyleValues.ListItemHeightSmall,
            decoration: BoxDecoration(
              color: ColorValues.SpotifyGray_2,
              borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
            ),
            child: Stack(),
          ),
        );
      },
    );
  }
}
