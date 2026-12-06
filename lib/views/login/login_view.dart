import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/login_server_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_image_swapper.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with SingleTickerProviderStateMixin {
  static const double _CardAngleMultiplier = 0.125;
  static const double _CardLerpRate = 0.1;

  // Services
  late final TokenService _tokenService;

  // Loading State
  bool _isLoading = false;
  late final AnimationController _loadingAnimController;

  // Mouse Hover Animation State
  final ValueNotifier<Offset> _currentRotation = ValueNotifier<Offset>(Offset.zero);

  @override
  void initState() {
    super.initState();

    _tokenService = TokenService();

    _loadingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: StyleValues.AnimDurationXLong),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _tokenService.isInitialized.addListener(_handleLoginRedirect);
      if (_tokenService.accessToken != null) {
        _handleLoginRedirect();
      }
    });
  }

  @override
  void dispose() {
    _currentRotation.dispose();
    _tokenService.isInitialized.removeListener(_handleLoginRedirect);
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
      onServerStartError: _handleLoginActionFailed,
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
    toastService.queueToast(
      ToastData(type: ToastType.Error, title: errorMessage)..toastDuration = 30 * ClockUtils.MillisecondsInSecond,
    );
  }

  void _handleLoginRedirect() {
    HistoryService().goNamed(context, AppRoutes.Loader);
  }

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

    final double mappedX = ui.lerpDouble(_currentRotation.value.dx, targetX, _CardLerpRate)!;
    final double mappedY = ui.lerpDouble(_currentRotation.value.dy, targetY, _CardLerpRate)!;

    _currentRotation.value = Offset(mappedX, mappedY);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MouseRegion(
        onHover: _handleMouseHoverEffect,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: AImageSwapper()),

            Center(
              child: Column(
                spacing: StyleValues.Space500,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isLoading)
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _handleSpotifyLogin,

                        child: ValueListenableBuilder<Offset>(
                          valueListenable: _currentRotation,
                          builder: (_, Offset rotation, _) {
                            return Transform(
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateX(rotation.dx.toRadians())
                                ..rotateY(rotation.dy.toRadians()),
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
                            );
                          },
                        ),
                      ),
                    ),

                  if (!_isLoading)
                    AUnderlineAnimatedText(
                      text: "Click To Login",
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        fontSize: FontValues.TextSize100,
                        color: ColorValues.OffWhite,
                      ),
                      onPressed: _handleSpotifyLogin,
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
