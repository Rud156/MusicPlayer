import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/search_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_double_tap_detector.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_rotating_icon.dart';
import 'package:material_ui/material_ui.dart';

class MSearchAlbumItem extends StatefulWidget {
  final AlbumLiteDef _albumLiteDef;
  final SSearchController _searchController;

  final void Function(List<ArtistLiteDef>, Offset) _handleAdditionalArtistsPressed;

  const MSearchAlbumItem({
    super.key,

    required this._albumLiteDef,
    required this._searchController,

    required this._handleAdditionalArtistsPressed,
  });

  @override
  State<MSearchAlbumItem> createState() => _MSearchAlbumItemState();
}

class _MSearchAlbumItemState extends State<MSearchAlbumItem> {
  // Constants
  static const int _MaxAdditionalArtists = 2;

  // Controllers
  late final PlayerController _playerController;

  // Data
  bool _isHovering = false;
  bool _isSavedToLibrary = false;
  bool _isNowPlayingInAlbum = false;
  bool _isAlbumContext = false;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _isSavedToLibrary = widget._searchController.isSearchItemFavorited(widget._albumLiteDef.uri);

      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);
      widget._searchController.searchData.addListener(_handleTrackUriUpdated);
      widget._searchController.searchFavoritesUpdated.addListener(_handleSearchFavoritesUpdated);

      _handleTrackUriUpdated();
      _handleSearchFavoritesUpdated();
    });
  }

  @override
  void dispose() {
    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    widget._searchController.searchData.removeListener(_handleTrackUriUpdated);
    widget._searchController.searchFavoritesUpdated.removeListener(_handleSearchFavoritesUpdated);

    super.dispose();
  }

  void _handleMouseEnter(_) {
    setState(() {
      _isHovering = true;
    });
  }

  void _handleMouseExit(_) {
    setState(() {
      _isHovering = false;
    });
  }

  void _handleTrackUriUpdated() {
    final bool isNowPlayingInAlbum = _playerController.isPlayingAlbum(widget._albumLiteDef.uri);
    final bool isAlbumContext = _playerController.isAlbumContext(widget._albumLiteDef.uri);

    if (_isNowPlayingInAlbum != isNowPlayingInAlbum) {
      setState(() {
        _isNowPlayingInAlbum = isNowPlayingInAlbum;
      });
    }

    if (_isAlbumContext != isAlbumContext) {
      setState(() {
        _isAlbumContext = isAlbumContext;
      });
    }
  }

  void _handleAlbumPressed() {
    HistoryService().pushNamed(
      context,
      AppRoutes.Album,
      pathParameters: {"id": widget._albumLiteDef.id},
      extra: widget._albumLiteDef,
    );
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, BuildContext additionalArtistsContext) {
    final RenderBox renderBox = additionalArtistsContext.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    widget._handleAdditionalArtistsPressed(additionalArtists, offset);
  }

  void _handleAlbumCopyLinkPressed() {
    final String albumLink = widget._albumLiteDef.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: albumLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Album link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );
  }

  void _handleSearchFavoritesUpdated() {
    final bool isFavorited = widget._searchController.isSearchItemFavorited(widget._albumLiteDef.uri);
    if (_isSavedToLibrary == isFavorited) {
      return;
    }

    setState(() {
      _isSavedToLibrary = isFavorited;
    });
  }

  void _handleSaveToLibraryPressed() {
    widget._searchController.toggleSearchItemFavorite(widget._albumLiteDef.uri);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> artistTexts = [];

    for (int i = 0; i < widget._albumLiteDef.artists.length && i < _MaxAdditionalArtists; i++) {
      final ArtistLiteDef artistDetail = widget._albumLiteDef.artists[i];

      artistTexts.add(
        AUnderlineAnimatedText(
          maxWidth: StyleValues.Size400,
          text: artistDetail.name,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w400,
            fontSize: FontValues.TextSize_25,
            color: ColorValues.Grey,
          ),
          onPressed: () {
            HistoryService().pushNamed(
              context,
              AppRoutes.Artist,
              pathParameters: {"id": artistDetail.id},
              extra: artistDetail,
            );
          },
        ),
      );
    }

    if (widget._albumLiteDef.artists.length > _MaxAdditionalArtists) {
      final int additionalArtistsCount = widget._albumLiteDef.artists.length - _MaxAdditionalArtists;
      final List<ArtistLiteDef> additionalArtists = widget._albumLiteDef.artists.sublist(_MaxAdditionalArtists);

      artistTexts.add(
        Builder(
          builder: (BuildContext additionalArtistsContext) {
            return AUnderlineAnimatedText(
              text: "+$additionalArtistsCount more",
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w400,
                fontSize: FontValues.TextSize_100,
                color: ColorValues.Grey,
              ),
              onPressed: () => _handleAdditionalArtistsPressed(additionalArtists, additionalArtistsContext),
            );
          },
        ),
      );
    }

    return ADoubleTapDetector(
      onTap: _handleAlbumPressed,

      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: _handleMouseEnter,
        onExit: _handleMouseExit,

        child: SizedBox(
          width: double.infinity,
          height: StyleValues.Size400,

          child: Stack(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                opacity: _isHovering ? 1.0 : 0.0,

                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                  child: SizedBox.expand(
                    child: ColoredBox(
                      color: ColorValues.SpotifyMainGray.withValues(alpha: ColorValues.DefaultHoverAlpha),
                    ),
                  ),
                ),
              ),

              Align(
                alignment: Alignment.centerLeft,

                child: Padding(
                  padding: const EdgeInsets.all(StyleValues.Space200),

                  child: Stack(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.max,
                        spacing: StyleValues.Space400,

                        children: [
                          // Album Art
                          SizedBox.square(
                            dimension: StyleValues.Size250,
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                  child: RepaintBoundary(
                                    child: ACachedCusImage(
                                      imageWidth: StyleValues.Size250,
                                      imageHeight: StyleValues.Size250,
                                      imageUrl: widget._albumLiteDef.images.getBestImage().url,
                                      memCacheWidth: StyleValues.Size250,
                                      memCacheHeight: StyleValues.Size250,
                                    ),
                                  ),
                                ),

                                if (_isNowPlayingInAlbum)
                                  Align(
                                    alignment: Alignment.topRight,

                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        right: StyleValues.Space400 - StyleValues.Space100,
                                        top: StyleValues.Space100,
                                      ),

                                      child: ValueListenableBuilder<bool>(
                                        valueListenable: _playerController.playerStateModel.isPlaying,
                                        builder: (_, bool isPlaying, _) {
                                          return ARotatingIcon(
                                            isRotating: isPlaying,
                                            iconColor: _isAlbumContext
                                                ? ColorValues.SpotifyMainColor
                                                : ColorValues.OffWhite,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Album Name, Album Artist, and other details...
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            spacing: StyleValues.Space50,

                            children: [
                              // Album Name
                              SizedBox(
                                width: StyleValues.Size800,
                                child: Text(
                                  widget._albumLiteDef.name,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize25,
                                    color: _isAlbumContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                                  ),
                                ),
                              ),

                              // Artist Name
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                spacing: StyleValues.Space200,
                                children: artistTexts,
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
                                      fontSize: FontValues.TextSize_50,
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
                                      fontSize: FontValues.TextSize_50,
                                      color: ColorValues.Grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),

                      Align(
                        alignment: Alignment.centerRight,

                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          spacing: StyleValues.Space200,

                          children: [
                            AIconOnlyButton(
                              iconSize: StyleValues.GoogleFontIconSizeTiny,
                              onPressed: _handleSaveToLibraryPressed,
                              iconColor: _isSavedToLibrary ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,

                              icon: Icon(
                                _isSavedToLibrary ? Icons.check_circle : Icons.add_circle,
                                color: _isSavedToLibrary ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                              ),
                            ),

                            AIconOnlyButton(
                              icon: FaIcon(FontAwesomeIcons.link, color: ColorValues.OffWhite),
                              onPressed: _handleAlbumCopyLinkPressed,
                            ),
                          ],
                        ),
                      ),
                    ],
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
