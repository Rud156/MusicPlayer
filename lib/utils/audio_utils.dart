import 'package:font_awesome_flutter/font_awesome_flutter.dart';

sealed class AudioUtils {
  // Constants
  static const FaIconData _IconMute = FontAwesomeIcons.volumeXmark;
  static const FaIconData _Icon25Per = FontAwesomeIcons.volumeOff;
  static const FaIconData _Icon50Per = FontAwesomeIcons.volumeLow;
  static const FaIconData _Icon75Per = FontAwesomeIcons.volumeHigh;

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
}
