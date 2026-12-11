import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';

class PlayerService {
  // Singleton
  static PlayerService? _instance;

  // Private Constructor
  PlayerService._();

  // Factory Constructor
  factory PlayerService() {
    _instance ??= PlayerService._();
    return _instance!;
  }

  // Constants
  static const String _SpotifyPlayerUrl = "${SpotifyUrlService.ApiBase}/me/player";

  // Controllers
  PlayerController? _playerController;

  // Services
  late final RpcService _rpcService;
  late final TokenService _tokenService;

  void initialize({required RpcService rpcService, required TokenService tokenService}) {
    _rpcService = rpcService;
    _tokenService = tokenService;

    _tokenService.isInitialized.addListener(_activatePlayerController);
    _handleTokenServiceInitialized();
  }

  Future<void> deinitialize() async {
    await _deactivatePlayerController();
  }

  void _handleTokenServiceInitialized() {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    _activatePlayerController();
    _tokenService.isInitialized.removeListener(_activatePlayerController);
  }

  void _activatePlayerController() {
    if (!_tokenService.isInitialized.value) {
      return;
    }

    _playerController = playerController;
    _playerController!.initialize();
  }

  PlayerController get playerController => _playerController ??= PlayerController();

  Future<void> _deactivatePlayerController() async {
    await Future.delayed(const Duration(milliseconds: StyleValues.AnimDurationShort));

    _playerController!.deinitialize();
    _playerController = null;
  }

  void getPlayerState(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: _SpotifyPlayerUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void transferPlayback(
    String rpcKey,
    String deviceId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  ) {
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url: _SpotifyPlayerUrl,
      jsonData: {
        "device_ids": [deviceId],
      },
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getAvailableDevices(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String availableDevicesUrl = "$_SpotifyPlayerUrl/devices";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: availableDevicesUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getCurrentlyPlaying(String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback) {
    final String currentlyPlayingUrl = "$_SpotifyPlayerUrl/currently-playing";
    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: currentlyPlayingUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void startResumePlayback({
    required String rpcKey,
    String? deviceId,
    String? contextUri,
    int? offsetPosition,
    String? trackUri,
    int? positionMs,
    List<String>? uris,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String startPlaybackUrl = "$_SpotifyPlayerUrl/play";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcFilterType: RpcFilterType.PlayerPlayPause,
      rpcType: RpcEnum.PUT,
      url: startPlaybackUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      jsonData: {
        "context_uri": ?contextUri,
        if (offsetPosition != null || trackUri != null) "offset": {"position": ?offsetPosition, "uri": ?trackUri},
        "position_ms": ?positionMs,
        "uris": ?uris,
      },
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void pausePlayback({
    required String rpcKey,
    String? deviceId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String pausePlaybackUrl = "$_SpotifyPlayerUrl/pause";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcFilterType: RpcFilterType.PlayerPlayPause,
      rpcType: RpcEnum.PUT,
      url: pausePlaybackUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void skipToNext({
    required String rpcKey,
    String? deviceId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String skipToNextUrl = "$_SpotifyPlayerUrl/next";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.POST,
      url: skipToNextUrl + (deviceId != null ? "?device_id=$deviceId" : ""),
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void skipToPrevious({
    required String rpcKey,
    String? deviceId,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String skipToPreviousUrl = "$_SpotifyPlayerUrl/previous";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.POST,
      url: skipToPreviousUrl + (deviceId != null ? "?device_id=$deviceId" : ""),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void seekToPosition({
    required String rpcKey,
    String? deviceId,
    required int positionMs,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String seekToPositionUrl = "$_SpotifyPlayerUrl/seek";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcFilterType: RpcFilterType.PlayerSeekPosition,
      rpcType: RpcEnum.PUT,
      url:
          seekToPositionUrl +
          (deviceId != null ? "?device_id=$deviceId&position_ms=$positionMs" : "?position_ms=$positionMs"),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setRepeatMode({
    required String rpcKey,
    String? deviceId,
    required RepeatState repeatState,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String setRepeatModeUrl = "$_SpotifyPlayerUrl/repeat";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.PUT,
      url:
          setRepeatModeUrl +
          (deviceId != null
              ? "?device_id=$deviceId&state=${repeatState.repeatState}"
              : "?state=${repeatState.repeatState}"),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setVolume({
    required String rpcKey,
    String? deviceId,
    required int volumePercent,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String setVolumeUrl = "$_SpotifyPlayerUrl/volume";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcFilterType: RpcFilterType.PlayerSetVolume,
      rpcType: RpcEnum.PUT,
      url:
          setVolumeUrl +
          (deviceId != null ? "?device_id=$deviceId&volume_percent=$volumePercent" : "?volume_percent=$volumePercent"),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void setShuffleState({
    required String rpcKey,
    String? deviceId,
    required bool shuffleState,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String toggleShuffleUrl = "$_SpotifyPlayerUrl/shuffle";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcFilterType: RpcFilterType.PlayerShuffleState,
      rpcType: RpcEnum.PUT,
      url: toggleShuffleUrl + (deviceId != null ? "?device_id=$deviceId&state=$shuffleState" : "?state=$shuffleState"),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getRecentlyPlayed({
    required String rpcKey,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String recentlyPlayedUrl = "$_SpotifyPlayerUrl/recently-played";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: recentlyPlayedUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void getQueue({required String rpcKey, void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback}) {
    final String queueUrl = "$_SpotifyPlayerUrl/queue";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.GET,
      url: queueUrl,
      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }

  void addToQueue({
    required String rpcKey,
    String? deviceId,
    required String itemUri,
    void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback,
  }) {
    final String addToQueueUrl = "$_SpotifyPlayerUrl/queue";

    final RpcData rpcData = RpcData(
      rpcKey: rpcKey,
      rpcType: RpcEnum.POST,
      url: addToQueueUrl + (deviceId != null ? "?device_id=$deviceId&uri=$itemUri" : "?uri=$itemUri"),

      finishedCallback: finishedCallback,
    );
    _rpcService.queue(rpcData: rpcData);
  }
}
