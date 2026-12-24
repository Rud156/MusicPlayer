# Music Player

> Just wanted to make a music player while learning Flutter.
> This is my first project in Flutter so there could be a lot of things I could do better but I think this is in a pretty usable state.
> The square aspect ratio was inspired by iPod Classic.

### Screenshots
![Player View](./app_images/PlayerView.png)
<br />
![Album View](./app_images/AlbumView.png)
<br />
![Artist View](./app_images/ArtistView.png)
<br />
![Search View](./app_images/SearchView.png)
<br />
![User Queue](./app_images/UserQueue.png)

#### Requirement of Spotify to use the WebPlayback API you need to have Spotify Premium

### Things supported by the Player:
- Playing Music (Has to be)
- Album, Artist, Searching
- Adding to Queue (Spotify does NOT provide remove Queue)
- Adding Favorites/Saving Albums/Saving Artists
- Switching devices
- OS integration (So can control with keyboard play/pause or with the OS provided buttons in the Notification Panel)
- Support for Taskbar buttons on Windows
- Support Mouse Back and Forward buttons for History
- Support for SpaceBar for Play/Pause

### Why this project was made:
For some reason Spotify on my PC consumes about 1 GB of memory and also takes a decent time to long to boot from a cold boot. Since I don't really use all the features of Spotify I wanted to see if I can build a viable alternative using the public API that is available to users.
As for memory usage for my app usually it sits between 80 to 90. I have seen it go down all the way to 60 sometimes as well after using for a long time.
<img width="1042" height="36" alt="image" src="https://github.com/user-attachments/assets/53e63c31-8dc5-4708-a904-55f7fb87ab69" />
<br />
Since I am using Soloist internally to allow for Spotify playback. Soloist consumes about 40 - 50 MBs. So the total consumption is around 120 MBs


I wanted to make something that uses as minimal memory and non existent CPU usage

> Why not Rust, C++ or something low level?
> I actually was debating quite a bit to use D Lang but then their autocomplete never worked on any of my machines after a lot of trial. I gave up LMAO.
> I am a game dev by profession so I use C++ all day. Kinda wanted something else.
> Rust I don't really like the language. To me it seems more convoluted than it needs to be

I did not really care much about choosing which framework but it needed to satisfy certain requirements:
- Has to relatively memory efficient
- Has to be a framework/language I have NOT used before
- Preferably compiles to native code
- Good/Ok Dev Exp
- Should be able to animate and stuff like that
- Has to be cross platform (Atleast Windows and Linux). Don't use Mac don't care
- Finally a blank app should not use too much memory
<br />
Frameworks considered: DLangUI, Raylib, .dotnet MAUI, Kotlin Multiplatform, QT, Flutter, Electron with Vue/SolidJS, Rust GPUI. So basically nothing was off the table but I was less tending towards C++ and Rust.
<br />
Ended up with Flutter


### How AI was used in the project
- AI in this project was mostly used as a Google Search
- I don't really like GenAI since it is completely built on the concept of Theft and Copyright Infringement... Along with that I have yet to see LLMs produce good code that is not verbose...
- All of the code written in the project is by me
- The only other case I used AI was to let it go ham on my codebase and report me back the bugs it found. There was a lot of false positives but it did provide some good points as well!
- There are 2 functions in `soloist_service.dart` that were generated using AI since I have 0 idea of powershell and process on Linux
  - I do understand what those functions do and how they do it but its not my code


### How to run:
- You will need an `.env` with the following:
  - Put it in the root of the directory
  - Definitely can cut down some of the SPOTIFY_SCOPE requirements. I need to remove some LOL
```
SPOTIFY_CLIENT_ID="<your_client_id>"
SPOTIFY_CLIENT_SECRET="<your_client_secret>"
SPOTIFY_SCOPE="ugc-image-upload user-read-playback-state user-modify-playback-state user-read-currently-playing streaming playlist-read-private playlist-read-collaborative playlist-modify-private playlist-modify-public user-follow-modify user-follow-read user-read-playback-position user-top-read user-read-recently-played user-library-modify user-library-read user-read-email user-read-private"
SPOTIFY_SOLOIST_KEY="<your_soloist_key>"
SPOTIFY_REDIRECT_URI="http://127.0.0.1:3000/spotify_login"
```
- The soloist executable is already there in the `assets` folder but idk if it works with another account
  - If it does not work follow the steps here https://developer.spotify.com/personal/documentation/soloist

### TODOs: (Maybe I'll find time to finish)
https://pub.dev/packages/animations
Maybe use later

- [ ] Respect Spotify Restrictions
- [ ] Currently the Soloist executable leaks memory when running on Windows 11. Find a way to track this and restart the process when it hits threshold
- [ ] Add support for searching and displaying Playlists in the Search View
- [x] For Artist View swap Albums to the top
- [ ] Make it work with Plasma Music Toolbar for Linux
- [x] Increase Windows window height since the height also encompasses the Title Bar
- [ ] Better handle 403 so that we don't get kicked out
- [ ] Better handle Spotify invalid error response so that the app does not freeze or crash when invalid data is received
- [ ] See if I can reduce memory and improve performance even more
- [ ] After the player is paused for a while the Soloist service dies. Find a way to detect that and restart the service when needed
- [ ] Add per route rate limiting


### Made with ❤️ By Rud156