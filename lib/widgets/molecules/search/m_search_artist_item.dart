import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/search_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_double_tap_detector.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_rotating_icon.dart';
import 'package:material_ui/material_ui.dart';

class MSearchArtistItem extends StatefulWidget {
  final ArtistDef _artist;
  final SSearchController _searchController;

  const MSearchArtistItem({super.key, required this._artist, required this._searchController});

  @override
  State<MSearchArtistItem> createState() => _MSearchArtistItemState();
}

class _MSearchArtistItemState extends State<MSearchArtistItem> {
  // Controller
  late final PlayerController _playerController;

  // Data
  bool _isHovered = false;
  bool _isFollowing = false;
  bool _isNowPlayingByArtist = false;
  bool _isArtistContext = false;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _isFollowing = widget._searchController.isSearchItemFavorited(widget._artist.uri);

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

  void _handleArtistPressed() {
    final ArtistDef artist = widget._artist;
    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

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

  void _handleTrackUriUpdated() {
    final bool isNowPlayingByArtist = _playerController.isPlayingArtist(widget._artist.uri);
    final bool isArtistContext = _playerController.isArtistContext(widget._artist.uri);

    if (_isArtistContext != isArtistContext) {
      setState(() {
        _isArtistContext = isArtistContext;
      });
    }

    if (_isNowPlayingByArtist != isNowPlayingByArtist) {
      setState(() {
        _isNowPlayingByArtist = isNowPlayingByArtist;
      });
    }
  }

  void _handleArtistCopyLinkPressed() {
    final String artistLink = widget._artist.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: artistLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Artist link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );
  }

  void _handleSearchFavoritesUpdated() {
    final bool isFavorited = widget._searchController.isSearchItemFavorited(widget._artist.uri);
    if (_isFollowing == isFavorited) {
      return;
    }

    setState(() {
      _isFollowing = isFavorited;
    });
  }

  void _handleFollowArtistPressed() {
    widget._searchController.toggleSearchItemFavorite(widget._artist.uri);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: StyleValues.ListItemHeightSmall,

      child: ADoubleTapDetector(
        onTap: _handleArtistPressed,

        child: MouseRegion(
          onEnter: _handleMouseEnter,
          onExit: _handleMouseExit,
          cursor: SystemMouseCursors.click,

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
                padding: const EdgeInsets.only(left: StyleValues.Space200, right: StyleValues.Space200),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: StyleValues.Space300,

                        children: [
                          // Artist Image
                          Stack(
                            children: [
                              Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusCircle)),
                                  child: RepaintBoundary(
                                    child: ACachedCusImage(
                                      imageWidth: StyleValues.IconSizeLarge,
                                      imageHeight: StyleValues.IconSizeLarge,
                                      imageUrl: widget._artist.images.getSmallestImage().url,
                                      memCacheWidth: StyleValues.IconSizeLarge,
                                      memCacheHeight: StyleValues.IconSizeLarge,
                                    ),
                                  ),
                                ),
                              ),

                              if (_isNowPlayingByArtist)
                                SizedBox(
                                  width: StyleValues.IconSizeLarge,
                                  child: Center(
                                    child: ValueListenableBuilder<bool>(
                                      valueListenable: _playerController.playerStateModel.isPlaying,
                                      builder: (_, bool isPlaying, _) {
                                        return ARotatingIcon(
                                          isRotating: isPlaying,
                                          iconColor: _isArtistContext
                                              ? ColorValues.SpotifyMainColor
                                              : ColorValues.OffWhite,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          // Artist Name
                          SizedBox(
                            width: StyleValues.Size700 - StyleValues.Space400,
                            height: StyleValues.Size50,
                            child: Text(
                              widget._artist.name,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize25,
                                color: _isArtistContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Artist Controls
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
                            onPressed: _handleFollowArtistPressed,
                            iconColor: _isFollowing ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,

                            icon: Icon(
                              _isFollowing ? Icons.check_circle : Icons.add_circle,
                              color: _isFollowing ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                            ),
                          ),

                          AIconOnlyButton(
                            icon: FaIcon(FontAwesomeIcons.link, color: ColorValues.OffWhite),
                            onPressed: _handleArtistCopyLinkPressed,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
