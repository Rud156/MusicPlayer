import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class AImageSwapper extends StatefulWidget {
  final double imageWidth;
  final double imageHeight;

  const AImageSwapper({super.key, this.imageWidth = double.infinity, this.imageHeight = double.infinity});

  @override
  State<AImageSwapper> createState() => _AImageSwapperState();
}

class _AImageSwapperState extends State<AImageSwapper> {
  // Constants
  static const Duration _BackgroundSwitchDelay = Duration(milliseconds: 7 * StyleValues.AnimDurationLong);

  // Crossfade Images
  int _crossFadeIndex = 0;
  late final Timer _crossFadeImageTimer;

  @override
  void initState() {
    super.initState();

    _crossFadeImageTimer = Timer.periodic(_BackgroundSwitchDelay, (_) {
      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= AssetValues.BackgroundImagePaths.length;
      });
    });
  }

  @override
  void dispose() {
    _crossFadeImageTimer.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: StyleValues.BlurAmountDefault, sigmaY: StyleValues.BlurAmountDefault),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: ClockUtils.MillisecondsInSecond),
        switchInCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
        switchOutCurve: const Interval(0.5, 1.0, curve: Curves.easeIn),
        child: Image.asset(
          AssetValues.BackgroundImagePaths[_crossFadeIndex],
          key: ValueKey(_crossFadeIndex),
          width: widget.imageWidth,
          height: widget.imageHeight,
          cacheWidth: StyleValues.SpotifyImageSizeDefault.toInt(),
          cacheHeight: StyleValues.SpotifyImageSizeDefault.toInt(),
          fit: BoxFit.cover,
          semanticLabel: "Background Image: ${AssetValues.BackgroundImagePaths[_crossFadeIndex]}",
        ),
      ),
    );
  }
}
