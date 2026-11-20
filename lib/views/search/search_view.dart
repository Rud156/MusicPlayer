import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/search_controller.dart';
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
  late final SSearchController _searchController;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;
    _searchController = SSearchController();
    _searchController.initialize();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _searchController.search("Hello World");
    });
  }

  @override
  void dispose() {
    _searchController.deinitialize();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<SearchViewSection, dynamic>> searchViewSections = [];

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

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(
                left: StyleValues.Space200 + StyleValues.Space800,
                right: StyleValues.Space200 + StyleValues.Space800,
                top: StyleValues.Space200,
                bottom: StyleValues.Space200,
              ),

              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                child: ListView.builder(
                  itemCount: searchViewSections.length,
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,

                  itemBuilder: (BuildContext context, int index) {
                    final MapEntry<SearchViewSection, dynamic> item = searchViewSections[index];

                    switch (item.key) {
                      case SearchViewSection.Track:
                        return Container(); // Replace with actual track widget
                      case SearchViewSection.Album:
                        return Container(); // Replace with actual album widget
                      case SearchViewSection.Artist:
                        return Container(); // Replace with actual artist widget
                      case SearchViewSection.Playlist:
                        return Container(); // Replace with actual playlist widget
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum SearchViewSection { Track, Album, Artist, Playlist }
