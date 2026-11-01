import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_player_bottom.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyGray_1,
      body: Stack(
        children: [
          Center(
            child: Text("Home View", style: TextStyle(color: ColorValues.OffWhite)),
          ),


          MPlayerBottom(),
        ],
      ),
    );
  }
}
