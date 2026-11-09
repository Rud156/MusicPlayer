import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class LoaderView extends StatefulWidget {
  const LoaderView({super.key});

  @override
  State<LoaderView> createState() => _LoaderViewState();
}

class _LoaderViewState extends State<LoaderView> {
  static const int _BackgroundSwitchDelay = 7 * ClockUtils.MillisecondsInSecond;

  // Crossfade Images
  int _crossFadeIndex = 0;
  late final Timer _crossFadeImageTimer;

  @override
  void initState() {
    _crossFadeImageTimer = Timer.periodic(const Duration(milliseconds: _BackgroundSwitchDelay), (_) {
      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= AssetValues.BackgroundImagePaths.length;
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _crossFadeImageTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyMainGray,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: StyleValues.BlurAmountDefault,
              sigmaY: StyleValues.BlurAmountDefault,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: ClockUtils.MillisecondsInSecond),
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
          ),

          const Center(
            child: SizedBox.square(
              dimension: StyleValues.ItemSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    color: ColorValues.SpotifyMainColor,
                    backgroundColor: ColorValues.SpotifyMainGray,
                    strokeWidth: StyleValues.StrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),

                  Padding(
                    padding: EdgeInsets.all(StyleValues.Space100),
                    child: Image(image: AssetImage(AssetValues.SpotifyLogoPath), semanticLabel: "Spotify Icon"),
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
