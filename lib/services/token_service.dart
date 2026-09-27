import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:idk_some_flutter_app/data/common/env_def.dart';
import 'package:idk_some_flutter_app/data/spotify/spotify_access_responses_def.dart';
import 'package:idk_some_flutter_app/services/spotify_url_service.dart';
import 'package:idk_some_flutter_app/services/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';

class TokenService {
  // Token Storage Constants
  static const String _AccessTokenStore = "AccessToken";
  static const String _ExpiresInStore = "ExpiresIn";
  static const String _RefreshTokenStore = "RefreshToken";

  // Spotify Configs...
  final String _spotifyClientId = dotenv.get(EnvDef.spotifyClientId);
  final String _spotifyClientSecret = dotenv.get(EnvDef.spotifyClientSecret);
  final String _spotifyRedirectUri = dotenv.get(EnvDef.spotifyRedirectUri);
  final String _spotifyScope = dotenv.get(EnvDef.spotifyScope);

  // Url fetcher for this service...
  final Dio _dio = Dio();

  // Services
  late final StorageService _storageService;

  // Data
  late final String _accessToken;
  late final String _refreshToken;
  late final DateTime _expiresIn;
  late final String _state;

  // Properties
  String get accessToken => _accessToken;

  String get refreshToken => _refreshToken;

  DateTime get expiresIn => _expiresIn;

  Future<void> initialize({required StorageService storageService}) async {
    _storageService = storageService;

    final String now = DateTime.now().toIso8601String();
    final Digest nowEncodedData = sha256.convert(utf8.encode(now));
    _state = nowEncodedData.toString();

    await _loadTokenData();
  }

  void executeSpotifyAccessCodeLaunch() async {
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

  void executeSpotifyAccessTokenRequest(String code) async {
    final String authString = "$_spotifyClientId:$_spotifyClientSecret";
    final String encodedAuthString = base64.encode(utf8.encode(authString));

    final FormData formBody = FormData.fromMap({
      "code": code,
      "redirect_uri": _spotifyRedirectUri,
      "grant_type": "authorization_code",
    });
    final Response response = await _dio.post(
      SpotifyUrlService.accessTokenUrl,
      data: formBody,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
    );
    if (response.statusCode == HttpStatus.ok) {
      final SpotifyAccessTokenResponse tokenResponse = SpotifyAccessTokenResponse.fromJson(
        response.data,
      );

      _saveTokenData(
        tokenResponse.accessToken,
        tokenResponse.expiresIn,
        tokenResponse.refreshToken,
      );
      // TODO: Do something with the Token Response...
    } else {
      // TODO: Ask the User to relogin again...
      // Tell them it failed then click a button to go back to home...
    }
  }

  void executeSpotifyRefreshTokenRequest({required String refreshToken}) async {
    final String authString = "$_spotifyClientId:$_spotifyClientSecret";
    final String encodedAuthString = base64.encode(utf8.encode(authString));

    final FormData formBody = FormData.fromMap({
      "refresh_token": refreshToken,
      "grant_type": "refresh_token",
      "client_id": _spotifyClientId,
    });
    final Response response = await _dio.post(
      SpotifyUrlService.accessTokenUrl,
      data: formBody,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {"Authorization": "Basic $encodedAuthString"},
      ),
    );

    if (response.statusCode == HttpStatus.ok) {
      final SpotifyAccessTokenResponse tokenResponse = SpotifyAccessTokenResponse.fromJson(
        response.data,
      );
      _saveTokenData(
        tokenResponse.accessToken,
        tokenResponse.expiresIn,
        tokenResponse.refreshToken,
      );

      // TODO: Do something with the Token Response...
    } else {
      // TODO: Try again a couple of times if still fails relogin...
      // Preferably show a toast with an action button to login before the timer runs out...
    }
  }

  Future<void> _loadTokenData() async {
    final accessToken = await _storageService.getKey(_AccessTokenStore);
    final expiresIn = await _storageService.getKeyAsInt(_ExpiresInStore);
    final refreshToken = await _storageService.getKey(_RefreshTokenStore);

    if (accessToken == null || expiresIn == null || refreshToken == null) {
      // TODO: Ask the user to login again...
    } else {
      _accessToken = accessToken;
      _expiresIn = DateTime.now().add(Duration(seconds: expiresIn));
      _refreshToken = refreshToken;
    }
  }

  void _saveTokenData(String accessToken, int expiresIn, String refreshToken) {
    _storageService.setKey(_AccessTokenStore, accessToken);
    _storageService.setKeyAsInt(_ExpiresInStore, expiresIn);
    _storageService.setKey(_RefreshTokenStore, refreshToken);

    _accessToken = accessToken;
    _expiresIn = DateTime.now().add(Duration(seconds: expiresIn));
    _refreshToken = refreshToken;
  }
}
