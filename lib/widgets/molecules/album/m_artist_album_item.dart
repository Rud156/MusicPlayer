import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/album/album_type.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:material_ui/material_ui.dart';

class MArtistAlbumItem extends StatefulWidget {
  final AlbumLiteDef _album;

  const MArtistAlbumItem({super.key, required this._album});

  @override
  State<MArtistAlbumItem> createState() => _MArtistAlbumItemState();
}

class _MArtistAlbumItemState extends State<MArtistAlbumItem> {
  // Constants
  static const double _AlbumTypeBadgeAlpha = 0.75;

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

  void _handleAlbumPressed() {
    context.goNamed(AppRoutes.Album, pathParameters: {"id": widget._album.id}, extra: widget._album);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleAlbumPressed,

      child: MouseRegion(
        onEnter: (_) => _handleMouseEntered(),
        onExit: (_) => _handleMouseExited(),
        cursor: SystemMouseCursors.click,

        child: AnimatedContainer(
          duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(StyleValues.Space200),
          decoration: BoxDecoration(
            color: ColorValues.SpotifyMainGray.withValues(alpha: _isHovering ? ColorValues.DefaultHoverAlpha : 0),
            borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
          ),

          child: Stack(
            alignment: Alignment.topCenter,

            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: StyleValues.Space200,

                children: [
                  // Add album artwork here
                  ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                    child: ACachedCusImage(
                      imageWidth: StyleValues.Size400,
                      imageHeight: StyleValues.Size400,
                      imageUrl: widget._album.images.getMiddleImage().url,
                      memCacheWidth: StyleValues.Size400,
                      memCacheHeight: StyleValues.Size400,
                    ),
                  ),

                  // Add album title here
                  SizedBox(
                    width: StyleValues.Size400,

                    child: Text(
                      widget._album.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w400,
                        fontSize: FontValues.TextSize_25,
                        color: ColorValues.OffWhite,
                      ),
                    ),
                  ),
                ],
              ),

              AnimatedOpacity(
                opacity: _isHovering ? 1.0 : 0.0,
                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),

                child: Align(
                  alignment: Alignment.topRight,

                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: StyleValues.Space400 - StyleValues.Space100,
                      top: StyleValues.Space100,
                    ),

                    child: SizedBox.square(
                      dimension: StyleValues.Size50,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ColorValues.SpotifyMainGray.withValues(alpha: _AlbumTypeBadgeAlpha),
                          borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                        ),

                        child: Text(
                          widget._album.albumType.simpleName,
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: FontValues.TextSize_50,
                            color: ColorValues.OffWhite,
                          ),
                        ),
                      ),
                    ),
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
