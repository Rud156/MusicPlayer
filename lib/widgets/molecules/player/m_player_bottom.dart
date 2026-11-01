import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/a_icon_only_button.dart';

class MPlayerBottom extends StatefulWidget {
  const MPlayerBottom({super.key});

  @override
  State<MPlayerBottom> createState() => _MPlayerBottomState();
}

class _MPlayerBottomState extends State<MPlayerBottom> with TickerProviderStateMixin {
  static const int MaxTrackNameLength = 28;
  static const int MaxArtistNameLength = 15;

  // Player State
  bool _isFavorite = false;
  bool _isPlaying = true;
  late AnimationController _isPlayingAnimController;

  @override
  void initState() {
    _isPlayingAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,

      child: SizedBox(
        width: double.infinity,
        height: StyleValues.PlayerHeight,
        child: ColoredBox(
          color: ColorValues.SpotifyGray_1,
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
                                AIconOnlyButton(
                                  onPressed: () {
                                    setState(() {
                                      _isFavorite = !_isFavorite;
                                    });
                                  },
                                  icon: FaIcon(_isFavorite ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart),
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
                            AIconOnlyButton(
                              onPressed: () {
                                if (_isPlaying) {
                                  _isPlayingAnimController.forward();
                                } else {
                                  _isPlayingAnimController.reverse();
                                }

                                _isPlaying = !_isPlaying;
                              },
                              icon: AnimatedIcon(icon: AnimatedIcons.play_pause, progress: _isPlayingAnimController),
                              iconSize: StyleValues.IconSizeSmall,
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
                            const SizedBox(
                              width: StyleValues.SizeColumn5,
                              height: StyleValues.BorderRadiusDefault,
                              child: LinearProgressIndicator(
                                value: 0.5,
                                semanticsLabel: "Player Time",
                                borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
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
                  const Align(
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
                        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.volume)),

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
