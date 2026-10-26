import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';

class MusicPlayerApp extends StatefulWidget {
  final Future<void> Function() onExit;

  const MusicPlayerApp({super.key, required this.onExit});

  @override
  State<MusicPlayerApp> createState() => _MusicPlayerAppState();
}

class _MusicPlayerAppState extends State<MusicPlayerApp> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onExitRequested: () async {
        await widget.onExit();
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "Music Player",
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      routerConfig: AppRoutes.getRoutesData(),
    );
  }
}
