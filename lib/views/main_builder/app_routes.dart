import 'package:flutter/gestures.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/views/playlist/playlist_view.dart';
import 'package:idk_some_flutter_app/views/user_queue/user_queue_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/views/artist/artist_view.dart';
import 'package:idk_some_flutter_app/views/home/home_view.dart';
import 'package:idk_some_flutter_app/views/loader/loader_view.dart';
import 'package:idk_some_flutter_app/views/login/login_view.dart';
import 'package:idk_some_flutter_app/views/album/album_view.dart';
import 'package:idk_some_flutter_app/views/search/search_view.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_logout_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/misc/m_navigator_bar.dart';

sealed class AppRoutes {
  static const String Loader = "loader";
  static const String Login = "login";
  static const String Home = "home";
  static const String Album = "album";
  static const String Artist = "artist";
  static const String Playlist = "playlist";
  static const String Search = "search";
  static const String UserQueue = "queue";

  static GoRouter getRoutesData() => GoRouter(
    initialLocation: "/$Loader",
    refreshListenable: TokenService().isInitialized,
    redirect: (BuildContext context, GoRouterState state) {
      TokenService tokenService = TokenService();
      if (tokenService.accessToken == null) {
        return "/$Login";
      }

      return null;
    },
    routes: [
      GoRoute(
        path: "/$Login",
        name: Login,
        builder: (BuildContext _, GoRouterState _) {
          return const LoginView();
        },
      ),

      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (PointerDownEvent event) {
              if (event.kind != PointerDeviceKind.mouse) {
                return;
              }

              if ((event.buttons & kBackMouseButton) != 0) {
                HistoryService().back(context);
              } else if ((event.buttons & kForwardMouseButton) != 0) {
                HistoryService().forward(context);
              }
            },

            child: Scaffold(
              body: Stack(
                children: [
                  child,

                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: StyleValues.Space200, top: StyleValues.Space200),
                      child: const MLogoutButton(),
                    ),
                  ),

                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: StyleValues.Space200, top: StyleValues.Space200),
                      child: MNavigatorBar(route: state.topRoute?.name),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        routes: [
          GoRoute(
            path: "/$Loader",
            name: Loader,
            builder: (BuildContext _, GoRouterState _) {
              return const LoaderView();
            },
          ),

          GoRoute(
            path: "/$Home",
            name: Home,
            builder: (BuildContext _, GoRouterState _) {
              return const HomeView();
            },

            routes: [
              GoRoute(
                path: "$Album/:id",
                name: Album,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  AlbumLiteDef albumLiteDef;
                  if (state.extra is AlbumLiteDef) {
                    albumLiteDef = state.extra as AlbumLiteDef;
                  } else {
                    albumLiteDef = AlbumLiteDef.fromJson(state.extra as Map<String, dynamic>);
                  }

                  return AlbumView(albumId: id, albumLiteDef: albumLiteDef);
                },
              ),

              GoRoute(
                path: "$Artist/:id",
                name: Artist,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  ArtistDef? artistDef;
                  ArtistLiteDef? artistLiteDef;

                  if (state.extra is ArtistDef) {
                    artistDef = state.extra as ArtistDef;
                  } else if (state.extra is ArtistLiteDef) {
                    artistLiteDef = state.extra as ArtistLiteDef;
                  } else {
                    artistDef = ArtistDef.fromJson(state.extra as Map<String, dynamic>);
                  }

                  return ArtistView(artistId: id, artistDef: artistDef, artistLiteDef: artistLiteDef);
                },
              ),

              GoRoute(
                path: "$Playlist/:id",
                name: Playlist,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  PlaylistLiteDef playlistLiteDef;

                  if (state.extra is PlaylistLiteDef) {
                    playlistLiteDef = state.extra as PlaylistLiteDef;
                  } else {
                    playlistLiteDef = PlaylistLiteDef.fromJson(state.extra as Map<String, dynamic>);
                  }

                  return PlaylistView(playlistId: id, playlistLiteDef: playlistLiteDef);
                },
              ),

              GoRoute(
                path: UserQueue,
                name: UserQueue,
                builder: (BuildContext _, GoRouterState _) {
                  return UserQueueView();
                },
              ),

              GoRoute(
                path: Search,
                name: Search,
                builder: (BuildContext _, GoRouterState state) {
                  final String? query = state.extra as String?;
                  return SearchView(searchQuery: query);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
