import 'dart:async';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class LoaderView extends StatefulWidget {
  const LoaderView({super.key});

  @override
  State<LoaderView> createState() => _LoaderViewState();
}

class _LoaderViewState extends State<LoaderView> {
  static const int _BackgroundSwitchDelay = 7 * StyleValues.AnimDurationLong;
  static const double _ProgressIndicatorStrokeWidth = 2;

  int _crossFadeIndex = 0;
  Timer? _crossFadeImageTimer;
  bool _allImagesPreCached = false;

  @override
  void initState() {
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

    super.initState();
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
            child: SizedBox.square(
              dimension: StyleValues.ItemSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    color: ColorValues.SpotifyMainColor,
                    backgroundColor: ColorValues.SpotifyGray_1,
                    strokeWidth: _ProgressIndicatorStrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),
                  Padding(
                    padding: const EdgeInsets.all(StyleValues.Space100),
                    child: Image.asset(AssetValues.SpotifyLogoPath, semanticLabel: "Spotify Icon"),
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
