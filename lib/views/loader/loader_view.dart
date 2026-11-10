import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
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

  // Services
  late final PlayerService _playerService;

  @override
  void initState() {
    _playerService = PlayerService();
    _playerService.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);

    _crossFadeImageTimer = Timer.periodic(const Duration(milliseconds: _BackgroundSwitchDelay), (_) {
      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= AssetValues.BackgroundImagePaths.length;
      });
    });

    _handleInitialDataLoading();
    super.initState();
  }

  @override
  void dispose() {
    _crossFadeImageTimer.cancel();
    _playerService.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    super.dispose();
  }

  void _handleInitialDataLoading() {
    final TokenService tokenService = TokenService();
    if (tokenService.accessToken == null) {
      context.go("/login");
      return;
    }

    _playerService.startOnDemandPlayerStateRefresh();
  }

  void _handleTrackUriUpdated() => context.go("/home");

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
