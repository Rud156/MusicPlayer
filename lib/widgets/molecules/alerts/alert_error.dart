import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

sealed class AlertError {
  static Widget build(BuildContext context, ToastificationItem holder) {
    throw UnimplementedError();
  }
}
