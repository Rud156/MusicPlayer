import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class ErrorService {
  // Singleton
  static ErrorService? _instance;

  // Private Constructor
  ErrorService._();

  // Factory Constructor
  factory ErrorService() {
    _instance ??= ErrorService._();
    return _instance!;
  }

  // Constants
  static const int _ErrorThresholdLimit = 5;
  static const int _InitialBackoffTime = ClockUtils.SecondsInMinute * 1;

  // Services
  late final RpcService _rpcService;
  late final ToastService _toastService;
  late final TokenService _tokenService;

  // Timers
  Timer? _rateLimitTimer;

  // Data
  int _errorThresholdCounter = 0;
  bool _isRateLimited = false;
  int _initialBackoffMultiplier = 1;

  void initialize({
    required ToastService toastService,
    required TokenService tokenService,
    required RpcService rpcService,
  }) {
    _rpcService = rpcService;
    _toastService = toastService;
    _tokenService = tokenService;
  }

  void deinitialize() {
    _rateLimitTimer?.cancel();
    _rateLimitTimer = null;
  }

  void rpcTokenErrorThresholdUpdate({required bool success, SpotifyErrorDef? error}) {
    if (success) {
      _errorThresholdCounter = 0;
      _initialBackoffMultiplier = 1;
    } else {
      _errorThresholdCounter += 1;
    }

    if (_errorThresholdCounter >= _ErrorThresholdLimit) {
      _errorThresholdCounter = 0;
      _tokenService.forceClearTokenData();
    }

    if (error != null) {
      handleError(error);
    }
  }

  void handleError(SpotifyErrorDef error) {
    switch (error.error.status) {
      case HttpStatus.badRequest:
        _toastService.queueToast(ToastData(type: ToastType.Error, title: "We sent a bad request..."));
        debugPrint("Bad request error: ${error.error.message}");
        break;

      case HttpStatus.unauthorized:
      case HttpStatus.forbidden:
        // Yeah we fucked up. We get out...
        _tokenService.forceClearTokenData();
        _toastService.queueToast(ToastData(type: ToastType.Error, title: "WE DONT HAVE PERMISSION... ABORTING..."));
        break;

      case HttpStatus.notFound:
        break;

      case HttpStatus.tooManyRequests:
        _isRateLimited = true;
        _rpcService.setRequestsPaused(true);
        _toastService.queueToast(ToastData(type: ToastType.Error, title: "We are being rate limited..."));
        break;

      case HttpStatus.internalServerError:
        break;

      case HttpStatus.badGateway:
        break;

      case HttpStatus.serviceUnavailable:
        break;

      case -1:
        _toastService.queueToast(ToastData(type: ToastType.Error, title: "Unknown error occurred..."));
        debugPrint("Unknown error: ${error.error.message}");
        break;

      default:
        break;
    }

    // This means we need to pause RPCs for a bit...
    if (_isRateLimited && _rateLimitTimer == null) {
      _rateLimitTimer = Timer(Duration(seconds: _InitialBackoffTime * _initialBackoffMultiplier), () {
        _isRateLimited = false;
        _initialBackoffMultiplier += 1;
        _rpcService.setRequestsPaused(false);
        _rateLimitTimer = null;
      });
    }
  }
}
