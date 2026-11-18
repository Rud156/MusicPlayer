import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/artist_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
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
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _artistController.artistDef,
          _artistController.artistAlbumsCount,
          _artistController.isFollowingArtist,
        ]),

        builder: (BuildContext context, Widget? child) {
          return Stack(
            children: [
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
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,

                      itemBuilder: (BuildContext context, int index) {
                        final String artistImage = widget.artistDef.images.getBestImage().url;
                        final String artistName = widget.artistDef.name;

                        return Container();
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
