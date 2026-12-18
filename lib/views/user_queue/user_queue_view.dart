import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_double_tap_detector.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:idk_some_flutter_app/widgets/molecules/user_queue/m_user_queue_track_item.dart';
import 'package:material_ui/material_ui.dart';

class UserQueueView extends StatefulWidget {
  const UserQueueView({super.key});

  @override
  State<UserQueueView> createState() => _UserQueueViewState();
}

class _UserQueueViewState extends State<UserQueueView> {
  // Constants
  static const double _BackgroundBlurAmount = 14;
  static const int _MaxAdditionalArtists = 2;

  // Controllers
  late final PlayerController _playerController;

  // Additional Actions Overlay
  QueueViewAdditionalActionsType _additionalActionsType = QueueViewAdditionalActionsType.Track;
  bool _isAdditionalActionsOverlayVisible = false;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;

  // Additional Actions Data
  TrackDef? _trackForAdditionalActions;
  List<ArtistLiteDef> _additionalArtistsForActions = [];

  // Current Track Display
  bool _isCurrentTrackHovering = false;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;
  }

  void _handleAdditionalOptionsOverlayPressed() {
    _closeAdditionalActionsOverlay();
  }

  void _handleTrackAdditionalOptionsPressed(TrackDef track, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = QueueViewAdditionalActionsType.Track;
      _trackForAdditionalActions = track;
    });
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = QueueViewAdditionalActionsType.AdditionalArtists;
      _additionalArtistsForActions = additionalArtists;
    });
  }

  void _handleTrackGoToAlbumPressed() {
    if (_trackForAdditionalActions != null) {
      final albumId = _trackForAdditionalActions!.album.id;

      HistoryService().pushNamed(
        context,
        AppRoutes.Album,
        pathParameters: {"id": albumId},
        extra: _trackForAdditionalActions!.album,
      );
    }

    _closeAdditionalActionsOverlay();
  }

  void _handleAddTrackToQueuePressed() {
    if (_trackForAdditionalActions == null) {
      return;
    }

    _playerController.addItemToQueue(itemUri: _trackForAdditionalActions!.uri);
    _closeAdditionalActionsOverlay();
  }

  void _handleCopyTrackLinkPressed() {
    if (_trackForAdditionalActions == null) {
      return;
    }

    final String trackLink = _trackForAdditionalActions!.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: trackLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Track link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );

    _closeAdditionalActionsOverlay();
  }

  void _handleArtistNamePressed(ArtistLiteDef artist) {
    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

  void _closeAdditionalActionsOverlay() {
    setState(() {
      _isAdditionalActionsOverlayVisible = false;
    });
  }

  void _handleCurrentPlayingTrackPressed() {
    final AlbumLiteDef album = _playerController.playerStateModel.playerStateDef!.track!.album;
    HistoryService().pushNamed(context, AppRoutes.Album, pathParameters: {"id": album.id}, extra: album);
  }

  void _handleCurrentPlayingSecondaryPressed(TapDownDetails tapDetails) {
    final Offset offset = tapDetails.globalPosition;
    _handleTrackAdditionalOptionsPressed(_playerController.playerStateModel.playerStateDef!.track!, offset);
  }

  void _handleCurrentPlayingTrackMouseEntered() {
    setState(() {
      _isCurrentTrackHovering = true;
    });
  }

  void _handleCurrentPlayingTrackMouseExited() {
    setState(() {
      _isCurrentTrackHovering = false;
    });
  }

  void _handleQueueRefreshPressed() {
    _playerController.refreshUserQueue();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> artistTexts = [];
    TrackDef currentTrack = _playerController.playerStateModel.playerStateDef!.track!;
    for (int i = 0; i < currentTrack.artists.length && i < _MaxAdditionalArtists; i++) {
      final ArtistLiteDef artistDetail = currentTrack.artists[i];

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

    List<ContextActionData> additionalActions = [];
    switch (_additionalActionsType) {
      case QueueViewAdditionalActionsType.Track:
        if (_trackForAdditionalActions != null) {
          additionalActions = [
            ContextActionData(
              actionText: "Go to Album",
              onPressed: _handleTrackGoToAlbumPressed,
              actionIcon: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                child: RepaintBoundary(
                  child: ACachedCusImage(
                    imageUrl: _trackForAdditionalActions!.album.images.getSmallestImage().url,
                    imageWidth: StyleValues.GoogleFontIconSizeTiny,
                    imageHeight: StyleValues.GoogleFontIconSizeTiny,
                    memCacheWidth: StyleValues.GoogleFontIconSizeTiny,
                    memCacheHeight: StyleValues.GoogleFontIconSizeTiny,
                  ),
                ),
              ),
            ),

            ContextActionData(
              actionText: "Add To Queue",
              onPressed: _handleAddTrackToQueuePressed,
              actionIcon: const Icon(
                Icons.format_list_bulleted_add,
                size: StyleValues.GoogleFontIconSizeTiny,
                color: ColorValues.OffWhite,
              ),
            ),

            ContextActionData(
              actionText: "Copy Track Link",
              onPressed: _handleCopyTrackLinkPressed,
              actionIcon: const Icon(Icons.link, size: StyleValues.GoogleFontIconSizeTiny, color: ColorValues.OffWhite),
            ),
          ];
        }
      case QueueViewAdditionalActionsType.AdditionalArtists:
        {
          additionalActions = [];

          for (final ArtistLiteDef artist in _additionalArtistsForActions) {
            additionalActions.add(
              ContextActionData(
                actionText: artist.name,
                onPressed: () => _handleArtistNamePressed(artist),
                actionIcon: FaIcon(FontAwesomeIcons.music, size: StyleValues.IconSizeTiny, color: ColorValues.OffWhite),
              ),
            );
          }
        }
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background
          ValueListenableBuilder<String>(
            valueListenable: _playerController.playerStateModel.albumArt,
            builder: (_, String albumArt, _) {
              return RepaintBoundary(
                child: ABlurImage(
                  backgroundBlurX: _BackgroundBlurAmount,
                  backgroundBlurY: _BackgroundBlurAmount,
                  backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                  imageUrl: albumArt,
                  imageWidth: double.infinity,
                  imageHeight: double.infinity,
                ),
              );
            },
          ),

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _playerController.playerStateModel.trackUri,
                  _playerController.playerStateModel.queueUpdated,
                ]),
                builder: (_, _) {
                  List<MapEntry<QueueViewSection, dynamic>> userQueueSections = [];

                  userQueueSections.add(MapEntry(QueueViewSection.CurrentTrack, null));
                  userQueueSections.add(MapEntry(QueueViewSection.Spacer, StyleValues.Space200));

                  if (_playerController.playerStateModel.queue.isNotEmpty) {
                    for (TrackDef track in _playerController.playerStateModel.queue) {
                      userQueueSections.add(MapEntry(QueueViewSection.Track, track));
                    }
                  }

                  return ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                    child: ListView.builder(
                      padding: const EdgeInsets.only(
                        left: StyleValues.Space200 + StyleValues.Space800,
                        right: StyleValues.Space200 + StyleValues.Space800,
                      ),
                      itemCount: userQueueSections.length,
                      scrollDirection: Axis.vertical,

                      itemBuilder: (_, int index) {
                        final MapEntry<QueueViewSection, dynamic> item = userQueueSections[index];
                        switch (item.key) {
                          case QueueViewSection.CurrentTrack:
                            {
                              TrackDef currentPlayingTrack = _playerController.playerStateModel.playerStateDef!.track!;

                              return ADoubleTapDetector(
                                onTap: () => _handleCurrentPlayingTrackPressed(),
                                onSecondaryTap: _handleCurrentPlayingSecondaryPressed,

                                child: MouseRegion(
                                  onEnter: (_) => _handleCurrentPlayingTrackMouseEntered(),
                                  onExit: (_) => _handleCurrentPlayingTrackMouseExited(),
                                  cursor: SystemMouseCursors.click,

                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                                    curve: Curves.easeInOut,
                                    padding: EdgeInsets.all(StyleValues.Space200),
                                    decoration: BoxDecoration(
                                      color: ColorValues.SpotifyMainGray.withValues(
                                        alpha: _isCurrentTrackHovering ? ColorValues.DefaultHoverAlpha : 0,
                                      ),
                                      borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                    ),

                                    child: SizedBox(
                                      height: StyleValues.Size500,
                                      child: Stack(
                                        children: [
                                          Align(
                                            alignment: Alignment.centerLeft,

                                            child: Column(
                                              spacing: StyleValues.Space200,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,

                                              children: [
                                                Text(
                                                  "Currently Playing!",
                                                  style: GoogleFonts.nunito(
                                                    fontWeight: FontWeight.w300,
                                                    fontSize: FontValues.TextSize25,
                                                    color: ColorValues.OffWhite,
                                                  ),
                                                ),

                                                Row(
                                                  spacing: StyleValues.Space400,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,

                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.all(
                                                        Radius.circular(StyleValues.BorderRadiusDefault),
                                                      ),
                                                      child: RepaintBoundary(
                                                        child: ACachedCusImage(
                                                          imageWidth: StyleValues.Size350,
                                                          imageHeight: StyleValues.Size350,
                                                          imageUrl: currentPlayingTrack.album.images.getBestImage().url,
                                                          memCacheWidth: StyleValues.Size350,
                                                          memCacheHeight: StyleValues.Size350,
                                                        ),
                                                      ),
                                                    ),

                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      mainAxisSize: MainAxisSize.min,
                                                      spacing: StyleValues.Space200,

                                                      children: [
                                                        // Track Name
                                                        SizedBox(
                                                          width: StyleValues.Size800,
                                                          child: Text(
                                                            currentPlayingTrack.name,
                                                            overflow: TextOverflow.ellipsis,
                                                            maxLines: 1,
                                                            style: GoogleFonts.nunito(
                                                              fontWeight: FontWeight.w600,
                                                              fontSize: FontValues.TextSize50,
                                                              color: ColorValues.OffWhite,
                                                            ),
                                                          ),
                                                        ),

                                                        // Track Length
                                                        ValueListenableBuilder<int>(
                                                          valueListenable:
                                                              _playerController.playerStateModel.trackProgress,
                                                          builder: (_, int trackProgress, _) {
                                                            return Text(
                                                              "Duration: ${trackProgress.durationMillisToString()} / ${currentPlayingTrack.durationMs.durationMillisToString()}",
                                                              style: GoogleFonts.nunito(
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: FontValues.TextSize_25,
                                                                color: ColorValues.Grey,
                                                              ),
                                                            );
                                                          },
                                                        ),

                                                        // Artist Names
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
                                              ],
                                            ),
                                          ),

                                          Align(
                                            alignment: Alignment.centerRight,

                                            child: Builder(
                                              builder: (BuildContext additionalActionsContext) {
                                                return AIconOnlyButton(
                                                  iconColor: ColorValues.Grey,
                                                  icon: FaIcon(FontAwesomeIcons.ellipsis, color: ColorValues.Grey),
                                                  onPressed: () {
                                                    final RenderBox renderBox =
                                                        additionalActionsContext.findRenderObject() as RenderBox;
                                                    final Offset offset = renderBox.localToGlobal(Offset.zero);
                                                    _handleTrackAdditionalOptionsPressed(currentPlayingTrack, offset);
                                                  },
                                                  iconSize: StyleValues.IconSizeSmall,
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }
                          case QueueViewSection.Track:
                            {
                              TrackDef track = userQueueSections[index].value as TrackDef;
                              return MUserQueueTrackItem(
                                track: track,
                                handleAdditionalActionsPressed: _handleTrackAdditionalOptionsPressed,
                                handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                              );
                            }

                          case QueueViewSection.Spacer:
                            {
                              final double spacerHeight = userQueueSections[index].value as double;
                              return SizedBox(width: double.infinity, height: spacerHeight);
                            }
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // Device Button, Favorite Button
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: StyleValues.Space200, bottom: StyleValues.Space200),
              child: AIconOnlyButton(
                iconSize: StyleValues.GoogleFontIconSizeTiny,
                iconColor: ColorValues.OffWhite,
                icon: Icon(Icons.refresh, color: ColorValues.OffWhite),
                onPressed: _handleQueueRefreshPressed,
              ),
            ),
          ),

          if (_isAdditionalActionsOverlayVisible)
            MContextActionButtonList(
              onPressed: _handleAdditionalOptionsOverlayPressed,
              actions: additionalActions,
              positionX: _additionalActionsPositionX,
              positionY: _additionalActionsPositionY + StyleValues.Space700,
            ),
        ],
      ),
    );
  }
}

enum QueueViewSection { CurrentTrack, Track, Spacer }

enum QueueViewAdditionalActionsType { Track, AdditionalArtists }
