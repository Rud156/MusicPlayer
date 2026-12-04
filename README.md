# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Player View](./app_images/PlayerView.png)


TODOs:

- [ ] Global:
  - [x] Make a custom History Service
    - [x] All we need to store is the location and the data
    - [x] We can keep using `context.goNamed` since the render should be fast enough
  - [x] Add a Global Keyboard Handler (Made it specific to Player for now)
    - [x] https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
  - [x] Add a Global Mouse Handler
    - [x] https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
  - [x] Add consistency between handling what it means for an item to be in Context, Playing and stuff
  - [ ] Maybe switch to  Authorization Code with PKCE and no secret
  - [ ] Update to better handle query parameters. Use Dio's Query Parameters data
  - [x] Check for all cases of `playerStateDef!` since when going through Search it can be `null`

https://pub.dev/packages/animations
https://pub.dev/packages/flutter_media_session
Maybe use later
