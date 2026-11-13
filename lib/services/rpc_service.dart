import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/error_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class RpcService {
  // Singleton
  static RpcService? _instance;

  // Private Constructor
  RpcService._();

  // Factory Constructor
  factory RpcService() {
    _instance ??= RpcService._();
    return _instance!;
  }

  // Constants
  static const String _RpcCacheKey = "_RpcCache";
  static const int _MaxRequestsPerBatch = 5;

  // Services
  late final ErrorService _errorService;
  late final TokenService _tokenService;

  // Timers
  Timer? _requestTimer;

  // Data
  late final Dio _dio;
  late final Queue<RpcData> _rpcQueue;
  bool _isRequestsPaused = false;
  ValueNotifier<int> rpcCounter = ValueNotifier(0);

  void initialize({required TokenService tokenService, required ErrorService errorService}) {
    _errorService = errorService;
    _tokenService = tokenService;

    _dio = Dio();
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          // TODO: Move this cache store out since we need to clear the store if we get logged out...
          store: HiveCacheStore(_RpcCacheKey),
          policy: CachePolicy.request,
          // TODO: Once we have Playlists and Search. We need to add additional options to RPC Data for Caching...
          maxStale: const Duration(seconds: ClockUtils.SecondsInMinute * 60),
          priority: CachePriority.normal,
        ),
      ),
    );

    _rpcQueue = Queue<RpcData>();

    _requestTimer = Timer.periodic(const Duration(milliseconds: ClockUtils.MillisecondsInSecond), (_) {
      _fireRequests();
    });
  }

  void deinitialize() {
    _dio.close(force: false);
    _rpcQueue.clear();

    _requestTimer?.cancel();
    _requestTimer = null;
  }

  void setRequestsPaused(bool isPaused) {
    _isRequestsPaused = isPaused;
  }

  Options getDefaultSpotifyHeader() {
    return Options(
      contentType: Headers.jsonContentType,
      headers: {"Authorization": "Bearer ${_tokenService.accessToken}"},
    );
  }

  Options getCustomSpotifyHeader({required String contentType}) {
    return Options(contentType: contentType, headers: {"Authorization": "Bearer ${_tokenService.accessToken}"});
  }

  void queue({required RpcData rpcData, bool fireImmediately = false}) {
    // If there is a filter applied remove the other ones that have come in earlier...
    if (rpcData.rpcFilterType != RpcFilterType.None) {
      _rpcQueue.removeWhere((RpcData data) => data.rpcFilterType == rpcData.rpcFilterType);
    }

    _rpcQueue.add(rpcData);
    if (fireImmediately) {
      _fireRequests();
    }
  }

  void _fireRequests() {
    if (_rpcQueue.isEmpty || _isRequestsPaused) {
      return;
    }

    for (int i = 0; i < _MaxRequestsPerBatch; i++) {
      if (_rpcQueue.isEmpty) {
        break;
      }

      rpcCounter.value += 1;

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
  }

  void _fireGetRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.get(rpcData.url, options: rpcData.urlOptions);
      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
        rpcData: rpcData,
      );
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    }
  }

  void _firePostRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.post(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
        rpcData: rpcData,
      );
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    }
  }

  void _firePutRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.put(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
        rpcData: rpcData,
      );
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    }
  }

  void _fireDeleteRequest(RpcData rpcData) async {
    try {
      final Response response = await _dio.delete(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: rpcData.urlOptions,
      );
      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
        rpcData: rpcData,
      );
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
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
