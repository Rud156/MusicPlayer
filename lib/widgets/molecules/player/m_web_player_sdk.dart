import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:webview_all/webview_all.dart';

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
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);
    await _playerService.deactivatePlayerController();

    super.dispose();
  }

  void _handleTokenServiceInitialized() async {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    await _playerService.activatePlayerController();
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      bottom: 0,
      width: 1,
      height: 1,
      child: IgnorePointer(
        child: ValueListenableBuilder<WebViewController?>(
          valueListenable: _playerService.playerController.mountableWebViewController,
          builder: (_, WebViewController? controller, _) {
            if (controller == null) {
              return const SizedBox.shrink();
            }

            return WebViewWidget(controller: controller);
          },
        ),
      ),
    );
  }
}
