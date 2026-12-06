import 'dart:ui' as ui;

import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:material_ui/material_ui.dart';

class MContextActionButtonList extends StatefulWidget {
  final void Function() _onPressed;

  final List<ContextActionData> _actions;
  final double _positionX;
  final double _positionY;

  const MContextActionButtonList({
    super.key,

    required this._onPressed,

    required this._actions,
    required this._positionX,
    required this._positionY,
  });

  @override
  State<MContextActionButtonList> createState() => _MContextActionButtonListState();
}

class _MContextActionButtonListState extends State<MContextActionButtonList> {
  // Constants
  static const double _BackgroundBlur = 4;
  static const double _BackgroundBlurAlpha = ColorValues.DefaultHoverAlpha;

  // Sizing Information
  late final GlobalKey _columnSizeKey;

  // Data
  bool _isVisible = false;
  List<bool> _isHoveredList = [];
  double _adjustedX = 0;
  double _adjustedY = 0;

  @override
  void initState() {
    super.initState();

    _columnSizeKey = GlobalKey();
    _isHoveredList = List<bool>.filled(widget._actions.length, false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _adjustToScreenBounds();
      setState(() {
        _isVisible = true;
      });
    });
  }

  @override
  void didUpdateWidget(covariant MContextActionButtonList oldWidget) {
    super.didUpdateWidget(oldWidget);

    _isHoveredList = List<bool>.filled(widget._actions.length, false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _adjustToScreenBounds();
    });
  }

  void _handleHovered(int index, bool hovered) {
    setState(() {
      _isHoveredList[index] = hovered;
    });
  }

  void _adjustToScreenBounds() {
    final RenderBox? renderBox = _columnSizeKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return;
    }

    final Size columnSize = renderBox.size;
    final Size screenSize = MediaQuery.sizeOf(context);

    final Offset topLeft = Offset(StyleValues.Space400, StyleValues.Space400);
    final Offset bottomRight = Offset(
      screenSize.width - StyleValues.Space400,
      screenSize.height - StyleValues.Space400,
    );

    setState(() {
      if (widget._positionX < topLeft.dx) {
        _adjustedX = topLeft.dx;
      } else if (widget._positionX + columnSize.width > bottomRight.dx) {
        _adjustedX = bottomRight.dx - columnSize.width;
      } else {
        _adjustedX = widget._positionX;
      }

      if (widget._positionY < topLeft.dy) {
        _adjustedY = topLeft.dy;
      } else if (widget._positionY + columnSize.height > bottomRight.dy) {
        _adjustedY = bottomRight.dy - columnSize.height;
      } else {
        _adjustedY = widget._positionY;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget._onPressed,

      child: AnimatedOpacity(
        opacity: _isVisible ? 1 : 0,
        duration: Duration(milliseconds: StyleValues.AnimDurationXShort),

        child: SizedBox.expand(
          child: Stack(
            children: [
              RepaintBoundary(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: _BackgroundBlur, sigmaY: _BackgroundBlur),
                  child: SizedBox.expand(
                    child: ColoredBox(color: ColorValues.SpotifyMainGray.withValues(alpha: _BackgroundBlurAlpha)),
                  ),
                ),
              ),

              Positioned(
                left: _adjustedX,
                top: _adjustedY,

                child: Column(
                  key: _columnSizeKey,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: StyleValues.Space400,

                  children: widget._actions.indexed.map(((int, ContextActionData) entry) {
                    final ContextActionData action = entry.$2;
                    final int index = entry.$1;

                    return AnimatedOpacity(
                      opacity: _isVisible ? 1 : 0,
                      duration: Duration(milliseconds: StyleValues.AnimDurationXShort * (index + 1)),
                      curve: Curves.easeInOut,

                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => _handleHovered(index, true),
                        onExit: (_) => _handleHovered(index, false),

                        child: GestureDetector(
                          onTap: action.onPressed,

                          child: Row(
                            spacing: StyleValues.Space200,

                            children: [
                              action.actionIcon,

                              AUnderlineAnimatedText(
                                text: action.actionText,
                                isHovered: _isHoveredList[index],
                                onPressed: action.onPressed,

                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w400,
                                  fontSize: FontValues.TextSize25,
                                  color: action.textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContextActionData {
  String actionText;
  Widget actionIcon;

  void Function() onPressed;

  Color textColor;

  ContextActionData({
    required this.actionText,
    required this.actionIcon,
    required this.onPressed,
    this.textColor = ColorValues.OffWhite,
  });
}
