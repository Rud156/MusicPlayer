# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Player View](./app_images/PlayerView.png)

https://pub.dev/packages/animations
https://pub.dev/packages/flutter_media_session
Maybe use later



### 5. Unknown Spotify device types break player state parsing
- `data/player/device_def.dart`: `DeviceType` only has `Computer`, `Smartphone` and `Speaker`. Spotify also returns `TV`, `AVR`, `STB`, `AudioDongle`, `GameConsole`, `CastVideo`, `CastAudio`, `Automobile`, `Tablet` and others. `$enumDecode` throws on these, so the whole player state fails to parse.
- `DeviceDef.id` can be `null` (restricted devices). It is defaulted to `""` and then sent as `?device_id=`, which returns a 400.
- **Fix:** Add `unknownEnumValue: DeviceType.Unknown` and send `device_id` only when it is not empty.

---

## 🟠 Functional Bugs
- `MSearchTrackItem._isFavorited` always starts as `false` and is never fetched from the library, so the heart icon is wrong for tracks you already liked.
- 
### Player
- `MWebSdkManager.dispose` → `deactivatePlayerController()` disposes `playerStateModel` notifiers. Sibling widgets (AlbumView, MPlayer and others) then call `removeListener` on already-disposed notifiers. Depending on dispose order, this triggers "used after being disposed" assertions.
- `isPlayingLocally` is never set to `true`, so `MWebPlayerSdk` is never built (Web Playback SDK integration is dead code).