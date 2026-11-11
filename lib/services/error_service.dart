import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';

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
  static const int _ErrorThresholdLimit = 3;

  // Services
  late final ToastService _toastService;
  late final TokenService _tokenService;

  // Data
  int _errorThresholdCounter = 0;

  void initialize({required ToastService toastService, required TokenService tokenService}) {
    _toastService = toastService;
    _tokenService = tokenService;
  }

  void deinitialize() {}

  void rpcTokenErrorThresholdUpdate({required bool success, SpotifyErrorDef? error}) {
    if (success) {
      _errorThresholdCounter = 0;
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
        // Yeah we fcked up. We get out...
        _tokenService.forceClearTokenData();
        _toastService.queueToast(ToastData(type: ToastType.Error, title: "WE DONT HAVE PERMISSION... ABORTING..."));
        break;

      case HttpStatus.notFound:
        break;

      case HttpStatus.tooManyRequests:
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
  }
}
