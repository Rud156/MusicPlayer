import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/playlist_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_outline_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/playlist/m_playlist_view_track_item.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistView extends StatefulWidget {
  final String playlistId;
  final PlaylistLiteDef playlistLiteDef;

  const PlaylistView({super.key, required this.playlistId, required this.playlistLiteDef});

  @override
  State<PlaylistView> createState() => _PlaylistViewState();
}

class _PlaylistViewState extends State<PlaylistView> with SingleTickerProviderStateMixin {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final AnimationController _isPlayingAnimController;
  late final PlaylistController _playlistController;
  late final PlayerController _playerController;

  // Data
  bool _isPlaylistContext = false;
  bool _isPlaying = false;

  // Additional Actions Overlay
  bool _isAdditionalActionsOverlayVisible = false;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;
  // Actions Data
  PlaylistAdditionalActionsType _additionalActionsType = PlaylistAdditionalActionsType.Playlist;
  TrackDef? _trackForAdditionalActions;
  List<ArtistLiteDef> _additionalArtistsForActions = [];

  @override
  void initState() {
    super.initState();

    _playlistController = PlaylistController();
    _playlistController.initialize();
    _playlistController.fetchPlaylistDetails(widget.playlistId);

    _playerController = PlayerService().playerController;

    _isPlayingAnimController = AnimationController(
      vsync: this,
      value: 1,
      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.spotifyContext.addListener(_updatePlaylistState);
      _playerController.playerStateModel.trackUri.addListener(_updatePlaylistState);
      _playerController.playerStateModel.isPlaying.addListener(_updatePlaylistState);

      _updatePlaylistState();
    });
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();

    _playlistController.deinitialize();

    _playerController.playerStateModel.spotifyContext.removeListener(_updatePlaylistState);
    _playerController.playerStateModel.trackUri.removeListener(_updatePlaylistState);
    _playerController.playerStateModel.isPlaying.removeListener(_updatePlaylistState);

    super.dispose();
  }

  void _updatePlaylistState() {
    setState(() {
      _isPlaylistContext = _playerController.isPlaylistContext(widget.playlistLiteDef.uri);

      if (_isPlaylistContext) {
        _isPlaying = _playerController.playerStateModel.isPlaying.value;
      } else {
        _isPlaying = false;
      }

      if (_isPlaying) {
        _isPlayingAnimController.forward();
      } else {
        _isPlayingAnimController.reverse();
      }
    });
  }

  void _handlePlayPauseButtonPressed() {
    _playlistController.togglePlayPausePlaylist();
  }

  void _handleAddToLibraryPressed() {
    _playlistController.togglePlaylistSaveToLibrary();
  }

  void _handlePlaylistAdditionalOptionsPressed(BuildContext additionalOptionsContext) {
    final RenderBox renderBox = additionalOptionsContext.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = PlaylistAdditionalActionsType.Playlist;
    });
  }

  void _handleAdditionalOptionsOverlayPressed() {
    _closeAdditionalActionsOverlay();
  }

  void _handleTrackAdditionalActionsPressed(TrackDef track, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = PlaylistAdditionalActionsType.Track;
      _trackForAdditionalActions = track;
    });
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = PlaylistAdditionalActionsType.AdditionalArtists;
      _additionalArtistsForActions = additionalArtists;
    });
  }

  void _handleAddPlaylistToQueuePressed() {
    _playlistController.addPlaylistToQueue();
    _closeAdditionalActionsOverlay();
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

  void _handleCopyPlaylistLinkPressed() {
    if (_playlistController.playlistDef.value == null) {
      return;
    }

    final String playlistLink = _playlistController.playlistDef.value!.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: playlistLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Album link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );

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

  void _closeAdditionalActionsOverlay() {
    setState(() {
      _isAdditionalActionsOverlayVisible = false;
    });
  }

  void _handleLoadMorePressed() {
    _playlistController.resumeFetchingPlaylistTracks();
  }

  void _handleArtistNamePressed(ArtistLiteDef artist) {
    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

  @override
  Widget build(BuildContext context) {
    List<ContextActionData> additionalActions = [];

    switch (_additionalActionsType) {
      case PlaylistAdditionalActionsType.Playlist:
        {
          additionalActions = [
            // Add To Queue
            ContextActionData(
              actionText: "Add To Queue",
              onPressed: _handleAddPlaylistToQueuePressed,
              actionIcon: const Icon(
                Icons.format_list_bulleted_add,
                size: StyleValues.GoogleFontIconSizeTiny,
                color: ColorValues.OffWhite,
              ),
            ),

            // Copy Playlist Link
            ContextActionData(
              actionText: "Copy Playlist Link",
              onPressed: _handleCopyPlaylistLinkPressed,
              actionIcon: const Icon(Icons.link, size: StyleValues.GoogleFontIconSizeTiny, color: ColorValues.OffWhite),
            ),
          ];
        }
      case PlaylistAdditionalActionsType.Track:
        {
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
                actionIcon: const Icon(
                  Icons.link,
                  size: StyleValues.GoogleFontIconSizeTiny,
                  color: ColorValues.OffWhite,
                ),
              ),
            ];
          }
        }

      case PlaylistAdditionalActionsType.AdditionalArtists:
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
          RepaintBoundary(
            child: ABlurImage(
              backgroundBlurX: _BackgroundBlurAmount,
              backgroundBlurY: _BackgroundBlurAmount,
              backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
              imageUrl: widget.playlistLiteDef.images.getBestImage().url,
              imageWidth: double.infinity,
              imageHeight: double.infinity,
            ),
          ),

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _playlistController.playlistDef,
                  _playlistController.playlistTracksCount, // This is actually used to update the track list...
                  _playlistController.isFetchingPlaylistTracks,
                ]),
                builder: (BuildContext context, Widget? child) {
                  // Initially populate with AlbumLiteDef data...
                  String playlistArt = widget.playlistLiteDef.images.getBestImage().url;
                  String playlistName = widget.playlistLiteDef.name;
                  String trackCount = "";
                  String totalAlbumLength = "";
                  String ownerName = "";

                  List<MapEntry<PlaylistViewSection, dynamic>> playlistViewSections = [];
                  playlistViewSections.add(MapEntry(PlaylistViewSection.Header, null));
                  playlistViewSections.add(MapEntry(PlaylistViewSection.OwnerNameNControls, null));

                  // Update with actual data when we have it...
                  final PlaylistDef? playlistDef = _playlistController.playlistDef.value;
                  if (playlistDef != null) {
                    final int totalTracks = playlistDef.tracks.tracks.length;
                    trackCount = "$totalTracks Track${totalTracks == 1 ? "" : "s"}";
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));

                    int totalDuration = 0;
                    for (int i = 0; i < playlistDef.tracks.tracks.length; i++) {
                      final TrackDef track = playlistDef.tracks.tracks[i].track;
                      playlistViewSections.add(MapEntry(PlaylistViewSection.Track, MapEntry(i, track)));

                      totalDuration += track.durationMs;
                    }
                    totalAlbumLength = "Length: ${Duration(milliseconds: totalDuration).toTimeString()}";

                    ownerName = playlistDef.owner.displayName;

                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_playlistController.playlistDef.value == null ||
                      _playlistController.isFetchingPlaylistTracks.value) {
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Loader, null));
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_playlistController.playlistNextPageUrl.isNotEmpty &&
                      !_playlistController.isFetchingPlaylistTracks.value) {
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                    playlistViewSections.add(MapEntry(PlaylistViewSection.LoadMore, null));
                    playlistViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  return ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                    child: ListView.builder(
                      padding: const EdgeInsets.only(
                        left: StyleValues.Space200 + StyleValues.Space800,
                        right: StyleValues.Space200 + StyleValues.Space800,
                      ),
                      itemCount: playlistViewSections.length,
                      scrollDirection: Axis.vertical,

                      itemBuilder: (_, index) {
                        final MapEntry<PlaylistViewSection, dynamic> item = playlistViewSections[index];
                        switch (item.key) {
                          case PlaylistViewSection.Header:
                            {
                              return SizedBox(
                                width: double.infinity,
                                height: StyleValues.Size500 + StyleValues.Space300,

                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: StyleValues.Space400,

                                  children: [
                                    // Playlist Art
                                    ClipRRect(
                                      borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                      child: RepaintBoundary(
                                        child: ACachedCusImage(
                                          imageWidth: StyleValues.Size500,
                                          imageHeight: StyleValues.Size500,
                                          imageUrl: playlistArt,
                                          memCacheWidth: StyleValues.Size500,
                                          memCacheHeight: StyleValues.Size500,
                                        ),
                                      ),
                                    ),

                                    // Playlist Name, Playlist Owner, and other details...
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min,
                                      spacing: StyleValues.Space200,

                                      children: [
                                        // Playlist Name
                                        SizedBox(
                                          width: StyleValues.Size800,
                                          child: Text(
                                            playlistName,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2,
                                            style: GoogleFonts.nunito(
                                              fontWeight: FontWeight.w700,
                                              fontSize: FontValues.TextSize100,
                                              color: ColorValues.OffWhite,
                                            ),
                                          ),
                                        ),

                                        // Total Playlist Length
                                        Text(
                                          totalAlbumLength,
                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w400,
                                            fontSize: FontValues.TextSize_25,
                                            color: ColorValues.Grey,
                                          ),
                                        ),

                                        // Track Count
                                        Text(
                                          trackCount,
                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w400,
                                            fontSize: FontValues.TextSize_25,
                                            color: ColorValues.Grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }

                          case PlaylistViewSection.OwnerNameNControls:
                            {
                              return Padding(
                                padding: const EdgeInsets.only(top: StyleValues.Space400),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: StyleValues.IconSizeLarge,
                                  child: Stack(
                                    children: [
                                      // Play Button, Add To Library, Additional Options
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Play Button
                                            Container(
                                              width: StyleValues.Size100 + StyleValues.Space200,
                                              height: StyleValues.Size100 + StyleValues.Space200,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: _isPlaylistContext
                                                      ? ColorValues.SpotifyMainColor
                                                      : ColorValues.OffWhite,
                                                  width: StyleValues.StrokeWidth,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: AIconOnlyButton(
                                                onPressed: _handlePlayPauseButtonPressed,
                                                iconColor: _isPlaylistContext
                                                    ? ColorValues.SpotifyMainColor
                                                    : ColorValues.OffWhite,
                                                icon: AnimatedIcon(
                                                  icon: AnimatedIcons.play_pause,
                                                  progress: _isPlayingAnimController,
                                                  color: _isPlaylistContext
                                                      ? ColorValues.SpotifyMainColor
                                                      : ColorValues.OffWhite,
                                                ),
                                              ),
                                            ),

                                            // Add To Library
                                            ValueListenableBuilder<bool>(
                                              valueListenable: _playlistController.isPlaylistSavedToLibrary,
                                              builder: (_, bool isSavedToLibrary, _) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(left: StyleValues.Space200),
                                                  child: AIconOnlyButton(
                                                    iconColor: isSavedToLibrary
                                                        ? ColorValues.SpotifyMainColor
                                                        : ColorValues.OffWhite,
                                                    iconSize: StyleValues.GoogleFontIconSizeTiny,
                                                    icon: Icon(
                                                      isSavedToLibrary ? Icons.check_circle : Icons.add_circle,
                                                      color: isSavedToLibrary
                                                          ? ColorValues.SpotifyMainColor
                                                          : ColorValues.OffWhite,
                                                    ),
                                                    onPressed: _handleAddToLibraryPressed,
                                                  ),
                                                );
                                              },
                                            ),

                                            // Additional Options
                                            Builder(
                                              builder: (BuildContext additionalOptionsContext) {
                                                return AIconOnlyButton(
                                                  icon: FaIcon(FontAwesomeIcons.ellipsis, color: ColorValues.OffWhite),
                                                  onPressed: () =>
                                                      _handlePlaylistAdditionalOptionsPressed(additionalOptionsContext),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Owner
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          ownerName,

                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w400,
                                            fontSize: FontValues.TextSize_100,
                                            color: ColorValues.Grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                          case PlaylistViewSection.Track:
                            {
                              final MapEntry<int, TrackDef> trackData =
                                  playlistViewSections[index].value as MapEntry<int, TrackDef>;

                              return MPlaylistViewTrackItem(
                                key: ValueKey(trackData.value.id),
                                track: trackData.value,
                                trackIndex: trackData.key,
                                playlistController: _playlistController,
                                isPlaylistContext: _isPlaylistContext,
                                handleAdditionalActionsPressed: _handleTrackAdditionalActionsPressed,
                                handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                              );
                            }

                          case PlaylistViewSection.Spacer:
                            {
                              final double spacerHeight = playlistViewSections[index].value as double;
                              return SizedBox(width: double.infinity, height: spacerHeight);
                            }

                          case PlaylistViewSection.Loader:
                            {
                              return Center(
                                child: SizedBox.square(
                                  dimension: StyleValues.Size300,

                                  child: CircularProgressIndicator(
                                    color: ColorValues.SpotifyMainColor,
                                    backgroundColor: ColorValues.SpotifyMainGray,
                                    strokeWidth: StyleValues.LoaderStrokeWidth,
                                    semanticsLabel: "Loading Infinitely",
                                  ),
                                ),
                              );
                            }

                          case PlaylistViewSection.LoadMore:
                            {
                              return MOutlineButton(onPressed: _handleLoadMorePressed, text: "Load More");
                            }
                        }
                      },
                    ),
                  );
                },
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

enum PlaylistViewSection { Header, OwnerNameNControls, Track, Spacer, Loader, LoadMore }

enum PlaylistAdditionalActionsType { Playlist, Track, AdditionalArtists }
