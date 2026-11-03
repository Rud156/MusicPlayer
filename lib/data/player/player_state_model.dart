import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';

class PlayerStateModel {
  // Main Data Model
  PlayerStateDef? _playerStateDef;

  // Visual Display
  // Track Display Details
  ValueNotifier<String> albumArt = ValueNotifier("https://i.scdn.co/image/ab67616d0000b2733884e8b15fa96945e8f91cf4");
  ValueNotifier<String> trackName = ValueNotifier("Warm British Winter Song");
  ValueNotifier<String> artistName = ValueNotifier("Moon In June");
  ValueNotifier<int> additionalArtistCount = ValueNotifier(0);

  // Player Data
  ValueNotifier<int> trackLengthMs = ValueNotifier(20000);
  ValueNotifier<int> trackProgress = ValueNotifier(4000);
  ValueNotifier<int> volumePercent = ValueNotifier(100);
  ValueNotifier<bool> isPlaying = ValueNotifier(false);
  ValueNotifier<bool> isShuffleActive = ValueNotifier(false);
  ValueNotifier<RepeatState> repeatState = ValueNotifier(RepeatState.Off);

  // Playlist State
  ValueNotifier<bool> isFavorite = ValueNotifier(false);
  ValueNotifier<bool> isInAnotherPlaylist = ValueNotifier(false);

  void updatePlayerState(PlayerStateDef newPlayerStateDef) {
    _playerStateDef = newPlayerStateDef;

    albumArt.value = newPlayerStateDef.track.album.images.getBestImage().url;
    trackName.value = newPlayerStateDef.track.name;
    artistName.value = newPlayerStateDef.track.artists.first.name;
    additionalArtistCount.value = newPlayerStateDef.track.artists.length - 1;

    trackLengthMs.value = newPlayerStateDef.track.durationMs;
    trackProgress.value = newPlayerStateDef.progressMs;
    volumePercent.value = newPlayerStateDef.device.volumePercent;
    isPlaying.value = newPlayerStateDef.isPlaying;
    isShuffleActive.value = newPlayerStateDef.shuffle;
    repeatState.value = newPlayerStateDef.repeatState;

    // TODO: Add isFavorite and isInAnotherPlaylist logic...

    // We compare the Current Track Time and the Response Track Time
    // If they are different then we kill the existing timer and start a new one...
  }

  void updateIsPlaying(bool isPlaying) {
    if (_playerStateDef!.isPlaying != isPlaying) {
      _playerStateDef!.isPlaying = isPlaying;
      this.isPlaying.value = isPlaying;
    }
  }

  void updateRepeatState(RepeatState repeatState) {
    if (_playerStateDef!.repeatState != repeatState) {
      _playerStateDef!.repeatState = repeatState;
      this.repeatState.value = repeatState;
    }
  }

  void updateShuffleState(bool shuffle) {
    if (_playerStateDef!.shuffle != shuffle) {
      _playerStateDef!.shuffle = shuffle;
      isShuffleActive.value = shuffle;
    }
  }

  void updateVolume(int volume) {
    if (_playerStateDef!.device.volumePercent != volume) {
      _playerStateDef!.device.volumePercent = volume;
      volumePercent.value = volume;
    }
  }

  void updateTrackProgress({required int progress, required bool fireRemoteRequest}) {
    if (_playerStateDef!.progressMs != progress) {
      _playerStateDef!.progressMs = progress;
      trackProgress.value = progress;
    }
  }
}
