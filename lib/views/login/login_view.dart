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
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/a_icon_button.dart';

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
    // if (_isLoading) {
    //   return;
    // }

    setState(() {
      _isLoading = !_isLoading;
    });

    // Fetch the required services...
    TokenService tokenService = TokenService();
    LoginServerService loginServerService = LoginServerService();

    // Setup the required login data
    // loginServerService.startServer(onSeverStartError: _handleLoginActionFailed);
    // tokenService.executeSpotifyAccessCodeLaunch(onUrlLaunchFailed: _handleLoginActionFailed);

    ToastService toastService = ToastService();
    toastService.queueToast(ToastData(type: ToastType.Error, title: "This is some test..."));
  }

  void _handleLoginActionFailed(String errorMessage) {
    setState(() {
      _isLoading = false;
    });

    ToastService toastService = ToastService();
    toastService.queueToast(ToastData(type: ToastType.Error, title: errorMessage));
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
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                  ),
                  child: const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                    child: Image(image: AssetImage(AssetValues.SpotifyHeroImagePath), width: StyleValues.Size900),
                  ),
                ),

                SizedBox.fromSize(
                  size: const Size(StyleValues.Size900, StyleValues.ButtonHeightDefault),

                  child: AIconButton(
                    // Label
                    label: "Login To Spotify",
                    labelStyle: GoogleFonts.cherryBombOne(
                      color: ColorValues.SpotifyMainColor,
                      fontSize: FontValues.TextSize50,
                    ),
                    // Icon Data
                    iconPath: AssetValues.SpotifyLogoPath,
                    iconLabelColor: ColorValues.SpotifyMainColor,
                    isLoading: _isLoading,
                    // Button Data
                    hasCustomHoverEffect: true,
                    onPressed: _handleSpotifyLogin,
                    buttonStyle: ElevatedButton.styleFrom(
                      backgroundColor: ColorValues.SpotifyGray_1,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                      ),

                      backgroundBuilder: (BuildContext context, Set<WidgetState> states, Widget? child) {
                        final active = states.contains(WidgetState.hovered) || states.contains(WidgetState.focused);
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: active ? 1 : 0),
                          duration: const Duration(milliseconds: StyleValues.AnimDurationMedium),
                          curve: Curves.bounceOut,
                          child: child,
                          builder: (BuildContext context, double progress, Widget? bChild) {
                            return Stack(
                              children: [
                                SizedBox.expand(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: progress.clamp(0, 1),
                                      heightFactor: 1,
                                      child: ColoredBox(color: ColorValues.SpotifyMainColor),
                                    ),
                                  ),
                                ),
                                DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: Color.lerp(
                                      ColorValues.SpotifyMainColor,
                                      ColorValues.SpotifyGray_1,
                                      progress,
                                    ),
                                  ),
                                  child: bChild!,
                                ),
                              ],
                            );
                          },
                        );
                      },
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
