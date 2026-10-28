import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/views/home/home_view.dart';
import 'package:idk_some_flutter_app/views/loader/loader_view.dart';
import 'package:idk_some_flutter_app/views/login/login_view.dart';

class AppRoutes {
  static GoRouter getRoutesData() => GoRouter(
    initialLocation: "/",
    redirect: (BuildContext context, GoRouterState state) {
      TokenService tokenService = TokenService();
      if (tokenService.accessToken == null) {
        return "/login";
      } else if (tokenService.accessToken != null) {
        if (state.matchedLocation == "/") {
          return "/home";
        }
        return null;
      }
      return null;
    },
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
