import 'dart:math' as math;

import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';

class MFavoriteButton extends StatelessWidget {
  final void Function() _onPressed;
  final AnimationController _favAnimController;
  final bool _isFavorite;
  final double _iconSize;

  const MFavoriteButton({
    super.key,
    required this._isFavorite,
    required this._favAnimController,
    required this._onPressed,
    this._iconSize = StyleValues.IconSizeTiny,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _favAnimController,
      builder: (BuildContext context, Widget? child) {
        // The animation from Favorite to Un-Favorite is:
        // Shake
        // Scale and Shake
        // Change Icon to Broken Heart
        // Scale and Fade Out
        // Do the reverse for Un-Favorite to Favorite...

        final double progress = _favAnimController.value;
        double shakeAngle = 0;
        double scaleAmount = 1;
        double opacity = 0;
        final Color? iconColor = Color.lerp(ColorValues.FavoriteColor, ColorValues.OffWhite, progress);

        // Forward is Favorite to Un-Favorite
        // Reverse is Un-Favorite to Favorite
        if (progress > 0 && progress <= ColorValues.DefaultHoverAlpha) {
          shakeAngle = math.sin(progress.map(0, ColorValues.DefaultHoverAlpha, -10, 10).toRadians());
          opacity = 1;
          scaleAmount = 1;
        } else if (progress > ColorValues.DefaultHoverAlpha && progress <= 0.5) {
          shakeAngle = math.sin(progress.map(ColorValues.DefaultHoverAlpha, 0.5, -10, 10).toRadians());
          scaleAmount = progress.map(ColorValues.DefaultHoverAlpha, 0.5, 1, 1.2);
          opacity = 1;
        } else if (progress > 0.5 && progress < 1) {
          shakeAngle = 0;
          scaleAmount = progress.map(0.5, 1, 1.2, 1);
          opacity = progress.map(0.5, 1, 1, 0);
        } else {
          shakeAngle = 0;
          scaleAmount = 1;
          opacity = 0;
        }

        return AIconOnlyButton(
          iconColor: iconColor!,
          onPressed: _onPressed,
          iconSize: _iconSize,
          icon: Transform.rotate(
            angle: shakeAngle,
            child: Transform.scale(
              scale: scaleAmount,
              child: Stack(
                children: [
                  _isFavorite && opacity == 0 ? FaIcon(FontAwesomeIcons.solidHeart) : FaIcon(FontAwesomeIcons.heart),
                  if (opacity != 0) Opacity(opacity: opacity, child: const Icon(Icons.heart_broken)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
