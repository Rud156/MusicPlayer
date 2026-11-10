import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_model.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

class PlayerService {
  // Singleton
  static PlayerService? _instance;

  // Private Constructor
  PlayerService._();

  // Factory Constructor
  factory PlayerService() {
    _instance ??= PlayerService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyPlayerUrl = "${SpotifyUrlService.ApiBase}/me/player";
  static const Duration _OnDemandPlayerRefresh = Duration(seconds: ClockUtils.SecondsInMinute);
  static const Duration _PlaybackTimerRefresh = Duration(milliseconds: ClockUtils.MillisecondsInSecond);

  // Services
  late final RpcService _rpcService;
  late final TokenService _tokenService;
  late final ToastService _toastService;

  // Data
  late PlayerStateModel playerStateModel;
  Timer? _refreshTimer;
  Timer? _playbackTimer;
  ValueNotifier<bool> isPlayingLocally = ValueNotifier(false);
  ValueNotifier<bool> initialDataLoaded = ValueNotifier(false);

  void initialize({
    required RpcService rpcService,
    required TokenService tokenService,
    required ToastService toastService,
  }) {
    _rpcService = rpcService;
    _tokenService = tokenService;
    _toastService = toastService;

    playerStateModel = PlayerStateModel();
  }

  void deinitialize() {
    resetPlayerService(false);
  }

  void resetPlayerService(bool createNewModel) {
    _refreshTimer?.cancel();
    _refreshTimer = null;

    _playbackTimer?.cancel();
    _playbackTimer = null;

    playerStateModel.dispose();
    if (createNewModel) {
      playerStateModel = PlayerStateModel();
    }

    isPlayingLocally.value = false;
    initialDataLoaded.value = false;
  }

  void startOnDemandPlayerStateRefresh() {
    getPlayerState(_handlePlayerStateResponse);

    // Start a Timer to periodically refresh the player state...
    _refreshTimer = Timer.periodic(_OnDemandPlayerRefresh, (_) {
      if (_tokenService.accessToken == null) {
        // Yeah the Token has been remove. Nothing matters. We kill everything...
        resetPlayerService(true);
        return;
      }

      getPlayerState(_handlePlayerStateResponse);
    });
  }

  void stopOnDemandPlayerStateRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void updateIsPlayingLocally(bool isPlayingLocally) {
    this.isPlayingLocally.value = isPlayingLocally;
  }

  void getPlayerState(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: _SpotifyPlayerUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void transferPlayback(String deviceId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url: _SpotifyPlayerUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      jsonData: {
        "device_ids": [deviceId],
      },
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getAvailableDevices(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String availableDevicesUrl = "$_SpotifyPlayerUrl/devices";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: availableDevicesUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getCurrentlyPlaying(void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String currentlyPlayingUrl = "$_SpotifyPlayerUrl/currently-playing";
    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: currentlyPlayingUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void startResumePlayback({
    String? deviceId,
    required String contextUri,
    int? offsetPosition,
    required int positionMs,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String startPlaybackUrl = "$_SpotifyPlayerUrl/play";

    final RpcData rpcData = RpcData(
      rpcFilterType: RpcFilterType.PlayerPlayPause,
      rpcType: RpcEnum.PUT,
      url: startPlaybackUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      jsonData: {
        "context_uri": [contextUri],
        if (offsetPosition != null) "offset": {"position": offsetPosition},
        "position_ms": positionMs,
      },
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void pausePlayback({String? deviceId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String pausePlaybackUrl = "$_SpotifyPlayerUrl/pause";

    final RpcData rpcData = RpcData(
      rpcFilterType: RpcFilterType.PlayerPlayPause,
      rpcType: RpcEnum.PUT,
      url: pausePlaybackUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void skipToNext({String? deviceId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String skipToNextUrl = "$_SpotifyPlayerUrl/next";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: skipToNextUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void skipToPrevious({String? deviceId, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String skipToPreviousUrl = "$_SpotifyPlayerUrl/previous";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: skipToPreviousUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void seekToPosition({
    String? deviceId,
    required int positionMs,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String seekToPositionUrl = "$_SpotifyPlayerUrl/seek";

    final RpcData rpcData = RpcData(
      rpcFilterType: RpcFilterType.PlayerSeekPosition,
      rpcType: RpcEnum.PUT,
      url:
          seekToPositionUrl +
          (deviceId != null ? "?device_id=$deviceId&position_ms=$positionMs" : "?position_ms=$positionMs"),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setRepeatMode({
    String? deviceId,
    required RepeatState repeatState,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String setRepeatModeUrl = "$_SpotifyPlayerUrl/repeat";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.PUT,
      url:
          setRepeatModeUrl +
          (deviceId != null
              ? "?device_id=$deviceId&state=${repeatState.repeatState}"
              : "?state=${repeatState.repeatState}"),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setVolume({
    String? deviceId,
    required int volumePercent,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String setVolumeUrl = "$_SpotifyPlayerUrl/volume";

    final RpcData rpcData = RpcData(
      rpcFilterType: RpcFilterType.PlayerSetVolume,
      rpcType: RpcEnum.PUT,
      url:
          setVolumeUrl +
          (deviceId != null ? "?device_id=$deviceId&volume_percent=$volumePercent" : "?volume_percent=$volumePercent"),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setShuffleState({
    String? deviceId,
    required bool shuffleState,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String toggleShuffleUrl = "$_SpotifyPlayerUrl/shuffle";

    final RpcData rpcData = RpcData(
      rpcFilterType: RpcFilterType.PlayerShuffleState,
      rpcType: RpcEnum.PUT,
      url: toggleShuffleUrl + (deviceId != null ? "?device_id=$deviceId&state=$shuffleState" : "?state=$shuffleState"),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getRecentlyPlayed({void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String recentlyPlayedUrl = "$_SpotifyPlayerUrl/recently-played";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: recentlyPlayedUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getQueue({void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String queueUrl = "$_SpotifyPlayerUrl/queue";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.GET,
      url: queueUrl,
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void addToQueue({
    String? deviceId,
    required String trackUri,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String addToQueueUrl = "$_SpotifyPlayerUrl/queue";

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: addToQueueUrl + (deviceId != null ? "?device_id=$deviceId&uri=$trackUri" : "?uri=$trackUri"),
      urlOptions: _rpcService.getDefaultSpotifyHeader(),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void _handlePlayerStateResponse(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      _toastService.queueToast(ToastData(type: ToastType.Error, title: error.error.message));
      return;
    }

    // If we are here means Response is not NULL
    assert(response != null, "If this is NULL means something else is majorly broken...");

    if (response!.statusCode == HttpStatus.ok) {
      final PlayerStateDef playerStateDef = PlayerStateDef.fromJson(response.data);
      playerStateModel.updatePlayerState(playerStateDef);
      initialDataLoaded.value = true;

      if (_playbackTimer != null) {
        _playbackTimer!.cancel();
        _playbackTimer = null;
      }
      // Only if a track is playing do we start the Playback Timer...
      if (playerStateDef.isPlaying) {
        _playbackTimer = Timer.periodic(_PlaybackTimerRefresh, _handlePlaybackTimerUpdate);
      }
    } else if (response.statusCode == HttpStatus.noContent) {
      initialDataLoaded.value = true;
    } else {
      _toastService.queueToast(ToastData(type: ToastType.Error, title: "Failed to fetch Player State!"));
    }
  }

  void _handlePlaybackTimerUpdate(Timer timer) {
    final int trackProgress = playerStateModel.trackProgress.value;
    final int mappedTrackProgress = (trackProgress + ClockUtils.MillisecondsInSecond).clamp(
      0,
      playerStateModel.playerStateDef!.track!.durationMs,
    );
    playerStateModel.trackProgress.value = mappedTrackProgress;

    // This means that the track has reached the end...
    // So we can safely request the next track details...
    if (mappedTrackProgress >= playerStateModel.playerStateDef!.track!.durationMs) {
      getPlayerState(_handlePlayerStateResponse);
      _playbackTimer!.cancel();
      _playbackTimer = null;
    }
  }
}
