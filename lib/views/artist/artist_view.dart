import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/artist_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:material_ui/material_ui.dart';

class ArtistView extends StatefulWidget {
  final String artistId;
  final ArtistDef artistDef;

  const ArtistView({super.key, required this.artistId, required this.artistDef});

  @override
  State<ArtistView> createState() => _ArtistViewState();
}

class _ArtistViewState extends State<ArtistView> with SingleTickerProviderStateMixin {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final ArtistController _artistController;
  late final AnimationController _isPlayingAnimController;

  @override
  void initState() {
    super.initState();

    _artistController = ArtistController();
    _artistController.initialize();

    _isPlayingAnimController = AnimationController(
      vsync: this,
      value: 1,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _artistController.artistDef.value = widget.artistDef;
      _artistController.fetchArtistFavorite(widget.artistDef.uri);
      _artistController.fetchArtistAlbums(widget.artistId);
    });
  }

  @override
  void dispose() {
    _artistController.deinitialize();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _artistController.artistDef,
          _artistController.artistAlbumsCount,
          _artistController.isFollowingArtist,
        ]),

        builder: (BuildContext context, Widget? child) {
          final String artistImage = widget.artistDef.images.getBestImage().url;
          final String artistName = widget.artistDef.name;

          List<MapEntry<ArtistViewSection, dynamic>> artistViewSections = [];
          artistViewSections.add(MapEntry(ArtistViewSection.Header, null));

          // Check for Latest Album
          if (_artistController.artistAlbums.isNotEmpty) {
            final AlbumLiteDef latestAlbum = _artistController.artistAlbums.first;
            final DateTime now = DateTime.now();

            if (now.difference(latestAlbum.releaseDate) <= ArtistController.LatestAlbumThreshold) {
              artistViewSections.add(MapEntry(ArtistViewSection.LatestAlbum, latestAlbum));
            }
          }

          // Add Filters
          artistViewSections.add(MapEntry(ArtistViewSection.Filters, null));

          // Based on the Filters will the rest of the content change...

          return Stack(
            children: [
              // Background
              ABlurImage(
                backgroundBlurX: _BackgroundBlurAmount,
                backgroundBlurY: _BackgroundBlurAmount,
                backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                imageUrl: artistImage,
                imageWidth: double.infinity,
                imageHeight: double.infinity,
              ),

              SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: StyleValues.Space200 + StyleValues.Space800,
                    right: StyleValues.Space200 + StyleValues.Space800,
                    top: StyleValues.Space200,
                    bottom: StyleValues.Space200,
                  ),

                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                    child: ListView.builder(
                      itemCount: artistViewSections.length,
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,

                      itemBuilder: (BuildContext context, int index) {
                        final MapEntry<ArtistViewSection, dynamic> item = artistViewSections[index];

                        switch (item.key) {
                          case ArtistViewSection.Header:
                            {
                              return SizedBox(
                                width: double.infinity,
                                height: StyleValues.Size500 + StyleValues.Space300,

                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: StyleValues.Space400,

                                  children: [
                                    // Artist Art
                                    ClipRRect(
                                      borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                      child: ACachedCusImage(
                                        imageWidth: StyleValues.Size500,
                                        imageHeight: StyleValues.Size500,
                                        imageUrl: artistImage,
                                      ),
                                    ),

                                    // Artist Name, Controls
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
                                            artistName,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2,
                                            style: GoogleFonts.nunito(
                                              fontWeight: FontWeight.w700,
                                              fontSize: FontValues.TextSize100,
                                              color: ColorValues.OffWhite,
                                            ),
                                          ),
                                        ),

                                        // Controls
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,

                                          children: [
                                            // Play Button
                                            Container(
                                              width: StyleValues.Size100 + StyleValues.Space200,
                                              height: StyleValues.Size100 + StyleValues.Space200,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: ColorValues.OffWhite,
                                                  width: StyleValues.StrokeWidth,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: AIconOnlyButton(
                                                onPressed: () {},
                                                iconColor: ColorValues.OffWhite,
                                                icon: AnimatedIcon(
                                                  icon: AnimatedIcons.play_pause,
                                                  progress: _isPlayingAnimController,
                                                ),
                                              ),
                                            ),

                                            // Add To Library
                                            Padding(
                                              padding: const EdgeInsets.only(left: StyleValues.Space200),
                                              child: AIconOnlyButton(
                                                iconSize: StyleValues.GoogleFontIconSizeTiny,
                                                icon: Icon(Icons.add_circle, color: ColorValues.OffWhite),
                                                onPressed: () {},
                                              ),
                                            ),

                                            // Additional Options
                                            AIconOnlyButton(
                                              icon: FaIcon(FontAwesomeIcons.link, color: ColorValues.OffWhite),
                                              onPressed: () {},
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }

                          case ArtistViewSection.LatestAlbum:
                            return Container(child: Text("Latest Album Section"));

                          case ArtistViewSection.Filters:
                            return Container(child: Text("Filters Section"));

                          case ArtistViewSection.CategoryHeader:
                            return Container(child: Text("Category Header Section"));

                          case ArtistViewSection.Albums:
                            return Container(child: Text("Albums Section"));
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

enum ArtistViewSection { Header, LatestAlbum, Filters, CategoryHeader, Albums }
