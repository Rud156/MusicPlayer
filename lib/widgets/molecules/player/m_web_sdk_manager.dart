import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_web_player_sdk.dart';

class MWebSdkManager extends StatefulWidget {
  const MWebSdkManager({super.key});

  @override
  State<MWebSdkManager> createState() => _MWebSdkManagerState();
}

class _MWebSdkManagerState extends State<MWebSdkManager> {
  // Controllers
  late final PlayerController _playerController;

  // Services
  late final PlayerService _playerService;

  @override
  void initState() {
    super.initState();

    _playerService = PlayerService();
    _playerService.activatePlayerController();
    _playerController = _playerService.playerController;
  }

  @override
  void dispose() {
    _playerService.deactivatePlayerController();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _playerController.isPlayingLocally,
      builder: (BuildContext context, bool isPlayingLocally, Widget? child) {
        return isPlayingLocally ? MWebPlayerSdk() : const SizedBox.shrink();
      },
    );
  }
}
