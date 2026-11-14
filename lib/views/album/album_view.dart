import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/album_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:material_ui/material_ui.dart';

class AlbumView extends StatefulWidget {
  final String albumId;
  final AlbumLiteDef albumLiteDef;

  const AlbumView({super.key, required this.albumId, required this.albumLiteDef});

  @override
  State<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends State<AlbumView> {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final AlbumController _playlistController;

  @override
  void initState() {
    super.initState();

    _playlistController = AlbumController();
    _playlistController.initialize(albumService: AlbumService());
    _playlistController.fetchAlbumDetails(widget.albumId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ValueListenableBuilder<AlbumDef?>(
            valueListenable: _playlistController.albumDef,
            builder: (BuildContext context, AlbumDef? albumDef, Widget? child) {
              // Initially populate with AlbumLiteDef data...
              String albumArt = widget.albumLiteDef.images.getBestImage().url;
              String albumName = widget.albumLiteDef.name;
              String releaseDate = widget.albumLiteDef.releaseDate.toDateString();
              String trackCount =
                  "${widget.albumLiteDef.trackCount.toString()} track${widget.albumLiteDef.trackCount == 1 ? "" : "s"}";

              // Update with actual data when we have it...
              if (albumDef != null) {
                albumArt = albumDef.images.getBestImage().url;
                albumName = albumDef.name;
                releaseDate = albumDef.releaseDate.toDateString();
                trackCount = "${albumDef.trackCount.toString()} track${albumDef.trackCount == 1 ? "" : "s"}";
              }

              return Stack(
                children: [
                  // Background
                  ABlurImage(
                    backgroundBlurX: _BackgroundBlurAmount,
                    backgroundBlurY: _BackgroundBlurAmount,
                    backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                    imageUrl: albumArt,
                    imageWidth: double.infinity,
                    imageHeight: double.infinity,
                  ),

                  // Top Layout
                  SizedBox(
                    width: double.infinity,
                    height: StyleValues.Size500 + StyleValues.Space300,

                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: StyleValues.Space200,
                        right: StyleValues.Space200,
                        top: StyleValues.Space300,
                      ),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: StyleValues.Space400,
                        children: [
                          // Album Art
                          Padding(
                            padding: const EdgeInsets.only(left: StyleValues.Space800),
                            child: ClipRRect(
                              borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                              child: ACachedCusImage(
                                imageWidth: StyleValues.Size500,
                                imageHeight: StyleValues.Size500,
                                imageUrl: albumArt,
                              ),
                            ),
                          ),

                          // Album Name, Album Artist, and other details...
                          Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            spacing: StyleValues.Space200,

                            children: [
                              // Album Name
                              SizedBox(
                                width: StyleValues.Size800,
                                child: Text(
                                  albumName,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 3,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w700,
                                    fontSize: FontValues.TextSize100,
                                    color: ColorValues.OffWhite,
                                  ),
                                ),
                              ),

                              // Release Date, Track Count
                              Row(
                                spacing: StyleValues.Space200,
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Release Date
                                  Text(
                                    releaseDate,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w400,
                                      fontSize: FontValues.TextSize25,
                                      color: ColorValues.SpotifyGray_3,
                                    ),
                                  ),

                                  Text(
                                    "・",
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w400,
                                      fontSize: FontValues.TextSize25,
                                      color: ColorValues.SpotifyGray_3,
                                    ),
                                  ),

                                  // Track Count
                                  Text(
                                    trackCount,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w400,
                                      fontSize: FontValues.TextSize25,
                                      color: ColorValues.SpotifyGray_3,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
