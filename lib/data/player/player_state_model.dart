import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/common/spotify_context_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';

class PlayerStateModel {
  // Main Data Model
  PlayerStateDef? playerStateDef;

  // Core Data
  ValueNotifier<String> trackUri = ValueNotifier("");
  ValueNotifier<SpotifyContextDef?> spotifyContext = ValueNotifier(null);

  // Visual Display
  // Track Display Details
  ValueNotifier<String> albumArt = ValueNotifier(AssetValues.DefaultUnknownNetworkImage640);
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

  // Favorite State
  ValueNotifier<bool> isFavorite = ValueNotifier(false);

  // Device Data
  ValueNotifier<bool> availableDevicesUpdated = ValueNotifier(false);
  List<DeviceDef> availableDevices = [];
  String localPlaybackDeviceId = "";

  // Queue Data
  List<TrackDef> queue = [];
  ValueNotifier<bool> queueUpdated = ValueNotifier(false);

  void dispose() {
    trackUri.dispose();
    spotifyContext.dispose();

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

    availableDevicesUpdated.dispose();

    queueUpdated.dispose();
  }

  void updatePlayerState(PlayerStateDef playerStateDef) {
    this.playerStateDef = playerStateDef;

    spotifyContext.value = playerStateDef.context;

    albumArt.value = playerStateDef.track?.album.images.getBestImage().url ?? "";
    trackName.value = playerStateDef.track?.name ?? "";
    artistName.value = playerStateDef.track?.artists.first.name ?? "";
    albumName.value = playerStateDef.track?.album.name ?? "";
    additionalArtistCount.value = playerStateDef.track?.artists.length ?? 0;

    trackLengthMs.value = playerStateDef.track?.durationMs ?? 0;
    trackProgress.value = playerStateDef.progressMs;
    isPlaying.value = playerStateDef.isPlaying;
    isShuffleActive.value = playerStateDef.shuffle;
    repeatState.value = playerStateDef.repeatState;
    deviceType.value = playerStateDef.device.type;

    volumePercent.value = playerStateDef.device.volumePercent;

    // We update the Track URI the last since we want to ensure everything else is setup
    // Most things rely on the track URI being set correctly...
    trackUri.value = playerStateDef.track?.uri ?? "";
  }

  void updateAvailableDevices(List<DeviceDef> devices) {
    availableDevices = devices;
    availableDevicesUpdated.value = !availableDevicesUpdated.value;
  }

  void updateLocalPlaybackDeviceId(String deviceId) {
    localPlaybackDeviceId = deviceId;
  }

  void updateQueue(List<TrackDef> newQueue) {
    queue = newQueue;
    queueUpdated.value = !queueUpdated.value;
  }
}
