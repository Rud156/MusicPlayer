import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:material_ui/material_ui.dart';

class ARotatingIcon extends StatefulWidget {
  final bool _isRotating;

  final Color _iconColor;
  final double _iconSize;
  final Widget? _customIcon;

  const ARotatingIcon({
    super.key,

    this._isRotating = true,

    this._iconColor = ColorValues.OffWhite,
    this._iconSize = StyleValues.IconSizeTiny,
    this._customIcon,
  });

  @override
  State<ARotatingIcon> createState() => _ARotatingIconState();
}

class _ARotatingIconState extends State<ARotatingIcon> with SingleTickerProviderStateMixin {
  // Controllers
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationXLong * 2),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget._isRotating) {
        _animController.repeat();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ARotatingIcon oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget._isRotating && !oldWidget._isRotating) {
      _animController.repeat();
    } else if (!widget._isRotating && oldWidget._isRotating) {
      _animController.stop();
      _animController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _animController,
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: widget._iconSize,
        child:
            widget._customIcon ??
            FaIcon(FontAwesomeIcons.compactDisc, size: StyleValues.IconSizeTiny, color: widget._iconColor),
      ),
    );
  }
}
