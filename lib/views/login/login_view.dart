import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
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
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with SingleTickerProviderStateMixin {
  static const Duration _BackgroundSwitchDelay = Duration(milliseconds: 7 * StyleValues.AnimDurationLong);
  static const double _CardAngleMultiplier = 0.125;
  static const double _CardLerpRate = 0.1;

  // Crossfade Images
  int _crossFadeIndex = 0;
  late final Timer _crossFadeImageTimer;

  // Loading State
  bool _isLoading = false;
  late final AnimationController _loadingAnimController;

  // Mouse Hover Animation State
  double _currentRotateX = 0;
  double _currentRotateY = 0;

  @override
  void initState() {
    TokenService().addListener(_handleLoginRedirect);

    _crossFadeImageTimer = Timer.periodic(_BackgroundSwitchDelay, (_) {
      setState(() {
        _crossFadeIndex += 1;
        _crossFadeIndex %= AssetValues.BackgroundImagePaths.length;
      });
    });
    _loadingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: StyleValues.AnimDurationXLong),
    );

    super.initState();
  }

  @override
  void dispose() {
    TokenService().removeListener(_handleLoginRedirect);
    _crossFadeImageTimer.cancel();
    _loadingAnimController.dispose();

    super.dispose();
  }

  void _handleSpotifyLogin() async {
    setState(() {
      _isLoading = true;
      _loadingAnimController.repeat();
    });

    // Fetch the required services...
    TokenService tokenService = TokenService();
    LoginServerService loginServerService = LoginServerService();

    // Setup the required login data
    final bool serverStarted = await loginServerService.startServer(
      killExisting: true,
      onSeverStartError: _handleLoginActionFailed,
    );
    if (serverStarted) {
      tokenService.executeSpotifyAccessCodeLaunch(onUrlLaunchFailed: _handleLoginActionFailed);
    }
  }

  void _handleLoginActionFailed(String errorMessage) {
    setState(() {
      _isLoading = false;
      _loadingAnimController.stop();
    });

    ToastService toastService = ToastService();
    toastService.queueToast(ToastData(type: ToastType.Error, title: errorMessage));
  }

  void _handleLoginRedirect() => context.go("/home");

  void _handleMouseHoverEffect(PointerHoverEvent event) {
    // Horizontal Angle: Basically the value with some sort of multiplier
    // Vertical Angle: Basically the value with some sort of multiplier

    final double mouseX = event.localPosition.dx;
    final double mouseY = event.localPosition.dy;

    // Find the center of the screen
    final double centerX = MediaQuery.of(context).size.width / 2;
    final double centerY = MediaQuery.of(context).size.height / 2;

    // Calculate the direction vector
    final double relativeMouseX = mouseX - centerX;
    final double relativeMouseY = mouseY - centerY;

    // Calculate the rotation angles based on the mouse position...
    final double targetX = relativeMouseY * _CardAngleMultiplier;
    final double targetY = -relativeMouseX * _CardAngleMultiplier;

    final double mappedX = ui.lerpDouble(_currentRotateX, targetX, _CardLerpRate)!;
    final double mappedY = ui.lerpDouble(_currentRotateY, targetY, _CardLerpRate)!;

    setState(() {
      _currentRotateX = mappedX;
      _currentRotateY = mappedY;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyGray_2,
      body: MouseRegion(
        onHover: _handleMouseHoverEffect,
        child: Stack(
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

            Image.asset(
              AssetValues.UITexturePaper,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              color: Colors.white.withValues(alpha: 0.25),
            ),

            Center(
              child: Column(
                spacing: StyleValues.Space500,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isLoading)
                    GestureDetector(
                      onTap: _handleSpotifyLogin,
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(_currentRotateX.toRadians())
                          ..rotateY(_currentRotateY.toRadians()),
                        alignment: FractionalOffset.center,
                        child: Container(
                          width: StyleValues.Size500,
                          height: StyleValues.Size500,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              const BoxShadow(
                                color: ColorValues.SpotifyGray_1,
                                blurRadius: StyleValues.BlurAmountDefault,
                                spreadRadius: StyleValues.BlurAmountDefault,
                              ),
                            ],
                          ),
                          child: const Image(image: AssetImage(AssetValues.SpotifyLogoPath)),
                        ),
                      ),
                    ),

                  if (_isLoading)
                    RotationTransition(
                      turns: _loadingAnimController,
                      child: Container(
                        width: StyleValues.Size500,
                        height: StyleValues.Size500,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            const BoxShadow(
                              color: ColorValues.SpotifyGray_1,
                              blurRadius: StyleValues.BlurAmountDefault,
                              spreadRadius: StyleValues.BlurAmountDefault,
                            ),
                          ],
                        ),
                        child: const Image(image: AssetImage(AssetValues.SpotifyLogoPath)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
