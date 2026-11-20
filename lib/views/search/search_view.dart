import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:material_ui/material_ui.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  // Constants
  static const double _BackgroundBlurAmount = 14.0;

  // Controllers
  late final PlayerController _playerController;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ValueListenableBuilder<String>(
            valueListenable: _playerController.playerStateModel.albumArt,
            builder: (BuildContext context, String albumArtUrl, Widget? child) {
              return ABlurImage(
                backgroundBlurX: _BackgroundBlurAmount,
                backgroundBlurY: _BackgroundBlurAmount,
                backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                imageUrl: albumArtUrl,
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
