import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class MIconButton extends StatelessWidget {
  // Icon
  final String? iconPath;
  final IconData? icon;
  final Color iconColor;
  final double iconSize;
  final bool isLoading;

  // Text Display
  final String label;
  final TextStyle labelStyle;

  // Pressed Functions
  final void Function() onPressed;

  // Global Styles
  final ButtonStyle buttonStyle;

  const MIconButton({
    super.key,

    this.iconPath,
    this.icon,
    this.iconColor = Colors.black,
    this.iconSize = StyleValues.IconSizeSmall,
    this.isLoading = false,

    required this.label,
    this.labelStyle = const TextStyle(color: Colors.black, fontSize: FontValues.TextSize50),

    required this.onPressed,

    this.buttonStyle = const ButtonStyle(),
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: buttonStyle,
      onPressed: onPressed,
      child: Center(
        child: Row(
          spacing: StyleValues.Space200,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null && !isLoading)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: StyleValues.StokeWidth),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon!, color: iconColor, semanticLabel: "Icon: $icon", size: iconSize),
              ),

            if (iconPath != null && iconPath != "" && !isLoading)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: StyleValues.StokeWidth),
                  shape: BoxShape.circle,
                ),
                child: Image(
                  image: AssetImage(iconPath!),
                  semanticLabel: "Icon: $iconPath",
                  width: iconSize,
                  height: iconSize,
                ),
              ),

            if (isLoading)
              SizedBox.square(
                dimension: iconSize,
                child: const CircularProgressIndicator(
                  color: Colors.black,
                  backgroundColor: ColorValues.SpotifyMainColor,
                  strokeWidth: StyleValues.StokeWidth,
                  semanticsLabel: "Loading Infinitely",
                ),
              ),

            Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
