import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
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
  static const int _MaxTrackNameLength = 30;
  static const int _MaxArtistNameLength = 30;
  static const int _MaxAlbumNameLength = 20;
  static const double _BackgroundBlurAmount = 14;

  // Anim Controllers
  late final AnimationController _isPlayingAnimController;
  late final AnimationController _favoriteAnimController;

  // Services
  late final PlayerService _playerService;

  // Data
  Color _albumBackgroundColor = ColorValues.SpotifyGray_2;
  Color _albumPrimaryColor = ColorValues.OffWhite;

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
    _playerService.playerStateModel.albumArt.addListener(_handleAlbumArtUpdated);

    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();
    _playerService.playerStateModel.isPlaying.removeListener(_handlePlayPauseUpdated);
    _playerService.playerStateModel.albumArt.removeListener(_handleAlbumArtUpdated);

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

  void _handleVolumeChange(double value) {
    _playerService.playerStateModel.updateVolume(value.round());
  }

  void _handleAlbumArtUpdated() async {
    final ColorScheme albumColorScheme = await ColorUtils.getColorSchemeFromImage(
      _playerService.playerStateModel.albumArt.value,
    );

    setState(() {
      _albumBackgroundColor = albumColorScheme.primary;
      _albumPrimaryColor = ColorUtils.getContrastingTextColor(_albumBackgroundColor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: _BackgroundBlurAmount, sigmaY: _BackgroundBlurAmount),
            child: ValueListenableBuilder<String>(
              valueListenable: _playerService.playerStateModel.albumArt,
              builder: (BuildContext context, String albumArtUrl, Widget? child) {
                return Image.network(albumArtUrl, width: double.infinity, height: double.infinity, fit: BoxFit.cover);
              },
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
                    crossAxisAlignment: CrossAxisAlignment.end,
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
                          color: _albumBackgroundColor,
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
                                color: _albumPrimaryColor,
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
                    spacing: StyleValues.Space200,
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
                            thumbColor: _albumBackgroundColor,
                            activeTrackColor: _albumBackgroundColor,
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
        ],
      ),
    );
  }
}
