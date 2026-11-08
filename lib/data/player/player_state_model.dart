import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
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
  ValueNotifier<String> albumName = ValueNotifier("The Queen Is Dead");
  ValueNotifier<int> additionalArtistCount = ValueNotifier(0);

  // Player Data
  ValueNotifier<int> trackLengthMs = ValueNotifier(20000);
  ValueNotifier<int> trackProgress = ValueNotifier(4000);
  ValueNotifier<bool> isPlaying = ValueNotifier(false);
  ValueNotifier<bool> isShuffleActive = ValueNotifier(false);
  ValueNotifier<RepeatState> repeatState = ValueNotifier(RepeatState.Off);
  ValueNotifier<DeviceType> deviceType = ValueNotifier(DeviceType.Computer);

  // Volume Data
  ValueNotifier<int> volumePercent = ValueNotifier(100);
  ValueNotifier<bool> isMuted = ValueNotifier(false);

  // Playlist State
  ValueNotifier<bool> isFavorite = ValueNotifier(false);
  ValueNotifier<bool> isInAnotherPlaylist = ValueNotifier(false);

  void dispose() {
    albumArt.dispose();
    trackName.dispose();
    artistName.dispose();
    albumName.dispose();
    additionalArtistCount.dispose();
    trackLengthMs.dispose();
    trackProgress.dispose();
    isPlaying.dispose();
    isShuffleActive.dispose();
    repeatState.dispose();
    deviceType.dispose();
    volumePercent.dispose();
    isMuted.dispose();
    isFavorite.dispose();
    isInAnotherPlaylist.dispose();
  }

  void updatePlayerState(PlayerStateDef newPlayerStateDef) {
    playerStateDef = newPlayerStateDef;

    // TODO: Put better default values here...
    albumArt.value = newPlayerStateDef.track?.album.images.getBestImage().url ?? "";
    trackName.value = newPlayerStateDef.track?.name ?? "";
    artistName.value = newPlayerStateDef.track?.artists.first.name ?? "";
    albumName.value = newPlayerStateDef.track?.album.name ?? "";
    additionalArtistCount.value = newPlayerStateDef.track?.artists.length ?? 0;

    trackLengthMs.value = newPlayerStateDef.track?.durationMs ?? 0;
    trackProgress.value = newPlayerStateDef.progressMs;
    isPlaying.value = newPlayerStateDef.isPlaying;
    isShuffleActive.value = newPlayerStateDef.shuffle;
    repeatState.value = newPlayerStateDef.repeatState;
    deviceType.value = newPlayerStateDef.device.type;

    volumePercent.value = newPlayerStateDef.device.volumePercent;
    isMuted.value = newPlayerStateDef.device.volumePercent == 0;

    // TODO: Add isFavorite and isInAnotherPlaylist logic...

    // We compare the Current Track Time and the Response Track Time
    // If they are different then we kill the existing timer and start a new one...
  }

  void updateIsPlaying(bool isPlaying) {
    this.isPlaying.value = isPlaying;
  }

  void updateRepeatState(RepeatState repeatState) {
    this.repeatState.value = repeatState;
  }

  void updateShuffleState(bool shuffle) {
    isShuffleActive.value = shuffle;
  }

  void updateVolume(int volume) {
    if (volume > volumePercent.value) {
      isMuted.value = false;
    }

    volumePercent.value = volume;
  }

  void toggleMutedState() {
    isMuted.value = !isMuted.value;
  }

  void updateTrackProgress(int progress) {
    trackProgress.value = progress;
  }
}
