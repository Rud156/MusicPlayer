import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:material_ui/material_ui.dart';

class MOutlineButton extends StatefulWidget {
  final void Function() onPressed;
  final String text;

  const MOutlineButton({super.key, required this.onPressed, required this.text});

  @override
  State<MOutlineButton> createState() => _MOutlineButtonState();
}

class _MOutlineButtonState extends State<MOutlineButton> {
  // Data
  bool _isHovering = false;

  void _handleMouseEntered() {
    setState(() {
      _isHovering = true;
    });
  }

  void _handleMouseExited() {
    setState(() {
      _isHovering = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,

      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _handleMouseEntered(),
        onExit: (_) => _handleMouseExited(),

        child: AnimatedContainer(
          duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(StyleValues.Space200),
          decoration: BoxDecoration(
            border: Border.all(
              color: ColorValues.SpotifyMainGray.withValues(alpha: _isHovering ? ColorValues.DefaultHoverAlpha : 0),
            ),
            borderRadius: BorderRadius.circular(StyleValues.BorderRadiusDefault),
          ),

          child: Center(
            child: AUnderlineAnimatedText(
              text: widget.text,
              isHovered: _isHovering,
              onPressed: widget.onPressed,
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w600,
                fontSize: FontValues.TextSize25,
                color: ColorValues.Grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
