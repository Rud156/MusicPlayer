import 'dart:io';

import 'package:flutter_media_session/flutter_media_session.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/custom_image_cache_service.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/services/soloist_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:idk_some_flutter_app/services/error_service.dart';
import 'package:idk_some_flutter_app/services/login_server_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/search_service.dart';
import 'package:idk_some_flutter_app/services/storage_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/views/main_builder/music_player_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows) {
    await FlutterMediaSession().setAppId(SpotifyItemTypesDef.AppId);

    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
      FlutterMediaSession().setAppId(
        SpotifyItemTypesDef.AppId,
        displayName: SpotifyItemTypesDef.AppName,
        iconPath: AssetValues.LogoPath,
      );
    });
  }

  // Load Environment File
  await dotenv.load();

  // Create All Services
  final RpcService rpcService = RpcService();
  final StorageService storageService = StorageService();
  final CustomImageCacheService customImageCacheService = CustomImageCacheService();
  final ToastService toastService = ToastService();
  final ErrorService errorService = ErrorService();
  final HistoryService historyService = HistoryService();
  final TokenService tokenService = TokenService();
  final LoginServerService loginServerService = LoginServerService();
  final AlbumService albumService = AlbumService();
  final ArtistService artistService = ArtistService();
  final PlaylistService playlistService = PlaylistService();
  final PlayerService playerService = PlayerService();
  final SearchService searchService = SearchService();
  final SoloistService soloistService = SoloistService();
  final UserService userService = UserService();

  // Initialize All Services
  await rpcService.initialize(tokenService: tokenService, errorService: errorService);
  await storageService.initialize();
  customImageCacheService.initialize();
  toastService.initialize();
  errorService.initialize(toastService: toastService, tokenService: tokenService, rpcService: rpcService);
  historyService.initialize();
  tokenService.initialize(storageService: storageService, rpcService: rpcService, toastService: toastService);
  // Now we can initialize all the other services
  loginServerService.initialize(tokenService: tokenService);
  albumService.initialize(rpcService: rpcService);
  artistService.initialize(rpcService: rpcService);
  playlistService.initialize(rpcService: rpcService);
  playerService.initialize(rpcService: rpcService, tokenService: tokenService);
  searchService.initialize(rpcService: rpcService);
  soloistService.initialize(toastService: toastService, tokenService: tokenService);
  userService.initialize(rpcService: rpcService);

  // Run The App
  runApp(
    MusicPlayerApp(
      onExit: () async {
        userService.deinitialize();
        await soloistService.deinitialize();
        searchService.deinitialize();
        await playerService.deinitialize();
        artistService.deinitialize();
        playlistService.deinitialize();
        albumService.deinitialize();
        loginServerService.deinitialize();
        tokenService.deinitialize();
        historyService.deinitialize();
        errorService.deinitialize();
        toastService.deinitialize();
        await customImageCacheService.deinitialize();
        await storageService.deinitialize();
        await rpcService.deinitialize();
      },
    ),
  );
}
