import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistView extends StatelessWidget {
  final String playlistId;
  final PlaylistLiteDef playlistLiteDef;

  const PlaylistView({super.key, required this.playlistId, required this.playlistLiteDef});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Playlist View: ${playlistLiteDef.name}')));
  }
}
