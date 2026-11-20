import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:toastification/toastification.dart';

class MusicPlayerApp extends StatefulWidget {
  final Future<void> Function() onExit;

  const MusicPlayerApp({super.key, required this.onExit});

  @override
  State<MusicPlayerApp> createState() => _MusicPlayerAppState();
}

class _MusicPlayerAppState extends State<MusicPlayerApp> {
  late final AppLifecycleListener _listener;
  final GoRouter _router = AppRoutes.getRoutesData();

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
    _router.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: "Music Player",
        theme: ThemeData(
          colorSchemeSeed: ColorValues.SpotifyMainGray,
          scaffoldBackgroundColor: ColorValues.SpotifyMainGray,
          chipTheme: const ChipThemeData(
            backgroundColor: Colors.transparent,
            selectedColor: Colors.transparent,
            showCheckmark: false,
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
