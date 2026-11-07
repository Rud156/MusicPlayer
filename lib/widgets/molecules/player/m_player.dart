import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/audio_utils.dart';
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
  static const int MaxTrackNameLength = 28;
  static const int MaxArtistNameLength = 15;

  // Anim Controllers
  late final AnimationController _isPlayingAnimController;
  late final AnimationController _favoriteAnimController;

  // Services
  late final PlayerService _playerService;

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

    _playerService = PlayerService();
    _playerService.playerStateModel.isPlaying.addListener(_handlePlayPauseUpdated);

    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();
    _playerService.playerStateModel.isPlaying.removeListener(_handlePlayPauseUpdated);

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

  void _handlePlayPauseUpdated() {
    if (_playerService.playerStateModel.isPlaying.value) {
      _isPlayingAnimController.forward();
    } else {
      _isPlayingAnimController.reverse();
    }
  }

  void _handlePlayPauseButtonPressed() {
    _playerService.playerStateModel.updateIsPlaying(!_playerService.playerStateModel.isPlaying.value);
  }

  void _handleTrackPositionChanged(double value) {
    _playerService.playerStateModel.updateTrackProgress(progress: value.round(), fireRemoteRequest: true);
  }

  void _handleVolumeChange(double value) {
    _playerService.playerStateModel.updateVolume(value.round());
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,

      child: SizedBox(
        width: double.infinity,
        height: StyleValues.PlayerHeight,
        child: ColoredBox(
          color: ColorValues.SpotifyGray_2,
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.all(StyleValues.Space300),
              child: Stack(
                children: [
                  Row(
                    spacing: StyleValues.Space400,
                    children: [
                      // Album Image
                      ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                        child: ValueListenableBuilder<String>(
                          valueListenable: _playerService.playerStateModel.albumArt,
                          builder: (BuildContext context, String value, Widget? child) {
                            return Image.network(
                              value,
                              width: StyleValues.PlayerImageSize,
                              height: StyleValues.PlayerImageSize,
                            );
                          },
                        ),
                      ),

                      // Track Name and Artist Name
                      SizedBox(
                        width: StyleValues.Size800,
                        height: double.infinity,
                        child: Column(
                          spacing: StyleValues.Space50,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Track Name
                            ValueListenableBuilder<String>(
                              valueListenable: _playerService.playerStateModel.trackName,
                              builder: (BuildContext context, String value, Widget? child) {
                                return Text(
                                  value.truncate(MaxTrackNameLength),
                                  style: GoogleFonts.fredoka(
                                    color: ColorValues.OffWhite,
                                    fontSize: FontValues.TextSize25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              },
                            ),

                            Row(
                              children: [
                                // Artist Name
                                ValueListenableBuilder<String>(
                                  valueListenable: _playerService.playerStateModel.artistName,
                                  builder: (BuildContext context, String value, Widget? child) {
                                    return Text(
                                      value.truncate(MaxArtistNameLength),
                                      style: GoogleFonts.fredoka(
                                        color: ColorValues.DarkGrey,
                                        fontSize: FontValues.TextSize_25,
                                      ),
                                    );
                                  },
                                ),

                                // Space In Between
                                Expanded(child: Container()),

                                // Favorite
                                ValueListenableBuilder<bool>(
                                  valueListenable: _playerService.playerStateModel.isFavorite,
                                  builder: (BuildContext context, bool value, Widget? child) {
                                    return MFavoriteButton(
                                      isFavorite: value,
                                      favAnimController: _favoriteAnimController,
                                      onPressed: _handleFavoriteButtonPressed,
                                    );
                                  },
                                ),

                                // Add to Playlist
                                const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.list)),

                                // Right Spacer
                                const SizedBox(height: StyleValues.IconSizeTiny, width: StyleValues.Space600),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Player Controls
                  Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Top Row
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          spacing: StyleValues.Space200,
                          children: [
                            // Shuffle
                            const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.shuffle)),

                            // Previous
                            const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.chevronLeft)),

                            // Play/Pause
                            Container(
                              width: StyleValues.Size100,
                              height: StyleValues.Size100,
                              decoration: BoxDecoration(
                                border: Border.all(color: ColorValues.OffWhite, width: StyleValues.StrokeWidth),
                                shape: BoxShape.circle,
                              ),
                              child: AIconOnlyButton(
                                onPressed: _handlePlayPauseButtonPressed,
                                iconSize: StyleValues.IconSizeSmall,
                                icon: AnimatedIcon(icon: AnimatedIcons.play_pause, progress: _isPlayingAnimController),
                              ),
                            ),

                            // Next
                            const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.chevronRight)),

                            // Repeat
                            const AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.repeat)),
                          ],
                        ),

                        // Bottom Row
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          spacing: StyleValues.Space300,
                          children: [
                            // Current Time
                            ValueListenableBuilder(
                              valueListenable: _playerService.playerStateModel.trackProgress,
                              builder: (BuildContext context, int value, Widget? child) {
                                return Text(
                                  _playerService.playerStateModel.trackProgress.value.durationMillisToString(),
                                  style: GoogleFonts.fredoka(color: ColorValues.OffWhite),
                                );
                              },
                            ),

                            // Progress
                            SizedBox(
                              width: StyleValues.SizeColumn5,
                              height: StyleValues.BorderRadiusDefault,
                              child: SliderTheme(
                                data: SliderThemeData(
                                  // Colors
                                  thumbColor: ColorValues.SpotifyMainColor,
                                  activeTrackColor: ColorValues.SpotifyMainColor,
                                  inactiveTrackColor: ColorValues.SpotifyGray_1,

                                  // Size
                                  thumbShape: RoundSliderThumbShape(
                                    enabledThumbRadius: StyleValues.PlayerSliderThumbSize,
                                  ),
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
                              builder: (BuildContext context, int value, Widget? child) {
                                return Text(
                                  _playerService.playerStateModel.trackLengthMs.value.durationMillisToString(),
                                  style: GoogleFonts.fredoka(color: ColorValues.OffWhite),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Right Side Controls
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Lyrics
                        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.microphone)),

                        // Queue
                        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.clipboard)),

                        // Devices
                        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.laptop)),

                        // Volume
                        AIconOnlyButton(
                          icon: ValueListenableBuilder<int>(
                            valueListenable: _playerService.playerStateModel.volumePercent,
                            builder: (BuildContext context, int value, Widget? child) {
                              return FaIcon(AudioUtils.resolveVolumeIcon(value));
                            },
                          ),
                        ),

                        // Fullscreen
                        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.maximize)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
