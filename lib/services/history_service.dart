import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HistoryService {
  // Singleton
  static HistoryService? _instance;

  // Private Constructor
  HistoryService._();

  // Factory Constructor
  factory HistoryService() {
    _instance ??= HistoryService._();
    return _instance!;
  }

  // Data
  List<HistoryData> history = [];

  void initialize() {}

  void deinitialize() {}

  void goNamed(BuildContext context, String appRoute, {Map<String, String>? pathParameters, dynamic extra}) {
    history = [];
    history.add(HistoryData(appRoute: appRoute, pathParameters: pathParameters, extra: extra));

    if (pathParameters != null) {
      context.goNamed(appRoute, pathParameters: pathParameters, extra: extra);
    } else {
      context.goNamed(appRoute, extra: extra);
    }
  }

  void pushNamed(BuildContext context, String appRoute, {Map<String, String>? pathParameters, dynamic extra}) {
    history.add(HistoryData(appRoute: appRoute, pathParameters: pathParameters, extra: extra));

    if (pathParameters != null) {
      context.goNamed(appRoute, pathParameters: pathParameters, extra: extra);
    } else {
      context.goNamed(appRoute, extra: extra);
    }
  }

  void pop(BuildContext context) {
    final HistoryData? last = history.isNotEmpty ? history.removeLast() : null;
    if (last == null) {
      return;
    }

    if (last.pathParameters != null) {
      context.goNamed(last.appRoute, pathParameters: last.pathParameters!, extra: last.extra);
    } else {
      context.goNamed(last.appRoute, extra: last.extra);
    }
  }
}

class HistoryData {
  final String appRoute;
  final Map<String, String>? pathParameters;
  final dynamic extra;

  HistoryData({required this.appRoute, this.pathParameters, this.extra});
}
