import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_model.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:material_ui/material_ui.dart';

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

  // Colors
  ValueNotifier<Color?> albumPrimaryColor = ValueNotifier(null);
  ValueNotifier<Color?> albumContrastingColor = ValueNotifier(null);

  // Model
  late final PlayerStateModel playerStateModel;

  // RPC Key UID
  late final String _rpcKeyUid;

  String get rpcKey => "$_PlayerControllerRpcKey-$_rpcKeyUid";

  void initialize() {
    playerStateModel = PlayerStateModel();

    isPlayingLocally.value = false;
    initialDataLoaded.value = false;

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

    _playerService.getPlayerState(rpcKey, _handlePlayerStateResponse);
    _remotePlayerPollTimer = Timer.periodic(_RemotePlayerPollDuration, (_) {
      if (_tokenService.accessToken == null) {
        _stopAllTimers();
        return;
      }

      _playerService.getPlayerState(rpcKey, _handlePlayerStateResponse);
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
      _playerService.startResumePlayback(rpcKey: rpcKey);
      _trackProgressTimer ??= Timer.periodic(_TrackProgressUpdateDuration, _handlePlaybackTimerUpdated);
    } else {
      _playerService.pausePlayback(rpcKey: rpcKey);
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

    final String deviceId = playerStateModel.playerStateDef!.device.id;
    final int maxPosition = playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedPosition = positionMs.ceil().clamp(0, maxPosition);
    _playerService.seekToPosition(rpcKey: rpcKey, positionMs: mappedPosition, deviceId: deviceId);
  }

  void skipToNextTrack() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;
    _playerService.skipToNext(rpcKey: rpcKey, deviceId: deviceId);
    _triggerForcePlaybackRefreshTimer();
  }

  void checkAndSkipToPreviousTrack() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;
    final int trackProgress = playerStateModel.trackProgress.value;
    if (trackProgress < _PreviousTrackThresholdMs) {
      _playerService.skipToPrevious(rpcKey: rpcKey, deviceId: deviceId);
      _triggerForcePlaybackRefreshTimer();
    } else {
      _playerService.seekToPosition(rpcKey: rpcKey, deviceId: deviceId, positionMs: 0);
      playerStateModel.trackProgress.value = 0;
    }
  }

  void toggleShuffle() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;
    final bool isShuffleActive = !playerStateModel.isShuffleActive.value;
    _playerService.setShuffleState(rpcKey: rpcKey, shuffleState: isShuffleActive, deviceId: deviceId);
    playerStateModel.isShuffleActive.value = isShuffleActive;
  }

  void incrementRepeat() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;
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
    _playerService.setRepeatMode(rpcKey: rpcKey, repeatState: newRepeatState, deviceId: deviceId);
    playerStateModel.repeatState.value = newRepeatState;
  }

  void setVolume(double volumePercent) {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;
    final int clampedVolume = volumePercent.ceil().clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume);
    _playerService.setVolume(rpcKey: rpcKey, volumePercent: clampedVolume, deviceId: deviceId);
    playerStateModel.volumePercent.value = clampedVolume;
  }

  void toggleMute() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = playerStateModel.playerStateDef!.device.id;

    if (playerStateModel.volumePercent.value > 0) {
      _playerService.setVolume(rpcKey: rpcKey, volumePercent: 0, deviceId: deviceId);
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

  void addItemToQueue({String? deviceId, required String trackUri}) {
    _playerService.addToQueue(rpcKey: rpcKey, trackUri: trackUri, deviceId: deviceId);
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
      _playerService.getPlayerState(rpcKey, _handlePlayerStateResponse);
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
  }
}
