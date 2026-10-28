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

  // Button
  final void Function() onPressed;
  final ButtonStyle buttonStyle;
  final Color? hoverBackgroundColor;
  final Color? hoverForegroundColor;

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
    this.hoverBackgroundColor,
    this.hoverForegroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: hoverBackgroundColor == null
          ? buttonStyle
          : buttonStyle.copyWith(
              backgroundBuilder: (context, states, child) {
                final active = states.contains(WidgetState.hovered) || states.contains(WidgetState.focused);
                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: active ? 1 : 0),
                  duration: Duration(
                    milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : StyleValues.AnimDurationMedium,
                  ),
                  curve: Curves.easeInOutCubic,
                  child: child,
                  builder: (context, progress, child) => Stack(
                    children: [
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            heightFactor: 1,
                            child: ColoredBox(color: hoverBackgroundColor!),
                          ),
                        ),
                      ),
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          color: Color.lerp(
                            labelStyle.color ?? Theme.of(context).colorScheme.onPrimary,
                            hoverForegroundColor ?? labelStyle.color ?? Theme.of(context).colorScheme.onPrimary,
                            progress,
                          ),
                        ),
                        child: child!,
                      ),
                    ],
                  ),
                );
              },
            ),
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
                child: Builder(
                  builder: (context) => CircularProgressIndicator(
                    color: hoverBackgroundColor == null ? iconColor : DefaultTextStyle.of(context).style.color,
                    backgroundColor: ColorValues.SpotifyMainColor,
                    strokeWidth: StyleValues.StokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),
                ),
              ),

            Builder(
              builder: (context) => Text(
                label,
                style: hoverBackgroundColor == null
                    ? labelStyle
                    : labelStyle.copyWith(color: DefaultTextStyle.of(context).style.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
