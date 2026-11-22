import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:material_ui/material_ui.dart';

class MSearchAlbumItem extends StatefulWidget {
  final AlbumLiteDef _albumLiteDef;

  const MSearchAlbumItem({super.key, required this._albumLiteDef});

  @override
  State<MSearchAlbumItem> createState() => _MSearchAlbumItemState();
}

class _MSearchAlbumItemState extends State<MSearchAlbumItem> {
  // Data
  bool _isHovered = false;

  void _handleMouseEnter(_) {
    setState(() {
      _isHovered = true;
    });
  }

  void _handleMouseExit(_) {
    setState(() {
      _isHovered = false;
    });
  }

  void _handleAdditionalOptionsPressed() {}

  void _handleAlbumDoublePressed() {}

  void _handleAlbumPressed() {}

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleAlbumPressed,
      onDoubleTap: _handleAlbumDoublePressed,

      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: _handleMouseEnter,
        onExit: _handleMouseExit,

        child: SizedBox(
          width: double.infinity,
          height: StyleValues.Size350,

          child: Stack(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                opacity: _isHovered ? 1.0 : 0.0,

                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                  child: SizedBox.expand(
                    child: ColoredBox(
                      color: ColorValues.SpotifyMainGray.withValues(alpha: ColorValues.DefaultHoverAlpha),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(StyleValues.Space200),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  spacing: StyleValues.Space200,

                  children: [
                    // Album Art
                    ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                      child: ACachedCusImage(
                        imageWidth: StyleValues.Size250,
                        imageHeight: StyleValues.Size250,
                        imageUrl: widget._albumLiteDef.images.getBestImage().url,
                      ),
                    ),

                    // Album Name, Album Artist, and other details...
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      spacing: StyleValues.Space200,

                      children: [
                        // Album Name
                        SizedBox(
                          width: StyleValues.Size800,
                          child: Text(
                            widget._albumLiteDef.name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize25,
                              color: ColorValues.OffWhite,
                            ),
                          ),
                        ),

                        // Release Date, Track Count
                        Row(
                          spacing: StyleValues.Space200,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            // Release Date
                            Text(
                              widget._albumLiteDef.releaseDate.toDateString(),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize_25,
                                color: ColorValues.Grey,
                              ),
                            ),

                            Text(
                              "／",
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize_25,
                                color: ColorValues.Grey,
                              ),
                            ),

                            // Track Count
                            Text(
                              "${widget._albumLiteDef.trackCount.toString()} Tracks",
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize_25,
                                color: ColorValues.Grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: StyleValues.Space200),

                  child: AIconOnlyButton(
                    icon: FaIcon(FontAwesomeIcons.ellipsis, color: ColorValues.OffWhite),
                    onPressed: _handleAdditionalOptionsPressed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
