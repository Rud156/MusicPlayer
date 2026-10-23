import 'package:idk_some_flutter_app/services/rpc_service.dart';

class LastFmService {
  // Singleton
  static LastFmService? _instance;

  // Private Constructor
  LastFmService._();

  // Factory Constructor
  factory LastFmService() {
    _instance ??= LastFmService._();
    return _instance!;
  }

  // Services
  RpcService? _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }

  void deinitialize() {
    _rpcService = null;
  }
}
