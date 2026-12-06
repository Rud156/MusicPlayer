import 'dart:convert';

import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_web_player_events_def.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:webview_all/webview_all.dart';

class MWebPlayerSdk extends StatefulWidget {
  const MWebPlayerSdk({super.key});

  @override
  State<MWebPlayerSdk> createState() => _MWebPlayerSdkState();
}

class _MWebPlayerSdkState extends State<MWebPlayerSdk> {
  // WebView Session
  late final OffscreenWebViewSession _webViewSession;

  // Controllers
  late final WebViewController _webViewController;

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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      _tokenService.isInitialized.addListener(_handleTokenServiceInitialized);
      _handleTokenServiceInitialized();

      _webViewSession = await OffscreenWebViewSession.create();
      _webViewController = _webViewSession.controller;
      await _webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _webViewController.addJavaScriptChannel(
        SpotifyWebPlayerEventsDef.JSChannel,
        onMessageReceived: _handleMessageReceivedFromChannel,
      );
      await _webViewController.loadFlutterAsset(AssetValues.FakePlayer);
    });
  }

  @override
  void dispose() {
    _disposeWebViewController();
    _tokenService.tokenUpdated.removeListener(_updateAccessToken);

    _playerService.deactivatePlayerController();
    _tokenService.isInitialized.removeListener(_handleTokenServiceInitialized);

    super.dispose();
  }

  void _disposeWebViewController() async {
    await _webViewController.clearCache();
    await _webViewController.clearLocalStorage();
    await _webViewController.clearNavigationHistory();
    await _webViewController.removeAllJavaScriptHandlers();
    await _webViewSession.close();
  }

  void _handleMessageReceivedFromChannel(JavaScriptMessage jsMsg) async {
    final Map<String, dynamic> message = jsonDecode(jsMsg.message);

    switch (message['type']) {
      case SpotifyWebPlayerEventsDef.SdkReady:
        _tokenService.tokenUpdated.addListener(_updateAccessToken);
        await _updateAccessToken();
        await _createSpotifyPlayer();
        await _connectSpotifyPlayer();
        break;

      case SpotifyWebPlayerEventsDef.PlayerConnected:
        await _handlePlayerConnected(message);
        break;

      case SpotifyWebPlayerEventsDef.PlayerReady:
        await _handlePlayerReady(message);
        break;

      case SpotifyWebPlayerEventsDef.PlayerNotReady:
        await _handlePlayerNotReady(message);
        break;

      case SpotifyWebPlayerEventsDef.PlayerStateChanged:
        await _handlePlayerStateChange(message);
        break;

      case SpotifyWebPlayerEventsDef.AutoPlayFailed:
        // Not sure what to do with this...
        break;

      case SpotifyWebPlayerEventsDef.SkdTest:
        debugPrint("SDK test event received: $message");
        break;

      case SpotifyWebPlayerEventsDef.SdkError:
        debugPrint("SDK error event received: $message");
        break;
    }
  }

  Future<void> _updateAccessToken() async {
    debugPrint("SDK is ready");
    await _webViewController.runJavaScript("window.updateAccessToken('${_tokenService.accessToken}');");
  }

  Future<void> _createSpotifyPlayer() async {
    debugPrint("Token updated");
    await _webViewController.runJavaScript("window.createSpotifyPlayer();");
  }

  Future<void> _connectSpotifyPlayer() async {
    debugPrint("Connecting Spotify player");
    await _webViewController.runJavaScript("window.connectSpotifyPlayer()");
  }

  Future<void> _handlePlayerConnected(Map<String, dynamic> message) async {
    final bool success = message["success"] ?? false;
    if (!success) {
      ToastService toastService = ToastService();
      toastService.queueToast(
        ToastData(type: ToastType.Error, title: "Failed to load Spotify Player...")
          ..toastDuration = 10 * ClockUtils.MillisecondsInSecond,
      );
    } else {
      debugPrint("Player connected successfully");
    }
  }

  Future<void> _handlePlayerReady(Map<String, dynamic> message) async {
    final String deviceId = message["device_id"] ?? "";
    _playerController.playerStateModel.updateLocalPlaybackDeviceId(deviceId);
    _playerController.isWebPlayerSdkReady.value = true;
    debugPrint("Player ready with device ID: $deviceId");
  }

  Future<void> _handlePlayerNotReady(Map<String, dynamic> message) async {
    debugPrint("Player is not ready");
  }

  Future<void> _handlePlayerStateChange(Map<String, dynamic> message) async {
    debugPrint("Player state changed: $message");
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
    return const SizedBox.shrink();
  }
}
