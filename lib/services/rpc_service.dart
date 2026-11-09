import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';

class RpcService {
  // Singleton
  static RpcService? _instance;

  // Private Constructor
  RpcService._() : _nextExecutionTime = DateTime.now();

  // Factory Constructor
  factory RpcService() {
    _instance ??= RpcService._();
    return _instance!;
  }

  // Constants
  static const int _MaxRequestsPerBatch = 5;
  static const double _TimerNearlyEqual = 100;

  // Services
  TokenService? _tokenService;

  // Timers
  Timer? _requestTimer;

  // Data
  late final Dio _dio;
  late final Queue<RpcData> _rpcQueue;
  DateTime _nextExecutionTime;

  void initialize({required TokenService tokenService}) {
    _tokenService = tokenService;

    _dio = Dio();
    _rpcQueue = Queue<RpcData>();
    _nextExecutionTime = DateTime.now();
  }

  void deinitialize() {
    _dio.close(force: true);
    _rpcQueue.clear();

    _tokenService = null;
  }

  Options getDefaultSpotifyHeader() {
    return Options(
      contentType: Headers.jsonContentType,
      headers: {"Authorization": "Bearer ${_tokenService!.accessToken}"},
    );
  }

  Options getCustomSpotifyHeader({required String contentType}) {
    return Options(contentType: contentType, headers: {"Authorization": "Bearer ${_tokenService!.accessToken}"});
  }

  void queue({required RpcData rpcData, bool fireImmediately = false}) {
    // If there is a filter applied remove the other ones that have come in earlier...
    if (rpcData.rpcFilterType != RpcFilterType.None) {
      _rpcQueue.removeWhere((RpcData data) => data.rpcFilterType == rpcData.rpcFilterType);
    }

    _rpcQueue.add(rpcData);
    _checkAndFireRequests(fireImmediately: fireImmediately);
  }

  void _checkAndFireRequests({bool fireImmediately = false}) {
    final DateTime now = DateTime.now();

    // If we have crossed the time for when we can execute next, fire off requests...
    final int timeCompare = now.compareTo(_nextExecutionTime);
    if (timeCompare.isNearlyEqualTo(0, _TimerNearlyEqual) || timeCompare > 0 || fireImmediately) {
      for (int i = 0; i < _MaxRequestsPerBatch; i++) {
        if (_rpcQueue.isEmpty) {
          break;
        }

        final RpcData rpcData = _rpcQueue.removeFirst();
        switch (rpcData.rpcType) {
          case RpcEnum.GET:
            _fireGetRequest(rpcData);
            break;
          case RpcEnum.POST:
            _firePostRequest(rpcData);
            break;
          case RpcEnum.PUT:
            _firePutRequest(rpcData);
            break;
          case RpcEnum.DELETE:
            _fireDeleteRequest(rpcData);
            break;
        }
      }

      if (_rpcQueue.isNotEmpty) {
        _requestTimer?.cancel();
        _requestTimer = Timer(
          const Duration(seconds: 1, milliseconds: StyleValues.AnimDurationXShort),
          _checkAndFireRequests,
        );
      }

      // If it is not empty we cannot blast requests, so we will queue them for the next time we are allowed to fire requests...
      _nextExecutionTime = DateTime.now().add(const Duration(seconds: 1));
    } else {
      debugPrint("RPC request queue is waiting for the next execution time.");
    }
  }

  void _fireGetRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.get(rpcData.url, options: rpcData.urlOptions);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      rpcData.finishedCallback?.call(
        null,
        SpotifyErrorDef(error: SpotifyErrorDetailsDef(status: -1, message: e.toString())),
      );
    }
  }

  void _firePostRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.post(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      rpcData.finishedCallback?.call(
        null,
        SpotifyErrorDef(error: SpotifyErrorDetailsDef(status: -1, message: e.toString())),
      );
    }
  }

  void _firePutRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.put(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      rpcData.finishedCallback?.call(
        null,
        SpotifyErrorDef(error: SpotifyErrorDetailsDef(status: -1, message: e.toString())),
      );
    }
  }

  void _fireDeleteRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.delete(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      rpcData.finishedCallback?.call(
        null,
        SpotifyErrorDef(error: SpotifyErrorDetailsDef(status: -1, message: e.toString())),
      );
    }
  }
}

class RpcData {
  final RpcFilterType rpcFilterType;
  final RpcEnum rpcType;

  final String url;
  final Options urlOptions;

  FormData? formData;
  Map<String, Object>? jsonData;
  String? data;

  void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback;

  RpcData({
    this.rpcFilterType = RpcFilterType.None,
    required this.rpcType,

    required this.url,
    required this.urlOptions,

    this.formData,
    this.jsonData,
    this.data,

    this.finishedCallback,
  });
}

enum RpcEnum { GET, POST, PUT, DELETE }

// These are to be used for filtering out same requests before the batch is sent...
enum RpcFilterType {
  None,

  // Player
  PlayerPlayPause,
  PlayerSetVolume,
  PlayerShuffleState,
  PlayerSeekPosition,

  // Playlists
  TrackToLiked,
}
