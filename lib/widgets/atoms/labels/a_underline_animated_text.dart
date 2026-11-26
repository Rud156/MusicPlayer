import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class AUnderlineAnimatedText extends StatefulWidget {
  final String _text;
  final TextStyle _style;

  final Function()? _onPressed;
  final bool? _isHovered;

  final double? _maxWidth;

  const AUnderlineAnimatedText({
    super.key,
    required this._text,
    required this._style,
    this._onPressed,
    this._isHovered,
    this._maxWidth,
  });

  @override
  State<AUnderlineAnimatedText> createState() => _AUnderlineAnimatedTextState();
}

class _AUnderlineAnimatedTextState extends State<AUnderlineAnimatedText> with SingleTickerProviderStateMixin {
  // Controllers
  late final AnimationController _animationController;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    _animation = CurvedAnimation(curve: Curves.easeInOut, parent: _animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AUnderlineAnimatedText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget._isHovered != null) {
      _handleTextHovered(widget._isHovered!);
    }
  }

  void _handleTextHovered(bool hovered) {
    if (hovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget._maxWidth ?? double.infinity),

      child: MouseRegion(
        onEnter: (_) {
          if (widget._isHovered == null) {
            _handleTextHovered(true);
          }
        },
        onExit: (_) {
          if (widget._isHovered == null) {
            _handleTextHovered(false);
          }
        },
        cursor: SystemMouseCursors.click,

        child: GestureDetector(
          onTap: () => widget._onPressed?.call(),

          child: Stack(
            children: [
              Text(widget._text, style: widget._style, maxLines: 1, overflow: TextOverflow.ellipsis),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,

                child: AnimatedBuilder(
                  animation: _animation,
                  child: Container(
                    height: StyleValues.StrokeWidth,
                    decoration: BoxDecoration(
                      color: widget._style.color,
                      borderRadius: BorderRadius.circular(StyleValues.BorderRadiusDefault),
                    ),
                  ),
                  builder: (BuildContext context, Widget? child) {
                    return FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _animation.value,
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
