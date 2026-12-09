import "dart:async";
import "dart:convert";
import "dart:io";

import "package:flutter/foundation.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";
import "package:idk_some_flutter_app/constants/asset_values.dart";
import "package:idk_some_flutter_app/constants/style_values.dart";
import "package:idk_some_flutter_app/controllers/player_controller.dart";
import "package:idk_some_flutter_app/data/common/env_def.dart";
import "package:idk_some_flutter_app/data/common/spotify_item_types_def.dart";
import "package:idk_some_flutter_app/data/player/device_def.dart";
import "package:idk_some_flutter_app/services/player_service.dart";
import "package:idk_some_flutter_app/services/toast_service.dart";
import "package:idk_some_flutter_app/services/token_service.dart";
import "package:idk_some_flutter_app/utils/clock_utils.dart";

class SoloistService {
  // Singleton
  static SoloistService? _instance;

  // Private Constructor
  SoloistService._();

  // Factory Constructor
  factory SoloistService() {
    _instance ??= SoloistService._();
    return _instance!;
  }

  // Constants
  static const int _SoloistPort = 4000;
  static const int _SoloistExitCodeExpired = 10;
  static const String _AuthEvent = "auth_state";
  static const String _ErrorEvent = "error";

  // Services
  late final ToastService _toastService;
  late final TokenService _tokenService;

  // Controller
  late final PlayerController _playerController;

  // Soloist Controllers
  late final Process _process;
  late final WebSocket _socket;

  // Data
  ValueNotifier<bool> isInitialized = ValueNotifier(false);

  void initialize({required ToastService toastService, required TokenService tokenService}) {
    _toastService = toastService;
    _tokenService = tokenService;

    _tokenService.isInitialized.addListener(_handleTokenInitialized);
    _handleTokenInitialized();
  }

  Future<void> deinitialize() async {
    _tokenService.isInitialized.removeListener(_handleTokenInitialized);
    isInitialized.dispose();

    _deactivateSoloist();
    await _socket.close();

    // Let the soloist process terminate gracefully before killing it...
    await Future.delayed(const Duration(milliseconds: StyleValues.AnimDurationXShort));
    _process.kill();
  }

  void _handleDataReceived(dynamic data) async {
    final Map<String, dynamic> jsonData = await compute(jsonDecode, data as String) as Map<String, dynamic>;

    switch (jsonData["type"]) {
      case _AuthEvent:
        {
          final bool loggedIn = jsonData["logged_in"] as bool;
          isInitialized.value = loggedIn;
        }
        break;
      case _ErrorEvent:
        debugPrint("Error event received: ${jsonData["error"]}");
        break;
    }
  }

  void getState() => _send("get_state");

  void _deactivateSoloist() => _send("deactivate");

  void startResumePlayback({String? uri}) => _send("play", {"uri": ?uri});
  void pausePlayback() => _send("pause");
  void seekToPosition(int positionMs) => _send("seek", {"position_ms": positionMs});

  void skipToNext() => _send("next");
  void skipToPrevious() => _send("prev");

  void setVolume(int volume) => _send("set_volume", {"volume": volume});

  void _send(String command, [Map<String, dynamic> fields = const {}]) {
    _socket.add(jsonEncode({"type": "command", "command": command, ...fields}));
  }

  void _handleTokenInitialized() async {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    _playerController = PlayerService().playerController;

    _playerController.initialDataLoaded.addListener(_handlePlayerControllerLoaded);
    _handlePlayerControllerLoaded();
  }

  void _handlePlayerControllerLoaded() async {
    if (!_playerController.initialDataLoaded.value) {
      return;
    }

    _playerController.initialDataLoaded.removeListener(_handlePlayerControllerLoaded);
    await _setupSoloist();

    _playerController.fetchAvailableDevices();
    _playerController.playerStateModel.availableDevicesUpdated.addListener(_handleAvailableDevicesUpdated);
    _handleAvailableDevicesUpdated();
  }

  void _handleAvailableDevicesUpdated() {
    bool deviceFound = false;
    final List<DeviceDef> availableDevices = _playerController.playerStateModel.availableDevices;

    for (final DeviceDef device in availableDevices) {
      // Since we don't get the Device Id from the Soloist directly, we match by device name...
      if (device.name == SpotifyItemTypesDef.AppName) {
        final String deviceId = device.id;
        _playerController.playerStateModel.updateLocalPlaybackDeviceId(deviceId);

        if (isInitialized.value) {
          // So basically we check if we have some playback state. If there is no state then we automatically transfer the device to the current device...
          if (_playerController.playerStateModel.playerStateDef == null) {
            _playerController.transferPlayback(deviceId);
          }
        }

        deviceFound = true;
        break;
      }
    }

    if (deviceFound) {
      isInitialized.value = true;
      _playerController.playerStateModel.availableDevicesUpdated.removeListener(_handleAvailableDevicesUpdated);
    }
  }

  Future<void> _setupSoloist() async {
    final String soloistPath = Platform.isWindows ? AssetValues.SoloistWindowsPath : AssetValues.SoloistLinuxPath;
    final String soloistKey = dotenv.get(EnvDef.spotifySoloistKey);

    _process = await Process.start(soloistPath, [
      "--device-name",
      SpotifyItemTypesDef.AppName,
      "--api-key",
      soloistKey,
      "--ws",
      "${InternetAddress.loopbackIPv4.address}:$_SoloistPort",
    ]);

    _process.stdout.transform(utf8.decoder).listen((String log) => debugPrint('[soloist] $log'));
    _process.stderr.transform(utf8.decoder).listen((String log) => debugPrint('[soloist:err] $log'));
    _process.exitCode.then((int code) {
      if (code == _SoloistExitCodeExpired) {
        _toastService.queueToast(
          ToastData(type: ToastType.Error, title: "SOLOIST EXPIRED...")
            ..toastDuration = 30 * ClockUtils.MillisecondsInSecond,
        );
      }
    });

    final Uri endpoint = Uri.parse("ws://${InternetAddress.loopbackIPv4.address}:$_SoloistPort");
    _socket = await WebSocket.connect(endpoint.toString());
    _socket.listen(_handleDataReceived);
  }
}
