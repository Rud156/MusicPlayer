import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';

sealed class PlayerUtils {
  //　Volume Constants
  static const FaIconData _IconMute = FontAwesomeIcons.volumeXmark;
  static const FaIconData _Icon25Per = FontAwesomeIcons.volumeOff;
  static const FaIconData _Icon50Per = FontAwesomeIcons.volumeLow;
  static const FaIconData _Icon75Per = FontAwesomeIcons.volumeHigh;

  // Repeat Constants
  static const IconData _IconRepeatOff = Icons.repeat;
  static const IconData _IconRepeatContext = Icons.repeat;
  static const IconData _IconRepeatTrack = Icons.repeat_one;

  // Colors
  static const Color ColorDisabled = ColorValues.SpotifyGray_2;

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

  static IconData resolveRepeatIcon(RepeatState repeatState) {
    switch (repeatState) {
      case RepeatState.Off:
        return _IconRepeatOff;
      case RepeatState.Context:
        return _IconRepeatContext;
      case RepeatState.Track:
        return _IconRepeatTrack;
    }
  }

  static Color resolveRepeatColor(RepeatState repeatState) {
    switch (repeatState) {
      case RepeatState.Off:
        return ColorValues.OffWhite;
      case RepeatState.Track:
        return ColorValues.SpotifyMainColor;
      case RepeatState.Context:
        return ColorValues.SpotifyMainColor;
    }
  }

  static IconData resolveDeviceIcon(DeviceType deviceType) {
    switch (deviceType) {
      case DeviceType.Computer:
        return Icons.computer;
      case DeviceType.Smartphone:
        return Icons.smartphone;
      case DeviceType.Speaker:
        return Icons.speaker;
      case DeviceType.TV:
        return Icons.tv;
      case DeviceType.AudioDongle:
        return Icons.usb;
      case DeviceType.GameConsole:
        return Icons.videogame_asset;
      case DeviceType.Automobile:
        return Icons.directions_car;
      case DeviceType.Tablet:
        return Icons.tablet;
      case DeviceType.CastAudio:
        return Icons.cast;
      case DeviceType.Unknown:
        return Icons.device_unknown;
    }
  }
}
