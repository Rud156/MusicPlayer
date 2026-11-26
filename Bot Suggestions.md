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

---

## 2. Memory / Resource Leaks & Lifecycle Bugs

### 🟡 Stale async responses mix into new state
- `ArtistController.fetchMultipleArtists` (called on every track change from `MPlayer`) doesn't cancel or tag earlier requests. Late responses for the previous track's artists get appended to the new list.
- The same pattern applies to album/artist paging if the fetch is started again while requests are in flight.
- **Fix:** Use a request "generation" counter, or `cancelRequests(rpcKey)` before starting again.


---

## 3. Correctness / Crash Risks

### ⚪ Misc
- `ArtistController`: if a page fails, `isFetchingArtistAlbums` stays `true` forever.

---

## 4. Performance

- 🟠 `main.dart` sets `debugRepaintRainbowEnabled = true`. Debug-only, but it makes every debug/profile check misleading. Remove it, or guard it behind a flag.
- 🟠 Full-screen `ImageFiltered` blur (`ABlurImage`, `AImageSwapper`, Search/Album backgrounds) is GPU-heavy and sits inside `ListenableBuilder`s that rebuild often. Decode the background tiny (e.g. 64px; it's blurred anyway), wrap it in a `RepaintBoundary`, and keep it outside rebuilding builders.