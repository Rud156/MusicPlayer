I reviewed every file in `lib/` except the generated `*.g.dart` files and the simple `data/` classes. Nothing was changed and I didn't run the app or `flutter analyze`, so this is from reading the code. Issues are grouped by severity and each one says where to fix it.

## Critical: crashes or features that stop working

1. **After one HTTP 429 (rate limit), all requests stay paused for good.** In `error_service.dart`, `_rateLimitTimer` is never set back to `null` when it fires. The next 429 sees a non-null timer, so nothing ever un-pauses the requests. Also, `setRequestsPaused(true)` empties the queue without calling the callbacks, so state like `isFetchingArtistAlbums` stays `true` forever.
2. **Network errors throw a second, unhandled error.** In `rpc_service.dart`, `SpotifyErrorDef.fromJson(e.response!.data)` crashes when there's no response (timeouts, connection errors). It also crashes when the body isn't Spotify's error format, e.g. `/api/token` returns `{"error":"invalid_grant"}`. The exception is thrown inside the `on DioException` block, so the `catch (e)` below doesn't catch it and the callback never runs. This is copied four times (GET/POST/PUT/DELETE); one shared helper would fix it once.
3. **Users get logged out for harmless errors.** `rpcTokenErrorThresholdUpdate(success:false)` counts every status ≥ 400, including 404 and 429. Five of those in a row clear the token. For example, `fetchArtistFavorite("")` in `artist_view.dart` sends an empty URI when the route has no `extra`, which returns 400.
4. **`m_web_player_sdk.dart`:**
   - `initState() async` and `dispose() async` break Flutter's rules: they trigger debug asserts, and `super.dispose()` runs late.
   - If the widget is disposed before `OffscreenWebViewSession.create()` finishes, `_webViewController` hasn't been set yet, so `dispose()` throws. The session that finishes creating afterwards is never closed. That's a WebView process left running.
   - The JS sends `"AutoplayFailed"` but Dart checks for `"AutoPlayFailed"`, so that event is never handled.
   - The access token is copied into the JS once, so `getOAuthToken` keeps returning it after it expires (about 1 hour).
   - `destroySpotifyPlayer()` is never called.
   - Nothing ever sets `isPlayingLocally` to `true`, so this widget never actually appears.
5. **`m_web_sdk_manager.dart`:**
   - If it's disposed before the token is ready:
     - the `isInitialized` listener is never removed (the singleton `TokenService` keeps the dead State alive);
     - `deactivatePlayerController()` calls `deinitialize()` on a controller that was never initialized, which throws `LateInitializationError` on `playerStateModel`.
   - When the token later becomes ready, `_playerController!` is null and that crashes too.
6. **`PlayerController` breaks on podcasts, ads, or local files.**
   - `_handlePlaybackTimerUpdated` uses `playerStateDef!.track!` and would throw every second if the timer ran while `track` is null.
   - `PlayerStateModel.updatePlayerState` uses `artists.first`, which throws on an empty list.
   - `MPlayer._handleTrackUriUpdated` uses `track!.artists[0]`, which has the same problem.
7. **Polling never restarts after logout and login.** `_remotePlayerPollTimer` calls `_stopAllTimers()` when the token is null. The `MWebSdkManager` listener removes itself after the first activation, so nothing starts polling again.
8. **Search reads a file path at runtime.** `File(AssetValues.SearchAsset).readAsStringSync()` in `search_controller.dart` only works when the working directory is the repo root, so it fails in release builds. It also blocks the UI thread and ignores `query`. Its `deinitialize` cancels `_SearchControllerRpcKey` instead of `rpcKey`, so it cancels nothing.

## Memory leaks and lifecycle problems

- **`setState` after `await` with no `mounted` check:**
  - `MPlayer._handleAlbumArtUpdated`, which also writes to controller notifiers that may already be disposed.
  - `ArtistView._setupArtistColors`.
  - `LoginView._handleLoginActionFailed`, which is called from async callbacks.
- **Palette race:** when tracks change quickly, an older `ColorScheme.fromImageProvider` result can finish last and overwrite the colors for the current track.
- **No error handling in `ColorUtils.getColorSchemeFromImage`.** A bad or empty URL causes an unhandled async error.
- **A new `HiveCacheStore` per request.** `_getDefaultCacheOptions` builds `HiveCacheStore(_RpcCacheKey)` for every request plus once at startup, so stores and box handles pile up. Create one store and reuse it.
- **Controllers holding an old `PlayerController`.** `AlbumController`, `ArtistController` and every list item store `PlayerService().playerController` once. After deactivate/recreate (logout), they keep using a disposed model.
- **Stale responses merge into new state.**
  - `ArtistController.fetchMultipleArtists` and `AlbumController` paging don't cancel or tag earlier requests. In `MPlayer`, artists from the previous track get appended to `additionalArtists`.
  - `PlayerController._handleIsItemInLibraryFetched` can set the favorite flag for the wrong track.
- **The login server leaks connections.** Requests to paths other than `/spotify_login` (e.g. `/favicon.ico`) never get a response, so they stay open. A login the user abandons keeps the spinner up forever, with no timeout.
- **`ToastService` counter can get stuck.** `_currentToastsDisplayed` only goes down on auto-close or the X button. If a toast is dismissed any other way, the queue fills up and toasts stop showing. The logout toast's `closeCallback` depends on this too.
- **`late final _rpcKeyUid` / `playerStateModel`.** Calling `initialize()` twice throws.

## Performance

1. **Full-screen blur redraws every second.** `ABlurImage` (an `ImageFiltered` blur of sigma 14 over a full-screen network image) shares a paint layer with the per-second progress `ValueListenableBuilder`s in `MPlayer`. Wrap the background in a `RepaintBoundary`, and decode the blurred image small (`memCacheWidth` around 64–128) since it's blurred anyway. The same applies to Album, Artist and Search views and to the `MContextActionButtonList` `BackdropFilter`.
2. **`shrinkWrap: true` lists.**
   - `album_view.dart` and `artist_view.dart` use `shrinkWrap: true` for no reason.
   - The nested `GridView(shrinkWrap: true, NeverScrollable)` at `artist_view.dart` builds every album at once. Each loads a 640px image (`getBestImage`) shown at thumbnail size, which is a large memory spike for big discographies.
   - Use `CustomScrollView` + `SliverGrid`, `getSmallestImage` or `memCacheWidth`, and drop `shrinkWrap`.
3. **Too many rebuilds per poll.**
   - Every `MAlbumViewTrackItem`, `MSearchTrackItem` and `MSearchArtistItem` listens to `isPlaying` and `trackUri` and calls `setState` even when nothing changed. That's N×2 rebuilds per update.
   - AlbumView listens to three notifiers that all fire in the same `updatePlayerState`, so it does three `setState`s.
   - Compare old and new values before calling `setState`.
4. **The whole screen rebuilds on hover.**
   - `MPlayer` hover over the artist name calls `setState` on the whole player, including the blur.
   - `LoginView` calls `setState` on the whole screen on every mouse move, including the `AImageSwapper` blur. Use a `ValueNotifier` with an `AnimatedBuilder` around just the `Transform`.
5. **Album and Artist views rebuild everything on each update.** Every page or favorites update recreates the section list, the blur background, and every `GoogleFonts.nunito(...)` `TextStyle`. Move the background out of the `ListenableBuilder` and make the TextStyles `static final`.
6. **Album art is downloaded twice.** `ColorUtils` uses `NetworkImage`, which bypasses `CustomImageCacheService` and fills the global `ImageCache` with a second copy.
7. **Request batching slows everything down.**
   - All requests wait for a 1-second timer and then go out at most 5 at a time, so play/pause/skip can lag by up to 1 second.
   - `addAlbumToQueue` sends N separate requests, which arrive out of order and trigger rate limits.
   - `fetchMultipleArtists` sends one request per artist.
   - The timer runs even when the app is idle.
8. **Responses are cached to disk.** With `CachePolicy.request`, GET responses (player state, library contains, user data) can be written to the Hive disk cache. That costs disk I/O, can serve stale "is favorite" or player state, and isn't cleared on logout.
9. **`AUnderlineAnimatedText` creates a `GlobalKey` per instance.** That's heavy in long lists. It also calls `setState` inside `didUpdateWidget`, which is redundant. `ArtistView`'s `LoadMore` button uses `UniqueKey()`, which forces it to be recreated on every rebuild.
10. **Rebuilding on every request.** `rpcCounter` updates on every request and rebuilds the logout button. It looks like debug output.

## Correctness and logic

- **Pausing doesn't stop the progress timer.** `togglePlayback` doesn't stop or start `_trackProgressTimer`, so progress keeps counting for up to 2 minutes after a pause and doesn't move after resume.
- **Not all album favorites load.** `AlbumController` fetches favorites and track pages at the same time. Favorites stop when they run out of loaded tracks, so tracks on page 2 and later never get their favorite status. `togglePlayPauseAlbum` uses `tracks[0]` and `playAlbumFromTrack` uses `albumDef.value!` without checking for empty or null.
- **Seek slider can assert.** In `MPlayer`, the max is `trackLengthMs` read without listening, and it's 0 when there's no track. The progress timer and polling also overwrite the value while the user drags.
- **Album and artist overlay positions go stale.** They're calculated once in a post-frame callback, so they're wrong after scrolling or resizing. AlbumView also casts `as RenderBox` on a value that can be null.
- **The loader spins forever if the first player-state request fails.** `initialDataLoaded` is only set on 200/204.
- **Unescaped URL parameters.** The OAuth URL doesn't encode `scope` (which has spaces) or `redirect_uri`. Search `q`, `uris=` and queue `uri=` are also unescaped. Build them with `Uri(queryParameters:)`.
- **Route `extra` handling throws.** It uses try/catch casts, and `state.extra as Map` throws when `extra` is null (deep link or refresh).
- **Duplicate method.** `ArtistController.toggleArtistSaveToLibrary` and `toggleFollowArtist` do the same thing, and `togglePlayPauseArtist` is empty.
- **Unchecked index.** `_handleArtistFavoriteFetched` uses `response!.data[0]` without checking that the list isn't empty.
- **Mute restores to 0.** `toggleMute` can bring the volume back to `previousVolumePercent == 0`.

## Security

- **The client secret ships inside the app.** `.env` is listed in `pubspec.yaml` assets, so the secret is in the app bundle and anyone can extract it. Desktop apps should use Authorization Code with PKCE and no secret.
- **The HTTP cache is a disk file next to the app.** It's a relative `_RpcCache/` folder in the working directory that holds user data and isn't cleared on logout. The image cache isn't cleared on logout either.

## Suggested fix order

1. ErrorService timer reset, RpcService null-safety and error classification (Critical 1–3).
2. WebView and SDK manager lifecycle (Critical 4–5).
3. `mounted` checks and stale-response guards.
4. `RepaintBoundary` and small decodes for the blur backgrounds, plus replacing the `shrinkWrap` lists with slivers.
5. Removing the per-request `HiveCacheStore`, then the rest.

I can't edit files in this mode. Switch to an agent that can make changes if you want any of these fixed.