import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class MIconButton extends StatelessWidget {
  final String? iconPath;
  final IconData? icon;
  final String label;
  final double fontSize;
  final void Function() onPressed;
  final ButtonStyle buttonStyle;
  final Color iconColor;
  final Color labelColor;

  const MIconButton({
    super.key,
    this.iconPath,
    this.icon,
    required this.label,
    required this.onPressed,
    this.buttonStyle = const ButtonStyle(),
    this.iconColor = Colors.black,
    this.labelColor = Colors.black,
    this.fontSize = FontValues.TextSize50,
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
            if (icon != null)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: StyleValues.StokeWidth),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon!, color: iconColor, semanticLabel: "Icon: $icon", size: StyleValues.IconSizeSmall),
              ),

            if (iconPath != null && iconPath != "")
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: StyleValues.StokeWidth),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  iconPath!,

                  semanticLabel: "Icon: $iconPath",
                  width: StyleValues.IconSizeSmall,
                  height: StyleValues.IconSizeSmall,
                ),
              ),

            Text(
              label,
              style: TextStyle(color: labelColor, fontSize: fontSize),
            ),
          ],
        ),
      ),
    );
  }
}
