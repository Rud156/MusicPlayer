import 'package:material_ui/material_ui.dart';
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
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_logout_button.dart';
import 'package:idk_some_flutter_app/widgets/molecules/misc/m_navigator_bar.dart';
import 'package:idk_some_flutter_app/widgets/molecules/player/m_web_sdk_manager.dart';

sealed class AppRoutes {
  static const String Loader = "loader";
  static const String Login = "login";
  static const String Home = "home";
  static const String Track = "track";
  static const String Playlist = "playlist";
  static const String Album = "album";
  static const String Artist = "artist";
  static const String Search = "search";
  static const String Library = "library";

  static GoRouter getRoutesData() => GoRouter(
    initialLocation: "/$Loader",
    refreshListenable: TokenService(),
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
          return Scaffold(
            body: Stack(
              children: [
                child,

                MWebSdkManager(),

                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: StyleValues.Space200, top: StyleValues.Space200),
                    child: MLogoutButton(),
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
                path: "$Track/:id",
                name: Track,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  return TrackView(trackId: id);
                },
              ),

              GoRoute(
                path: "$Album/:id",
                name: Album,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  return PlaylistView(playlistId: id, isAlbum: true);
                },
              ),

              GoRoute(
                path: "$Playlist/:id",
                name: Playlist,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  return PlaylistView(playlistId: id, isAlbum: false);
                },
              ),

              GoRoute(
                path: "$Artist/:id",
                name: Artist,
                builder: (BuildContext _, GoRouterState state) {
                  final String id = state.pathParameters["id"]!;
                  return ArtistView(artistId: id);
                },
              ),

              GoRoute(
                path: Search,
                name: Search,
                builder: (BuildContext _, GoRouterState _) {
                  return SearchView();
                },
              ),

              GoRoute(
                path: Library,
                name: Library,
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
