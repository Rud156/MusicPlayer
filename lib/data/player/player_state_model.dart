import 'package:flutter/cupertino.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';

class PlayerStateModel with ChangeNotifier {
  late PlayerStateDef _playerStateDef;

  void updatePlayerState(PlayerStateDef newPlayerStateDef) {
    _playerStateDef = newPlayerStateDef;
    notifyListeners();
  }

  void updateIsPlaying(bool isPlaying) {
    _playerStateDef.isPlaying = isPlaying;
    notifyListeners();
  }

  void updateRepeatState(RepeatState repeatState) {
    _playerStateDef.repeatState = repeatState;
    notifyListeners();
  }

  void updateShuffleState(bool shuffle) {
    _playerStateDef.shuffle = shuffle;
    notifyListeners();
  }

  void updateVolume(int volume) {
    _playerStateDef.device.volumePercent = volume;
    notifyListeners();
  }

  void updateProgress(int progress) {
    _playerStateDef.progressMs = progress;
    notifyListeners();
  }
}
