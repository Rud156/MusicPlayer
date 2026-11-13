import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';

class MLogoutButton extends StatefulWidget {
  const MLogoutButton({super.key});

  @override
  State<MLogoutButton> createState() => _MLogoutButtonState();
}

class _MLogoutButtonState extends State<MLogoutButton> {
  // Services
  late final RpcService _rpcService;
  late final TokenService _tokenService;

  @override
  void initState() {
    super.initState();

    _rpcService = RpcService();
    _tokenService = TokenService();
  }

  void _handleLogoutPressed() {
    _tokenService.forceClearTokenData();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AIconOnlyButton(onPressed: _handleLogoutPressed, icon: FaIcon(FontAwesomeIcons.personThroughWindow)),

        ValueListenableBuilder<int>(
          valueListenable: _rpcService.rpcCounter,
          builder: (BuildContext context, int rpcCount, Widget? child) {
            return Text(
              "$rpcCount",
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w700,
                fontSize: FontValues.TextSize100,
                color: ColorValues.SpotifyGray_1,
              ),
            );
          },
        ),
      ],
    );
  }
}
