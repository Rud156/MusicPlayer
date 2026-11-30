import 'package:idk_some_flutter_app/services/custom_image_cache_service.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:idk_some_flutter_app/services/error_service.dart';
import 'package:idk_some_flutter_app/services/last_fm_service.dart';
import 'package:idk_some_flutter_app/services/login_server_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:idk_some_flutter_app/services/search_service.dart';
import 'package:idk_some_flutter_app/services/storage_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/services/token_service.dart';
import 'package:idk_some_flutter_app/services/track_service.dart';
import 'package:idk_some_flutter_app/services/user_service.dart';
import 'package:idk_some_flutter_app/views/main_builder/music_player_app.dart';

Future<void> main() async {
  // Debug Settings for Flutter Rendering...
  // debugRepaintRainbowEnabled = true;

  WidgetsFlutterBinding.ensureInitialized();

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
  final TrackService trackService = TrackService();
  final PlaylistService playlistService = PlaylistService();
  final PlayerService playerService = PlayerService();
  final SearchService searchService = SearchService();
  final LastFmService lastFmService = LastFmService();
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
  trackService.initialize(rpcService: rpcService);
  playlistService.initialize(rpcService: rpcService);
  playerService.initialize(rpcService: rpcService);
  searchService.initialize(rpcService: rpcService);
  lastFmService.initialize(rpcService: rpcService);
  userService.initialize(rpcService: rpcService);

  // Run The App
  runApp(
    MusicPlayerApp(
      onExit: () async {
        userService.deinitialize();
        lastFmService.deinitialize();
        searchService.deinitialize();
        playerService.deinitialize();
        playlistService.deinitialize();
        trackService.deinitialize();
        artistService.deinitialize();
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
