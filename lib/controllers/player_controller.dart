import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_media_session/flutter_media_session.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_model.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_web_player_events_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_all/webview_all.dart';
import 'package:webview_all_windows/webview_all_windows.dart';

class PlayerController {
  // Constant
  static const String _PlayerControllerRpcKey = "PlayerControllerRpc";
  static const int _PreviousTrackThresholdMs = ClockUtils.MillisecondsInSecond * 3;
  static const Duration _RemotePlayerPollDuration = Duration(seconds: ClockUtils.SecondsInMinute * 2);
  static const Duration _FavoritesPollDuration = Duration(seconds: ClockUtils.SecondsInMinute * 3);
  static const Duration _TrackProgressUpdateDuration = Duration(milliseconds: ClockUtils.MillisecondsInSecond);
  static const Duration _ForcePlaybackRefreshDuration = Duration(milliseconds: ClockUtils.MillisecondsInSecond * 5);

  // Services
  final PlayerService _playerService = PlayerService();
  final RpcService _rpcService = RpcService();
  final ToastService _toastService = ToastService();
  final TokenService _tokenService = TokenService();
  final UserService _userService = UserService();

  // Timers
  Timer? _favoritesRefreshTimer;
  Timer? _remotePlayerPollTimer;
  Timer? _trackProgressTimer;
  Timer? _forcePlaybackRefreshTimer;

  // Data
  ValueNotifier<bool> isPlayingLocally = ValueNotifier(false);
  ValueNotifier<bool> isWebPlayerSdkReady = ValueNotifier(false);
  ValueNotifier<bool> initialDataLoaded = ValueNotifier(false);

  // Media Session
  late final FlutterMediaSession _mediaSession;

  // Colors
  ValueNotifier<Color?> albumPrimaryColor = ValueNotifier(null);
  ValueNotifier<Color?> albumContrastingColor = ValueNotifier(null);

  // Webview Data
  late final OffscreenWebViewSession _webViewSession;
  late final WebViewController _webViewController;
  final ValueNotifier<WebViewController?> mountableWebViewController = ValueNotifier(null);

  // Model
  late final PlayerStateModel playerStateModel;

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_PlayerControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    isPlayingLocally.value = false;
    initialDataLoaded.value = false;

    playerStateModel = PlayerStateModel();
    playerStateModel.trackUri.addListener(_handleTrackUriUpdated);

    _rpcKeyUid = CommonUtils.generateUid();

    _handleTrackUriUpdated();
    _setupInitialSystems();
  }

  void deinitialize() {
    playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);

    playerStateModel.dispose();

    isPlayingLocally.dispose();
    initialDataLoaded.dispose();

    albumPrimaryColor.dispose();
    albumContrastingColor.dispose();

    _stopAllTimers();
    _rpcService.cancelRequests(rpcKey);
  }

  void _setupInitialSystems() {
    _favoritesRefreshTimer = Timer.periodic(_FavoritesPollDuration, _handleFavoritesTimerUpdated);
    _setupMediaSession();
    _fetchPlayerData();

    _remotePlayerPollTimer = Timer.periodic(_RemotePlayerPollDuration, (_) {
      if (_tokenService.accessToken == null) {
        _stopAllTimers();
        return;
      }

      _fetchPlayerData();
    });
  }

  void _stopAllTimers() {
    _favoritesRefreshTimer?.cancel();
    _favoritesRefreshTimer = null;

    _remotePlayerPollTimer?.cancel();
    _remotePlayerPollTimer = null;

    _trackProgressTimer?.cancel();
    _trackProgressTimer = null;

    _forcePlaybackRefreshTimer?.cancel();
    _forcePlaybackRefreshTimer = null;
  }

  void _setupMediaSession() async {
    _mediaSession = FlutterMediaSession();
    await _mediaSession.activate();

    await FlutterMediaSessionPlatform.instance.updateAvailableActions({
      MediaAction.play,
      MediaAction.pause,
      MediaAction.skipToNext,
      MediaAction.skipToPrevious,
      MediaAction.seekTo,
      MediaAction.shuffle,
      MediaAction.repeat,
    });

    _mediaSession.setActionHandler(
      onPlay: togglePlayback,
      onPause: togglePlayback,
      onSkipToNext: skipToNextTrack,
      onSkipToPrevious: checkAndSkipToPreviousTrack,
      onShuffle: toggleShuffle,
      onRepeat: incrementRepeat,
      onSeekTo: (Duration duration) {
        if (playerStateModel.playerStateDef == null) {
          return;
        }

        seekToPosition(duration.inMilliseconds.clamp(0, playerStateModel.playerStateDef!.track!.durationMs).toDouble());
      },
    );
  }

  void _handlePlayerStateResponse(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    if (response!.statusCode == HttpStatus.ok) {
      final PlayerStateDef playerStateDef = PlayerStateDef.fromJson(response.data);
      playerStateModel.updatePlayerState(playerStateDef);

      initialDataLoaded.value = true;

      if (_trackProgressTimer != null) {
        _trackProgressTimer!.cancel();
        _trackProgressTimer = null;
      }

      // If there is a Track Playing then we start a timer
      // Else nothing is running...
      if (playerStateDef.isPlaying) {
        _trackProgressTimer = Timer.periodic(_TrackProgressUpdateDuration, _handlePlaybackTimerUpdated);
      }
    } else if (response.statusCode == HttpStatus.noContent) {
      // This can only happen the first time...
      // So basically we check if we have some playback state. If there is no state then we automatically transfer the device to the current device...
      initialDataLoaded.value = true;
    } else {
      _toastService.queueToast(ToastData(type: ToastType.Error, title: "Failed to fetch Player State!"));
    }
  }

  void _handlePlaybackTimerUpdated(_) {
    final int trackProgress = playerStateModel.trackProgress.value;
    final int trackDuration = playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedTrackProgress = (trackProgress + ClockUtils.MillisecondsInSecond).clamp(0, trackDuration);

    playerStateModel.trackProgress.value = mappedTrackProgress;

    FlutterMediaSessionPlatform.instance.updatePlaybackState(
      PlaybackState(
        status: PlaybackStatus.playing,
        position: Duration(milliseconds: mappedTrackProgress),
        speed: 1.0,
        shuffleModeEnabled: playerStateModel.isShuffleActive.value,
        repeatMode: RepeatState.toMediaRepeatMode(playerStateModel.repeatState.value),
      ),
    );

    // This means that the track has reached the end...
    // So we can safely request the next track details...
    if (mappedTrackProgress >= trackDuration) {
      _trackProgressTimer!.cancel();
      _trackProgressTimer = null;

      _triggerForcePlaybackRefreshTimer();
    }
  }

  void _handleTrackUriUpdated() {
    final String trackUri = playerStateModel.trackUri.value;
    if (!trackUri.isNullOrEmpty()) {
      final TrackDef track = playerStateModel.playerStateDef!.track!;
      FlutterMediaSessionPlatform.instance.updateMetadata(
        MediaMetadata(
          title: track.name,
          artist: track.artists.first.name,
          album: track.album.name,
          artworkUri: track.album.images.getBestImage().url,
          duration: Duration(milliseconds: track.durationMs),
        ),
      );

      _userService.checkItemsInLibrary(rpcKey, [trackUri], _handleIsItemInLibraryFetched);
    }
  }

  void _handleFavoritesTimerUpdated(_) {
    _handleTrackUriUpdated();
  }

  void _handleIsItemInLibraryFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final List<dynamic> isFavorite = response!.data;
    playerStateModel.isFavorite.value = isFavorite.isNotEmpty ? isFavorite[0] as bool : false;
  }

  void togglePlayback() {
    playerStateModel.isPlaying.value = !playerStateModel.isPlaying.value;
    if (playerStateModel.isPlaying.value) {
      if (isPlayingLocally.value) {
        spotifyResume();
      } else {
        _playerService.startResumePlayback(rpcKey: rpcKey);
      }

      _trackProgressTimer ??= Timer.periodic(_TrackProgressUpdateDuration, _handlePlaybackTimerUpdated);
    } else {
      if (isPlayingLocally.value) {
        spotifyPause();
      } else {
        _playerService.pausePlayback(rpcKey: rpcKey);
      }

      _trackProgressTimer!.cancel();
      _trackProgressTimer = null;
    }
  }

  void startAlbumPlayback(String albumUri, String trackUri) {
    _playerService.startResumePlayback(rpcKey: rpcKey, contextUri: albumUri, trackUri: trackUri);
    _triggerForcePlaybackRefreshTimer();
  }

  void startAlbumPlaybackWithOffset(String albumUri, int trackOffset) {
    _playerService.startResumePlayback(rpcKey: rpcKey, contextUri: albumUri, offsetPosition: trackOffset);
    _triggerForcePlaybackRefreshTimer();
  }

  void startArtistPlayback(String artistUri) {
    _playerService.startResumePlayback(rpcKey: rpcKey, contextUri: artistUri);
    _triggerForcePlaybackRefreshTimer();
  }

  void startTrackPlayback(String trackUri) {
    _playerService.startResumePlayback(rpcKey: rpcKey, uris: [trackUri]);
    _triggerForcePlaybackRefreshTimer();
  }

  void toggleFavorite() {
    final String trackUri = playerStateModel.trackUri.value;
    if (trackUri.isEmpty) {
      return;
    }

    playerStateModel.isFavorite.value = !playerStateModel.isFavorite.value;

    if (playerStateModel.isFavorite.value) {
      _userService.saveItemsToLibrary(rpcKey, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(rpcKey, [trackUri], null);
    }
  }

  void seekToPosition(double positionMs) {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final int maxPosition = playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedPosition = positionMs.ceil().clamp(0, maxPosition);
    if (isPlayingLocally.value) {
      spotifySeek(mappedPosition.toDouble());
    } else {
      _playerService.seekToPosition(rpcKey: rpcKey, positionMs: mappedPosition);
    }
  }

  void skipToNextTrack() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    if (isPlayingLocally.value) {
      spotifyNextTrack();
    } else {
      _playerService.skipToNext(rpcKey: rpcKey);
    }

    _triggerForcePlaybackRefreshTimer();
  }

  void checkAndSkipToPreviousTrack() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final int trackProgress = playerStateModel.trackProgress.value;
    if (trackProgress < _PreviousTrackThresholdMs) {
      if (isPlayingLocally.value) {
        spotifyPreviousTrack();
      } else {
        _playerService.skipToPrevious(rpcKey: rpcKey);
      }
      _triggerForcePlaybackRefreshTimer();
    } else {
      seekToPosition(0);

      playerStateModel.trackProgress.value = 0;
    }
  }

  void toggleShuffle() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final bool isShuffleActive = !playerStateModel.isShuffleActive.value;
    _playerService.setShuffleState(rpcKey: rpcKey, shuffleState: isShuffleActive);
    playerStateModel.isShuffleActive.value = isShuffleActive;
  }

  void incrementRepeat() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final RepeatState currentRepeatState = playerStateModel.repeatState.value;
    final RepeatState newRepeatState;

    switch (currentRepeatState) {
      case RepeatState.Off:
        newRepeatState = RepeatState.Context;
        break;
      case RepeatState.Context:
        newRepeatState = RepeatState.Track;
        break;
      case RepeatState.Track:
        newRepeatState = RepeatState.Off;
        break;
    }
    _playerService.setRepeatMode(rpcKey: rpcKey, repeatState: newRepeatState);
    playerStateModel.repeatState.value = newRepeatState;
  }

  void setVolume(double volumePercent) {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final int clampedVolume = volumePercent.ceil().clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume);
    if (isPlayingLocally.value) {
      spotifySetVolume(clampedVolume / DeviceDef.MaxVolume);
    } else {
      _playerService.setVolume(rpcKey: rpcKey, volumePercent: clampedVolume);
    }

    playerStateModel.volumePercent.value = clampedVolume;
  }

  void toggleMute() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;

    if (playerStateModel.volumePercent.value > 0) {
      _playerService.setVolume(rpcKey: rpcKey, volumePercent: 0);
      playerStateModel.previousVolumePercent = playerStateModel.volumePercent.value;
      playerStateModel.volumePercent.value = 0;
    } else {
      _playerService.setVolume(
        rpcKey: rpcKey,
        volumePercent: playerStateModel.previousVolumePercent,
        deviceId: deviceId,
      );
      playerStateModel.volumePercent.value = playerStateModel.previousVolumePercent;
    }
  }

  void addItemToQueue({String? deviceId, required String itemUri}) {
    _playerService.addToQueue(rpcKey: rpcKey, itemUri: itemUri);
  }

  bool _hasContext() {
    if (playerStateModel.playerStateDef == null) {
      return false;
    }

    if (playerStateModel.playerStateDef!.context == null) {
      return false;
    }

    return true;
  }

  bool isTrackContext(String trackUri) {
    final bool hasContext = _hasContext();
    if (!hasContext) {
      return false;
    }

    return playerStateModel.playerStateDef!.context!.uri == trackUri;
  }

  bool isAlbumContext(String albumUri) {
    final bool hasContext = _hasContext();
    if (!hasContext) {
      return false;
    }

    return playerStateModel.playerStateDef!.context!.uri == albumUri;
  }

  bool isArtistContext(String artistUri) {
    final bool hasContext = _hasContext();
    if (!hasContext) {
      return false;
    }

    return playerStateModel.playerStateDef!.context!.uri == artistUri;
  }

  bool _hasValidTrack() {
    if (playerStateModel.playerStateDef == null) {
      return false;
    }

    if (playerStateModel.playerStateDef!.track == null) {
      return false;
    }

    return true;
  }

  bool isPlayingTrack(String trackUri) {
    final bool hasValidTrack = _hasValidTrack();
    if (!hasValidTrack) {
      return false;
    }

    return playerStateModel.playerStateDef!.track!.uri == trackUri;
  }

  bool isPlayingAlbum(String albumUri) {
    final bool hasValidTrack = _hasValidTrack();
    if (!hasValidTrack) {
      return false;
    }

    return playerStateModel.playerStateDef!.track!.album.uri == albumUri;
  }

  bool isPlayingArtist(String artistUri) {
    final bool hasValidTrack = _hasValidTrack();
    if (!hasValidTrack) {
      return false;
    }

    return playerStateModel.playerStateDef!.track!.artists.any((artist) => artist.uri == artistUri);
  }

  void _triggerForcePlaybackRefreshTimer() {
    _forcePlaybackRefreshTimer?.cancel(); // Ideally this line should never run...
    _forcePlaybackRefreshTimer = Timer(_ForcePlaybackRefreshDuration, () {
      _fetchPlayerData();
    });
  }

  void fetchAvailableDevices() {
    _playerService.getAvailableDevices(rpcKey, _handleFetchAvailableDevicesResponse);
  }

  void _handleFetchAvailableDevicesResponse(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final Map<String, dynamic> data = response!.data;
    final List<dynamic> devicesData = data["devices"];

    final List<DeviceDef> devices = devicesData.map((deviceData) => DeviceDef.fromJson(deviceData)).toList();
    playerStateModel.updateAvailableDevices(devices);
  }

  void transferPlayback(String deviceId) {
    _playerService.transferPlayback(rpcKey, deviceId, null);

    if (deviceId == playerStateModel.localPlaybackDeviceId) {
      isPlayingLocally.value = true;
    } else {
      isPlayingLocally.value = false;
    }
  }

  void refreshUserQueue() {
    _playerService.getQueue(rpcKey: rpcKey, finishedCallback: _handleUserQueueFetched);
  }

  void _handleUserQueueFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final Map<String, dynamic> data = response!.data;
    final List<dynamic> queueData = data["queue"];
    final List<TrackDef> queue = queueData.map((trackData) => TrackDef.fromJson(trackData)).toList();
    playerStateModel.updateQueue(queue);
  }

  void _fetchPlayerData() {
    _playerService.getPlayerState(rpcKey, _handlePlayerStateResponse);
    refreshUserQueue();
  }

  //======================================================================================================
  // Player Controls
  //======================================================================================================

  Future<void> setupWebPlaybackSdk() async {
    // The offscreen WebView never receives a user gesture, so Chromium's autoplay policy keeps the SDK's audio element silent.
    // WebView2 ignores the per-view media policy, so the flag must be set on the shared environment before any WebView is created.
    if (Platform.isWindows) {
      await WindowsWebViewController.ensureEnvironment(
        additionalArguments:
            "--autoplay-policy=no-user-gesture-required${kDebugMode ? " --remote-debugging-port=9222" : ""}",
      );
    }

    _webViewSession = await OffscreenWebViewSession.create(
      mediaPlaybackPolicy: Platform.isWindows ? null : WebViewMediaPlaybackPolicy.allowWithoutUserGesture,
    );
    _webViewController = _webViewSession.controller;
    mountableWebViewController.value = _webViewController;

    await _webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _webViewController.addJavaScriptChannel(
      SpotifyWebPlayerEventsDef.JSChannel,
      onMessageReceived: _handleMessageReceivedFromChannel,
    );
    await _webViewController.loadFlutterAsset(AssetValues.FakePlayer);

    _tokenService.tokenUpdated.addListener(_updateAccessToken);
    _updateAccessToken();
  }

  Future<void> disposeWebPlaybackSdk() async {
    _tokenService.tokenUpdated.removeListener(_updateAccessToken);

    await _disconnectPlayer();

    await _webViewController.clearCache();
    await _webViewController.clearLocalStorage();
    await _webViewController.clearNavigationHistory();
    await _webViewController.removeAllJavaScriptHandlers();

    mountableWebViewController.dispose();
    mountableWebViewController.value = null;

    await _webViewSession.close();
  }

  void _handleMessageReceivedFromChannel(JavaScriptMessage jsMsg) async {
    final Map<String, dynamic> message = await compute(jsonDecode, jsMsg.message) as Map<String, dynamic>;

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
        debugPrint("SDK autoplay was blocked by the WebView's media policy");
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
    await _webViewController.runJavaScript("window.createSpotifyPlayer('${SpotifyItemTypesDef.AppName}');");
  }

  Future<void> _connectSpotifyPlayer() async {
    debugPrint("Connecting Spotify player");
    await _webViewController.runJavaScript("window.connectSpotifyPlayer()");
  }

  Future<void> _handlePlayerConnected(Map<String, dynamic> message) async {
    final bool success = message["success"] ?? false;
    if (!success) {
      _toastService.queueToast(
        ToastData(type: ToastType.Error, title: "Failed to load Spotify Player...")
          ..toastDuration = 10 * ClockUtils.MillisecondsInSecond,
      );
    } else {
      debugPrint("Player connected successfully");
    }
  }

  Future<void> _handlePlayerReady(Map<String, dynamic> message) async {
    final String deviceId = message["deviceId"] ?? "";
    debugPrint("Player ready with device ID: $deviceId");

    playerStateModel.updateLocalPlaybackDeviceId(deviceId);
    isWebPlayerSdkReady.value = true;

    // So basically we check if we have some playback state. If there is no state then we automatically transfer the device to the current device...
    if (playerStateModel.playerStateDef == null) {
      transferPlayback(deviceId);
    }
  }

  Future<void> _handlePlayerNotReady(Map<String, dynamic> message) async {
    debugPrint("Player is not ready");
  }

  Future<void> _handlePlayerStateChange(Map<String, dynamic> message) async {
    debugPrint("Player state changed: $message");
  }

  Future<void> _disconnectPlayer() async {
    debugPrint("Disconnecting Spotify player");
    await _webViewController.runJavaScript("window.disconnectSpotifyPlayer()");
  }

  Future<Map<String, dynamic>> spotifyGetCurrentState() async {
    final Object result = await _webViewController.runJavaScriptReturningResult("window.spotifyGetCurrentState()");
    return result as Map<String, dynamic>;
  }

  void spotifySetVolume(double volume) async {
    await _webViewController.runJavaScript("window.spotifySetVolume($volume)");
  }

  void spotifyPause() async {
    await _webViewController.runJavaScript("window.spotifyPause()");
  }

  void spotifyResume() async {
    await _webViewController.runJavaScript("window.spotifyResume()");
  }

  void spotifyTogglePlay() async {
    await _webViewController.runJavaScript("window.spotifyTogglePlay()");
  }

  void spotifySeek(double positionMs) async {
    await _webViewController.runJavaScript("window.spotifySeek($positionMs)");
  }

  void spotifyPreviousTrack() async {
    await _webViewController.runJavaScript("window.spotifyPreviousTrack()");
  }

  void spotifyNextTrack() async {
    await _webViewController.runJavaScript("window.spotifyNextTrack()");
  }
}
