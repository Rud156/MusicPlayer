import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_media_session/flutter_media_session.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_model.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/soloist_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:windows_taskbar/windows_taskbar.dart';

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
  final SoloistService _soloistService = SoloistService();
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
  ValueNotifier<bool> initialDataLoaded = ValueNotifier(false);
  List<RepeatState> _lastAllowedRepeatStates = [];

  // Media Session
  late final FlutterMediaSession _mediaSession;

  // Colors
  ValueNotifier<Color?> albumPrimaryColor = ValueNotifier(null);
  ValueNotifier<Color?> albumContrastingColor = ValueNotifier(null);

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

    _soloistService.trackChanged.addListener(_handleEventTrackChanged);
    _soloistService.playbackChanged.addListener(_handleEventPlaybackChanged);
    _soloistService.soloistVolumeChanged.addListener(_handleEventVolumeChanged);
    _soloistService.soloistDeviceChanged.addListener(_handleEventDeviceChanged);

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
    fetchAvailableDevices();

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
      onRepeat: () {
        incrementRepeat(_lastAllowedRepeatStates);
      },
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

    _setupTaskbarButtons();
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

    _setupTaskbarButtons();
  }

  void togglePlayback() {
    playerStateModel.isPlaying.value = !playerStateModel.isPlaying.value;
    _triggerPlayback();
    _setupTaskbarButtons();
  }

  void _triggerPlayback() {
    if (playerStateModel.isPlaying.value) {
      if (isPlayingLocally.value && _soloistService.isInitialized.value) {
        _soloistService.startResumePlayback();
      } else {
        _playerService.startResumePlayback(rpcKey: rpcKey);
      }

      _trackProgressTimer ??= Timer.periodic(_TrackProgressUpdateDuration, _handlePlaybackTimerUpdated);
    } else {
      if (isPlayingLocally.value && _soloistService.isInitialized.value) {
        _soloistService.pausePlayback();
      } else {
        _playerService.pausePlayback(rpcKey: rpcKey);
      }

      _trackProgressTimer?.cancel();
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

  void startPlaylistPlayback(String playlistUri, String trackUri) {
    _playerService.startResumePlayback(rpcKey: rpcKey, contextUri: playlistUri, trackUri: trackUri);
    _triggerForcePlaybackRefreshTimer();
  }

  void startPlaylistPlaybackWithOffset(String playlistUri, int trackOffset) {
    _playerService.startResumePlayback(rpcKey: rpcKey, contextUri: playlistUri, offsetPosition: trackOffset);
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

    _setupTaskbarButtons();
  }

  void seekToPosition(double positionMs) {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final int maxPosition = playerStateModel.playerStateDef!.track!.durationMs;
    final int mappedPosition = positionMs.ceil().clamp(0, maxPosition);
    if (isPlayingLocally.value && _soloistService.isInitialized.value) {
      _soloistService.seekToPosition(mappedPosition);
    } else {
      _playerService.seekToPosition(rpcKey: rpcKey, positionMs: mappedPosition);
    }
  }

  void skipToNextTrack() {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    if (isPlayingLocally.value && _soloistService.isInitialized.value) {
      _soloistService.skipToNext();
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
      if (isPlayingLocally.value && _soloistService.isInitialized.value) {
        _soloistService.skipToPrevious();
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

  void incrementRepeat(List<RepeatState> allowedRepeatStates) {
    _lastAllowedRepeatStates = allowedRepeatStates;

    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final RepeatState currentRepeatState = playerStateModel.repeatState.value;
    int currentRepeatIndex = currentRepeatState.index;
    currentRepeatIndex = (currentRepeatIndex + 1) % allowedRepeatStates.length;
    final RepeatState newRepeatState = RepeatState.values[currentRepeatIndex];

    _playerService.setRepeatMode(rpcKey: rpcKey, repeatState: newRepeatState);
    playerStateModel.repeatState.value = newRepeatState;
  }

  void setVolume(double volumePercent) {
    if (playerStateModel.playerStateDef == null) {
      return;
    }

    final int clampedVolume = volumePercent.ceil().clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume);
    if (isPlayingLocally.value && _soloistService.isInitialized.value) {
      _soloistService.setVolume(clampedVolume);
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

  bool isPlaylistContext(String playlistUri) {
    final bool hasContext = _hasContext();
    if (!hasContext) {
      return false;
    }

    return playerStateModel.playerStateDef!.context!.uri == playlistUri;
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
    if (isPlayingLocally.value) {
      _forcePlaybackRefreshTimer?.cancel(); // Ideally this line should never run...
      _forcePlaybackRefreshTimer = Timer(_ForcePlaybackRefreshDuration, () {
        _fetchPlayerData();
      });
    }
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

  void transferPlayback(String deviceId, DeviceType newDeviceType) {
    final String currentDeviceId = playerStateModel.playerStateDef?.device.id ?? "";
    if (isPlayingLocally.value && deviceId == SpotifyItemTypesDef.AppName) {
      return;
    } else if (deviceId == currentDeviceId) {
      return;
    }

    // Since means we want to switch to Soloist...
    if (deviceId == SpotifyItemTypesDef.AppName) {
      isPlayingLocally.value = true;
      _soloistService.activateSoloist();

      Timer(const Duration(milliseconds: StyleValues.AnimDurationXLong), () {
        _soloistService.setVolume(playerStateModel.volumePercent.value);
      });
    } else {
      if (isPlayingLocally.value) {
        _soloistService.deactivateSoloist();
      }

      isPlayingLocally.value = false;
      Timer(const Duration(milliseconds: StyleValues.AnimDurationXLong), () {
        _playerService.transferPlayback(rpcKey, deviceId, null);

        _triggerPlayback();
      });
    }

    playerStateModel.updateDeviceType(newDeviceType);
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

    _setupTaskbarButtons();
    refreshUserQueue();
  }

  void _handleEventTrackChanged() {
    _fetchPlayerData();
  }

  void _handleEventPlaybackChanged() {
    final bool wasPlaying = playerStateModel.isPlaying.value;
    final bool isPlaying = _soloistService.playbackChanged.value;

    if (wasPlaying != isPlaying) {
      if (wasPlaying && !isPlaying) {
        _trackProgressTimer?.cancel();
        _trackProgressTimer = null;
      } else if (!wasPlaying && isPlaying) {
        _trackProgressTimer ??= Timer.periodic(_TrackProgressUpdateDuration, _handlePlaybackTimerUpdated);
      }
    }

    playerStateModel.isPlaying.value = isPlaying;
  }

  void _handleEventVolumeChanged() {
    playerStateModel.volumePercent.value = _soloistService.soloistVolumeChanged.value;
  }

  void _handleEventDeviceChanged() {
    final bool isUsingSoloist = _soloistService.soloistDeviceChanged.value;

    if (isUsingSoloist) {
      isPlayingLocally.value = true;
      Timer(const Duration(milliseconds: StyleValues.AnimDurationXLong), () {
        _soloistService.setVolume(playerStateModel.volumePercent.value);
      });
    } else {
      isPlayingLocally.value = false;
    }

    _fetchPlayerData();
    fetchAvailableDevices();
  }

  void _setupTaskbarButtons() async {
    if (!Platform.isWindows) {
      return;
    }

    List<ThumbnailToolbarButton> taskbarButtons = [];

    // Skip Previous
    taskbarButtons.add(
      ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.CaretLeft), "Previous", checkAndSkipToPreviousTrack),
    );

    // Playback
    if (playerStateModel.isPlaying.value) {
      taskbarButtons.add(ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.Pause), "Pause", togglePlayback));
    } else {
      taskbarButtons.add(ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.Play), "Play", togglePlayback));
    }

    // Skip Next
    taskbarButtons.add(
      ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.CaretRight), "Next", skipToNextTrack),
    );

    // Favorite
    if (playerStateModel.isFavorite.value) {
      taskbarButtons.add(
        ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.Favorite), "Unfavorite", toggleFavorite),
      );
    } else {
      taskbarButtons.add(
        ThumbnailToolbarButton(ThumbnailToolbarAssetIcon(AssetValues.Unfavorite), "Favorite", toggleFavorite),
      );
    }

    try {
      await WindowsTaskbar.setThumbnailToolbar(taskbarButtons);
    } on PlatformException catch (e) {
      debugPrint("Failed to update taskbar buttons: ${e.message}");

      // Try once again...
      await Future.delayed(const Duration(milliseconds: ClockUtils.MillisecondsInSecond * 5));
      await WindowsTaskbar.setThumbnailToolbar(taskbarButtons);
    }
  }
}
