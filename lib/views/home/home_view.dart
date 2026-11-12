import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_player.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyMainGray,
      body: Center(child: Stack(children: [MPlayer()])),
    );
  }
}
