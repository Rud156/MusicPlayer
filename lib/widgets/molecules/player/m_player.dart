import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/audio_utils.dart';
import 'package:idk_some_flutter_app/utils/color_utils.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_favorite_button.dart';

class MPlayer extends StatefulWidget {
  const MPlayer({super.key});

  @override
  State<MPlayer> createState() => _MPlayerState();
}

class _MPlayerState extends State<MPlayer> with TickerProviderStateMixin {
  // Constants
  static const int VolumeOverlayHideDelay = 3 * StyleValues.AnimDurationXLong;
  static const int _MaxTrackNameLength = 30;
  static const int _MaxArtistNameLength = 30;
  static const int _MaxAlbumNameLength = 20;
  static const double _BackgroundBlurAmount = 14;

  // Anim Controllers
  late final AnimationController _isPlayingAnimController;
  late final AnimationController _favoriteAnimController;

  // Services
  late final PlayerService _playerService;

  // Volume Hover Display
  Timer? _volumeOverlayHideTimer;
  late final LayerLink _volumeOverlayLink;
  OverlayEntry? _volumeOverlay;

  // Data
  Color _albumPrimaryColor = ColorValues.SpotifyGray_2;
  Color _albumContrastingColor = ColorValues.OffWhite;

  @override
  void initState() {
    _isPlayingAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    _favoriteAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationMedium),
    );

    _volumeOverlayLink = LayerLink();

    _playerService = PlayerService();
    _playerService.playerStateModel.isPlaying.addListener(_handlePlayPauseUpdated);
    _playerService.playerStateModel.albumArt.addListener(_handleAlbumArtUpdated);

    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();

    _playerService.playerStateModel.isPlaying.removeListener(_handlePlayPauseUpdated);
    _playerService.playerStateModel.albumArt.removeListener(_handleAlbumArtUpdated);

    _volumeOverlayHideTimer?.cancel();
    _volumeOverlayHideTimer = null;
    _toggleVolumeOverlay(true);

    super.dispose();
  }

  void _handleFavoriteButtonPressed() {
    // TODO: This is wrong but fine for now till I get Playlists setup...
    _playerService.playerStateModel.isFavorite.value = !_playerService.playerStateModel.isFavorite.value;
    if (_playerService.playerStateModel.isFavorite.value) {
      // This means we are going to un-favorite the track
      _favoriteAnimController.value = 1;
      _favoriteAnimController.reverse();
    } else {
      // This means we are going to favorite the track
      _favoriteAnimController.value = 0;
      _favoriteAnimController.forward();
    }
  }

  void _handlePlayPauseButtonPressed() {
    _playerService.playerStateModel.updateIsPlaying(!_playerService.playerStateModel.isPlaying.value);
  }

  void _handlePlayPauseUpdated() {
    if (_playerService.playerStateModel.isPlaying.value) {
      _isPlayingAnimController.forward();
    } else {
      _isPlayingAnimController.reverse();
    }
  }

  void _handleTrackPositionChanged(double value) {
    _playerService.playerStateModel.updateTrackProgress(progress: value.round(), fireRemoteRequest: true);
  }

  OverlayEntry _createVolumeOverlay() {
    return OverlayEntry(
      builder: (BuildContext context) {
        return UnconstrainedBox(
          child: CompositedTransformFollower(
            link: _volumeOverlayLink,
            showWhenUnlinked: false,
            targetAnchor: Alignment.centerRight,
            followerAnchor: Alignment.centerLeft,
            offset: const Offset(-StyleValues.Space300, 0),

            child: Material(
              type: MaterialType.transparency,
              child: MouseRegion(
                onEnter: _handleVolumeIconEntered,
                onExit: _handleVolumeIconExited,
                child: SizedBox(
                  width: StyleValues.Size600,
                  height: StyleValues.IconSizeTiny,
                  child: SliderTheme(
                    data: SliderThemeData(
                      // Colors
                      thumbColor: ColorValues.SpotifyMainColor,
                      activeTrackColor: ColorValues.SpotifyMainColor,
                      inactiveTrackColor: ColorValues.SpotifyGray_1,

                      // Size
                      thumbShape: RoundSliderThumbShape(enabledThumbRadius: StyleValues.PlayerSliderThumbSize),
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _playerService.playerStateModel.volumePercent,
                      builder: (BuildContext context, int volumePercent, Widget? child) {
                        return ValueListenableBuilder<bool>(
                          valueListenable: _playerService.playerStateModel.isMuted,
                          builder: (BuildContext context, bool isMuted, Widget? bChild) {
                            return Slider(
                              value: isMuted ? 0.0 : volumePercent.toDouble(),
                              min: DeviceDef.MinVolume.toDouble(),
                              max: DeviceDef.MaxVolume.toDouble(),
                              onChanged: _handleVolumeChange,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleVolumeIconEntered(PointerEnterEvent event) {
    // Basic logic is like this...
    // When the user hovers over the Volume Icon we show the overlay
    // When the user leaves the icon we start the Timer to hide the overlay
    // If the user hovers over the Overlay kill the Timer
    // Start it again if the user leaves the Overlay or the Volume Icon
    if (_volumeOverlay == null) {
      _toggleVolumeOverlay(false);
    } else if (_volumeOverlayHideTimer != null) {
      _volumeOverlayHideTimer!.cancel();
      _volumeOverlayHideTimer = null;
    }
  }

  void _handleVolumeIconExited(PointerExitEvent event) {
    _volumeOverlayHideTimer = Timer(Duration(milliseconds: VolumeOverlayHideDelay), () {
      _toggleVolumeOverlay(true);
    });
  }

  void _toggleVolumeOverlay(bool destroy) {
    if (destroy) {
      _volumeOverlay!.remove();
      _volumeOverlay = null;
    } else {
      _volumeOverlay = _createVolumeOverlay();
      Overlay.of(context).insert(_volumeOverlay!);
    }
  }

  void _handleVolumePressed() {
    _playerService.playerStateModel.toggleMutedState();
  }

  void _handleVolumeChange(double value) {
    _playerService.playerStateModel.updateVolume(value.round());
  }

  void _handleAlbumArtUpdated() async {
    final ColorScheme albumColorScheme = await ColorUtils.getColorSchemeFromImage(
      _playerService.playerStateModel.albumArt.value,
    );

    setState(() {
      _albumPrimaryColor = albumColorScheme.primaryContainer;
      _albumContrastingColor = ColorUtils.getContrastingTextColor(_albumPrimaryColor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: _BackgroundBlurAmount, sigmaY: _BackgroundBlurAmount),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(ColorValues.SpotifyGray_2.withValues(alpha: 0.3), ui.BlendMode.multiply),
              child: ValueListenableBuilder<String>(
                valueListenable: _playerService.playerStateModel.albumArt,
                builder: (BuildContext context, String albumArtUrl, Widget? child) {
                  return Image.network(albumArtUrl, width: double.infinity, height: double.infinity, fit: BoxFit.cover);
                },
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: EdgeInsets.all(StyleValues.Space400),
              child: Column(
                spacing: StyleValues.Space400,
                children: [
                  // Album Art, Favorite Button, Playlist Button
                  Row(
                    spacing: StyleValues.Space200,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Album Art
                      Padding(
                        padding: EdgeInsets.only(left: StyleValues.Size300),
                        child: SizedBox.square(
                          dimension: StyleValues.Size700,
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                            child: ValueListenableBuilder<String>(
                              valueListenable: _playerService.playerStateModel.albumArt,
                              builder: (BuildContext context, String albumArtUrl, Widget? child) {
                                return Image.network(albumArtUrl, fit: BoxFit.cover);
                              },
                            ),
                          ),
                        ),
                      ),

                      // Favorite Button, Playlist Button
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Favorite Button
                          ValueListenableBuilder<bool>(
                            valueListenable: _playerService.playerStateModel.isFavorite,
                            builder: (BuildContext context, bool isFavorite, Widget? child) {
                              return MFavoriteButton(
                                isFavorite: _playerService.playerStateModel.isFavorite.value,
                                favAnimController: _favoriteAnimController,
                                onPressed: _handleFavoriteButtonPressed,
                              );
                            },
                          ),

                          // Playlist Button
                          AIconOnlyButton(
                            icon: FaIcon(FontAwesomeIcons.list, color: ColorValues.SpotifyMainColor),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Track Name
                  ValueListenableBuilder<String>(
                    valueListenable: _playerService.playerStateModel.trackName,
                    builder: (BuildContext context, String trackName, Widget? child) {
                      return Text(
                        trackName.truncate(_MaxTrackNameLength),
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: FontValues.TextSize100,
                          color: ColorValues.OffWhite,
                        ),
                      );
                    },
                  ),

                  // Artist Name, Album Name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    spacing: StyleValues.Space400,
                    children: [
                      // Artist Name
                      ValueListenableBuilder<String>(
                        valueListenable: _playerService.playerStateModel.artistName,
                        builder: (BuildContext context, String artistName, Widget? child) {
                          return Text(
                            artistName.truncate(_MaxArtistNameLength),
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize50,
                              color: ColorValues.OffWhite,
                            ),
                          );
                        },
                      ),

                      // Album Name
                      Container(
                        padding: const EdgeInsets.all(StyleValues.Space100),
                        decoration: BoxDecoration(
                          color: _albumPrimaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                        ),
                        child: ValueListenableBuilder<String>(
                          valueListenable: _playerService.playerStateModel.albumName,
                          builder: (BuildContext context, String albumName, Widget? child) {
                            return Text(
                              albumName.truncate(_MaxAlbumNameLength),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize25,
                                color: _albumContrastingColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Current Time, Seek Bar, Total Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Current Time
                      ValueListenableBuilder<int>(
                        valueListenable: _playerService.playerStateModel.trackProgress,
                        builder: (BuildContext context, int trackProgress, Widget? child) {
                          return Text(
                            trackProgress.durationMillisToString(),
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize25,
                              color: ColorValues.OffWhite,
                            ),
                          );
                        },
                      ),

                      // Seek Bar
                      SizedBox(
                        width: StyleValues.SizeColumn3,
                        height: StyleValues.IconSizeTiny,
                        child: SliderTheme(
                          data: SliderThemeData(
                            // Colors
                            thumbColor: _albumPrimaryColor,
                            activeTrackColor: _albumPrimaryColor,
                            inactiveTrackColor: ColorValues.SpotifyGray_1,

                            // Size
                            thumbShape: RoundSliderThumbShape(enabledThumbRadius: StyleValues.PlayerSliderThumbSize),
                          ),
                          child: ValueListenableBuilder<int>(
                            valueListenable: _playerService.playerStateModel.trackProgress,
                            builder: (BuildContext context, int value, Widget? child) {
                              return Slider(
                                value: value.toDouble(),
                                min: 0,
                                max: _playerService.playerStateModel.trackLengthMs.value.toDouble(),
                                onChanged: _handleTrackPositionChanged,
                              );
                            },
                          ),
                        ),
                      ),

                      // Total Time
                      ValueListenableBuilder<int>(
                        valueListenable: _playerService.playerStateModel.trackLengthMs,
                        builder: (BuildContext context, int trackLengthMs, Widget? child) {
                          return Text(
                            trackLengthMs.durationMillisToString(),
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize25,
                              color: ColorValues.OffWhite,
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  // Shuffle, Seek Left, Play/Pause, Seek Right, Repeat
                  Row(
                    spacing: StyleValues.Space200,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Shuffle Button
                      const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.shuffle)),

                      // Seek Left Button
                      const AIconOnlyButton(
                        icon: FaIcon(FontAwesomeIcons.caretLeft),
                        iconSize: StyleValues.IconSizeSmall,
                      ),

                      // Play/Pause Button
                      Container(
                        width: StyleValues.Size250,
                        height: StyleValues.Size250,
                        decoration: BoxDecoration(
                          border: Border.all(color: ColorValues.OffWhite, width: StyleValues.StrokeWidth),
                          shape: BoxShape.circle,
                        ),
                        child: AIconOnlyButton(
                          onPressed: _handlePlayPauseButtonPressed,
                          iconSize: StyleValues.IconSizeDefault,
                          icon: AnimatedIcon(icon: AnimatedIcons.play_pause, progress: _isPlayingAnimController),
                        ),
                      ),

                      // Seek Right Button
                      const AIconOnlyButton(
                        icon: FaIcon(FontAwesomeIcons.caretRight),
                        iconSize: StyleValues.IconSizeSmall,
                      ),

                      // Repeat Button
                      const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.repeat)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Volume Button
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsetsGeometry.only(left: StyleValues.Space200, bottom: StyleValues.Space200),
              child: CompositedTransformTarget(
                link: _volumeOverlayLink,
                child: AIconOnlyButton(
                  icon: ValueListenableBuilder<int>(
                    valueListenable: _playerService.playerStateModel.volumePercent,
                    builder: (BuildContext context, int volumePercent, Widget? child) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: _playerService.playerStateModel.isMuted,
                        builder: (BuildContext context, bool isMuted, Widget? bChild) {
                          return FaIcon(AudioUtils.resolveVolumeIcon(isMuted ? 0 : volumePercent));
                        },
                      );
                    },
                  ),
                  onEnter: _handleVolumeIconEntered,
                  onExit: _handleVolumeIconExited,
                  onPressed: _handleVolumePressed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
