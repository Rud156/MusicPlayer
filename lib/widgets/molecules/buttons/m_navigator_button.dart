import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';

class MNavigatorButton extends StatefulWidget {
  const MNavigatorButton({super.key});

  @override
  State<MNavigatorButton> createState() => _MNavigatorButtonState();
}

class _MNavigatorButtonState extends State<MNavigatorButton> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: StyleValues.Space200,
      children: [
        // Home Buttons
        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.house)),

        // Search Button
        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.magnifyingGlass)),

        // Library Button
        AIconOnlyButton(icon: FaIcon(FontAwesomeIcons.book)),
      ],
    );
  }
}
