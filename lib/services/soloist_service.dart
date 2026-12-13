import "dart:async";
import "dart:convert";
import "dart:io";

import "package:idk_some_flutter_app/data/player/device_def.dart";
import 'package:path/path.dart' as path;

import "package:flutter/foundation.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";
import "package:idk_some_flutter_app/constants/asset_values.dart";
import "package:idk_some_flutter_app/constants/style_values.dart";
import "package:idk_some_flutter_app/controllers/player_controller.dart";
import "package:idk_some_flutter_app/data/common/env_def.dart";
import "package:idk_some_flutter_app/data/common/spotify_item_types_def.dart";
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
  static const int _SoloistConnectRetries = 3;
  static const Duration _SoloistConnectRetryDelay = Duration(milliseconds: StyleValues.AnimDurationShort);
  static const String _AuthEvent = "auth_state";
  static const String _ErrorEvent = "error";

  // Playback Events
  static const String _TrackChanged = "track_changed";
  static const String _PlaybackChanged = "playback_changed";
  static const String _VolumeChanged = "volume_changed";
  static const String _DeviceChanged = "device_changed";

  // Services
  late final ToastService _toastService;
  late final TokenService _tokenService;

  // Controller
  PlayerController? _playerController;

  // Soloist Controllers
  Process? _process;
  WebSocket? _socket;

  // Data
  ValueNotifier<bool> isInitialized = ValueNotifier(false);
  int _soloistConnectionAttempts = 0;

  // Additional Events...
  ValueNotifier<bool> trackChanged = ValueNotifier(false);
  ValueNotifier<bool> playbackChanged = ValueNotifier(false);
  ValueNotifier<int> soloistVolumeChanged = ValueNotifier(0);
  ValueNotifier<bool> soloistDeviceChanged = ValueNotifier(false);

  void initialize({required ToastService toastService, required TokenService tokenService}) {
    _toastService = toastService;
    _tokenService = tokenService;

    _tokenService.isInitialized.addListener(_handleTokenInitialized);
    _setupSoloistService();
  }

  Future<void> deinitialize() async {
    _tokenService.isInitialized.removeListener(_handleTokenInitialized);
    await _disposeSoloistService();

    isInitialized.dispose();

    trackChanged.dispose();
    playbackChanged.dispose();
    soloistVolumeChanged.dispose();
    soloistDeviceChanged.dispose();
  }

  void _setupSoloistService() {
    _handleTokenInitialized();
  }

  Future<void> _disposeSoloistService() async {
    // Need to do this first since we can't wait for Async gap
    isInitialized.value = false;

    deactivateSoloist();
    await _socket!.close();

    // Let the soloist process terminate gracefully before killing it...
    await Future.delayed(const Duration(milliseconds: StyleValues.AnimDurationXShort));
    _process!.kill();

    _playerController = null;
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

      case _TrackChanged:
        {
          debugPrint("Track changed: ${jsonData["item"]}");
          trackChanged.value = !trackChanged.value;
        }
        break;

      case _PlaybackChanged:
        {
          debugPrint("Playback changed: ${jsonData["status"]}");
          final String status = jsonData["status"] as String;
          playbackChanged.value = status == "playing";
        }
        break;

      case _VolumeChanged:
        {
          debugPrint("Volume changed: ${jsonData["volume"]}");
          soloistVolumeChanged.value = jsonData["volume"] as int;
        }
        break;

      case _DeviceChanged:
        {
          debugPrint("Device changed: ${jsonData["is_active"]}");
          soloistDeviceChanged.value = jsonData["is_active"] as bool;
        }
        break;

      case _ErrorEvent:
        debugPrint("Error event received: ${jsonData["message"]}");
        break;
    }
  }

  void getState() => _send("get_state");

  void activateSoloist() => _send("activate");
  void deactivateSoloist() => _send("deactivate");

  void startResumePlayback({String? uri}) => _send("play", {"uri": ?uri});
  void pausePlayback() => _send("pause");
  void seekToPosition(int positionMs) => _send("seek", {"position_ms": positionMs});

  void skipToNext() => _send("skip_next");
  void skipToPrevious() => _send("skip_prev");

  void setVolume(int volume) => _send("set_volume", {"volume": volume});

  void _send(String command, [Map<String, dynamic> fields = const {}]) {
    _socket!.add(jsonEncode({"type": "command", "command": command, ...fields}));
  }

  void _handleTokenInitialized() async {
    if (!_tokenService.isInitialized.value) {
      if (isInitialized.value) {
        await _disposeSoloistService();
      }

      return;
    }

    if (isInitialized.value) {
      return;
    }

    _playerController = PlayerService().playerController;

    _playerController!.initialDataLoaded.addListener(_handlePlayerControllerLoaded);
    _handlePlayerControllerLoaded();
  }

  void _handlePlayerControllerLoaded() async {
    if (!_playerController!.initialDataLoaded.value) {
      return;
    }

    _playerController!.initialDataLoaded.removeListener(_handlePlayerControllerLoaded);
    await _setupSoloist();

    if (_playerController!.playerStateModel.playerStateDef == null) {
      await Future.delayed(const Duration(milliseconds: StyleValues.AnimDurationXLong));
      _playerController!.transferPlayback(SpotifyItemTypesDef.AppName, DeviceType.Speaker);
    }
  }

  Future<void> _setupSoloist() async {
    final String exeDir = File(Platform.resolvedExecutable).parent.path;
    final String soloistOsPath = Platform.isWindows ? AssetValues.SoloistWindowsPath : AssetValues.SoloistLinuxPath;
    final String soloistPath = path.joinAll([exeDir, "data", "flutter_assets", ...path.posix.split(soloistOsPath)]);
    final String soloistKey = dotenv.get(EnvDef.spotifySoloistKey);

    if (Platform.isWindows) {
      await _stopExistingSoloistWindows(soloistPath);
    } else {
      await _stopExistingSoloistLinux(soloistPath);
    }

    _process = await Process.start(soloistPath, [
      "--device-name",
      SpotifyItemTypesDef.AppName,
      "--api-key",
      soloistKey,
      "--ws",
      "${InternetAddress.loopbackIPv4.address}:$_SoloistPort",
    ]);

    _process!.stdout.transform(utf8.decoder).listen((String log) => debugPrint('[soloist] $log'));
    _process!.stderr.transform(utf8.decoder).listen((String log) => debugPrint('[soloist:err] $log'));
    _process!.exitCode.then((int code) {
      if (code == _SoloistExitCodeExpired) {
        _toastService.queueToast(
          ToastData(type: ToastType.Error, title: "SOLOIST EXPIRED...")
            ..toastDuration = 30 * ClockUtils.MillisecondsInSecond,
        );
      }
    });

    final Uri endpoint = Uri.parse("ws://${InternetAddress.loopbackIPv4.address}:$_SoloistPort");
    _socket = await _connectToSoloist(endpoint);
    _socket!.listen(_handleDataReceived);
  }

  Future<WebSocket> _connectToSoloist(Uri endpoint) async {
    _soloistConnectionAttempts = 0;

    while (true) {
      try {
        return await WebSocket.connect(endpoint.toString());
      } on SocketException {
        _soloistConnectionAttempts += 1;
        if (_soloistConnectionAttempts >= _SoloistConnectRetries) {
          break;
        }

        await Future.delayed(_SoloistConnectRetryDelay);
      }
    }

    throw StateError("Could not connect to Soloist after $_SoloistConnectRetries attempts.");
  }

  Future<void> _stopExistingSoloistWindows(String soloistPath) async {
    final String executablePath = await File(soloistPath).resolveSymbolicLinks();

    const String script = r'''
$ErrorActionPreference = 'Stop'

Get-Process | Where-Object { $_.ProcessName -ieq 'soloist' } | ForEach-Object {
  $process = $_
  $path = $process.Path

  if (-not $path) {
    throw "Cannot determine executable path for process $($process.Id)."
  }

  if ($path -ieq $env:SOLOIST_EXPECTED_PATH) {
    Stop-Process -InputObject $process -Force
    if (-not $process.WaitForExit(5000)) {
      throw "Soloist process $($process.Id) did not exit."
    }
  }
}
''';

    final ProcessResult result = await Process.run(
      "powershell.exe",
      ["-NoProfile", "-NonInteractive", "-Command", script],
      environment: {"SOLOIST_EXPECTED_PATH": executablePath},
    );

    if (result.exitCode != 0) {
      throw ProcessException("powershell.exe", [], result.stderr.toString(), result.exitCode);
    }
  }

  Future<void> _stopExistingSoloistLinux(String soloistPath) async {
    final String executablePath = await File(soloistPath).resolveSymbolicLinks();
    final ProcessResult result = await Process.run("pgrep", ["-x", "soloist"]);

    if (result.exitCode == 1) return; // No matching processes.
    if (result.exitCode != 0) {
      throw ProcessException("pgrep", ["-x", "soloist"], result.stderr.toString(), result.exitCode);
    }

    for (final String line in const LineSplitter().convert(result.stdout.toString())) {
      final int pid = int.parse(line.trim());
      final Directory processDirectory = Directory("/proc/$pid");

      String processPath;
      try {
        processPath = await Link("/proc/$pid/exe").target();
      } on FileSystemException {
        if (!await processDirectory.exists()) continue; // Already exited.
        rethrow;
      }

      if (processPath != executablePath) continue;

      if (!Process.killPid(pid, ProcessSignal.sigterm)) {
        if (!await processDirectory.exists()) continue;
        throw StateError("Could not stop Soloist process $pid.");
      }

      final DateTime deadline = DateTime.now().add(const Duration(seconds: 5));
      while (await processDirectory.exists()) {
        if (DateTime.now().isAfter(deadline)) {
          throw StateError("Soloist process $pid did not exit.");
        }
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
  }
}
