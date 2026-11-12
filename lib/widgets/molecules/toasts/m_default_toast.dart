import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:toastification/toastification.dart';

sealed class MDefaultToast {
  static const double ToastWidth = StyleValues.SizeColumn3;
  static const double ToastHeight = StyleValues.ListItemHeightSmall;

  static const double ToastBackgroundImageScale = 5;
  static const double ToastIconAlpha = 0.75;

  static const double IconBorderRadius = 50.0;
  static const double IconGlowAlpha = 0.3;

  static const int MaxTitleLength = 30;

  static Widget build(
    BuildContext context,
    ToastificationItem holder,
    ToastType toastType,
    String toastTitle,
    void Function()? onToastTapped,
    void Function()? onClosePressed,
  ) {
    final String backgroundImage = switch (toastType) {
      ToastType.Success => AssetValues.ToastSuccessImage,
      ToastType.Error => AssetValues.ToastErrorImage,
      ToastType.Warning => AssetValues.ToastWarningImage,
    };

    final IconData toastIcon = switch (toastType) {
      ToastType.Success => Icons.check_circle_rounded,
      ToastType.Error => Icons.error,
      ToastType.Warning => Icons.warning,
    };

    final Color toastColor = switch (toastType) {
      ToastType.Success => ColorValues.SuccessColor,
      ToastType.Error => ColorValues.ErrorColor,
      ToastType.Warning => ColorValues.WarningColor,
    };

    final int totalTime = holder.originalDuration!.inMilliseconds;
    final int elapsedTime = holder.elapsedDuration!.inMilliseconds;
    final int remainingMilliseconds = totalTime - elapsedTime;
    final double ratio = remainingMilliseconds / totalTime;

    return GestureDetector(
      onTap: () => onToastTapped?.call(),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: StyleValues.Space200, horizontal: StyleValues.Space300),
        width: StyleValues.SizeColumn4,
        height: StyleValues.ButtonHeightDefault,
        decoration: BoxDecoration(
          color: ColorValues.SpotifyMainGray,
          borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                backgroundImage,
                fit: BoxFit.none,
                scale: ToastBackgroundImageScale,
                color: toastColor,
              ),
            ),

            Align(
              alignment: Alignment.bottomLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: ratio, end: 0),
                duration: Duration(milliseconds: remainingMilliseconds),
                builder: (BuildContext context, double progress, Widget? child) => LinearProgressIndicator(
                  value: progress,
                  backgroundColor: ColorValues.SpotifyMainGray,
                  color: toastColor,
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: StyleValues.Space400),
              child: Row(
                spacing: StyleValues.Space100,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(IconBorderRadius)),
                      boxShadow: [
                        BoxShadow(
                          color: toastColor.withValues(alpha: IconGlowAlpha),
                          spreadRadius: StyleValues.Space50,
                          blurStyle: BlurStyle.solid,
                          blurRadius: StyleValues.Space200,
                        ),
                      ],
                    ),
                    child: Icon(toastIcon, color: toastColor),
                  ),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: StyleValues.Space400),
                      child: Text(
                        toastTitle.truncate(MaxTitleLength),
                        style: GoogleFonts.fredoka(
                          color: ColorValues.Grey,
                          fontWeight: FontWeight.w500,
                          fontSize: FontValues.TextSize25,
                        ),
                      ),
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: StyleValues.Space200),
                      child: IconButton(
                        iconSize: StyleValues.IconSizeTiny,
                        onPressed: () {
                          onClosePressed?.call();
                          toastification.dismissById(holder.id);
                        },
                        icon: FaIcon(
                          size: StyleValues.IconSizeTiny,
                          FontAwesomeIcons.circleXmark,
                          color: ColorValues.OffWhite.withValues(alpha: ToastIconAlpha),
                        ),
                        hoverColor: toastColor.withValues(alpha: ToastIconAlpha),
                      ),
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
