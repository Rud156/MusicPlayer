# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Player View](./app_images/PlayerView.png)


TODOs:
- AlbumView:
  - Add a rate limit for fetching tracks
  - Update the artist count to display 2 Artists and then additional +X
  - Move the loader into the ListView
  - For Load More Button display the loader when making an RPC call so the user cannot spam
  - Make the disc on the Disc part spin if a track from the album is playing
  - Find a better way to fetch favorites based on tracks
- ArtistView:
  - Add a loader for the view in the ListView
  - For Load More Button display the loader when making an RPC call so the user cannot spam
  - Show a spinning Disc on the album image if the player is playing a track from that album
- Global:
  - Make a custom History Service
    - All we need to store is the location and the data
    - We can keep using `context.goNamed` since the render should be fast enough
  - Add a Global Keyboard Handler
    - https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
  - Add a Global Mouse Handler
    - https://api.flutter.dev/flutter/services/LogicalKeyboardKey-class.html
- AUnderlineAnimatedText:
  - Update to use a ConstraintBox
  ```
  ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 200),
    child: const Text('A long piece of text'),
  )
  ```
