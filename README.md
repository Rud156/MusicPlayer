# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Player View](./app_images/PlayerView.png)


TODOs:
- [x] AlbumView:
  - [x] Add a rate limit for fetching tracks
  - [x] Update the artist count to display 2 Artists and then additional +X
  - [x] Move the loader into the ListView
  - [x] For Load More Button display the loader when making an RPC call so the user cannot spam
  - [x] Make the disc on the Disc part spin if a track from the album is playing
  - [x] Find a better way to fetch favorites based on tracks
    - [x] Make sure the user can click Favorites and the app does not crash if the data has not loaded
  - [x] Album View Track:
      - [x] Context: Name and Disk will be Spotify Green
      - [x] Is Playing Track: Disk spinning
      - [x] Is not Playing Track: Disk not spinning

- [ ] ArtistView:
  - [x] Add a loader for the view in the ListView
  - [x] For Load More Button display the loader when making an RPC call so the user cannot spam
  - [ ] Show a spinning Disc on the album image if the player is playing a track from that album
  - [ ] Artist View Album:
    - [ ] Context: Name and Disk will be Spotify Green
    - [ ] If there is a track playing from that album it will have a disk on it
      - [ ] The disk will be spinning or not based on if the Player is paused or not

- [x] MContextActionButtonList:
  - [x] This should be able to automatically handle when the list items goes out of view and spawn it the other way

- [x] PlayerView:
  - [x] Add debounce to the slider for the track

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

- [x] AUnderlineAnimatedText:
  - [x] Update to use a ConstraintBox
  ```dart
  ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 200),
    child: const Text('A long piece of text'),
  )
  ```

- [x] ARotatingIcon:
  - [x] Move the controller inside this class


https://pub.dev/packages/animations
Maybe use later
