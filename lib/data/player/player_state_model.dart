import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';

class PlayerStateModel {
  // Main Data Model
  PlayerStateDef? playerStateDef;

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
    playerStateDef = newPlayerStateDef;

    // TODO: Put better default values here...
    albumArt.value = newPlayerStateDef.track?.album.images.getBestImage().url ?? "";
    trackName.value = newPlayerStateDef.track?.name ?? "";
    artistName.value = newPlayerStateDef.track?.artists.first.name ?? "";
    additionalArtistCount.value = newPlayerStateDef.track?.artists.length ?? 0;

    trackLengthMs.value = newPlayerStateDef.track?.durationMs ?? 0;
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
    if (playerStateDef!.isPlaying != isPlaying) {
      playerStateDef!.isPlaying = isPlaying;
      this.isPlaying.value = isPlaying;
    }
  }

  void updateRepeatState(RepeatState repeatState) {
    if (playerStateDef!.repeatState != repeatState) {
      playerStateDef!.repeatState = repeatState;
      this.repeatState.value = repeatState;
    }
  }

  void updateShuffleState(bool shuffle) {
    if (playerStateDef!.shuffle != shuffle) {
      playerStateDef!.shuffle = shuffle;
      isShuffleActive.value = shuffle;
    }
  }

  void updateVolume(int volume) {
    if (playerStateDef!.device.volumePercent != volume) {
      playerStateDef!.device.volumePercent = volume;
      volumePercent.value = volume;
    }
  }

  void updateTrackProgress({required int progress, required bool fireRemoteRequest}) {
    if (playerStateDef!.progressMs != progress) {
      playerStateDef!.progressMs = progress;
      trackProgress.value = progress;
    }
  }
}
