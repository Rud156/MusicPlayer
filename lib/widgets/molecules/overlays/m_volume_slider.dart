import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';

class MVolumeSliderOverlay extends StatelessWidget {
  // Constants
  static const FaIconData _IconMute = FontAwesomeIcons.volumeXmark;
  static const FaIconData _Icon25Per = FontAwesomeIcons.volumeOff;
  static const FaIconData _Icon50Per = FontAwesomeIcons.volumeLow;
  static const FaIconData _Icon75Per = FontAwesomeIcons.volumeHigh;

  // Overlay Functions
  final void Function(PointerEnterEvent)? _onEnter;
  final void Function(PointerExitEvent)? _onExit;

  // Data
  final int _volumePercent;
  final void Function(double) _handleVolumeChange;

  const MVolumeSliderOverlay({
    super.key,
    required this._volumePercent,
    required this._handleVolumeChange,
    this._onEnter,
    this._onExit,
  });

  static FaIconData resolveVolumeIcon(int volume) {
    if (volume == 0) {
      return _IconMute;
    } else if (volume <= 25) {
      return _Icon25Per;
    } else if (volume <= 50) {
      return _Icon50Per;
    } else {
      return _Icon75Per;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.canvas,
      color: ColorValues.SpotifyGray_2,

      child: MouseRegion(
        onEnter: _onEnter,
        onExit: _onExit,

        child: Container(
          width: StyleValues.SizeColumn4,
          height: StyleValues.ListItemHeightSmall,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(StyleValues.BorderRadiusDefault),
            border: Border.all(color: ColorValues.SpotifyGray_1, width: StyleValues.StrokeWidth),
            color: ColorValues.SpotifyGray_2,
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FaIcon(resolveVolumeIcon(_volumePercent), size: StyleValues.IconSizeTiny, color: ColorValues.OffWhite),

              SizedBox(
                width: StyleValues.SizeColumn3,
                height: StyleValues.BorderRadiusDefault,
                child: SliderTheme(
                  data: SliderThemeData(
                    // Colors
                    thumbColor: ColorValues.SpotifyMainColor,
                    activeTrackColor: ColorValues.SpotifyMainColor,
                    inactiveTrackColor: ColorValues.SpotifyGray_1,

                    // Size
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: StyleValues.PlayerSliderThumbSize),
                  ),
                  child: Slider(
                    value: _volumePercent.toDouble(),
                    min: DeviceDef.MinVolume.toDouble(),
                    max: DeviceDef.MaxVolume.toDouble(),
                    divisions: DeviceDef.MaxVolume,
                    onChanged: _handleVolumeChange,
                  ),
                ),
              ),

              Text("$_volumePercent%", style: GoogleFonts.cherryBombOne(color: ColorValues.OffWhite)),
            ],
          ),
        ),
      ),
    );
  }
}
