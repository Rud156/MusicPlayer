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
      // TokenService tokenService = TokenService();
      // if (tokenService.accessToken == null) {
      //   return "/login";
      // } else {
      //   // Redirect back to the same place where the user was...
      //   // Ideally this should never happen...
      //   assert(false, "User has an access token but is being redirected.");
      //   return state.path;
      // }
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
