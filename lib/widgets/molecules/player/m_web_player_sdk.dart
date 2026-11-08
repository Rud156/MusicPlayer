import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_web_player_events_def.dart';
import 'package:webview_all/webview_all.dart';

class MWebPlayerSdk extends StatefulWidget {
  final PlayerController playerController;

  const MWebPlayerSdk({super.key, required this.playerController});

  @override
  State<MWebPlayerSdk> createState() => _MWebPlayerSdkState();
}

class _MWebPlayerSdkState extends State<MWebPlayerSdk> {
  // Controllers
  late final WebViewController _webViewController;

  @override
  void initState() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.SdkReady, onMessageReceived: _handleSdkReady)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.PlayerReady, onMessageReceived: _handlePlayerReady)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.PlayerUnReady, onMessageReceived: _handlePlayerUnReady)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.PlayerStateChange, onMessageReceived: _handlePlayerStateChange)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.AutoPlayFailed, onMessageReceived: _handleAutoPlayFailed)
      ..loadFlutterAsset("assets/fake_player/index.html");

    super.initState();
  }

  void _handleSdkReady(JavaScriptMessage jsMsg) {}

  void _handlePlayerReady(JavaScriptMessage jsMsg) {}

  void _handlePlayerUnReady(JavaScriptMessage jsMsg) {}

  void _handlePlayerStateChange(JavaScriptMessage jsMsg) {}

  void _handleAutoPlayFailed(JavaScriptMessage jsMsg) {}

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
