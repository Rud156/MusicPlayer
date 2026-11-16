import 'dart:ui' as ui;

import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:material_ui/material_ui.dart';

class AContextActionButtonList extends StatelessWidget {
  // Constants
  static const double _BackgroundBlur = 14;

  final void Function() _onPressed;

  final List<MapEntry<String, void Function()>> _actions;
  final double _positionX;
  final double _positionY;

  const AContextActionButtonList({
    super.key,

    required this._onPressed,

    required this._actions,
    required this._positionX,
    required this._positionY,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onPressed,

      child: SizedBox.expand(
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: _BackgroundBlur, sigmaY: _BackgroundBlur),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  ColorValues.SpotifyMainGray.withValues(alpha: 0.35),
                  ui.BlendMode.multiply,
                ),
                child: SizedBox.expand(child: ColoredBox(color: ColorValues.SpotifyMainGray.withValues(alpha: 0.35))),
              ),
            ),

            Positioned(
              left: _positionX,
              top: _positionY,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: StyleValues.Space200,

                children: _actions.map((MapEntry<String, void Function()> action) {
                  return AUnderlineAnimatedText(
                    text: action.key,

                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w400,
                      fontSize: FontValues.TextSize25,
                      color: ColorValues.OffWhite,
                    ),
                    onPressed: action.value,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
