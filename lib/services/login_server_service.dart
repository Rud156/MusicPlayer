import 'dart:developer' as developer;
import 'dart:io';

import 'package:idk_some_flutter_app/services/spotify_url_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';

class LoginServerService {
  // Constants
  static const int _ServerPort = 3000;

  // Server
  late final HttpServer _server;

  // Services
  late final TokenService _tokenService;

  void initialize({required TokenService tokenService}) {
    _tokenService = tokenService;
  }

  void startServer() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, _ServerPort);
    developer.log("Login Server started on: ${_server.address.host}:${_server.port}");

    _listenForCallback();
  }

  void _listenForCallback() async {
    await for (HttpRequest request in _server) {
      final String path = request.uri.path;

      if (path == SpotifyUrlService.loginPath) {
        final Map<String, String> queryParams = request.uri.queryParameters;
        final String? code = queryParams[SpotifyUrlService.accessCodeParam];
        final String? state = queryParams[SpotifyUrlService.stateParam];
        final String? error = queryParams[SpotifyUrlService.errorParam];
        _tokenService.spotifyTokenReceivedCallback(code, state, error);

        // We only need the server for the time when we have the callback
        // Since that is now done. Just shut it down...
        _shutdownServer();
      }
    }
  }

  void _shutdownServer() async {
    await _server.close(force: true);
    developer.log("Shut down the Login Server");
  }
}
