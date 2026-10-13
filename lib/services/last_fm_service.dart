import 'package:idk_some_flutter_app/services/rpc_service.dart';

class LastFmService {
  // Services
  late RpcService _rpcService;

  void initialize({required RpcService rpcService}) {
    _rpcService = rpcService;
  }
}
