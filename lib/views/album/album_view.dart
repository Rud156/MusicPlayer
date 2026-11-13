import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/controllers/playlist_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:material_ui/material_ui.dart';

class AlbumView extends StatefulWidget {
  final String albumId;
  final AlbumLiteDef albumLiteDef;

  const AlbumView({super.key, required this.albumId, required this.albumLiteDef});

  @override
  State<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends State<AlbumView> {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final AlbumController _playlistController;

  @override
  void initState() {
    super.initState();

    _playlistController = AlbumController();
    _playlistController.initialize(albumService: AlbumService());
    _playlistController.fetchAlbumDetails(widget.albumId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorValues.SpotifyMainGray,
      body: Stack(
        children: [
          ValueListenableBuilder<AlbumDef?>(
            valueListenable: _playlistController.albumDef,
            builder: (BuildContext context, AlbumDef? albumDef, Widget? child) {
              // Initially populate with AlbumLiteDef data...
              String imageUrl = widget.albumLiteDef.images.getBestImage().url;

              // Update with actual data when we have it...
              if (albumDef != null) {
                imageUrl = albumDef.images.getBestImage().url;
              }

              return Stack(
                children: [
                  ABlurImage(
                    backgroundBlurX: _BackgroundBlurAmount,
                    backgroundBlurY: _BackgroundBlurAmount,
                    backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                    imageUrl: imageUrl,
                    imageWidth: double.infinity,
                    imageHeight: double.infinity,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
