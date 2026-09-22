import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';

class PlayerStateDef {
  DeviceDef? device;

  // Track Data
  RepeatState repeatState;
  bool shuffle;
  int progressMs;
  bool isPlaying;
  TrackDef track;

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
    required this.repeatState,
    required this.shuffle,
    required this.progressMs,
    required this.isPlaying,
    required this.track,
  });
}

enum RepeatState { off, track, context }
