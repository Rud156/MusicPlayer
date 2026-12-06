import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_image_swapper.dart';

class LoaderView extends StatefulWidget {
  const LoaderView({super.key});

  @override
  State<LoaderView> createState() => _LoaderViewState();
}

class _LoaderViewState extends State<LoaderView> {
  // Controllers
  late final PlayerController _playerController;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.initialDataLoaded.addListener(_handleInitialDataLoaded);
      _playerController.isWebPlayerSdkReady.addListener(_handleInitialDataLoaded);

      final TokenService tokenService = TokenService();
      if (tokenService.accessToken == null) {
        HistoryService().goNamed(context, AppRoutes.Login);
        return;
      }

      _handleInitialDataLoaded();
    });
  }

  @override
  void dispose() {
    _playerController.initialDataLoaded.removeListener(_handleInitialDataLoaded);
    _playerController.isWebPlayerSdkReady.removeListener(_handleInitialDataLoaded);

    super.dispose();
  }

  void _handleInitialDataLoaded() {
    if (_playerController.initialDataLoaded.value && _playerController.isWebPlayerSdkReady.value) {
      // So basically we check if we have some playback state. If there is no state then we automatically transfer the device to the current device...
      if (_playerController.playerStateModel.playerStateDef == null) {
        _playerController.transferPlayback(_playerController.playerStateModel.localPlaybackDeviceId);
      }

      HistoryService().goNamed(context, AppRoutes.Home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AImageSwapper(),

          const Center(
            child: SizedBox.square(
              dimension: StyleValues.ItemSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    color: ColorValues.SpotifyMainColor,
                    backgroundColor: ColorValues.SpotifyMainGray,
                    strokeWidth: StyleValues.LoaderStrokeWidth,
                    semanticsLabel: "Loading Infinitely",
                  ),

                  Padding(
                    padding: EdgeInsets.all(StyleValues.Space100),
                    child: Image(image: AssetImage(AssetValues.SpotifyLogoPath), semanticLabel: "Spotify Icon"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
