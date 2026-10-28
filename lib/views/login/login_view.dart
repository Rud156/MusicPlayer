import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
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

  // Loading State
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    TokenService().addListener(_handleLoginRedirect);

    _crossFadeImageTimer = Timer.periodic(const Duration(milliseconds: _BackgroundSwitchDelay), (_) {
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
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: StyleValues.BlurAmountDefault,
              sigmaY: StyleValues.BlurAmountDefault,
            ),
            child: AnimatedSwitcher(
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
                    hoverBackgroundColor: Colors.black,
                    hoverForegroundColor: ColorValues.SpotifyMainColor,
                    // Label
                    label: "Login To Spotify",
                    labelStyle: GoogleFonts.cherryBombOne(
                      color: Colors.black,
                      fontSize: FontValues.TextSize50,
                      fontWeight: FontWeight.w500,
                    ),
                    // Icon Data
                    iconPath: AssetValues.SpotifyLogoPath,
                    iconColor: Colors.white,
                    isLoading: _isLoading,
                    // Button Data
                    onPressed: _handleSpotifyLogin,
                    buttonStyle: ElevatedButton.styleFrom(
                      backgroundColor: ColorValues.SpotifyMainColor,
                      overlayColor: Colors.transparent,
                      elevation: 0,
                      side: const BorderSide(color: ColorValues.SpotifyMainColor, width: StyleValues.StokeWidth),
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
