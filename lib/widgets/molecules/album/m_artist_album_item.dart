import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:material_ui/material_ui.dart';

class MArtistAlbumItem extends StatefulWidget {
  final AlbumLiteDef _album;

  const MArtistAlbumItem({super.key, required this._album});

  @override
  State<MArtistAlbumItem> createState() => _MArtistAlbumItemState();
}

class _MArtistAlbumItemState extends State<MArtistAlbumItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(StyleValues.Space200),

      child: Column(
        children: [
          // Add album artwork here
          Container(width: 100, height: 100, color: Colors.grey),

          const SizedBox(height: 8.0),
          // Add album title here
          const Text('Album Title', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
