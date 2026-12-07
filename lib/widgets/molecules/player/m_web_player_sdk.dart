import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';

class MWebPlayerSdk extends StatefulWidget {
  const MWebPlayerSdk({super.key});

  @override
  State<MWebPlayerSdk> createState() => _MWebPlayerSdkState();
}

class _MWebPlayerSdkState extends State<MWebPlayerSdk> {
  // Services
  late final PlayerService _playerService;
  late final TokenService _tokenService;

  @override
  void initState() {
    super.initState();

    _playerService = PlayerService();

    _tokenService = TokenService();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      _tokenService.isInitialized.addListener(_handleTokenServiceInitialized);
      _handleTokenServiceInitialized();
    });
  }

  @override
  void dispose() async {
    await _disposeWebViewController();

    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);
    await _playerService.deactivatePlayerController();

    super.dispose();
  }

  Future<void> _disposeWebViewController() async {}

  void _handleTokenServiceInitialized() async {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    await _playerService.activatePlayerController();
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
