import 'dart:convert';
import 'dart:io';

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
  static const String _ExpiresIn = "ExpiresIn";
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

  void initialize({required StorageService storageService}) {
    _storageService = storageService;
  }

  void executeSpotifyAccessCodeLaunch() async {
    final Uri url = Uri.parse(
      SpotifyUrlService.getAccessCodeUrl(_spotifyClientId, _spotifyScope, _spotifyRedirectUri),
    );
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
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
      _storageService.setKey(_AccessTokenStore, tokenResponse.accessToken);
      _storageService.setKeyAsInt(_ExpiresIn, tokenResponse.expiresIn);
      _storageService.setKey(_RefreshTokenStore, tokenResponse.refreshToken);

      // TODO: Do something with the Token Response...
    } else {
      // TODO: Ask the User to relogin again...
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
      _storageService.setKey(_AccessTokenStore, tokenResponse.accessToken);
      _storageService.setKeyAsInt(_ExpiresIn, tokenResponse.expiresIn);
      _storageService.setKey(_RefreshTokenStore, tokenResponse.refreshToken);

      // TODO: Do something with the Token Response...
    } else {
      // TODO: Try again a couple of times if still fails relogin...
    }
  }
}
