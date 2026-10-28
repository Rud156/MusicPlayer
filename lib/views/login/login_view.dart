import 'dart:async';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/m_icon_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  static const int _BackgroundSwitchDelay = 7 * StyleValues.AnimDurationLong;

  int _crossFadeIndex = 0;
  Timer? _crossFadeImageTimer;
  bool _allImagesPreCached = false;

  @override
  void initState() {
    super.initState();

    _crossFadeImageTimer = Timer.periodic(const Duration(milliseconds: _BackgroundSwitchDelay), (_) {
      // The timer runs for the first time after _BackgroundSwitchDelay
      // So we need to ensure to cache _crossFadeIndex = 0 as well
      // So basically we cache like this. Assuming there are 4 images...
      // _crossFadeIndex = 1, 2
      // _crossFadeIndex = 2, 3
      // _crossFadeIndex = 3, 0 -> _allImagesPreCached = true
      if (!_allImagesPreCached) {
        if (_crossFadeIndex == AssetValues.BackgroundImagePaths.length - 1) {
          _allImagesPreCached = true;
        }

        int currentImageIndex = (_crossFadeIndex + 1) % AssetValues.BackgroundImagePaths.length;
        int nextImageIndex = (_crossFadeIndex + 2) % AssetValues.BackgroundImagePaths.length;
        precacheImage(AssetImage(AssetValues.BackgroundImagePaths[currentImageIndex]), context);
        precacheImage(AssetImage(AssetValues.BackgroundImagePaths[nextImageIndex]), context);
      }

      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= AssetValues.BackgroundImagePaths.length;
      });
    });
  }

  @override
  void dispose() {
    _crossFadeImageTimer!.cancel();
    _crossFadeImageTimer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyGray_1,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: StyleValues.AnimDurationXLong),
            switchInCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            switchOutCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            child: Image.asset(
              AssetValues.BackgroundImagePaths[_crossFadeIndex],
              key: ValueKey(_crossFadeIndex),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: "Background Image: ${AssetValues.BackgroundImagePaths[_crossFadeIndex]}",
            ),
          ),
          Center(
            child: Column(
              spacing: StyleValues.Space200,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: ColorValues.SpotifyMainColor,
                        spreadRadius: StyleValues.Space50,
                        blurStyle: BlurStyle.solid,
                        blurRadius: StyleValues.Space200,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.Space100)),
                    child: Image.asset(AssetValues.SpotifyHeroImagePath, width: StyleValues.Size900),
                  ),
                ),

                SizedBox.fromSize(
                  size: const Size(StyleValues.Size900, StyleValues.ButtonHeightDefault),
                  child: MIconButton(
                    label: "Login To Spotify",
                    onPressed: () {},
                    iconPath: AssetValues.SpotifyLogoPath,
                    iconColor: Colors.white,
                    buttonStyle: ElevatedButton.styleFrom(
                      backgroundColor: ColorValues.SpotifyMainColor,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(StyleValues.Space100)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
