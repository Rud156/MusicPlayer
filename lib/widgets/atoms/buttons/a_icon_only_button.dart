import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class AIconOnlyButton extends StatelessWidget {
  // Button Data
  final void Function()? _onPressed;
  final void Function(PointerEnterEvent event)? _onEnter;
  final void Function(PointerExitEvent event)? _onExit;
  final void Function(PointerHoverEvent event)? _onHover;
  final bool _isLoading;

  // Icon Data
  final double _iconSize;
  final Widget _icon;
  final Color _iconColor;

  const AIconOnlyButton({
    super.key,

    this._onPressed,
    this._onEnter,
    this._onExit,
    this._onHover,
    this._isLoading = false,

    this._iconSize = StyleValues.IconSizeTiny,
    required this._icon,
    this._iconColor = ColorValues.OffWhite,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: _onEnter,
      onExit: _onExit,
      onHover: _onHover,

      child: IconButton(
        padding: EdgeInsets.all(0),
        onPressed: () {
          _onPressed?.call();
        },
        color: _iconColor,
        iconSize: _iconSize,
        icon: _isLoading
            ? SizedBox.square(
                dimension: _iconSize,
                child: CircularProgressIndicator(
                  color: _iconColor,
                  strokeWidth: StyleValues.StrokeWidth,
                  semanticsLabel: "Loading Infinitely",
                ),
              )
            : _icon,
      ),
    );
  }
}
