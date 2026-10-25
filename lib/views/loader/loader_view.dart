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
  static const int _ProgressIndicatorStrokeWidth = 2;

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
    setState(() {
      _crossFadeIndex = 0;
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
      backgroundColor: Color(ColorValues.SpotifyGray_1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: Duration(milliseconds: StyleValues.AnimDurationLong),
            switchInCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            switchOutCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
            child: Image.asset(
              "$_BackgroundImagePath${_crossFadeIndex + 1}$_BackgroundImageExtension",
              key: ValueKey(_crossFadeIndex),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: "Background Image: ${_crossFadeIndex + 1}",
            ),
          ),
          Center(
            child: SizedBox.square(
              dimension: StyleValues.ItemSize.toDouble(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    color: Color(ColorValues.SpotifyMainColor),
                    backgroundColor: Color(ColorValues.SpotifyGray_1),
                    strokeWidth: _ProgressIndicatorStrokeWidth.toDouble(),
                    semanticsLabel: "Loading Infinitely",
                  ),
                  Padding(
                    padding: EdgeInsets.all(StyleValues.Space200.toDouble()),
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
