import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:material_ui/material_ui.dart';

class ARotatingIcon extends StatelessWidget {
  final AnimationController _controller;
  final double _iconSize;
  final Widget _icon;

  const ARotatingIcon({
    super.key,
    required this._controller,
    this._iconSize = StyleValues.IconSizeTiny,
    required this._icon,
  });

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      alignment: Alignment.center,
      child: SizedBox.square(dimension: _iconSize, child: _icon),
    );
  }
}
