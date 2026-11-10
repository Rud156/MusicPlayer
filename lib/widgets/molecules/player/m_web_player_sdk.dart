import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_web_player_events_def.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:webview_all/webview_all.dart';

class MWebPlayerSdk extends StatefulWidget {
  const MWebPlayerSdk({super.key});

  @override
  State<MWebPlayerSdk> createState() => _MWebPlayerSdkState();
}

class _MWebPlayerSdkState extends State<MWebPlayerSdk> {
  // Controllers
  late final PlayerController _playerController;
  late final WebViewController _webViewController;

  @override
  void initState() {
    _playerController = PlayerController();

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(SpotifyWebPlayerEventsDef.JSChannel, onMessageReceived: _handleMessageReceivedFromChannel)
      ..loadFlutterAsset("assets/fake_player/index.html");

    super.initState();
  }

  void _handleMessageReceivedFromChannel(JavaScriptMessage jsMsg) {
    final Map<String, dynamic> message = jsonDecode(jsMsg.message);

    switch (message['type']) {
      case SpotifyWebPlayerEventsDef.SdkReady:
        _handleSdkReady();
        break;
      case SpotifyWebPlayerEventsDef.PlayerReady:
        _handlePlayerReady();
        break;
      case SpotifyWebPlayerEventsDef.PlayerConnected:
        _handlePlayerConnected();
        break;
      case SpotifyWebPlayerEventsDef.PlayerUnReady:
        _handlePlayerUnReady();
        break;
      case SpotifyWebPlayerEventsDef.PlayerStateChange:
        _handlePlayerStateChange(message);
        break;
      case SpotifyWebPlayerEventsDef.AutoPlayFailed:
        // Not sure what to do with this...
        break;
    }
  }

  void _handleSdkReady() {
    debugPrint("SDK is ready");
    final TokenService tokenService = TokenService();
    _webViewController.runJavaScript("window.createSpotifyPlayer('${tokenService.accessToken}');");
  }

  void _handlePlayerReady() {
    debugPrint("Player is ready");
    _webViewController.runJavaScript("window.connectSpotifyPlayer()");
  }

  void _handlePlayerConnected() {
    debugPrint("Player is connected");
  }

  void _handlePlayerUnReady() {
    debugPrint("Player is not ready");
  }

  void _handlePlayerStateChange(Map<String, dynamic> message) {
    debugPrint("Player state changed: $message");
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
