import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/widgets/molecules/toasts/default_toast.dart';
import 'package:toastification/toastification.dart';

class ToastService {
  // Singleton
  static ToastService? _instance;

  // Private Constructor
  ToastService._();

  // Factory Constructor
  factory ToastService() {
    _instance ??= ToastService._();
    return _instance!;
  }

  // Constants
  static const int MaxToastDisplayed = 5;

  // Data
  late final Queue<ToastData> _toastQueue;
  late int _currentToastsDisplayed;

  void initialize() {
    _toastQueue = Queue();
    _currentToastsDisplayed = 0;
  }

  void deinitialize() {
    _toastQueue.clear();
  }

  void queueToast(ToastData toastData) {
    _toastQueue.add(toastData);
    _checkAndFireToasts();
  }

  void _checkAndFireToasts() {
    if (_toastQueue.isEmpty || _currentToastsDisplayed >= MaxToastDisplayed) {
      return;
    }

    final ToastData toastData = _toastQueue.removeFirst();
    _fireDefaultToast(toastData);
  }

  void _fireDefaultToast(ToastData toastData) {
    _currentToastsDisplayed += 1;
    final int toastDuration = toastData.toastDuration;
    final ToastType toastType = toastData.type;
    final String toastTitle = toastData.title;
    final Function()? closeCallback = toastData.closeCallback;
    final Function()? openCallback = toastData.openCallback;

    toastification.showCustom(
      autoCloseDuration: Duration(milliseconds: toastDuration),
      alignment: Alignment.topRight,

      callbacks: ToastificationCallbacks(onAutoCompleteCompleted: (value) => _onToastDismissed(closeCallback)),

      builder: (context, holder) => _getDefaultToast(
        context,
        holder,
        toastType,
        toastTitle,
        () => _onToastTapped(openCallback),
        () => _onToastDismissed(closeCallback),
      ),

      animationDuration: const Duration(milliseconds: StyleValues.AnimDurationShort),
      animationBuilder: (BuildContext context, Animation<double> animation, Alignment alignment, Widget child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  Widget _getDefaultToast(
    BuildContext context,
    ToastificationItem holder,
    ToastType toastType,
    String toastTitle,
    void Function()? onToastTapped,
    void Function()? onClosedPressed,
  ) {
    return DefaultToast.build(context, holder, toastType, toastTitle, onToastTapped, onClosedPressed);
  }

  void _onToastDismissed(Function()? closeCallback) {
    closeCallback?.call();

    _currentToastsDisplayed -= 1;
    _checkAndFireToasts();
  }

  void _onToastTapped(Function()? openCallback) {
    openCallback?.call();

    _currentToastsDisplayed -= 1;
    _checkAndFireToasts();
  }
}

class ToastData {
  final ToastType type;
  final String title;
  final int toastDuration;
  void Function()? closeCallback;
  void Function()? openCallback;

  ToastData({
    required this.type,
    required this.title,
    this.toastDuration = 5 * StyleValues.AnimDurationLong,
    this.closeCallback,
    this.openCallback,
  });
}

enum ToastType {
  Success,
  Error,
  Warning,

  // Add other custom toasts here like when Liked Tracks are updated and stuff...
}
