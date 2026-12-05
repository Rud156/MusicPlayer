import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_double_tap_detector.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_rotating_icon.dart';
import 'package:material_ui/material_ui.dart';

class MSearchPlaylistItem extends StatefulWidget {
  final PlaylistLiteDef _playlistLite;

  const MSearchPlaylistItem({super.key, required this._playlistLite});

  @override
  State<MSearchPlaylistItem> createState() => _MSearchPlaylistItemState();
}

class _MSearchPlaylistItemState extends State<MSearchPlaylistItem> {
  // Controllers
  late final PlayerController _playerController;

  // Data
  bool _isHovering = false;
  bool _isPlaylistContext = false;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);

      _handleTrackUriUpdated();
    });
  }

  @override
  void dispose() {
    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);

    super.dispose();
  }

  void _handlePlaylistPressed() {
    HistoryService().pushNamed(
      context,
      AppRoutes.Playlist,
      pathParameters: {"id": widget._playlistLite.id},
      extra: widget._playlistLite,
    );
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
    final bool isPlaylistContext = _playerController.isPlaylistContext(widget._playlistLite.uri);

    if (_isPlaylistContext != isPlaylistContext) {
      setState(() {
        _isPlaylistContext = isPlaylistContext;
      });
    }
  }

  void _handlePlaylistCopyLinkPressed() {
    final String playlistLink = widget._playlistLite.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: playlistLink));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Playlist link copied to clipboard")));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: StyleValues.Size400,

      child: ADoubleTapDetector(
        onTap: _handlePlaylistPressed,

        child: MouseRegion(
          onEnter: _handleMouseEnter,
          onExit: _handleMouseExit,
          cursor: SystemMouseCursors.click,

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
                          // Playlist Art
                          SizedBox.square(
                            dimension: StyleValues.Size250,
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                  child: ACachedCusImage(
                                    imageWidth: StyleValues.Size250,
                                    imageHeight: StyleValues.Size250,
                                    imageUrl: widget._playlistLite.images.getBestImage().url,
                                    memCacheWidth: StyleValues.Size250,
                                    memCacheHeight: StyleValues.Size250,
                                  ),
                                ),

                                if (_isPlaylistContext)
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
                                            iconColor: ColorValues.SpotifyMainColor,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            spacing: StyleValues.Space50,

                            children: [
                              // Playlist Name
                              SizedBox(
                                width: StyleValues.Size800,
                                child: Text(
                                  widget._playlistLite.name,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize25,
                                    color: _isPlaylistContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                                  ),
                                ),
                              ),

                              // Playlist Description
                              if (widget._playlistLite.description.isNotEmpty)
                                SizedBox(
                                  width: StyleValues.Size800,
                                  child: Text(
                                    widget._playlistLite.description,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w400,
                                      fontSize: FontValues.TextSize25,
                                      color: _isPlaylistContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                                    ),
                                  ),
                                ),

                              // Owner, Track Count
                              Row(
                                spacing: StyleValues.Space200,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  // Owner
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: StyleValues.Size600),

                                    child: Text(
                                      widget._playlistLite.owner.displayName,
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w400,
                                        fontSize: FontValues.TextSize_50,
                                        color: ColorValues.Grey,
                                      ),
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
                                    "${widget._playlistLite.tracks.totalTracks.toString()} Tracks",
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

                    // Playlist Controls
                    Align(
                      alignment: Alignment.centerRight,

                      child: AIconOnlyButton(
                        icon: FaIcon(FontAwesomeIcons.link, color: ColorValues.OffWhite),
                        onPressed: _handlePlaylistCopyLinkPressed,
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
