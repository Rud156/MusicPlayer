import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/common/env_def.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_access_responses_def.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/storage_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/spotify_url_utils.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

class TokenService with ChangeNotifier {
  // Singleton
  static TokenService? _instance;

  // Private Constructor
  TokenService._();

  // Factory Constructor
  factory TokenService() {
    _instance ??= TokenService._();
    return _instance!;
  }

  // Data Constants
  static const int _ErrorThresholdLimit = 3;

  // Token Storage Constants
  static const String _AccessTokenStore = "AccessToken";
  static const String _ExpiresInStore = "ExpiresIn";
  static const String _RefreshTokenStore = "RefreshToken";

  static const int LogoutWarningDisplayDuration = 10 * StyleValues.AnimDurationXLong;

  // Spotify Configs...
  final String _spotifyClientId = dotenv.get(EnvDef.spotifyClientId);
  final String _spotifyClientSecret = dotenv.get(EnvDef.spotifyClientSecret);
  final String _spotifyRedirectUri = dotenv.get(EnvDef.spotifyRedirectUri);
  final String _spotifyScope = dotenv.get(EnvDef.spotifyScope);

  // Services
  late final RpcService _rpcService;
  late final StorageService _storageService;
  late final ToastService _toastService;

  // Timers
  Timer? _refreshTokenTimer;

  // Data
  String? _accessToken;
  String? _refreshToken;
  DateTime? _expiresIn;
  late String _state;
  int _errorThresholdCounter = 0;

  String? get accessToken => _accessToken;

  void initialize({
    required RpcService rpcService,
    required StorageService storageService,
    required ToastService toastService,
  }) {
    _rpcService = rpcService;
    _storageService = storageService;
    _toastService = toastService;

    _loadTokenData();

    Timer(const Duration(seconds: 30), () {
      _clearTokenData();
      notifyListeners();
    });
  }

  void deinitialize() {
    if (_refreshTokenTimer != null) {
      _refreshTokenTimer!.cancel();
    }
  }

  void rpcTokenErrorThresholdUpdate(bool success) {
    if (success) {
      _errorThresholdCounter = 0;
    } else {
      _errorThresholdCounter += 1;
    }

    if (_errorThresholdCounter >= _ErrorThresholdLimit) {
      _errorThresholdCounter = 0;
      _clearTokenData();
      notifyListeners();
    }
  }

  void executeSpotifyAccessCodeLaunch({required void Function(String) onUrlLaunchFailed}) async {
    _refreshStateData();

    final Uri url = Uri.parse(
      SpotifyUrlService.getAccessCodeUrl(_spotifyClientId, _spotifyScope, _spotifyRedirectUri, _state),
    );

    try {
      if (!await launchUrl(url)) {
        onUrlLaunchFailed("Unable to launch $url");
      }
    } catch (e) {
      onUrlLaunchFailed("Unable to launch $url: ${e.toString()}");
    }
  }

  void spotifyTokenReceivedCallback(String? code, String? state, String? error) {
    if (error != null || state != _state) {
      _clearTokenData();
      notifyListeners();
    } else {
      if (code == null) {
        _clearTokenData();
        notifyListeners();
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
      url: SpotifyUrlService.AccessTokenUrl,
      urlOptions: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
      jsonData: {"code": code, "redirect_uri": _spotifyRedirectUri, "grant_type": "authorization_code"},
      finishedCallback: _handleAccessTokenResponse,
    );

    _rpcService.queue(rpcData: rpcData);
  }

  void executeSpotifyRefreshTokenRequest({required String refreshToken}) {
    final String authString = "$_spotifyClientId:$_spotifyClientSecret";
    final String encodedAuthString = base64.encode(utf8.encode(authString));

    final RpcData rpcData = RpcData(
      rpcType: RpcEnum.POST,
      url: SpotifyUrlService.AccessTokenUrl,
      urlOptions: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
      jsonData: {"refresh_token": refreshToken, "client_id": _spotifyClientId, "grant_type": "refresh_token"},
      finishedCallback: _handleAccessTokenResponse,
    );

    _rpcService.queue(rpcData: rpcData);
  }

  void _handleAccessTokenResponse(Response<dynamic>? response, Object? error) {
    if (error != null) {
      _toastService.queueToast(
        ToastData(type: ToastType.Error, title: "Access Token fetch failed! You'll be logged out...")
          ..toastDuration = LogoutWarningDisplayDuration
          ..closeCallback = () {
            _clearTokenData();
            notifyListeners();
          },
      );

      return;
    }

    // If we are here means Response is not NULL
    assert(response != null, "If this is NULL means something else is majorly broken...");

    if (response!.statusCode == HttpStatus.ok) {
      try {
        final SpotifyAccessTokenResponse tokenResponse = SpotifyAccessTokenResponse.fromJson(response.data);

        // According to Spotify documentation if a refresh token is not sent back keep using the existing one...
        if (tokenResponse.refreshToken.isEmpty) {
          tokenResponse.refreshToken = _refreshToken!;
        }

        _saveTokenData(
          accessToken: tokenResponse.accessToken,
          expiresInSeconds: tokenResponse.expiresIn,
          refreshToken: tokenResponse.refreshToken,
        );
      } on MissingRequiredKeysException {
        _clearTokenData();
      }
      notifyListeners();
    } else {
      _toastService.queueToast(
        ToastData(type: ToastType.Warning, title: "Access Token fetch failed! You'll be logged out...")
          ..toastDuration = LogoutWarningDisplayDuration
          ..closeCallback = () {
            _clearTokenData();
            notifyListeners();
          },
      );
    }
  }

  void _startRefreshTokenTimer(DateTime tokenExpireDateTime) {
    if (_refreshTokenTimer != null) {
      _refreshTokenTimer!.cancel();
    }

    final Duration duration = tokenExpireDateTime.difference(DateTime.now());
    _refreshTokenTimer = Timer(duration, () {
      executeSpotifyRefreshTokenRequest(refreshToken: _refreshToken!);
    });
  }

  void _loadTokenData() {
    final accessToken = _storageService.getKey(_AccessTokenStore);
    final tokenExpireEpochMilliseconds = _storageService.getKeyAsInt(_ExpiresInStore);
    final refreshToken = _storageService.getKey(_RefreshTokenStore);

    if (accessToken == null || tokenExpireEpochMilliseconds == null || refreshToken == null) {
      _clearTokenData();
      notifyListeners();
    } else {
      _accessToken = accessToken;
      _expiresIn = DateTime.fromMillisecondsSinceEpoch(tokenExpireEpochMilliseconds);
      _refreshToken = refreshToken;

      _startRefreshTokenTimer(_expiresIn!);
    }
  }

  void _saveTokenData({required String accessToken, required int expiresInSeconds, required String refreshToken}) {
    _storageService.setKey(_AccessTokenStore, accessToken);
    _storageService.setKey(_RefreshTokenStore, refreshToken);

    // Since we are sent the seconds from now when the Token will expire, we need to convert it
    DateTime tokenExpireDateTime = DateTime.now().add(Duration(seconds: expiresInSeconds));
    _storageService.setKey(_ExpiresInStore, tokenExpireDateTime.millisecondsSinceEpoch.toString());

    _accessToken = accessToken;
    _expiresIn = tokenExpireDateTime;
    _refreshToken = refreshToken;

    _startRefreshTokenTimer(tokenExpireDateTime);
  }

  void _clearTokenData() {
    _storageService.removeKey(_AccessTokenStore);
    _storageService.removeKey(_ExpiresInStore);
    _storageService.removeKey(_RefreshTokenStore);

    _accessToken = null;
    _expiresIn = null;
    _refreshToken = null;

    if (_refreshTokenTimer != null) {
      _refreshTokenTimer!.cancel();
      _refreshTokenTimer = null;
    }
  }

  void _refreshStateData() {
    final String now = DateTime.now().toIso8601String();
    final Digest nowEncodedData = sha256.convert(utf8.encode(now));
    _state = nowEncodedData.toString();
  }
}
