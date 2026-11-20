# Music Player

> Just wanted to make a music player while learning Flutter

![Album View](./app_images/AlbumView.png)
![Artist View](./app_images/ArtistView.png)
![Player View](./app_images/PlayerView.png)


TODOs:
- AlbumView:
  - Add a rate limit for fetching tracks
  - Update the artist count to display 2 Artists and then additional +X
- AUnderlineAnimatedText:
  - Update to use a ConstraintBox
  ```
  ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 200),
    child: const Text('A long piece of text'),
  )
  ```