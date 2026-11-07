import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';

class MPlayer extends StatefulWidget {
  const MPlayer({super.key});

  @override
  State<MPlayer> createState() => _MPlayerState();
}

class _MPlayerState extends State<MPlayer> with TickerProviderStateMixin {
  // Anim Controllers
  late final AnimationController _isPlayingAnimController;
  late final AnimationController _favoriteAnimController;

  // Services
  late final PlayerService _playerService;

  @override
  void initState() {
    _isPlayingAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    _favoriteAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationMedium),
    );

    _playerService = PlayerService();
    _playerService.playerStateModel.isPlaying.addListener(_handlePlayPauseUpdated);

    super.initState();
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();
    _playerService.playerStateModel.isPlaying.removeListener(_handlePlayPauseUpdated);

    super.dispose();
  }

  void _handleFavoriteButtonPressed() {
    // TODO: This is wrong but fine for now till I get Playlists setup...
    _playerService.playerStateModel.isFavorite.value = !_playerService.playerStateModel.isFavorite.value;
    if (_playerService.playerStateModel.isFavorite.value) {
      // This means we are going to un-favorite the track
      _favoriteAnimController.value = 1;
      _favoriteAnimController.reverse();
    } else {
      // This means we are going to favorite the track
      _favoriteAnimController.value = 0;
      _favoriteAnimController.forward();
    }
  }

  void _handlePlayPauseUpdated() {
    if (_playerService.playerStateModel.isPlaying.value) {
      _isPlayingAnimController.forward();
    } else {
      _isPlayingAnimController.reverse();
    }
  }

  void _handlePlayPauseButtonPressed() {
    _playerService.playerStateModel.updateIsPlaying(!_playerService.playerStateModel.isPlaying.value);
  }

  void _handleTrackPositionChanged(double value) {
    _playerService.playerStateModel.updateTrackProgress(progress: value.round(), fireRemoteRequest: true);
  }

  void _handleVolumeChange(double value) {
    _playerService.playerStateModel.updateVolume(value.round());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand();
  }
}
