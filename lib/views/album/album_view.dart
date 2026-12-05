import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/album_controller.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/copyright_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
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

class AlbumView extends StatefulWidget {
  final String albumId;
  final AlbumLiteDef albumLiteDef;

  const AlbumView({super.key, required this.albumId, required this.albumLiteDef});

  @override
  State<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends State<AlbumView> with SingleTickerProviderStateMixin {
  // Constants
  static const double _BackgroundBlurAmount = 14;
  static const int _MaxArtistDetails = 2;
  static const String _DiskNumberKey = "DN";
  static const String _IsCurrentDiskContextKey = "CDCK";
  static const String _IsDiskSpinning = "DS";

  // Controllers
  late final AnimationController _isPlayingAnimController;
  late final AlbumController _albumController;
  late final PlayerController _playerController;

  // Data
  bool _isAlbumContext = false;
  bool _isPlaying = false;

  // Additional Actions Overlay
  bool _isAdditionalActionsOverlayVisible = false;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;
  // Actions Data
  AlbumAdditionalActionsType _additionalActionsType = AlbumAdditionalActionsType.Album;
  TrackLiteDef? _trackForAdditionalActions;
  List<ArtistLiteDef> _additionalArtistsForActions = [];

  @override
  void initState() {
    super.initState();

    _albumController = AlbumController();
    _albumController.initialize();
    _albumController.fetchAlbumDetails(widget.albumId);

    _playerController = PlayerService().playerController;

    _isPlayingAnimController = AnimationController(
      vsync: this,
      value: 1,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.spotifyContext.addListener(_updateAlbumState);
      _playerController.playerStateModel.trackUri.addListener(_updateAlbumState);
      _playerController.playerStateModel.isPlaying.addListener(_updateAlbumState);

      _updateAlbumState();
    });
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();

    _albumController.deinitialize();

    _playerController.playerStateModel.spotifyContext.removeListener(_updateAlbumState);
    _playerController.playerStateModel.trackUri.removeListener(_updateAlbumState);
    _playerController.playerStateModel.isPlaying.removeListener(_updateAlbumState);

    super.dispose();
  }

  void _updateAlbumState() {
    setState(() {
      _isAlbumContext = _playerController.isAlbumContext(widget.albumLiteDef.uri);

      if (_isAlbumContext) {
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
    _albumController.togglePlayPauseAlbum();
  }

  void _handleAddToLibraryPressed() {
    _albumController.toggleAlbumSaveToLibrary();
  }

  void _handleArtistAdditionalOptionsPressed(BuildContext additionalOptionsContext) {
    final RenderBox renderBox = additionalOptionsContext.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = AlbumAdditionalActionsType.Album;
    });
  }

  void _handleAdditionalOptionsOverlayPressed() {
    _closeAdditionalActionsOverlay();
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = AlbumAdditionalActionsType.AdditionalArtists;
      _additionalArtistsForActions = additionalArtists;
    });
  }

  void _handleTrackAdditionalActionsPressed(TrackLiteDef track, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = AlbumAdditionalActionsType.Track;
      _trackForAdditionalActions = track;
    });
  }

  void _handleAddAlbumToQueuePressed() {
    _albumController.addAlbumToQueue();
    _closeAdditionalActionsOverlay();
  }

  void _handleAddTrackToQueuePressed() {
    if (_trackForAdditionalActions == null) {
      return;
    }

    _albumController.addTrackToQueue(_trackForAdditionalActions!.uri);
    _closeAdditionalActionsOverlay();
  }

  void _handleAddAlbumToPlaylistPressed() {
    // TODO: Implement this...
    _closeAdditionalActionsOverlay();
  }

  void _handleAddTrackToPlaylistPressed() {
    // TODO: Implement this...
    _closeAdditionalActionsOverlay();
  }

  void _handleCopyAlbumLinkPressed() {
    if (_albumController.albumDef.value == null) {
      return;
    }

    final String albumLink = _albumController.albumDef.value!.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: albumLink));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Album link copied to clipboard")));

    _closeAdditionalActionsOverlay();
  }

  void _handleCopyTrackLinkPressed() {
    if (_trackForAdditionalActions == null) {
      return;
    }

    final String trackLink = _trackForAdditionalActions!.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: trackLink));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Track link copied to clipboard")));

    _closeAdditionalActionsOverlay();
  }

  void _closeAdditionalActionsOverlay() {
    setState(() {
      _isAdditionalActionsOverlayVisible = false;
    });
  }

  void _handleLoadMorePressed() {
    _albumController.resumeFetchingAlbumTracks();
  }

  void _handleArtistNamePressed(ArtistLiteDef artist) {
    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

  @override
  Widget build(BuildContext context) {
    List<ContextActionData> additionalActions = [];

    switch (_additionalActionsType) {
      case AlbumAdditionalActionsType.Album:
        {
          additionalActions = [
            // Add To Queue
            ContextActionData(
              actionText: "Add To Queue",
              onPressed: _handleAddAlbumToQueuePressed,
              actionIcon: const Icon(
                Icons.format_list_bulleted_add,
                size: StyleValues.GoogleFontIconSizeTiny,
                color: ColorValues.OffWhite,
              ),
            ),

            // Add To Playlist
            ContextActionData(
              actionText: "Add To Playlist",
              onPressed: _handleAddAlbumToPlaylistPressed,
              actionIcon: const Icon(
                Icons.playlist_add,
                size: StyleValues.GoogleFontIconSizeTiny,
                color: ColorValues.OffWhite,
              ),
            ),

            // Copy Album Link
            ContextActionData(
              actionText: "Copy Album Link",
              onPressed: _handleCopyAlbumLinkPressed,
              actionIcon: const Icon(Icons.link, size: StyleValues.GoogleFontIconSizeTiny, color: ColorValues.OffWhite),
            ),
          ];
        }
      case AlbumAdditionalActionsType.Track:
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
                actionText: "Add To Playlist",
                onPressed: _handleAddTrackToPlaylistPressed,
                actionIcon: const Icon(
                  Icons.playlist_add,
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
      case AlbumAdditionalActionsType.AdditionalArtists:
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
              imageUrl: widget.albumLiteDef.images.getBestImage().url,
              imageWidth: double.infinity,
              imageHeight: double.infinity,
            ),
          ),

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _albumController.albumDef,
                  _albumController.albumTracksCount, // This is actually used to update the track list...
                  _albumController.isFetchingAlbumTracks,
                ]),
                builder: (BuildContext context, Widget? child) {
                  // Initially populate with AlbumLiteDef data...
                  String albumArt = widget.albumLiteDef.images.getBestImage().url;
                  String albumName = widget.albumLiteDef.name;
                  String releaseDate = widget.albumLiteDef.releaseDate.toDateString();
                  String trackCount =
                      "${widget.albumLiteDef.trackCount.toString()} Track${widget.albumLiteDef.trackCount == 1 ? "" : "s"}";
                  List<dynamic> artistDetails = [];
                  List<ArtistLiteDef> additionalArtists = [];
                  for (int i = 0; i < widget.albumLiteDef.artists.length && i < _MaxArtistDetails; i++) {
                    artistDetails.add(widget.albumLiteDef.artists[i]);
                  }
                  if (widget.albumLiteDef.artists.length > _MaxArtistDetails) {
                    artistDetails.add("+ ${widget.albumLiteDef.artists.length - _MaxArtistDetails} more");
                    additionalArtists = widget.albumLiteDef.artists.sublist(_MaxArtistDetails);
                  }

                  String totalAlbumLength = "";

                  List<MapEntry<AlbumViewSection, dynamic>> albumViewSections = [];
                  albumViewSections.add(MapEntry(AlbumViewSection.Header, null));
                  albumViewSections.add(MapEntry(AlbumViewSection.ArtistNameNControls, null));

                  // Update with actual data when we have it...
                  final AlbumDef? albumDef = _albumController.albumDef.value;
                  if (albumDef != null) {
                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));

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
                        final bool isCurrentDiskContext = isInAlbum && _isAlbumContext && isTrackInCurrentDisk;

                        albumViewSections.add(
                          MapEntry(AlbumViewSection.Disc, {
                            _DiskNumberKey: currentDiscNumber,
                            _IsCurrentDiskContextKey: isCurrentDiskContext,
                            _IsDiskSpinning: isTrackInCurrentDisk,
                          }),
                        );
                        albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                      }

                      albumViewSections.add(MapEntry(AlbumViewSection.Track, MapEntry(i, track)));
                      totalDuration += track.durationMs;
                    }
                    totalAlbumLength = "Length: ${Duration(milliseconds: totalDuration).toTimeString()}";

                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_albumController.albumDef.value == null || _albumController.isFetchingAlbumTracks.value) {
                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                    albumViewSections.add(MapEntry(AlbumViewSection.Loader, null));
                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                  }

                  if (_albumController.albumTrackNextPageUrl.isNotEmpty &&
                      !_albumController.isFetchingAlbumTracks.value) {
                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                    albumViewSections.add(MapEntry(AlbumViewSection.LoadMore, null));
                    albumViewSections.add(MapEntry(AlbumViewSection.Spacer, StyleValues.Space200));
                  }

                  if (albumDef != null) {
                    for (var copyRight in albumDef.copyrights) {
                      switch (copyRight.copyrightType) {
                        case CopyRightType.CopyRight:
                          albumViewSections.add(MapEntry(AlbumViewSection.Footer, copyRight.copyrightDetails));
                          break;
                        case CopyRightType.Performance:
                          albumViewSections.add(MapEntry(AlbumViewSection.Footer, copyRight.copyrightDetails));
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
                        final MapEntry<AlbumViewSection, dynamic> item = albumViewSections[index];
                        switch (item.key) {
                          case AlbumViewSection.Header:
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
                                      child: ACachedCusImage(
                                        imageWidth: StyleValues.Size500,
                                        imageHeight: StyleValues.Size500,
                                        imageUrl: albumArt,
                                        memCacheWidth: StyleValues.Size500,
                                        memCacheHeight: StyleValues.Size500,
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
                                            albumName,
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

                          case AlbumViewSection.ArtistNameNControls:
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
                                                  color: _isAlbumContext
                                                      ? ColorValues.SpotifyMainColor
                                                      : ColorValues.OffWhite,
                                                  width: StyleValues.StrokeWidth,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: AIconOnlyButton(
                                                onPressed: _handlePlayPauseButtonPressed,
                                                iconColor: _isAlbumContext
                                                    ? ColorValues.SpotifyMainColor
                                                    : ColorValues.OffWhite,
                                                icon: AnimatedIcon(
                                                  icon: AnimatedIcons.play_pause,
                                                  progress: _isPlayingAnimController,
                                                  color: _isAlbumContext
                                                      ? ColorValues.SpotifyMainColor
                                                      : ColorValues.OffWhite,
                                                ),
                                              ),
                                            ),

                                            // Add To Library
                                            ValueListenableBuilder<bool>(
                                              valueListenable: _albumController.isAlbumFavorite,
                                              builder: (_, bool isFavorite, _) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(left: StyleValues.Space200),
                                                  child: AIconOnlyButton(
                                                    iconColor: _isAlbumContext
                                                        ? ColorValues.SpotifyMainColor
                                                        : ColorValues.OffWhite,
                                                    iconSize: StyleValues.GoogleFontIconSizeTiny,
                                                    icon: Icon(
                                                      isFavorite ? Icons.check_circle : Icons.add_circle,
                                                      color: isFavorite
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
                                                      _handleArtistAdditionalOptionsPressed(additionalOptionsContext),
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

                          case AlbumViewSection.Disc:
                            {
                              final Map<String, dynamic> discData =
                                  albumViewSections[index].value as Map<String, dynamic>;
                              final int discNumber = discData[_DiskNumberKey];
                              final bool isCurrentDiskContext = discData[_IsCurrentDiskContextKey];
                              final bool isCurrentDiskSpinning = discData[_IsDiskSpinning];

                              return Container(
                                decoration: BoxDecoration(
                                  color: ColorValues.SpotifyMainGray.withValues(alpha: ColorValues.DefaultHoverAlpha),
                                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                ),

                                child: Padding(
                                  padding: const EdgeInsets.all(StyleValues.Space200),

                                  child: Row(
                                    spacing: StyleValues.Space200,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.max,

                                    children: [
                                      ValueListenableBuilder<bool>(
                                        valueListenable: _playerController.playerStateModel.isPlaying,
                                        builder: (_, bool isPlaying, _) {
                                          return ARotatingIcon(
                                            isRotating: isCurrentDiskSpinning && isPlaying,
                                            iconColor: isCurrentDiskContext
                                                ? ColorValues.SpotifyMainColor
                                                : ColorValues.OffWhite,
                                          );
                                        },
                                      ),

                                      Text(
                                        "Disc $discNumber",
                                        style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.w400,
                                          fontSize: FontValues.TextSize_25,
                                          color: isCurrentDiskContext
                                              ? ColorValues.SpotifyMainColor
                                              : ColorValues.OffWhite,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                          case AlbumViewSection.Track:
                            {
                              final MapEntry<int, TrackLiteDef> trackData =
                                  albumViewSections[index].value as MapEntry<int, TrackLiteDef>;

                              return MAlbumViewTrackItem(
                                key: ValueKey(trackData.value.id),
                                track: trackData.value,
                                trackIndex: trackData.key,
                                albumController: _albumController,
                                isAlbumContext: _isAlbumContext,
                                handleAdditionalActionsPressed: _handleTrackAdditionalActionsPressed,
                                handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                              );
                            }

                          case AlbumViewSection.Footer:
                            {
                              final String copyrightString = albumViewSections[index].value as String;
                              return Text(
                                copyrightString,
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w600,
                                  fontSize: FontValues.TextSize_50,
                                  color: ColorValues.Grey,
                                ),
                              );
                            }

                          case AlbumViewSection.Spacer:
                            {
                              final double spacerHeight = albumViewSections[index].value as double;
                              return SizedBox(width: double.infinity, height: spacerHeight);
                            }

                          case AlbumViewSection.Loader:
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

                          case AlbumViewSection.LoadMore:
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

enum AlbumViewSection { Header, ArtistNameNControls, Disc, Track, Footer, Spacer, Loader, LoadMore }

enum AlbumAdditionalActionsType { Album, Track, AdditionalArtists }
