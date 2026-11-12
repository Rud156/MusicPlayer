import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';

class AIconButton extends StatelessWidget {
  // Icon
  final String? _iconPath;
  final IconData? _icon;
  final double _iconSize;
  final bool _isLoading;

  // Text Display
  final String _label;
  final TextStyle _labelStyle;

  // Button
  final void Function() _onPressed;
  final Color _iconLabelColor;
  final ButtonStyle _buttonStyle;
  final bool _useCustomHoverEffectColors;

  const AIconButton({
    super.key,

    this._iconPath,
    this._icon,
    this._iconSize = StyleValues.IconSizeSmall,
    this._isLoading = false,

    required this._label,
    this._labelStyle = const TextStyle(fontSize: FontValues.TextSize50),

    required this._onPressed,
    this._iconLabelColor = ColorValues.SpotifyGray_2,
    this._buttonStyle = const ButtonStyle(),
    this._useCustomHoverEffectColors = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: _buttonStyle,
      onPressed: _onPressed,
      child: Center(
        child: Row(
          spacing: StyleValues.Space200,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_icon != null && !_isLoading)
              Builder(
                builder: (BuildContext context) => Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _useCustomHoverEffectColors ? DefaultTextStyle.of(context).style.color! : _iconLabelColor,
                      width: StyleValues.StrokeWidth,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _icon,
                    color: _useCustomHoverEffectColors ? DefaultTextStyle.of(context).style.color : _iconLabelColor,
                    semanticLabel: "Icon: $_icon",
                    size: _iconSize,
                  ),
                ),
              ),

            if (!_iconPath.isNullOrEmpty() && !_isLoading)
              Builder(
                builder: (BuildContext context) => Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _useCustomHoverEffectColors ? DefaultTextStyle.of(context).style.color! : _iconLabelColor,
                      width: StyleValues.StrokeWidth,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Image(
                    image: AssetImage(_iconPath!),
                    semanticLabel: "Icon: $_iconPath",
                    width: _iconSize,
                    height: _iconSize,
                  ),
                ),
              ),

            if (_isLoading)
              SizedBox.square(
                dimension: _iconSize,
                child: Builder(
                  builder: (BuildContext context) => CircularProgressIndicator(
                    color: _useCustomHoverEffectColors ? DefaultTextStyle.of(context).style.color : _iconLabelColor,
                    strokeWidth: StyleValues.StrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),
                ),
              ),

            Builder(
              builder: (BuildContext context) => Text(
                _label,
                style: _labelStyle.copyWith(
                  color: _useCustomHoverEffectColors ? DefaultTextStyle.of(context).style.color : _iconLabelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
