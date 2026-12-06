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

### Player
- `MWebSdkManager.dispose` → `deactivatePlayerController()` disposes `playerStateModel` notifiers. Sibling widgets (AlbumView, MPlayer and others) then call `removeListener` on already-disposed notifiers. Depending on dispose order, this triggers "used after being disposed" assertions.
- `isPlayingLocally` is never set to `true`, so `MWebPlayerSdk` is never built (Web Playback SDK integration is dead code).