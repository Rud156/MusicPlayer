import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';

class PlayerStateDef {
  DeviceDef device;

  // Track Data
  RepeatState repeatState;
  bool shuffle;
  int progressMs;
  bool isPlaying;
  TrackDef? track;

  // Allowed Actions
  bool canInterruptPlayback = true;
  bool canPause = true;
  bool canResume = true;
  bool canSeek = true;
  bool canSkipPrevious = true;
  bool canSkipNext = true;
  bool canShuffle = true;
  bool canRepeatTrack = true;
  bool canRepeatContext = true;
  bool canTransferPlayback = true;

  PlayerStateDef({
    required this.device,
    required this.repeatState,
    required this.shuffle,
    required this.progressMs,
    required this.isPlaying,
  });

  factory PlayerStateDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "device": final Map<String, Object> jDevice,
      "repeat_state": final String jRepeatState,
      "shuffle_state": final bool jShuffleState,
      "progress_ms": final int? jProgressMs,
      "is_playing": final bool jIsPlaying,
      "item": final Map<String, Object> jItem,
      "actions": {
        "interrupting_playback": final bool jInterruptingPlayback,
        "pausing": final bool? jPausing,
        "resuming": final bool? jResuming,
        "seeking": final bool? jSeeking,
        "skipping_next": final bool? jSkippingNext,
        "skipping_prev": final bool? jSkippingPrevious,
        "toggling_repeat_context": final bool? jTogglingRepeatContext,
        "toggling_repeat_track": final bool? jTogglingRepeatTrack,
        "toggling_shuffle": final bool? jTogglingShuffle,
        "transferring_playback": final bool? jTransferringPlayback,
      },
    }) {
      final DeviceDef deviceDef = DeviceDef.fromSpotifyJson(jDevice);
      final RepeatState repeatState = switch (jRepeatState) {
        "off" => RepeatState.off,
        "track" => RepeatState.track,
        "context" => RepeatState.context,
        _ => throw FormatException("Invalid repeat state: $jRepeatState"),
      };

      final PlayerStateDef playerStateDef = PlayerStateDef(
        device: deviceDef,
        repeatState: repeatState,
        shuffle: jShuffleState,
        progressMs: jProgressMs ?? 0,
        isPlaying: jIsPlaying,
      );

      try {
        playerStateDef.track = TrackDef.fromSpotifyJson(jItem);
      } on FormatException catch (_) {
        // This means that it is an episode so use that...
      }
      playerStateDef.canInterruptPlayback = jInterruptingPlayback;
      playerStateDef.canPause = jPausing ?? true;
      playerStateDef.canResume = jResuming ?? true;
      playerStateDef.canSeek = jSeeking ?? true;
      playerStateDef.canSkipNext = jSkippingNext ?? true;
      playerStateDef.canSkipPrevious = jSkippingPrevious ?? true;
      playerStateDef.canShuffle = jTogglingShuffle ?? true;
      playerStateDef.canRepeatTrack = jTogglingRepeatTrack ?? true;
      playerStateDef.canRepeatContext = jTogglingRepeatContext ?? true;
      playerStateDef.canTransferPlayback = jTransferringPlayback ?? true;

      return playerStateDef;
    } else {
      throw FormatException("Invalid JSON format for PlayerStateDef");
    }
  }
}

enum RepeatState { off, track, context }
