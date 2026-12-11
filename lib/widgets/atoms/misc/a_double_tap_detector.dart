import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class ADoubleTapDetector extends StatefulWidget {
  final Widget _child;

  final void Function()? _onDoubleTap;
  final void Function()? _onTap;
  final void Function(TapDownDetails)? _onSecondaryTap;

  final HitTestBehavior _behavior;
  final Duration _timeout;

  const ADoubleTapDetector({
    super.key,

    required this._child,

    this._onDoubleTap,
    this._onTap,
    this._onSecondaryTap,

    this._behavior = HitTestBehavior.opaque,
    this._timeout = kDoubleTapTimeout,
  });

  @override
  State<ADoubleTapDetector> createState() => _ADoubleTapDetectorState();
}

class _ADoubleTapDetectorState extends State<ADoubleTapDetector> {
  DateTime? _lastTapTime;

  void _handleGestureDetectorTapped() {
    final DateTime now = DateTime.now();
    final DateTime? lastTime = _lastTapTime;
    final bool isDoubleTap = lastTime != null && now.difference(lastTime) <= widget._timeout;

    if (isDoubleTap) {
      _lastTapTime = null;
      widget._onDoubleTap?.call();
    } else {
      _lastTapTime = now;
      widget._onTap?.call();
    }
  }

  void _handleGestureDetectorSecondaryTapped(TapDownDetails details) {
    widget._onSecondaryTap?.call(details);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget._behavior,
      onTap: _handleGestureDetectorTapped,
      onSecondaryTapDown: _handleGestureDetectorSecondaryTapped,
      child: widget._child,
    );
  }
}
