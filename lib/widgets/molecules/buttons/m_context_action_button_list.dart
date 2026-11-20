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

  // Data
  bool _isVisible = false;
  List<bool> _isHoveredList = [];

  @override
  void initState() {
    super.initState();

    _isHoveredList = List<bool>.filled(widget._actions.length, false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      setState(() {
        _isVisible = true;
      });
    });
  }

  @override
  void didUpdateWidget(covariant MContextActionButtonList oldWidget) {
    super.didUpdateWidget(oldWidget);

    _isHoveredList = List<bool>.filled(widget._actions.length, false);
  }

  void _handleHovered(int index, bool hovered) {
    setState(() {
      _isHoveredList[index] = hovered;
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
              BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: _BackgroundBlur, sigmaY: _BackgroundBlur),
                child: SizedBox.expand(
                  child: ColoredBox(color: ColorValues.SpotifyMainGray.withValues(alpha: _BackgroundBlurAlpha)),
                ),
              ),

              Positioned(
                left: widget._positionX,
                top: widget._positionY,

                child: Column(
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
                                  color: ColorValues.OffWhite,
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

  ContextActionData({required this.actionText, required this.actionIcon, required this.onPressed});
}
