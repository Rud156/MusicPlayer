## Performance

2. **`shrinkWrap: true` lists.**
   - The nested `GridView(shrinkWrap: true, NeverScrollable)` at `artist_view.dart` builds every album at once. Each loads a 640px image (`getBestImage`) shown at thumbnail size, which is a large memory spike for big discographies.
   - Use `CustomScrollView` + `SliverGrid`, `getSmallestImage` or `memCacheWidth`, and drop `shrinkWrap`.
3. **Too many rebuilds per poll.**
   - Every `MAlbumViewTrackItem`, `MSearchTrackItem` and `MSearchArtistItem` listens to `isPlaying` and `trackUri` and calls `setState` even when nothing changed. That's N×2 rebuilds per update.
   - AlbumView listens to three notifiers that all fire in the same `updatePlayerState`, so it does three `setState`s.
   - Compare old and new values before calling `setState`
3. **Album and Artist views rebuild everything on each update.** Every page or favorites update recreates the section list, the blur background, and every `GoogleFonts.nunito(...)` `TextStyle`. Move the background out of the `ListenableBuilder` and make the TextStyles `static final`.

## Correctness and logic

- **Pausing doesn't stop the progress timer.** `togglePlayback` doesn't stop or start `_trackProgressTimer`, so progress keeps counting for up to 2 minutes after a pause and doesn't move after resume.
- **Not all album favorites load.** `AlbumController` fetches favorites and track pages at the same time. Favorites stop when they run out of loaded tracks, so tracks on page 2 and later never get their favorite status. `togglePlayPauseAlbum` uses `tracks[0]` and `playAlbumFromTrack` uses `albumDef.value!` without checking for empty or null.
- **Seek slider can assert.** In `MPlayer`, the max is `trackLengthMs` read without listening, and it's 0 when there's no track. The progress timer and polling also overwrite the value while the user drags.
- **Album and artist overlay positions go stale.** They're calculated once in a post-frame callback, so they're wrong after scrolling or resizing. AlbumView also casts `as RenderBox` on a value that can be null.
- **The loader spins forever if the first player-state request fails.** `initialDataLoaded` is only set on 200/204.