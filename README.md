# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Player View](./app_images/PlayerView.png)


TODOs:

- [ ] SearchView:
  - [ ] Display list as 2 track, 2 albums, 2 artists and 2 playlists...
  - [ ] Tracks:
    - [ ] Context: Name and Disk will be Spotify Green
    - [ ] Is Playing Track: Disk spinning
    - [ ] Is Paused Track: Disk not spinning
    - [ ] In both cases the Disk is on top of the Album Art
  - [ ] Albums:
    - [ ] Context: Name and Disk will be Spotify Green
    - [ ] Make the Album Art big
    - [ ] Disk in one corner of the Album Art
    - [ ] Is playing track from album - Disk spinning
    - [ ] Is paused on track from album - Disk not spinning
  - [ ] Artists:
    - [ ] Context: Name and Disk will be Spotify Green
    - [ ] Is Playing Track: Disk spinning
    - [ ] Is Paused Track: Disk not spinning
    - [ ] In both cases the Disk is after the name of the artist

- [ ] Global:
  - [ ] Make a custom History Service
    - [ ] All we need to store is the location and the data
    - [ ] We can keep using `context.goNamed` since the render should be fast enough
  - [ ] Add a Global Keyboard Handler
    - [ ] https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
  - [ ] Add a Global Mouse Handler
    - [ ] https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
  - [ ] Add consistency between handling what it means for an item to be in Context, Playing and stuff
  - [ ] Maybe switch to  Authorization Code with PKCE and no secret
  - [ ] Update to better handle query parameters. Use Dio's Query Parameters data

https://pub.dev/packages/animations
Maybe use later
