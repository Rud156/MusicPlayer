import 'dart:developer';
import 'dart:io';

import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';

class LoginServerService {
  // Singleton
  static LoginServerService? _instance;

  // Private Constructor
  LoginServerService._();

  // Factory Constructor
  factory LoginServerService() {
    _instance ??= LoginServerService._();
    return _instance!;
  }

  // Constants
  static const int _ServerPort = 3000;

  // Server
  HttpServer? _server;

  // Services
  late final TokenService _tokenService;

  void initialize({required TokenService tokenService}) {
    _tokenService = tokenService;
  }

  void deinitialize() {
    _server?.close(force: true);
    _server = null;
  }

  Future<bool> startServer({required bool killExisting, required void Function(String) onServerStartError}) async {
    try {
      if (killExisting && _server != null) {
        await _shutdownServer();
      }

      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, _ServerPort);
      log("Login Server started on: ${_server!.address.host}:${_server!.port}");

      _listenForCallback();
      return true;
    } catch (exception) {
      log("Error starting Login Server: $exception");
      onServerStartError(exception.toString());
      return false;
    }
  }

  void _listenForCallback() async {
    await for (HttpRequest request in _server!) {
      final String path = request.uri.path;

      if (path == SpotifyUrlService.LoginPath) {
        final Map<String, String> queryParams = request.uri.queryParameters;
        final String? code = queryParams[SpotifyUrlService.AccessCodeParam];
        final String? state = queryParams[SpotifyUrlService.StateParam];
        final String? error = queryParams[SpotifyUrlService.ErrorParam];
        _tokenService.spotifyTokenReceivedCallback(code, state, error);

        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.text
          ..write("Successfully logged in! You can return to the app now and close this window.");
        await request.response.close();

        // We only need the server for the time when we have the callback
        // Since that is now done. Just shut it down...
        await _shutdownServer();
      }
    }
  }

  Future<void> _shutdownServer() async {
    await _server!.close(force: true);
    _server = null;
    log("Shutdown the Login Server");
  }
}
