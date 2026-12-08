import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:idk_some_flutter_app/utils/common_utils.dart';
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

  Map<String, dynamic> get defaultHeaders => {"Authorization": "Bearer ${_tokenService.accessToken}"};

  // Timers
  Timer? _requestTimer;

  // Store
  late final HiveCacheStore _hiveCacheStore;

  // Data
  late final Dio _dio;
  late final Queue<RpcData> _rpcQueue;
  late final Map<String, RpcData> _activeRequests;
  bool _isRequestsPaused = false;
  ValueNotifier<int> rpcCounter = ValueNotifier(0);

  Future<void> initialize({required TokenService tokenService, required ErrorService errorService}) async {
    _errorService = errorService;
    _tokenService = tokenService;

    _hiveCacheStore = HiveCacheStore(_RpcCacheKey);
    await _hiveCacheStore.openBox();

    _dio = Dio();
    _dio.transformer = FusedTransformer(contentLengthIsolateThreshold: 0);
    _dio.interceptors.add(
      DioCacheInterceptor(options: _getDefaultCacheOptions(const Duration(seconds: ClockUtils.SecondsInMinute * 10))),
    );

    _rpcQueue = Queue<RpcData>();
    _activeRequests = <String, RpcData>{};

    _requestTimer = Timer.periodic(const Duration(milliseconds: ClockUtils.MillisecondsInSecond), (_) {
      _fireRequests();
    });
  }

  Future<void> deinitialize() async {
    _dio.close(force: true);
    _rpcQueue.clear();
    _activeRequests.clear();

    _requestTimer?.cancel();
    _requestTimer = null;

    rpcCounter.dispose();

    await _hiveCacheStore.clean();
    await _hiveCacheStore.close();
  }

  void setRequestsPaused(bool isPaused) {
    _isRequestsPaused = isPaused;

    // On pausing clear the queue...
    if (isPaused) {
      for (final RpcData data in _rpcQueue) {
        data.finishedCallback?.call(
          null,
          SpotifyErrorDef(error: SpotifyErrorDetailsDef(status: -1, message: "Request cancelled"))..rpcData = data,
        );
      }
      _rpcQueue.clear();
    }
  }

  void queue({required RpcData rpcData, bool fireImmediately = false}) {
    // For Cancelling Requests:
    // 1. Have a Key on RpcData for where the request came from so we can remove them when needed... This will be owned by the one making the request...
    // 2. Keep a separate list of active requests so we can cancel them based on the previous call as well...

    // We don't accept new requests when paused...
    if (_isRequestsPaused) {
      return;
    }

    // If there is a filter applied remove the other ones that have come in earlier...
    if (rpcData.rpcFilterType != RpcFilterType.None) {
      _rpcQueue.removeWhere((RpcData data) => data.rpcFilterType == rpcData.rpcFilterType);
    }

    _rpcQueue.add(rpcData);
    if (fireImmediately) {
      _fireRequests();
    }
  }

  void cancelRequests(String rpcKey) {
    // Remove existing requests for the key...
    _rpcQueue.removeWhere((RpcData data) => data.rpcKey == rpcKey);

    // Cancel in-flight requests with the given rpcKey...
    for (final RpcData data in _activeRequests.values) {
      if (data.rpcKey == rpcKey) {
        data.cancelToken.cancel();
      }
    }
    _activeRequests.removeWhere((key, data) => data.rpcKey == rpcKey);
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
      debugPrint("RPC Count: ${rpcCounter.value}");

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
      final CacheOptions cacheOptions = _getDefaultCacheOptions(rpcData.cacheDuration);
      final Options options = cacheOptions.toOptions()
        ..contentType = rpcData.contentType
        ..headers = rpcData.headers ?? defaultHeaders;

      _activeRequests[rpcData.rpcId] = rpcData;
      final Response response = await _dio.get(
        rpcData.url,
        options: options,
        cancelToken: rpcData.cancelToken,
        queryParameters: rpcData.queryParameters,
      );

      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return;
      }

      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
      );
      errorResponse.rpcData = rpcData;
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    } finally {
      _activeRequests.remove(rpcData.rpcId);
    }
  }

  void _firePostRequest(RpcData rpcData) async {
    try {
      final CacheOptions cacheOptions = _getDefaultCacheOptions(rpcData.cacheDuration);
      final Options options = cacheOptions.toOptions()
        ..contentType = rpcData.contentType
        ..headers = rpcData.headers ?? defaultHeaders;

      _activeRequests[rpcData.rpcId] = rpcData;
      final Response response = await _dio.post(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: options,
        cancelToken: rpcData.cancelToken,
        queryParameters: rpcData.queryParameters,
      );

      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return;
      }

      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
      );
      errorResponse.rpcData = rpcData;
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    } finally {
      _activeRequests.remove(rpcData.rpcId);
    }
  }

  void _firePutRequest(RpcData rpcData) async {
    try {
      final CacheOptions cacheOptions = _getDefaultCacheOptions(rpcData.cacheDuration);
      final Options options = cacheOptions.toOptions()
        ..contentType = rpcData.contentType
        ..headers = rpcData.headers ?? defaultHeaders;

      _activeRequests[rpcData.rpcId] = rpcData;
      final Response response = await _dio.put(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: options,
        cancelToken: rpcData.cancelToken,
        queryParameters: rpcData.queryParameters,
      );

      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return;
      }

      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
      );
      errorResponse.rpcData = rpcData;
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    } finally {
      _activeRequests.remove(rpcData.rpcId);
    }
  }

  void _fireDeleteRequest(RpcData rpcData) async {
    try {
      final CacheOptions cacheOptions = _getDefaultCacheOptions(rpcData.cacheDuration);
      final Options options = cacheOptions.toOptions()
        ..contentType = rpcData.contentType
        ..headers = rpcData.headers ?? defaultHeaders;

      _activeRequests[rpcData.rpcId] = rpcData;
      final Response response = await _dio.delete(
        rpcData.url,
        data: rpcData.formData ?? rpcData.jsonData ?? rpcData.data,
        options: options,
        cancelToken: rpcData.cancelToken,
        queryParameters: rpcData.queryParameters,
      );

      _errorService.rpcTokenErrorThresholdUpdate(success: true);
      rpcData.finishedCallback?.call(response, null);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return;
      }

      final SpotifyErrorDef errorResponse = SpotifyErrorDef.fromJson(e.response!.data);
      if (errorResponse.error.status >= HttpStatus.badRequest) {
        _errorService.rpcTokenErrorThresholdUpdate(success: false, error: errorResponse..rpcData = rpcData);
      }
      rpcData.finishedCallback?.call(null, errorResponse);
    } catch (e) {
      final SpotifyErrorDef errorResponse = SpotifyErrorDef(
        error: SpotifyErrorDetailsDef(status: -1, message: e.toString()),
      );
      errorResponse.rpcData = rpcData;
      rpcData.finishedCallback?.call(null, errorResponse);
      _errorService.handleError(errorResponse);
    } finally {
      _activeRequests.remove(rpcData.rpcId);
    }
  }

  CacheOptions _getDefaultCacheOptions(Duration duration) {
    return CacheOptions(
      store: _hiveCacheStore,
      policy: CachePolicy.request,
      maxStale: duration,
      priority: CachePriority.normal,
      allowPostMethod: false,
      hitCacheOnNetworkFailure: false,
    );
  }
}

class RpcData {
  final String rpcId;

  final String rpcKey;
  final CancelToken cancelToken;

  final RpcFilterType rpcFilterType;
  final RpcEnum rpcType;

  final String url;
  final String contentType;
  final Map<String, dynamic>? headers;

  final Duration cacheDuration;

  FormData? formData;
  Map<String, Object>? jsonData;
  String? data;
  Map<String, dynamic>? queryParameters;

  void Function(Response<dynamic>?, SpotifyErrorDef?)? finishedCallback;

  RpcData({
    this.rpcKey = "",
    this.rpcFilterType = RpcFilterType.None,
    required this.rpcType,

    required this.url,

    this.contentType = Headers.jsonContentType,
    this.headers,
    this.cacheDuration = const Duration(seconds: 10),

    this.formData,
    this.jsonData,
    this.data,
    this.queryParameters,

    this.finishedCallback,
  }) : cancelToken = CancelToken(),
       rpcId = CommonUtils.generateQuickId();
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
}
