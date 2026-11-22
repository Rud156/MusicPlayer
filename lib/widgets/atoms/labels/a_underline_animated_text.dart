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
  // Key
  late final GlobalKey _textKey;

  // Controllers
  late final AnimationController _animationController;
  late final Animation<double> _animation;

  // Data
  double _textWidth = 0;

  @override
  void initState() {
    super.initState();

    _textKey = GlobalKey();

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
      setState(() {
        final RenderBox? renderBox = _textKey.currentContext?.findRenderObject() as RenderBox?;
        _textWidth = renderBox?.size.width ?? 0;
      });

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
              Text(widget._text, style: widget._style, key: _textKey, maxLines: 1, overflow: TextOverflow.ellipsis),

              Positioned(
                bottom: 0,
                left: 0,

                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (BuildContext context, Widget? child) {
                    return Container(
                      height: StyleValues.StrokeWidth,
                      width: _animation.value * _textWidth,
                      decoration: BoxDecoration(
                        color: widget._style.color,
                        borderRadius: BorderRadius.circular(StyleValues.BorderRadiusDefault),
                      ),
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
