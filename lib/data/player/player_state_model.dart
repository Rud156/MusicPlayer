import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';

class PlayerStateModel {
  // Main Data Model
  PlayerStateDef? playerStateDef;

  // Core Data
  ValueNotifier<String> trackUri = ValueNotifier("This is some invalid URI");

  // Visual Display
  // Track Display Details
  ValueNotifier<String> albumArt = ValueNotifier("https://fastly.picsum.photos/id/942/640/640.jpg?hmac=h4bZGULWMrf77cVZOT1f37JvbUbDEZKqkjeFCqN-vyU");
  ValueNotifier<String> trackName = ValueNotifier("Unknown Song");
  ValueNotifier<String> artistName = ValueNotifier("Unknown Artist");
  ValueNotifier<String> albumName = ValueNotifier("Unknown Album");
  ValueNotifier<int> additionalArtistCount = ValueNotifier(0);

  // Player Data
  ValueNotifier<int> trackLengthMs = ValueNotifier(10);
  ValueNotifier<int> trackProgress = ValueNotifier(0);
  ValueNotifier<bool> isPlaying = ValueNotifier(false);
  ValueNotifier<bool> isShuffleActive = ValueNotifier(false);
  ValueNotifier<RepeatState> repeatState = ValueNotifier(RepeatState.Off);
  ValueNotifier<DeviceType> deviceType = ValueNotifier(DeviceType.Computer);

  // Volume Data
  ValueNotifier<int> volumePercent = ValueNotifier(100);
  int previousVolumePercent = 100;

  // Playlist State
  ValueNotifier<bool> isFavorite = ValueNotifier(false);
  ValueNotifier<bool> isInAnotherPlaylist = ValueNotifier(false);

  void dispose() {
    trackUri.dispose();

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

    isFavorite.dispose();
    isInAnotherPlaylist.dispose();
  }

  void updatePlayerState(PlayerStateDef newPlayerStateDef) {
    playerStateDef = newPlayerStateDef;

    trackUri.value = newPlayerStateDef.track?.uri ?? "";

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
  }
}
