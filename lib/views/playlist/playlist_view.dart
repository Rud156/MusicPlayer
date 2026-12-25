import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/album_controller.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/playlist_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/copyright_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/misc/a_rotating_icon.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/molecules/album/m_album_view_track_item.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_outline_button.dart';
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
  TrackLiteDef? _trackForAdditionalActions;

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

  void _handleTrackAdditionalActionsPressed(TrackLiteDef track, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = PlaylistAdditionalActionsType.Track;
      _trackForAdditionalActions = track;
    });
  }

  void _handleAddPlaylistToQueuePressed() {
    _playlistController.addPlaylistToQueue();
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
                  
                  List<dynamic> artistDetails = [];
                  List<ArtistLiteDef> additionalArtists = [];
                  for (int i = 0; i < widget.playlistLiteDef.artists.length && i < _MaxArtistDetails; i++) {
                    artistDetails.add(widget.playlistLiteDef.artists[i]);
                  }
                  if (widget.playlistLiteDef.artists.length > _MaxArtistDetails) {
                    artistDetails.add("+ ${widget.playlistLiteDef.artists.length - _MaxArtistDetails} more");
                    additionalArtists = widget.playlistLiteDef.artists.sublist(_MaxArtistDetails);
                  }

                  String totalAlbumLength = "";

                  List<MapEntry<PlaylistViewSection, dynamic>> albumViewSections = [];
                  albumViewSections.add(MapEntry(PlaylistViewSection.Header, null));
                  albumViewSections.add(MapEntry(PlaylistViewSection.ArtistNameNControls, null));

                  // Update with actual data when we have it...
                  final AlbumDef? albumDef = _playlistController.albumDef.value;
                  if (albumDef != null) {
                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));

                    int totalDuration = 0;
                    int currentDiscNumber = -1;
                    int nowPlayingDiscNumber = -1;

                    if (_playerController.playerStateModel.playerStateDef != null) {
                      if (_playerController.playerStateModel.playerStateDef!.track != null) {
                        final TrackDef nowPlayingTrack = _playerController.playerStateModel.playerStateDef!.track!;
                        nowPlayingDiscNumber = nowPlayingTrack.discNumber;
                      }
                    }

                    for (int i = 0; i < albumDef.tracks.tracks.length; i++) {
                      final TrackLiteDef track = albumDef.tracks.tracks[i];

                      if (track.discNumber != currentDiscNumber) {
                        currentDiscNumber = track.discNumber;

                        final bool isInAlbum = _playerController.isPlayingAlbum(albumDef.uri);
                        final bool isTrackInCurrentDisk = isInAlbum && nowPlayingDiscNumber == currentDiscNumber;
                        final bool isCurrentDiskContext = isInAlbum && _isPlaylistContext && isTrackInCurrentDisk;

                        albumViewSections.add(
                          MapEntry(PlaylistViewSection.Disc, {
                            _DiskNumberKey: currentDiscNumber,
                            _IsCurrentDiskContextKey: isCurrentDiskContext,
                            _IsDiskSpinning: isTrackInCurrentDisk,
                          }),
                        );
                        albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                      }

                      albumViewSections.add(MapEntry(PlaylistViewSection.Track, MapEntry(i, track)));
                      totalDuration += track.durationMs;
                    }
                    totalAlbumLength = "Length: ${Duration(milliseconds: totalDuration).toTimeString()}";

                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_playlistController.albumDef.value == null || _playlistController.isFetchingAlbumTracks.value) {
                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                    albumViewSections.add(MapEntry(PlaylistViewSection.Loader, null));
                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_playlistController.albumTrackNextPageUrl.isNotEmpty &&
                      !_playlistController.isFetchingAlbumTracks.value) {
                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                    albumViewSections.add(MapEntry(PlaylistViewSection.LoadMore, null));
                    albumViewSections.add(MapEntry(PlaylistViewSection.Spacer, StyleValues.Space200));
                  }

                  if (albumDef != null) {
                    for (var copyRight in albumDef.copyrights) {
                      switch (copyRight.copyrightType) {
                        case CopyRightType.CopyRight:
                          albumViewSections.add(MapEntry(PlaylistViewSection.Footer, copyRight.copyrightDetails));
                          break;
                        case CopyRightType.Performance:
                          albumViewSections.add(MapEntry(PlaylistViewSection.Footer, copyRight.copyrightDetails));
                          break;
                      }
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
                      itemCount: albumViewSections.length,
                      scrollDirection: Axis.vertical,

                      itemBuilder: (_, index) {
                        final MapEntry<PlaylistViewSection, dynamic> item = albumViewSections[index];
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
                                    // Album Art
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

                                    // Album Name, Album Artist, and other details...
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

                                        // Total Album Length
                                        Text(
                                          totalAlbumLength,
                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w400,
                                            fontSize: FontValues.TextSize_25,
                                            color: ColorValues.Grey,
                                          ),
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
                                              releaseDate,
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
                                              valueListenable: _playlistController.isAlbumSavedToLibrary,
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

                                      // Artists
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: StyleValues.Space200,

                                          children: artistDetails.map((dynamic data) {
                                            if (data is ArtistLiteDef) {
                                              final ArtistLiteDef artist = data;
                                              return AUnderlineAnimatedText(
                                                maxWidth: StyleValues.Size400,
                                                text: artist.name,
                                                style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: FontValues.TextSize25,
                                                  color: ColorValues.OffWhite,
                                                ),
                                                onPressed: () => _handleArtistNamePressed(artist),
                                              );
                                            } else {
                                              final String text = data as String;
                                              return Builder(
                                                builder: (animatedLineContext) {
                                                  return AUnderlineAnimatedText(
                                                    text: text,

                                                    style: GoogleFonts.nunito(
                                                      fontWeight: FontWeight.w400,
                                                      fontSize: FontValues.TextSize_100,
                                                      color: ColorValues.Grey,
                                                    ),
                                                    onPressed: () {
                                                      final RenderBox renderBox =
                                                          animatedLineContext.findRenderObject() as RenderBox;
                                                      final Offset offset = renderBox.localToGlobal(Offset.zero);
                                                      _handleAdditionalArtistsPressed(additionalArtists, offset);
                                                    },
                                                  );
                                                },
                                              );
                                            }
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                          case PlaylistViewSection.Track:
                            {
                              final MapEntry<int, TrackLiteDef> trackData =
                                  albumViewSections[index].value as MapEntry<int, TrackLiteDef>;

                              return MAlbumViewTrackItem(
                                key: ValueKey(trackData.value.id),
                                track: trackData.value,
                                trackIndex: trackData.key,
                                albumController: _playlistController,
                                isAlbumContext: _isPlaylistContext,
                                handleAdditionalActionsPressed: _handleTrackAdditionalActionsPressed,
                                handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                              );
                            }

                          case PlaylistViewSection.Spacer:
                            {
                              final double spacerHeight = albumViewSections[index].value as double;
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

enum PlaylistAdditionalActionsType { Playlist, Track }
