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

class _MSearchArtistItemState extends State<MSearchArtistItem> with TickerProviderStateMixin {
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

      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);
      widget._searchController.searchData.addListener(_handleTrackUriUpdated);

      _handleTrackUriUpdated();
    });
  }

  @override
  void dispose() {
    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    widget._searchController.searchData.removeListener(_handleTrackUriUpdated);

    super.dispose();
  }

  void _handleArtistDoublePressed() {
    final ArtistDef artist = widget._artist;
    if (_playerController.isArtistContext(artist.uri)) {
      _playerController.togglePlayback();
    } else {
      _playerController.startArtistPlayback(artist.uri);
    }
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

    setState(() {
      if (_isArtistContext != isArtistContext) {
        _isArtistContext = isArtistContext;
      }

      if (_isNowPlayingByArtist != isNowPlayingByArtist) {
        _isNowPlayingByArtist = isNowPlayingByArtist;
      }
    });
  }

  void _handleFollowPressed() {
    final bool isFollowing = !_isFollowing;
    widget._searchController.toggleArtistFollow(widget._artist.uri, isFollowing);

    setState(() {
      _isFollowing = isFollowing;
    });
  }

  void _handleArtistCopyLinkPressed() {
    final String artistLink = widget._artist.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: artistLink));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: StyleValues.ListItemHeightSmall,

      child: ADoubleTapDetector(
        onTap: _handleArtistPressed,
        onDoubleTap: _handleArtistDoublePressed,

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
                                  child: ACachedCusImage(
                                    imageWidth: StyleValues.IconSizeLarge,
                                    imageHeight: StyleValues.IconSizeLarge,
                                    imageUrl: widget._artist.images.getSmallestImage().url,
                                    memCacheWidth: StyleValues.IconSizeLarge,
                                    memCacheHeight: StyleValues.IconSizeLarge,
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
                            width: StyleValues.Size700 - StyleValues.Space300,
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
                          // Following
                          AIconOnlyButton(
                            icon: Icon(
                              _isFollowing ? Icons.check_circle : Icons.add_circle,
                              color: _isFollowing ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                            ),
                            onPressed: _handleFollowPressed,
                          ),

                          // Share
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
