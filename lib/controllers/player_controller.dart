import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';

class PlayerController {
  // Singleton
  static PlayerController? _instance;

  // Private Constructor
  PlayerController._();

  // Factory Constructor
  factory PlayerController() {
    _instance ??= PlayerController._();
    return _instance!;
  }

  // Constant
  static const int PreviousTrackThresholdMs = ClockUtils.MillisecondsInSecond * 3;
  static const Duration _RemotePlayerPollDuration = Duration(seconds: ClockUtils.SecondsInMinute * 2);
  static const Duration _FavoritesPollDuration = Duration(seconds: ClockUtils.SecondsInMinute * 3);
  static const Duration _TrackProgressUpdateDuration = Duration(milliseconds: ClockUtils.MillisecondsInSecond);
  static const Duration _TrackEndRefreshDuration = Duration(milliseconds: ClockUtils.MillisecondsInSecond * 5);

  // Services
  final PlayerService _playerService = PlayerService();
  final ToastService _toastService = ToastService();
  final TokenService _tokenService = TokenService();
  final UserService _userService = UserService();

  // Timers
  Timer? _favoritesRefreshTimer;
  Timer? _remotePlayerPollTimer;
  Timer? _trackProgressTimer;

  // Data
  ValueNotifier<bool> isPlayingLocally = ValueNotifier(false);
  ValueNotifier<bool> initialDataLoaded = ValueNotifier(false);

  void initialize() {
    isPlayingLocally.value = false;
    initialDataLoaded.value = false;

    _playerService.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);

    _handleTrackUriUpdated();
    _setupInitialSystems();
  }

  void deinitialize() {
    isPlayingLocally.dispose();
    initialDataLoaded.dispose();

    _playerService.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    _playerService.resetPlayerService(true);

    _stopAllTimers();
  }

  void _setupInitialSystems() {
    _favoritesRefreshTimer = Timer.periodic(_FavoritesPollDuration, _handleFavoritesTimerUpdated);

    _playerService.getPlayerState(_handlePlayerStateResponse);
    _remotePlayerPollTimer = Timer.periodic(_RemotePlayerPollDuration, (_) {
      if (_tokenService.accessToken == null) {
        _stopAllTimers();
        return;
      }

      _playerService.getPlayerState(_handlePlayerStateResponse);
    });
  }

  void _stopAllTimers() {
    _favoritesRefreshTimer?.cancel();
    _favoritesRefreshTimer = null;

    _remotePlayerPollTimer?.cancel();
    _remotePlayerPollTimer = null;

    _trackProgressTimer?.cancel();
    _trackProgressTimer = null;
  }

  void _handlePlayerStateResponse(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      if (error.error.status == HttpStatus.tooManyRequests) {}
      return;
    }

    if (response!.statusCode == HttpStatus.ok) {
      final PlayerStateDef playerStateDef = PlayerStateDef.fromJson(response.data);
      _playerService.playerStateModel.updatePlayerState(playerStateDef);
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
      initialDataLoaded.value = true;
    } else {
      _toastService.queueToast(ToastData(type: ToastType.Error, title: "Failed to fetch Player State!"));
    }
  }

  void _handlePlaybackTimerUpdated(_) {
    final int trackProgress = _playerService.playerStateModel.trackProgress.value;
    final int trackDuration = _playerService.playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedTrackProgress = (trackProgress + ClockUtils.MillisecondsInSecond).clamp(0, trackDuration);

    _playerService.playerStateModel.trackProgress.value = mappedTrackProgress;

    // This means that the track has reached the end...
    // So we can safely request the next track details...
    if (mappedTrackProgress >= trackDuration) {
      _trackProgressTimer!.cancel();
      _trackProgressTimer = null;

      Timer(_TrackEndRefreshDuration, () {
        _playerService.getPlayerState(_handlePlayerStateResponse);
      });
    }
  }

  void _handleTrackUriUpdated() {
    final String trackUri = _playerService.playerStateModel.trackUri.value;
    if (!trackUri.isNullOrEmpty()) {
      _userService.checkItemsInLibrary(SpotifyItemTypesDef.Track, [trackUri], _handleIsItemInLibraryFetched);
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
    _playerService.playerStateModel.isFavorite.value = isFavorite.isNotEmpty ? isFavorite[0] as bool : false;
  }

  void togglePlayback() {
    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    _playerService.playerStateModel.isPlaying.value = !_playerService.playerStateModel.isPlaying.value;

    if (_playerService.playerStateModel.isPlaying.value) {
      // TODO: Figure out how resume playback works...
    } else {
      _playerService.pausePlayback(deviceId: deviceId);
    }
  }

  void toggleFavorite() {
    final String trackUri = _playerService.playerStateModel.trackUri.value;
    _playerService.playerStateModel.isFavorite.value = !_playerService.playerStateModel.isFavorite.value;

    if (_playerService.playerStateModel.isFavorite.value) {
      _userService.saveItemsToLibrary(SpotifyItemTypesDef.Track, [trackUri], null);
    } else {
      _userService.removeItemsFromLibrary(SpotifyItemTypesDef.Track, [trackUri], null);
    }
  }

  void seekToPosition(double positionMs) {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final int maxPosition = _playerService.playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedPosition = positionMs.ceil().clamp(0, maxPosition);
    _playerService.seekToPosition(positionMs: mappedPosition, deviceId: deviceId);
  }

  void skipToNextTrack() {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    _playerService.skipToNext(deviceId: deviceId);
  }

  void checkAndSkipToPreviousTrack() {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final int trackProgress = _playerService.playerStateModel.trackProgress.value;
    if (trackProgress < PreviousTrackThresholdMs) {
      _playerService.skipToPrevious(deviceId: deviceId);
    } else {
      _playerService.seekToPosition(deviceId: deviceId, positionMs: 0);
      _playerService.playerStateModel.trackProgress.value = 0;
    }
  }

  void toggleShuffle() {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final bool isShuffleActive = !_playerService.playerStateModel.isShuffleActive.value;
    _playerService.setShuffleState(shuffleState: isShuffleActive, deviceId: deviceId);
    _playerService.playerStateModel.isShuffleActive.value = isShuffleActive;
  }

  void incrementRepeat() {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final RepeatState currentRepeatState = _playerService.playerStateModel.repeatState.value;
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
    _playerService.setRepeatMode(repeatState: newRepeatState, deviceId: deviceId);
    _playerService.playerStateModel.repeatState.value = newRepeatState;
  }

  void setVolume(double volumePercent) {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final int clampedVolume = volumePercent.ceil().clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume);
    _playerService.setVolume(volumePercent: clampedVolume, deviceId: deviceId);
    _playerService.playerStateModel.volumePercent.value = clampedVolume;
  }

  void toggleMute() {
    if (_playerService.playerStateModel.playerStateDef == null) {
      return;
    }

    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;

    if (_playerService.playerStateModel.volumePercent.value > 0) {
      _playerService.setVolume(volumePercent: 0, deviceId: deviceId);
      _playerService.playerStateModel.previousVolumePercent = _playerService.playerStateModel.volumePercent.value;
      _playerService.playerStateModel.volumePercent.value = 0;
    } else {
      _playerService.setVolume(
        volumePercent: _playerService.playerStateModel.previousVolumePercent,
        deviceId: deviceId,
      );
      _playerService.playerStateModel.volumePercent.value = _playerService.playerStateModel.previousVolumePercent;
    }
  }
}
