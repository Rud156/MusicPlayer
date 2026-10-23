import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:idk_some_flutter_app/data/common/env_def.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_access_responses_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';
import 'package:idk_some_flutter_app/services/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';

class TokenService {
  // Singleton
  static TokenService? _instance;

  // Private Constructor
  TokenService._();

  // Factory Constructor
  factory TokenService() {
    _instance ??= TokenService._();
    return _instance!;
  }

  // Token Storage Constants
  static const String _AccessTokenStore = "AccessToken";
  static const String _ExpiresInStore = "ExpiresIn";
  static const String _RefreshTokenStore = "RefreshToken";

  // Spotify Configs...
  final String _spotifyClientId = dotenv.get(EnvDef.spotifyClientId);
  final String _spotifyClientSecret = dotenv.get(EnvDef.spotifyClientSecret);
  final String _spotifyRedirectUri = dotenv.get(EnvDef.spotifyRedirectUri);
  final String _spotifyScope = dotenv.get(EnvDef.spotifyScope);

  // Services
  StorageService? _storageService;
  RpcService? _rpcService;

  // Timers
  Timer? _refreshTokenTimer;

  // Data
  late final String _accessToken;
  late final String _refreshToken;
  late final DateTime _expiresIn;
  late final String _state;

  String get accessToken => _accessToken;

  void initialize({required StorageService storageService, required RpcService rpcService}) {
    _storageService = storageService;
    _rpcService = rpcService;

    _loadTokenData();
  }

  void deinitialize() {
    _storageService = null;
    _rpcService = null;
  }

  void executeSpotifyAccessCodeLaunch() async {
    _refreshStateData();

    final Uri url = Uri.parse(
      SpotifyUrlService.getAccessCodeUrl(
        _spotifyClientId,
        _spotifyScope,
        _spotifyRedirectUri,
        _state,
      ),
    );
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }

  void spotifyTokenReceivedCallback(String? code, String? state, String? error) {
    if (error != null || state != _state) {
      // TODO: Ask the User to relogin again...
      // Tell them it failed then click a button to go back to home...
    } else {
      if (code == null) {
        // TODO: Ask the User to relogin again...
        // Tell them it failed then click a button to go back to home...
      } else {
        executeSpotifyAccessTokenRequest(code);
      }
    }
  }

  void executeSpotifyAccessTokenRequest(String code) {
    final String authString = "$_spotifyClientId:$_spotifyClientSecret";
    final String encodedAuthString = base64.encode(utf8.encode(authString));

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: SpotifyUrlService.accessTokenUrl,
      urlOptions: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
      formData: FormData.fromMap({
        "code": code,
        "redirect_uri": _spotifyRedirectUri,
        "grant_type": "authorization_code",
      }),
      finishedCallback: _handleAccessTokenResponse,
    );

    _rpcService!.queue(rpcData: rpcData);
  }

  void executeSpotifyRefreshTokenRequest({required String refreshToken}) {
    final String authString = "$_spotifyClientId:$_spotifyClientSecret";
    final String encodedAuthString = base64.encode(utf8.encode(authString));

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: SpotifyUrlService.accessTokenUrl,
      urlOptions: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
      formData: FormData.fromMap({
        "refresh_token": refreshToken,
        "grant_type": "refresh_token",
        "client_id": _spotifyClientId,
      }),
      finishedCallback: _handleAccessTokenResponse,
    );

    _rpcService!.queue(rpcData: rpcData);
  }

  void _handleAccessTokenResponse(Response response) {
    if (response.statusCode == HttpStatus.ok) {
      final SpotifyAccessTokenResponse tokenResponse = SpotifyAccessTokenResponse.fromJson(
        response.data,
      );

      _saveTokenData(
        accessToken: tokenResponse.accessToken,
        expiresInSeconds: tokenResponse.expiresIn,
        refreshToken: tokenResponse.refreshToken,
      );
      // TODO: Do something with the Token Response...
    } else {
      // TODO: Ask the User to relogin again...
      // Tell them it failed then click a button to go back to home...
    }
  }

  void _startRefreshTokenTimer(DateTime tokenExpireDateTime) {
    if (_refreshTokenTimer != null) {
      _refreshTokenTimer!.cancel();
    }

    final Duration duration = tokenExpireDateTime.difference(DateTime.now());
    _refreshTokenTimer = Timer(duration, () {
      executeSpotifyRefreshTokenRequest(refreshToken: _refreshToken);
    });
  }

  void _loadTokenData() {
    final accessToken = _storageService!.getKey(_AccessTokenStore);
    final tokenExpireEpochMilliseconds = _storageService!.getKeyAsInt(_ExpiresInStore);
    final refreshToken = _storageService!.getKey(_RefreshTokenStore);

    if (accessToken == null || tokenExpireEpochMilliseconds == null || refreshToken == null) {
      // TODO: Ask the user to login again...
    } else {
      _accessToken = accessToken;
      _expiresIn = DateTime.fromMillisecondsSinceEpoch(tokenExpireEpochMilliseconds);
      _refreshToken = refreshToken;

      _startRefreshTokenTimer(_expiresIn);
    }
  }

  void _saveTokenData({
    required String accessToken,
    required int expiresInSeconds,
    required String refreshToken,
  }) {
    _storageService!.setKey(_AccessTokenStore, accessToken);
    _storageService!.setKey(_RefreshTokenStore, refreshToken);

    // Since we are sent the seconds from now when the Token will expire, we need to convert it
    DateTime tokenExpireDateTime = DateTime.now().add(Duration(seconds: expiresInSeconds));
    _storageService!.setKey(_ExpiresInStore, tokenExpireDateTime.millisecondsSinceEpoch.toString());

    _accessToken = accessToken;
    _expiresIn = tokenExpireDateTime;
    _refreshToken = refreshToken;

    _startRefreshTokenTimer(tokenExpireDateTime);
  }

  void _refreshStateData() {
    final String now = DateTime.now().toIso8601String();
    final Digest nowEncodedData = sha256.convert(utf8.encode(now));
    _state = nowEncodedData.toString();
  }
}
