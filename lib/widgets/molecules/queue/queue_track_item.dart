import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_rotating_icon.dart';
import 'package:material_ui/material_ui.dart';

class MQueueTrackItem extends StatefulWidget {
  final TrackDef _track;
  final void Function(TrackDef, Offset) _handleAdditionalActionsPressed;
  final void Function(List<ArtistLiteDef>, Offset) _handleAdditionalArtistsPressed;

  const MQueueTrackItem({
    super.key,
    required this._track,
    required this._handleAdditionalActionsPressed,
    required this._handleAdditionalArtistsPressed,
  });

  @override
  State<MQueueTrackItem> createState() => _MQueueTrackItemState();
}

class _MQueueTrackItemState extends State<MQueueTrackItem> with SingleTickerProviderStateMixin {
  // Constants
  static const int _MaxAdditionalArtists = 2;

  // Controller
  late final PlayerController _playerController;

  // Data
  bool _isHovered = false;
  bool _isCurrentTrack = false;

  // Track Number
  late final LayerLink _albumImageLayerLink;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    _albumImageLayerLink = LayerLink();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);

      _handleTrackUriUpdated();
    });
  }

  @override
  void dispose() {
    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);

    super.dispose();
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
    final bool isCurrentTrack = _playerController.isPlayingTrack(widget._track.uri);

    if (_isCurrentTrack != isCurrentTrack) {
      setState(() {
        _isCurrentTrack = isCurrentTrack;
      });
    }
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, BuildContext additionalArtistsContext) {
    final RenderBox renderBox = additionalArtistsContext.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    widget._handleAdditionalArtistsPressed(additionalArtists, offset);
  }

  void _handleTrackAdditionalActionsPressed(BuildContext additionalActionsContext) {
    final RenderBox renderBox = additionalActionsContext.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    widget._handleAdditionalActionsPressed(widget._track, offset);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> artistTexts = [];
    for (int i = 0; i < widget._track.artists.length && i < _MaxAdditionalArtists; i++) {
      final ArtistLiteDef artistDetail = widget._track.artists[i];

      artistTexts.add(
        AUnderlineAnimatedText(
          maxWidth: StyleValues.Size400,
          text: artistDetail.name,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w400,
            fontSize: FontValues.TextSize_50,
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

    if (widget._track.artists.length > _MaxAdditionalArtists) {
      final int additionalArtistsCount = widget._track.artists.length - _MaxAdditionalArtists;
      final List<ArtistLiteDef> additionalArtists = widget._track.artists.sublist(_MaxAdditionalArtists);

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
              onPressed: () {
                _handleAdditionalArtistsPressed(additionalArtists, additionalArtistsContext);
              },
            );
          },
        ),
      );
    }

    final String albumImage = widget._track.album.images.getSmallestImage().url;

    return SizedBox(
      width: double.infinity,
      height: StyleValues.ListItemHeightSmall,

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
                        // Album Image
                        CompositedTransformTarget(
                          link: _albumImageLayerLink,

                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                              opacity: !_isCurrentTrack && !_isHovered ? 1.0 : 0.0,

                              child: RepaintBoundary(
                                child: ACachedCusImage(
                                  imageWidth: StyleValues.IconSizeDefault,
                                  imageHeight: StyleValues.IconSizeDefault,
                                  imageUrl: albumImage,
                                  memCacheWidth: StyleValues.IconSizeDefault,
                                  memCacheHeight: StyleValues.IconSizeDefault,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Track Name, Artist Name
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            // Track Name
                            SizedBox(
                              width: StyleValues.Size700 - StyleValues.Space500,
                              height: StyleValues.Size50,
                              child: Text(
                                widget._track.name,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w400,
                                  fontSize: FontValues.TextSize25,
                                  color: _isCurrentTrack ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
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
                          ],
                        ),
                      ],
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      spacing: StyleValues.Space200,

                      children: [
                        // Duration
                        Text(
                          widget._track.durationMs.durationMillisToString(),
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: FontValues.TextSize25,
                            color: ColorValues.Grey,
                          ),
                        ),

                        // Additional Actions
                        Builder(
                          builder: (additionalActionsContext) {
                            return AIconOnlyButton(
                              iconColor: ColorValues.Grey,
                              icon: FaIcon(FontAwesomeIcons.ellipsis, color: ColorValues.Grey),
                              onPressed: () => _handleTrackAdditionalActionsPressed(additionalActionsContext),
                              iconSize: StyleValues.IconSizeXXSTiny,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  CompositedTransformFollower(
                    link: _albumImageLayerLink,
                    followerAnchor: Alignment.center,
                    targetAnchor: Alignment.center,

                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                      opacity: _isCurrentTrack && !_isHovered ? 1.0 : 0.0,

                      child: ValueListenableBuilder<bool>(
                        valueListenable: _playerController.playerStateModel.isPlaying,
                        builder: (_, bool isPlaying, _) {
                          return ARotatingIcon(
                            isRotating: _isCurrentTrack && isPlaying,
                            iconColor: _isCurrentTrack ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                          );
                        },
                      ),
                    ),
                  ),

                  CompositedTransformFollower(
                    link: _albumImageLayerLink,
                    targetAnchor: Alignment.center,
                    followerAnchor: Alignment.center,

                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                      opacity: _isHovered ? 1.0 : 0.0,

                      child: ValueListenableBuilder<bool>(
                        valueListenable: _playerController.playerStateModel.isPlaying,
                        builder: (_, bool isPlaying, _) {
                          return FaIcon(
                            _isCurrentTrack && isPlaying ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
                            color: ColorValues.OffWhite,
                            size: StyleValues.IconSizeTiny,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
