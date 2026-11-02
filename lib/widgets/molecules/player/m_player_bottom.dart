import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_favorite_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/overlays/m_volume_slider.dart';

class MPlayerBottom extends StatefulWidget {
  const MPlayerBottom({super.key});

  @override
  State<MPlayerBottom> createState() => _MPlayerBottomState();
}

class _MPlayerBottomState extends State<MPlayerBottom> with TickerProviderStateMixin {
  // Constants
  static const int MaxTrackNameLength = 28;
  static const int MaxArtistNameLength = 15;
  static const int VolumeOverlayHideDelay = 3 * StyleValues.AnimDurationXLong;

  // Playing
  bool _isPlaying = true;
  late AnimationController _isPlayingAnimController;

  // Favorite
  bool _isFavorite = false;
  late AnimationController _favoriteAnimController;

  // Slider
  double _trackPosition = 0;

  // Volume
  Timer? _volumeOverlayHideTimer;
  late final LayerLink _volumeOverlayLink;
  double _volumePercent = 1.0;
  OverlayEntry? _volumeOverlay;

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

    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();

    _volumeOverlayHideTimer?.cancel();
    _volumeOverlayHideTimer = null;

    _toggleVolumeOverlay(true);
    super.dispose();
  }

  void _handleFavoriteButtonPressed() {
    setState(() {
      _isFavorite = !_isFavorite;

      if (_isFavorite) {
        // This means we are going to un-favorite the track
        _favoriteAnimController.value = 1;
        _favoriteAnimController.reverse();
      } else {
        // This means we are going to favorite the track
        _favoriteAnimController.value = 0;
        _favoriteAnimController.forward();
      }
    });
  }

  void _handlePlayPauseButtonPressed() {
    if (_isPlaying) {
      _isPlayingAnimController.forward();
    } else {
      _isPlayingAnimController.reverse();
    }

    _isPlaying = !_isPlaying;
  }

  void _handleTrackPositionChanged(double value) {
    setState(() {
      _trackPosition = value;
    });
  }

  OverlayEntry _createVolumeOverlay() {
    return OverlayEntry(
      builder: (BuildContext context) {
        return UnconstrainedBox(
          child: CompositedTransformFollower(
            link: _volumeOverlayLink,
            showWhenUnlinked: false,
            targetAnchor: Alignment.topCenter,
            followerAnchor: Alignment.bottomCenter,
            offset: const Offset(-StyleValues.Size500 - StyleValues.Space200, -StyleValues.Space500),

            child: MVolumeSliderOverlay(
              volumePercent: _volumePercent,
              handleVolumeChange: _handleVolumeChange,
              onEnter: _handleVolumeIconEntered,
              onExit: _handleVolumeIconExited,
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

  void _handleVolumeChange(double value) {
    setState(() {
      _volumePercent = value;
    });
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
                        child: Image.network(
                          "https://i.scdn.co/image/ab67616d00001e02ff9ca10b55ce82ae553c8228",
                          width: StyleValues.PlayerImageSize,
                          height: StyleValues.PlayerImageSize,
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
                            Text(
                              "Warm British Winter Song".truncate(MaxTrackNameLength),
                              style: GoogleFonts.fredoka(
                                color: ColorValues.OffWhite,
                                fontSize: FontValues.TextSize25,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            Row(
                              children: [
                                // Artist Name
                                Text(
                                  "Moon In June".truncate(MaxArtistNameLength),
                                  style: GoogleFonts.fredoka(
                                    color: ColorValues.DarkGrey,
                                    fontSize: FontValues.TextSize_25,
                                  ),
                                ),

                                // Space In Between
                                Expanded(child: Container()),

                                // Favorite
                                MFavoriteButton(
                                  isFavorite: _isFavorite,
                                  favAnimController: _favoriteAnimController,
                                  onPressed: _handleFavoriteButtonPressed,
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
                            Text("4:51", style: GoogleFonts.fredoka(color: ColorValues.OffWhite)),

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
                                child: Slider(
                                  value: _trackPosition,
                                  min: 0,
                                  max: 1,
                                  onChanged: _handleTrackPositionChanged,
                                ),
                              ),
                            ),

                            // Total Time
                            Text("5:00", style: GoogleFonts.fredoka(color: ColorValues.OffWhite)),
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
                        CompositedTransformTarget(
                          link: _volumeOverlayLink,

                          child: AIconOnlyButton(
                            icon: FaIcon(MVolumeSliderOverlay.resolveVolumeIcon(_volumePercent)),
                            onEnter: _handleVolumeIconEntered,
                            onExit: _handleVolumeIconExited,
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
