import 'dart:async';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';

class LoaderView extends StatefulWidget {
  const LoaderView({super.key});

  @override
  State<LoaderView> createState() => _LoaderViewState();
}

class _LoaderViewState extends State<LoaderView> {
  static const String _BackgroundImagePath = "assets/images/background_images/Background_";
  static const String _BackgroundImageExtension = ".jpg";
  static const int _MaxBackgroundImages = 5;
  static const int _BackgroundSwitchDelay = 7 * StyleValues.AnimDurationLong;
  static const double _ProgressIndicatorStrokeWidth = 2;

  int _crossFadeIndex = 0;
  Timer? _crossFadeImageTimer;

  @override
  void initState() {
    _crossFadeImageTimer = Timer.periodic(const Duration(milliseconds: _BackgroundSwitchDelay), (
      _,
    ) {
      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= _MaxBackgroundImages;
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _crossFadeImageTimer?.cancel();
    _crossFadeImageTimer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(ColorValues.SpotifyGray_1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: StyleValues.AnimDurationLong),
            switchInCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            switchOutCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            child: Image.asset(
              "$_BackgroundImagePath${_crossFadeIndex + 1}$_BackgroundImageExtension",
              key: ValueKey(_crossFadeIndex),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              semanticLabel:
                  "Background Image: $_BackgroundImagePath${_crossFadeIndex + 1}$_BackgroundImageExtension",
            ),
          ),
          Center(
            child: SizedBox.square(
              dimension: StyleValues.ItemSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    color: const Color(ColorValues.SpotifyMainColor),
                    backgroundColor: const Color(ColorValues.SpotifyGray_1),
                    strokeWidth: _ProgressIndicatorStrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),
                  Padding(
                    padding: const EdgeInsets.all(StyleValues.Space200),
                    child: Image.asset(
                      "assets/images/SpotifyIcon.png",
                      semanticLabel: "Spotify Icon",
                    ),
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
