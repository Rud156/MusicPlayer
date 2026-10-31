import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';

class MPlayerBottom extends StatefulWidget {
  const MPlayerBottom({super.key});

  @override
  State<MPlayerBottom> createState() => _MPlayerBottomState();
}

class _MPlayerBottomState extends State<MPlayerBottom> {
  static const int MaxTrackNameLength = 22;
  static const int MaxArtistNameLength = 18;

  // Player State
  bool _isFavorite = false;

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
              padding: EdgeInsets.all(StyleValues.Space300),
              child: Row(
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
                    width: StyleValues.SizeColumn3 - StyleValues.Space600,
                    height: double.infinity,
                    child: Column(
                      spacing: StyleValues.Space50,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Track Name
                        Text(
                          "スインターネット　ー　Alternative".truncate(MaxTrackNameLength),
                          style: GoogleFonts.fredoka(
                            color: ColorValues.OffWhite,
                            fontSize: FontValues.TextSize50,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        // Artist Name
                        Text(
                          "Aimer".truncate(MaxArtistNameLength),
                          style: GoogleFonts.fredoka(color: ColorValues.DarkGrey, fontSize: FontValues.TextSize25),
                        ),
                      ],
                    ),
                  ),

                  // Like and Playlist Icon
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Favorite
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isFavorite = !_isFavorite;
                          });
                        },
                        iconSize: StyleValues.IconSizeTiny,
                        icon: FaIcon(
                          _isFavorite ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
                          color: ColorValues.OffWhite,
                        ),
                      ),
                      // Add to Playlist
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.list, color: ColorValues.OffWhite),
                      ),
                    ],
                  ),

                  // Player Controls
                  Center(child: Expanded(child: Column())),

                  // Right Side Controls
                  Row(
                    children: [
                      // Lyrics
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.microphone, color: ColorValues.OffWhite),
                      ),

                      // Queue
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.clipboard, color: ColorValues.OffWhite),
                      ),

                      // Devices
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.laptop, color: ColorValues.OffWhite),
                      ),

                      // Volumn
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.volume, color: ColorValues.OffWhite),
                      ),

                      // Fullscreen
                      IconButton(
                        onPressed: () {},
                        iconSize: StyleValues.IconSizeTiny,
                        icon: const FaIcon(FontAwesomeIcons.maximize, color: ColorValues.OffWhite),
                      ),
                    ],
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
