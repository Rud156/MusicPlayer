import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/common/env_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:material_ui/material_ui.dart';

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

  // Controller
  Process? _process;
  WebSocket? _socket;

  // Events
  final StreamController<Map<String, dynamic>> _events = StreamController.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

  String get _exePath => [
    File(Platform.resolvedExecutable).parent.path,
    'data',
    'flutter_assets',
    'assets',
    'soloist',
    Platform.isWindows ? 'soloist.exe' : 'soloist',
  ].join(Platform.pathSeparator);

  String get _dataDir => '${Platform.environment['LOCALAPPDATA']}\\idk_some_flutter_app\\soloist';

  Future<void> initialize() async {
    await _checkAndKillSoloist();
    await _deleteRuntimeFiles();

    _process = await Process.start(_exePath, [
      "--device-name",
      SpotifyItemTypesDef.AppName,
      "--api-key",
      EnvDef.spotifySoloistKey,
      "--data-dir",
      _dataDir,
      "--ws",
      "${InternetAddress.loopbackIPv4.address}:$_SoloistPort",
    ]);

    _process!.stdout.transform(utf8.decoder).listen((l) => debugPrint('[soloist] $l'));
    _process!.stderr.transform(utf8.decoder).listen((l) => debugPrint('[soloist:err] $l'));
    _process!.exitCode.then((code) {
      debugPrint('Soloist exited with $code${code == 10 ? ' (build expired)' : ''}');
      _process = null;
    });

    final Uri endpoint = Uri.parse("ws://${InternetAddress.loopbackIPv4.address}:$_SoloistPort");
    _socket = await WebSocket.connect(endpoint.toString());
    _socket!.listen(
      (data) => _events.add(jsonDecode(data as String) as Map<String, dynamic>),
      onDone: () => debugPrint("Soloist socket closed"),
    );
  }

  Future<void> deinitialize() async {
    await _socket?.close();
    _process?.kill();
  }

  Future<void> _checkAndKillSoloist() async {
    final File pidFile = File('$_dataDir\\soloist.pid');
    if (!await pidFile.exists()) return;
    final int? pid = int.tryParse((await pidFile.readAsString()).trim());
    if (pid != null) Process.killPid(pid);
    await Future.delayed(const Duration(milliseconds: StyleValues.AnimDurationXShort));
  }

  Future<void> _deleteRuntimeFiles() async {
    for (final String name in ["ws.addr", "ws.port"]) {
      final File f = File('$_dataDir\\$name');
      if (await f.exists()) await f.delete();
    }
  }

  void play({String? uri}) => _send('play', {'uri': ?uri});
  void pause() => _send('pause');
  void next() => _send('next');
  void previous() => _send('prev');
  void seek(int positionMs) => _send('seek', {'position_ms': positionMs});
  void setVolume(int volume) => _send('set_volume', {'volume': volume.clamp(0, 100)});
  void setShuffle(bool enabled) => _send('set_shuffle', {'enabled': enabled});
  void addToQueue(String trackUri) => _send('add_to_queue', {'uri': trackUri});
  void activate() => _send('activate');
  void getState() => _send('get_state'); // replies with a playback_state event
  void getQueue({int limit = 0}) => _send('get_queue', {'limit': limit});
  void setRepeat(RepeatState mode) {
    if (mode == RepeatState.Track) {
      _send('set_repeat_context', {'enabled': false});
      _send('set_repeat_track', {'enabled': true});
    } else {
      _send('set_repeat_track', {'enabled': false});
      _send('set_repeat_context', {'enabled': mode == 'context'});
    }
  }

  void _send(String command, [Map<String, dynamic> fields = const {}]) {
    _socket?.add(jsonEncode({'type': 'command', 'command': command, ...fields}));
  }
}
