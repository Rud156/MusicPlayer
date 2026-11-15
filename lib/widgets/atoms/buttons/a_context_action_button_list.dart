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

  final List<MapEntry<String, void Function()>> actions;

  const AContextActionButtonList({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: _BackgroundBlur, sigmaY: _BackgroundBlur),
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(ColorValues.OffWhite.withValues(alpha: 0.35), ui.BlendMode.multiply),
            child: Column(
              spacing: StyleValues.Space400,
              children: actions
                  .map(
                    (action) => AUnderlineAnimatedText(
                      text: action.key,
                      onPressed: action.value,

                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        fontSize: FontValues.TextSize100,
                        color: ColorValues.OffWhite,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
