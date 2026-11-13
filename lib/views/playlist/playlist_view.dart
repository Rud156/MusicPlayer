import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/controllers/playlist_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_def.dart';
import 'package:idk_some_flutter_app/services/album_service.dart';
import 'package:idk_some_flutter_app/services/playlist_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistView extends StatefulWidget {
  final String playlistId;
  final bool isAlbum;

  const PlaylistView({super.key, required this.playlistId, required this.isAlbum});

  @override
  State<PlaylistView> createState() => _PlaylistViewState();
}

class _PlaylistViewState extends State<PlaylistView> {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final PlaylistController _playlistController;

  @override
  void initState() {
    super.initState();

    _playlistController = PlaylistController();
    _playlistController.initialize(albumService: AlbumService(), playlistService: PlaylistService());

    if (widget.isAlbum) {
      _playlistController.fetchAlbumDetails(widget.playlistId);
    } else {
      _playlistController.fetchPlaylistDetails(widget.playlistId);
    }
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
              return albumDef == null
                  ? Container()
                  : ABlurImage(
                      backgroundBlurX: _BackgroundBlurAmount,
                      backgroundBlurY: _BackgroundBlurAmount,
                      backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                      imageUrl: albumDef.images.getBestImage().url,
                      imageWidth: double.infinity,
                      imageHeight: double.infinity,
                    );
            },
          ),
        ],
      ),
    );
  }
}
