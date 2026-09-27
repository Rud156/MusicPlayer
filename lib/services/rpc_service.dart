import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

class RpcService {
  // Constants
  static const int _MinSecondsDelayBetweenRequests = 5;
  static const Duration _NextDuration = Duration(seconds: _MinSecondsDelayBetweenRequests);
  static const int _MaxRequestsPerBatch = 5;

  // Data
  late final Dio _dio;
  late final Queue<RpcData> _rpcQueue;
  late final DateTime _nextExecutionTime;

  void initialize() {
    _dio = Dio();
    _rpcQueue = Queue<RpcData>();
    _nextExecutionTime = DateTime.now();
  }

  void queue({required RpcData rpcData}) {
    _rpcQueue.add(rpcData);

    _checkAndFireRequests();
  }

  void _checkAndFireRequests() {
    final DateTime now = DateTime.now();

    // If we have crossed the time for when we can execute next, fire off requests...
    final int timeCompare = now.compareTo(_nextExecutionTime);
    if (timeCompare == 0 || timeCompare > 0) {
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
        }
      }

      if (_rpcQueue.isNotEmpty) {
        _nextExecutionTime = DateTime.now().add(_NextDuration);
        Timer(_NextDuration, _checkAndFireRequests);
      } else {
        _nextExecutionTime = DateTime.now();
      }
    }
  }

  void _fireGetRequest(RpcData rpcData) async {
    final Response response = await _dio.get(rpcData.url, options: rpcData.urlOptions);
    rpcData.finishedCallback?.call(response);
  }

  void _firePostRequest(RpcData rpcData) async {
    final Response response = await _dio.post(
      rpcData.url,
      data: rpcData.formData ?? rpcData.jsonData,
      options: rpcData.urlOptions,
    );
    rpcData.finishedCallback?.call(response);
  }
}

class RpcData {
  final RpcEnum rpcType;
  final String url;
  FormData? formData;
  Map<String, Object>? jsonData;
  final Options urlOptions;

  ValueChanged<Response<dynamic>>? finishedCallback;

  RpcData({required this.rpcType, required this.url, required this.urlOptions});
}

enum RpcEnum { GET, POST }
