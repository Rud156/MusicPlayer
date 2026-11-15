import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class AUnderlineAnimatedText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Function()? onPressed;

  const AUnderlineAnimatedText({super.key, required this.text, required this.style, this.onPressed});

  @override
  State<AUnderlineAnimatedText> createState() => _AUnderlineAnimatedTextState();
}

class _AUnderlineAnimatedTextState extends State<AUnderlineAnimatedText> with SingleTickerProviderStateMixin {
  // Key
  late final GlobalKey _textKey;

  // Controllers
  late final AnimationController _controller;
  late final Animation<double> _animation;

  // Data
  double _textWidth = 0;

  @override
  void initState() {
    super.initState();

    _textKey = GlobalKey();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    _animation = CurvedAnimation(curve: Curves.easeInOut, parent: _controller);
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  void _handleTextHovered(bool hovered) {
    if (hovered) {
      setState(() {
        final RenderBox? renderBox = _textKey.currentContext?.findRenderObject() as RenderBox?;
        _textWidth = renderBox?.size.width ?? 0;
      });

      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleTextHovered(true),
      onExit: (_) => _handleTextHovered(false),
      cursor: SystemMouseCursors.click,

      child: GestureDetector(
        onTap: () => widget.onPressed?.call(),

        child: Stack(
          children: [
            Text(widget.text, style: widget.style, key: _textKey),
            Positioned(
              bottom: 0,
              left: 0,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Container(
                    height: StyleValues.StrokeWidth,
                    width: _animation.value * _textWidth,
                    decoration: BoxDecoration(
                      color: widget.style.color,
                      borderRadius: BorderRadius.circular(StyleValues.BorderRadiusDefault),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
