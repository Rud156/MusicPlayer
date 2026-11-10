import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_player.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyMainGray,
      body: Stack(children: [MPlayer()]),
    );
  }
}
