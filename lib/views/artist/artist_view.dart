import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:material_ui/material_ui.dart';

class ArtistView extends StatefulWidget {
  final String artistId;
  final ArtistLiteDef artistLiteDef;

  const ArtistView({super.key, required this.artistId, required this.artistLiteDef});

  @override
  State<ArtistView> createState() => _ArtistViewState();
}

class _ArtistViewState extends State<ArtistView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Artist View: ${widget.artistId}')));
  }
}
