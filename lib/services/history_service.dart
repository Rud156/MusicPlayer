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
  List<HistoryData> backHistory = [];
  List<HistoryData> forwardHistory = [];

  void initialize() {}

  void deinitialize() {}

  void goNamed(BuildContext context, String appRoute, {Map<String, String>? pathParameters, dynamic extra}) {
    // Don't navigate to the same page...
    final HistoryData? currentPageHistory = backHistory.isNotEmpty ? backHistory.last : null;
    if (currentPageHistory != null && currentPageHistory.appRoute == appRoute) {
      return;
    }

    // When we go forward somewhere we clear the previous Forward history...
    forwardHistory = [];
    backHistory = [];
    backHistory.add(HistoryData(appRoute: appRoute, pathParameters: pathParameters, extra: extra));

    if (pathParameters != null) {
      context.goNamed(appRoute, pathParameters: pathParameters, extra: extra);
    } else {
      context.goNamed(appRoute, extra: extra);
    }
  }

  void pushNamed(BuildContext context, String appRoute, {Map<String, String>? pathParameters, dynamic extra}) {
    // Don't navigate to the same page...
    final HistoryData? currentPageHistory = backHistory.isNotEmpty ? backHistory.last : null;
    if (currentPageHistory != null && currentPageHistory.appRoute == appRoute) {
      return;
    }

    // When we go forward somewhere we clear the previous Forward history...
    forwardHistory = [];
    backHistory.add(HistoryData(appRoute: appRoute, pathParameters: pathParameters, extra: extra));

    if (pathParameters != null) {
      context.goNamed(appRoute, pathParameters: pathParameters, extra: extra);
    } else {
      context.goNamed(appRoute, extra: extra);
    }
  }

  void back(BuildContext context) {
    if (backHistory.length <= 1) {
      return;
    }

    final HistoryData? currentPageHistory = backHistory.isNotEmpty ? backHistory.removeLast() : null;
    if (currentPageHistory == null) {
      return;
    }

    // When we go back we add the current page to the forward history...
    forwardHistory.add(currentPageHistory);

    // Get the previous page from the back history to navigate to it...
    final HistoryData previousPage = backHistory.last;
    if (previousPage.pathParameters != null) {
      context.goNamed(previousPage.appRoute, pathParameters: previousPage.pathParameters!, extra: previousPage.extra);
    } else {
      context.goNamed(previousPage.appRoute, extra: previousPage.extra);
    }
  }

  void forward(BuildContext context) {
    if (forwardHistory.isEmpty) {
      return;
    }

    final HistoryData nextPageHistory = forwardHistory.removeLast();

    // Add the next page to the back history...
    backHistory.add(nextPageHistory);

    if (nextPageHistory.pathParameters != null) {
      context.goNamed(
        nextPageHistory.appRoute,
        pathParameters: nextPageHistory.pathParameters!,
        extra: nextPageHistory.extra,
      );
    } else {
      context.goNamed(nextPageHistory.appRoute, extra: nextPageHistory.extra);
    }
  }
}

class HistoryData {
  final String appRoute;
  final Map<String, String>? pathParameters;
  final dynamic extra;

  HistoryData({required this.appRoute, this.pathParameters, this.extra});
}
