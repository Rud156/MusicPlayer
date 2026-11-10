import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/views/artist/artist_view.dart';
import 'package:idk_some_flutter_app/views/home/home_view.dart';
import 'package:idk_some_flutter_app/views/library/library_view.dart';
import 'package:idk_some_flutter_app/views/loader/loader_view.dart';
import 'package:idk_some_flutter_app/views/login/login_view.dart';
import 'package:idk_some_flutter_app/views/playlist/playlist_view.dart';
import 'package:idk_some_flutter_app/views/search/search_view.dart';
import 'package:idk_some_flutter_app/views/track/track_view.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_navigator_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_web_sdk_manager.dart';

class AppRoutes {
  static GoRouter getRoutesData() => GoRouter(
    initialLocation: "/",
    redirect: (BuildContext context, GoRouterState state) {
      TokenService tokenService = TokenService();
      if (tokenService.accessToken == null) {
        return "/login";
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
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return Scaffold(
            body: Stack(
              children: [
                child,

                MWebSdkManager(),

                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: StyleValues.Space200, top: StyleValues.Space200),
                    child: MNavigatorButton(),
                  ),
                ),
              ],
            ),
          );
        },
        routes: [
          GoRoute(
            path: "/home",
            builder: (BuildContext _, GoRouterState _) {
              return const HomeView();
            },
            routes: [
              GoRoute(
                path: "track",
                builder: (BuildContext _, GoRouterState _) {
                  return TrackView();
                },
              ),

              GoRoute(
                path: "playlist",
                builder: (BuildContext _, GoRouterState _) {
                  return PlaylistView();
                },
              ),

              GoRoute(
                path: "artist",
                builder: (BuildContext _, GoRouterState _) {
                  return ArtistView();
                },
              ),

              GoRoute(
                path: "search",
                builder: (BuildContext _, GoRouterState _) {
                  return SearchView();
                },
              ),

              GoRoute(
                path: "library",
                builder: (BuildContext _, GoRouterState _) {
                  return LibraryView();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
