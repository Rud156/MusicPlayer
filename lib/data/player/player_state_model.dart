import 'package:flutter/cupertino.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';

class PlayerStateModel {
  // Main Data Model
  late PlayerStateDef _playerStateDef;

  // Visual Display
  // Track Display Details
  ValueNotifier<String> albumArt = ValueNotifier("");
  ValueNotifier<String> trackName = ValueNotifier("");
  ValueNotifier<String> artistName = ValueNotifier("");
  ValueNotifier<int> additionalArtistCount = ValueNotifier(0);

  // Player Data
  ValueNotifier<int> trackProgress = ValueNotifier(0);
  ValueNotifier<int> volumePercent = ValueNotifier(100);
  ValueNotifier<bool> isPlaying = ValueNotifier(false);
  ValueNotifier<bool> isShuffleActive = ValueNotifier(false);
  ValueNotifier<RepeatState> repeatState = ValueNotifier(RepeatState.Off);

  // Playlist State
  ValueNotifier<bool> isFavorite = ValueNotifier(false);
  ValueNotifier<bool> isInAnotherPlaylist = ValueNotifier(false);

  void updatePlayerState(PlayerStateDef newPlayerStateDef) {
    _playerStateDef = newPlayerStateDef;

    albumArt.value = newPlayerStateDef.track.album.images.last.url;
    trackName.value = newPlayerStateDef.track.name;
    artistName.value = newPlayerStateDef.track.artists.first.name;
    additionalArtistCount.value = newPlayerStateDef.track.artists.length - 1;
    trackProgress.value = newPlayerStateDef.progressMs;
    volumePercent.value = newPlayerStateDef.device.volumePercent;
    isPlaying.value = newPlayerStateDef.isPlaying;
    isShuffleActive.value = newPlayerStateDef.shuffle;
    repeatState.value = newPlayerStateDef.repeatState;
  }

  void updateIsPlaying(bool isPlaying) {
    if (_playerStateDef.isPlaying != isPlaying) {
      _playerStateDef.isPlaying = isPlaying;
      this.isPlaying.value = isPlaying;
    }
  }

  void updateRepeatState(RepeatState repeatState) {
    if (_playerStateDef.repeatState != repeatState) {
      _playerStateDef.repeatState = repeatState;
      this.repeatState.value = repeatState;
    }
  }

  void updateShuffleState(bool shuffle) {
    if (_playerStateDef.shuffle != shuffle) {
      _playerStateDef.shuffle = shuffle;
      isShuffleActive.value = shuffle;
    }
  }

  void updateVolume(int volume) {
    if (_playerStateDef.device.volumePercent != volume) {
      _playerStateDef.device.volumePercent = volume;
      volumePercent.value = volume;
    }
  }

  void updateProgress(int progress) {
    if (_playerStateDef.progressMs != progress) {
      _playerStateDef.progressMs = progress;
      trackProgress.value = progress;
    }
  }
}
