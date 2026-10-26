import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';

class IconButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final Color iconColor;
  final Color labelColor;

  const IconButton({
    super.key,
    required this.iconPath,
    required this.label,
    this.iconColor = Colors.black,
    this.labelColor = ColorValues.SpotifyMainColor,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: Implement this...
    throw UnimplementedError();
  }
}
