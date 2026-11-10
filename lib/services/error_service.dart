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
      switch(error.error.status) {

      }
    }
  }
}
