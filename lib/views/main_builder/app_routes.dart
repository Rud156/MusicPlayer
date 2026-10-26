import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/views/home/home_view.dart';
import 'package:idk_some_flutter_app/views/loader/loader_view.dart';
import 'package:idk_some_flutter_app/views/login/login_view.dart';

class AppRoutes {
  static GoRouter getRoutesData() => GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: "/",
        builder: (BuildContext _, GoRouterState _) {
          return const LoaderView();
        },
      ),
      GoRoute(
        path: "/login",
        builder: (BuildContext _, GoRouterState _) {
          return const LoginView();
        },
      ),
      GoRoute(
        path: "/home",
        builder: (BuildContext _, GoRouterState _) {
          return const HomeView();
        },
      ),
    ],
  );
}
