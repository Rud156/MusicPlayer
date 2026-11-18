import 'package:idk_some_flutter_app/controllers/artist_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:material_ui/material_ui.dart';

class ArtistView extends StatefulWidget {
  final String artistId;
  final ArtistDef artistDef;

  const ArtistView({super.key, required this.artistId, required this.artistDef});

  @override
  State<ArtistView> createState() => _ArtistViewState();
}

class _ArtistViewState extends State<ArtistView> {
  // Controllers
  late final ArtistController _artistController;

  @override
  void initState() {
    super.initState();

    _artistController = ArtistController();
    _artistController.initialize();
  }

  @override
  void dispose() {
    _artistController.deinitialize();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Artist View: ${widget.artistId}')));
  }
}
