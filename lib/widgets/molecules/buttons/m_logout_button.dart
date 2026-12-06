import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';

class MLogoutButton extends StatefulWidget {
  const MLogoutButton({super.key});

  @override
  State<MLogoutButton> createState() => _MLogoutButtonState();
}

class _MLogoutButtonState extends State<MLogoutButton> {
  // Services
  late final TokenService _tokenService;

  @override
  void initState() {
    super.initState();

    _tokenService = TokenService();
  }

  void _handleLogoutPressed() {
    _tokenService.forceClearTokenData();
  }

  @override
  Widget build(BuildContext context) {
    return AIconOnlyButton(onPressed: _handleLogoutPressed, icon: FaIcon(FontAwesomeIcons.personThroughWindow));
  }
}
