import 'dart:async';

import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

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
  static const int PreviousTrackThresholdMs = 3000;

  // Services
  late final PlayerService _playerService;
  late final ToastService _toastService;
  late final UserService _userService;

  // Timer
  Timer? _refreshTimer;

  void initialize() {
    _playerService = PlayerService();
    _toastService = ToastService();
    _userService = UserService();

    _playerService.startOnDemandPlayerStateRefresh();
    _playerService.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);
    _handleTrackUriUpdated();
  }

  void deinitialize() {
    _playerService.stopOnDemandPlayerStateRefresh();
    _playerService.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    _playerService.resetPlayerService(true);

    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void _handleTrackUriUpdated() {
    _userService.checkItemsInLibrary(SpotifyItemTypesDef.Track, [
      _playerService.playerStateModel.trackUri.value,
    ], _handleIsItemInLibraryFetched);

    if (!_playerService.isPlayingLocally.value && _refreshTimer == null) {
      _refreshTimer = Timer.periodic(const Duration(seconds: ClockUtils.SecondsInMinute), (_) {
        _userService.checkItemsInLibrary(SpotifyItemTypesDef.Track, [
          _playerService.playerStateModel.trackUri.value,
        ], _handleIsItemInLibraryFetched);

        if (_playerService.isPlayingLocally.value || !_playerService.playerStateModel.isPlaying.value) {
          _refreshTimer!.cancel();
          _refreshTimer = null;
        }
      });
    }
  }

  void _handleIsItemInLibraryFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      _toastService.queueToast(ToastData(type: ToastType.Error, title: error.error.message));
      return;
    }

    assert(response != null && response.data != null);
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
    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final int maxPosition = _playerService.playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedPosition = positionMs.ceil().clamp(0, maxPosition);
    _playerService.seekToPosition(positionMs: mappedPosition, deviceId: deviceId);
  }

  void skipToNextTrack() {
    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    _playerService.skipToNext(deviceId: deviceId);
  }

  void checkAndSkipToPreviousTrack() {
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
    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final bool isShuffleActive = !_playerService.playerStateModel.isShuffleActive.value;
    _playerService.setShuffleState(shuffleState: isShuffleActive, deviceId: deviceId);
    _playerService.playerStateModel.isShuffleActive.value = isShuffleActive;
  }

  void incrementRepeat() {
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
    final String deviceId = _playerService.playerStateModel.playerStateDef!.device.id;
    final int clampedVolume = volumePercent.ceil().clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume);
    _playerService.setVolume(volumePercent: clampedVolume, deviceId: deviceId);
    _playerService.playerStateModel.volumePercent.value = clampedVolume;
  }

  void toggleMute() {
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
