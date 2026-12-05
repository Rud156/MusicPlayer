import 'package:idk_some_flutter_app/data/playlist/playlist_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistView extends StatelessWidget {
  final String playlistId;
  final PlaylistDef? playlistDef;
  final PlaylistLiteDef? playlistLiteDef;

  const PlaylistView({super.key, required this.playlistId, this.playlistDef, this.playlistLiteDef});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Playlist View: ${playlistDef?.name ?? playlistLiteDef?.name}')));
  }
}
