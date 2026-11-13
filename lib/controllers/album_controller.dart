import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_error_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:material_ui/material_ui.dart';

class AlbumController {
  // TODO: Remove this later on...
  final String tempJson =
      '{"id":"0mlVRocxtsFGfvc42j1bJ7","name":"TVアニメ「Re:ゼロから始める異世界生活」2nd season 後期エンディングテーマ「Believe in you」","album_type":"single","images":[{"url":"https://i.scdn.co/image/ab67616d0000b273a231e68ed58998dd325ad803","width":640,"height":640},{"url":"https://i.scdn.co/image/ab67616d00001e02a231e68ed58998dd325ad803","width":300,"height":300},{"url":"https://i.scdn.co/image/ab67616d00004851a231e68ed58998dd325ad803","width":64,"height":64}],"total_tracks":4,"release_date":"2021-03-03T00:00:00.000","artists":[{"id":"1QduecpnkRXRXtbFdEYZRC","name":"nonoc","uri":"spotify:artist:1QduecpnkRXRXtbFdEYZRC","external_urls":{"spotify":"https://open.spotify.com/artist/1QduecpnkRXRXtbFdEYZRC"},"href":"https://api.spotify.com/v1/artists/1QduecpnkRXRXtbFdEYZRC"},{"id":"78oRR9sySF2gaUSNJMADAJ","name":"Re:ZERO Music","uri":"spotify:artist:78oRR9sySF2gaUSNJMADAJ","external_urls":{"spotify":"https://open.spotify.com/artist/78oRR9sySF2gaUSNJMADAJ"},"href":"https://api.spotify.com/v1/artists/78oRR9sySF2gaUSNJMADAJ"}],"restrictions":null,"uri":"spotify:album:0mlVRocxtsFGfvc42j1bJ7","tracks":{"href":"https://api.spotify.com/v1/albums/0mlVRocxtsFGfvc42j1bJ7/tracks?offset=0&limit=50","next":"","previous":"","items":[{"id":"7sUlA1ZInPCXyjjXrbdxvB","name":"Believe in you","disc_number":1,"track_number":1,"artists":[{"id":"1QduecpnkRXRXtbFdEYZRC","name":"nonoc","uri":"spotify:artist:1QduecpnkRXRXtbFdEYZRC","external_urls":{"spotify":"https://open.spotify.com/artist/1QduecpnkRXRXtbFdEYZRC"},"href":"https://api.spotify.com/v1/artists/1QduecpnkRXRXtbFdEYZRC"},{"id":"78oRR9sySF2gaUSNJMADAJ","name":"Re:ZERO Music","uri":"spotify:artist:78oRR9sySF2gaUSNJMADAJ","external_urls":{"spotify":"https://open.spotify.com/artist/78oRR9sySF2gaUSNJMADAJ"},"href":"https://api.spotify.com/v1/artists/78oRR9sySF2gaUSNJMADAJ"}],"duration_ms":279333,"explicit":false,"is_playable":true,"uri":"spotify:track:7sUlA1ZInPCXyjjXrbdxvB","restrictions":null,"external_urls":{"spotify":"https://open.spotify.com/track/7sUlA1ZInPCXyjjXrbdxvB"},"href":"https://api.spotify.com/v1/tracks/7sUlA1ZInPCXyjjXrbdxvB"},{"id":"7AqNddDKRGIGA8SekJ4HhN","name":"ヒトリイロ","disc_number":1,"track_number":2,"artists":[{"id":"1QduecpnkRXRXtbFdEYZRC","name":"nonoc","uri":"spotify:artist:1QduecpnkRXRXtbFdEYZRC","external_urls":{"spotify":"https://open.spotify.com/artist/1QduecpnkRXRXtbFdEYZRC"},"href":"https://api.spotify.com/v1/artists/1QduecpnkRXRXtbFdEYZRC"},{"id":"78oRR9sySF2gaUSNJMADAJ","name":"Re:ZERO Music","uri":"spotify:artist:78oRR9sySF2gaUSNJMADAJ","external_urls":{"spotify":"https://open.spotify.com/artist/78oRR9sySF2gaUSNJMADAJ"},"href":"https://api.spotify.com/v1/artists/78oRR9sySF2gaUSNJMADAJ"}],"duration_ms":217733,"explicit":false,"is_playable":true,"uri":"spotify:track:7AqNddDKRGIGA8SekJ4HhN","restrictions":null,"external_urls":{"spotify":"https://open.spotify.com/track/7AqNddDKRGIGA8SekJ4HhN"},"href":"https://api.spotify.com/v1/tracks/7AqNddDKRGIGA8SekJ4HhN"},{"id":"1u6dulfrX8KVooHx6NXKPg","name":"Believe in you - instrumental","disc_number":1,"track_number":3,"artists":[{"id":"1QduecpnkRXRXtbFdEYZRC","name":"nonoc","uri":"spotify:artist:1QduecpnkRXRXtbFdEYZRC","external_urls":{"spotify":"https://open.spotify.com/artist/1QduecpnkRXRXtbFdEYZRC"},"href":"https://api.spotify.com/v1/artists/1QduecpnkRXRXtbFdEYZRC"},{"id":"78oRR9sySF2gaUSNJMADAJ","name":"Re:ZERO Music","uri":"spotify:artist:78oRR9sySF2gaUSNJMADAJ","external_urls":{"spotify":"https://open.spotify.com/artist/78oRR9sySF2gaUSNJMADAJ"},"href":"https://api.spotify.com/v1/artists/78oRR9sySF2gaUSNJMADAJ"}],"duration_ms":279300,"explicit":false,"is_playable":true,"uri":"spotify:track:1u6dulfrX8KVooHx6NXKPg","restrictions":null,"external_urls":{"spotify":"https://open.spotify.com/track/1u6dulfrX8KVooHx6NXKPg"},"href":"https://api.spotify.com/v1/tracks/1u6dulfrX8KVooHx6NXKPg"},{"id":"2l695Y4yzjDf0DTQwFcHqb","name":"ヒトリイロ - instrumental","disc_number":1,"track_number":4,"artists":[{"id":"1QduecpnkRXRXtbFdEYZRC","name":"nonoc","uri":"spotify:artist:1QduecpnkRXRXtbFdEYZRC","external_urls":{"spotify":"https://open.spotify.com/artist/1QduecpnkRXRXtbFdEYZRC"},"href":"https://api.spotify.com/v1/artists/1QduecpnkRXRXtbFdEYZRC"},{"id":"78oRR9sySF2gaUSNJMADAJ","name":"Re:ZERO Music","uri":"spotify:artist:78oRR9sySF2gaUSNJMADAJ","external_urls":{"spotify":"https://open.spotify.com/artist/78oRR9sySF2gaUSNJMADAJ"},"href":"https://api.spotify.com/v1/artists/78oRR9sySF2gaUSNJMADAJ"}],"duration_ms":217733,"explicit":false,"is_playable":true,"uri":"spotify:track:2l695Y4yzjDf0DTQwFcHqb","restrictions":null,"external_urls":{"spotify":"https://open.spotify.com/track/2l695Y4yzjDf0DTQwFcHqb"},"href":"https://api.spotify.com/v1/tracks/2l695Y4yzjDf0DTQwFcHqb"}]},"copyrights":[{"text":"長月達平・株式会社KADOKAWA刊／Re:ゼロから始める異世界生活2製作委員会","type":"C"},{"text":"2021 KADOKAWA CORPORATION","type":"P"}],"isrc":"","ean":"","upc":"4570162862397","href":"https://api.spotify.com/v1/albums/0mlVRocxtsFGfvc42j1bJ7","external_urls":{"spotify":"https://open.spotify.com/album/0mlVRocxtsFGfvc42j1bJ7"}}';

  // Services
  late final AlbumService _albumService;

  // Data
  ValueNotifier<AlbumDef?> albumDef = ValueNotifier<AlbumDef?>(null);

  void initialize({required AlbumService albumService}) {
    _albumService = albumService;
  }

  void fetchAlbumDetails(String albumId) {
    // _albumService.getAlbumDetails(albumId, _handleAlbumDetailsFetched);

    final AlbumDef album = AlbumDef.fromJson(jsonDecode(tempJson));
    albumDef.value = album;
  }

  void _handleAlbumDetailsFetched(Response<dynamic>? response, SpotifyErrorDef? error) {
    if (error != null) {
      return;
    }

    final AlbumDef album = AlbumDef.fromJson(response!.data);
    albumDef.value = album;
  }
}
