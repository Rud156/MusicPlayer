import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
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
  late final TokenService _tokenService;

  @override
  void initState() {
    super.initState();

    _playerService = PlayerService();
    _playerController = _playerService.playerController;

    _tokenService = TokenService();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _tokenService.isInitialized.addListener(_handleTokenServiceInitialized);
      _handleTokenServiceInitialized();
    });
  }

  @override
  void dispose() {
    _playerService.deactivatePlayerController();
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);

    super.dispose();
  }

  void _handleTokenServiceInitialized() {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    _playerService.activatePlayerController();
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);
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
