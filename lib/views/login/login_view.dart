import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/login_server_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/m_icon_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  static const int _BackgroundSwitchDelay = 7 * StyleValues.AnimDurationLong;

  // Crossfade Images
  int _crossFadeIndex = 0;
  Timer? _crossFadeImageTimer;
  bool _allImagesPreCached = false;

  // Loading State
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    TokenService().addListener(_handleLoginRedirect);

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
    TokenService().removeListener(_handleLoginRedirect);

    _crossFadeImageTimer!.cancel();
    _crossFadeImageTimer = null;

    super.dispose();
  }

  void _handleSpotifyLogin() {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Fetch the required services...
    TokenService tokenService = TokenService();
    LoginServerService loginServerService = LoginServerService();

    // Setup the required login data
    loginServerService.startServer(onSeverStartError: _handleServerStartError);
    tokenService.executeSpotifyAccessCodeLaunch();
  }

  void _handleServerStartError() {
    // TODO: Add a Toast Notification to tell the user that it failed...
    // Also update the screen to make it look nicer...
    setState(() {
      _isLoading = false;
    });
  }

  void _handleLoginRedirect() => context.go("/home");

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
              spacing: StyleValues.Space400,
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
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.Space100)),
                  ),
                  child: const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.Space100)),
                    child: Image(image: AssetImage(AssetValues.SpotifyHeroImagePath), width: StyleValues.Size900),
                  ),
                ),

                SizedBox.fromSize(
                  size: const Size(StyleValues.Size900, StyleValues.ButtonHeightDefault),
                  child: MIconButton(
                    label: "Login To Spotify",
                    onPressed: _handleSpotifyLogin,
                    isLoading: _isLoading,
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
