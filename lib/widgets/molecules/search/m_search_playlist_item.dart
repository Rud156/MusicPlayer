import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/search_controller.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_double_tap_detector.dart';
import 'package:material_ui/material_ui.dart';

class MSearchPlaylistItem extends StatefulWidget {
  final PlaylistLiteDef _playlistLiteDef;
  final SSearchController _searchController;

  const MSearchPlaylistItem({super.key, required this._playlistLiteDef, required this._searchController});

  @override
  State<MSearchPlaylistItem> createState() => _MSearchPlaylistItemState();
}

class _MSearchPlaylistItemState extends State<MSearchPlaylistItem> with SingleTickerProviderStateMixin {
  // Controller
  late final PlayerController _playerController;

  // Data
  bool _isHovering = false;
  bool _isSavedToLibrary = false;
  bool _isPlaylistContext = false;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _isSavedToLibrary = widget._searchController.isSearchItemFavorited(widget._playlistLiteDef.uri);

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
    final bool isPlaylistContext = _playerController.isPlaylistContext(widget._playlistLiteDef.uri);

    if (_isPlaylistContext != isPlaylistContext) {
      setState(() {
        _isPlaylistContext = isPlaylistContext;
      });
    }
  }

  void _handleSearchFavoritesUpdated() {
    final bool isFavorited = widget._searchController.isSearchItemFavorited(widget._playlistLiteDef.uri);
    if (_isSavedToLibrary == isFavorited) {
      return;
    }

    setState(() {
      _isSavedToLibrary = isFavorited;
    });
  }

  void _handlePlaylistPressed() {
    HistoryService().pushNamed(
      context,
      AppRoutes.Playlist,
      pathParameters: {"id": widget._playlistLiteDef.id},
      extra: widget._playlistLiteDef,
    );
  }

  void _handlePlaylistCopyLinkPressed() {
    final String albumLink = widget._playlistLiteDef.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: albumLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Playlist link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );
  }

  void _handleSaveToLibraryPressed() {
    widget._searchController.toggleSearchItemFavorite(widget._playlistLiteDef.uri);
  }

  @override
  Widget build(BuildContext context) {
    return ADoubleTapDetector(
      onTap: _handlePlaylistPressed,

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

              Padding(
                padding: const EdgeInsets.all(StyleValues.Space200),

                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.max,
                        spacing: StyleValues.Space400,

                        children: [
                          // Playlist Art
                          SizedBox.square(
                            dimension: StyleValues.Size250,
                            child: ClipRRect(
                              borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                              child: RepaintBoundary(
                                child: ACachedCusImage(
                                  imageWidth: StyleValues.Size250,
                                  imageHeight: StyleValues.Size250,
                                  imageUrl: widget._playlistLiteDef.images.getBestImage().url,
                                  memCacheWidth: StyleValues.Size250,
                                  memCacheHeight: StyleValues.Size250,
                                ),
                              ),
                            ),
                          ),

                          // Playlist Name, Playlist Owner, and other details...
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            spacing: StyleValues.Space100,

                            children: [
                              // Playlist Name
                              SizedBox(
                                width: StyleValues.Size800,
                                child: Text(
                                  widget._playlistLiteDef.name,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize25,
                                    color: _isPlaylistContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                                  ),
                                ),
                              ),

                              // Playlist Owner, Track Count
                              Row(
                                spacing: StyleValues.Space200,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  // Playlist Owner
                                  Text(
                                    widget._playlistLiteDef.owner.displayName,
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
                                    "${widget._playlistLiteDef.tracks.totalTracks.toString()} Tracks",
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
                    ),

                    Align(
                      alignment: Alignment.bottomRight,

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
                            onPressed: _handlePlaylistCopyLinkPressed,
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
