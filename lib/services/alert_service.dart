import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/molecules/alerts/default_alert.dart';
import 'package:toastification/toastification.dart';

class AlertService {
  // Singleton
  static AlertService? _instance;

  // Private Constructor
  AlertService._();

  // Factory Constructor
  factory AlertService() {
    _instance ??= AlertService._();
    return _instance!;
  }

  // Constants

  // Data
  late final Queue<AlertData> _alertQueue;

  void initialize() {
    _alertQueue = Queue();
  }

  void deinitialize() {
    _alertQueue.clear();
  }

  void queueAlert(AlertData alertData) {
    _alertQueue.add(alertData);
    _checkAndFireAlerts();
  }

  void _checkAndFireAlerts() {
    if (_alertQueue.isEmpty) {
      return;
    }

    final AlertData alertData = _alertQueue.removeFirst();
    _fireDefaultAlert(alertData);
  }

  void _fireDefaultAlert(AlertData alertData) {
    final int alertDuration = alertData.alertDuration;
    final AlertType alertType = alertData.type;
    final String alertTitle = alertData.title;
    final Function()? closeCallback = alertData.closeCallback;
    final Function()? openCallback = alertData.openCallback;

    toastification.showCustom(
      autoCloseDuration: Duration(milliseconds: alertDuration),
      alignment: Alignment.topRight,

      callbacks: ToastificationCallbacks(
        onAutoCompleteCompleted: (value) => _onAlertAutoClosed(value, closeCallback),
        onCloseButtonTap: (value) => _onAlertCloseButtonTap(value, closeCallback),
        onDismissed: (value) => _onAlertDismissed(value, closeCallback),
        onTap: (value) => _onAlertTapped(value, openCallback),
      ),

      builder: (context, holder) => _getDefaultAlert(context, holder, alertType, alertTitle),

      animationDuration: const Duration(milliseconds: StyleValues.AnimDurationShort),
      animationBuilder: (BuildContext context, Animation<double> animation, Alignment alignment, Widget child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  Widget _getDefaultAlert(BuildContext context, ToastificationItem holder, AlertType alertType, String alertTitle) {
    return DefaultAlert.build(context, holder, alertType, alertTitle);
  }

  void _onAlertAutoClosed(ToastificationItem value, Function()? closeCallback) {
    closeCallback?.call();
    _checkAndFireAlerts();
  }

  void _onAlertCloseButtonTap(ToastificationItem value, Function()? closeCallback) {
    closeCallback?.call();
    _checkAndFireAlerts();
  }

  void _onAlertDismissed(ToastificationItem value, Function()? closeCallback) {
    closeCallback?.call();
    _checkAndFireAlerts();
  }

  void _onAlertTapped(ToastificationItem value, Function()? openCallback) {
    openCallback?.call();
    _checkAndFireAlerts();
  }
}

class AlertData {
  final AlertType type;
  final String title;
  final int alertDuration;
  void Function()? closeCallback;
  void Function()? openCallback;

  AlertData({
    required this.type,
    required this.title,
    this.alertDuration = 5 * StyleValues.AnimDurationLong,
    this.closeCallback,
    this.openCallback,
  });
}

enum AlertType {
  Success,
  Error,
  Warning,

  // Add other custom alerts here like when Liked Tracks are updated and stuff...
}
