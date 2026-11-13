import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistView extends StatelessWidget {
  final PlaylistDef playlistDef;

  const PlaylistView({super.key, required this.playlistDef});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Playlist View: ${playlistDef.name}')));
  }
}
