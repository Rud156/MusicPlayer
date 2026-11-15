import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/services/artist_service.dart';
import 'package:material_ui/material_ui.dart';

class ArtistController {
  // Services
  late final ArtistService _artistService;

  // Data
  ValueNotifier<ArtistDef?> artistDef = ValueNotifier<ArtistDef?>(null);

  void initialize() {
    _artistService = ArtistService();
  }

  void deinitialize() {}
}
