import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';

class AIconButton extends StatelessWidget {
  // Icon
  final String? iconPath;
  final IconData? icon;
  final double iconSize;
  final bool isLoading;

  // Text Display
  final String label;
  final TextStyle labelStyle;

  // Button
  final void Function() onPressed;
  final Color iconLabelColor;
  final ButtonStyle buttonStyle;
  final bool _hasCustomHoverEffect;

  const AIconButton({
    super.key,

    this.iconPath,
    this.icon,
    this.iconSize = StyleValues.IconSizeSmall,
    this.isLoading = false,

    required this.label,
    this.labelStyle = const TextStyle(fontSize: FontValues.TextSize50),

    required this.onPressed,
    this.iconLabelColor = Colors.black,
    this.buttonStyle = const ButtonStyle(),
    this._hasCustomHoverEffect = false,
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
              Builder(
                builder: (BuildContext context) => Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _hasCustomHoverEffect ? DefaultTextStyle.of(context).style.color! : iconLabelColor,
                      width: StyleValues.StrokeWidth,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon!,
                    color: _hasCustomHoverEffect ? DefaultTextStyle.of(context).style.color : iconLabelColor,
                    semanticLabel: "Icon: $icon",
                    size: iconSize,
                  ),
                ),
              ),

            if (!iconPath.isNullOrEmpty() && !isLoading)
              Builder(
                builder: (BuildContext context) => Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _hasCustomHoverEffect ? DefaultTextStyle.of(context).style.color! : iconLabelColor,
                      width: StyleValues.StrokeWidth,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Image(
                    image: AssetImage(iconPath!),
                    semanticLabel: "Icon: $iconPath",
                    width: iconSize,
                    height: iconSize,
                  ),
                ),
              ),

            if (isLoading)
              SizedBox.square(
                dimension: iconSize,
                child: Builder(
                  builder: (BuildContext context) => CircularProgressIndicator(
                    color: _hasCustomHoverEffect ? DefaultTextStyle.of(context).style.color : iconLabelColor,
                    strokeWidth: StyleValues.StrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),
                ),
              ),

            Builder(
              builder: (BuildContext context) => Text(
                label,
                style: labelStyle.copyWith(
                  color: _hasCustomHoverEffect ? DefaultTextStyle.of(context).style.color : iconLabelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
