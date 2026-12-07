import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:material_ui/material_ui.dart';

class UserQueueView extends StatefulWidget {
  const UserQueueView({super.key});

  @override
  State<UserQueueView> createState() => _UserQueueViewState();
}

class _UserQueueViewState extends State<UserQueueView> {
  // Constants
  static const double _BackgroundBlurAmount = 14;
  static const int _MaxArtistDetails = 2;

  // Controllers
  late final PlayerController _playerController;

  // Additional Actions Overlay
  bool _isAdditionalActionsOverlayVisible = false;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;

  // Additional Actions Data
  TrackDef? _trackForAdditionalActions;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.trackUri.addListener(_handlePlaybackStateUpdated);
      _playerController.playerStateModel.isPlaying.addListener(_handlePlaybackStateUpdated);
    });
  }

  @override
  void dispose() {
    _playerController.playerStateModel.trackUri.removeListener(_handlePlaybackStateUpdated);
    _playerController.playerStateModel.isPlaying.removeListener(_handlePlaybackStateUpdated);

    super.dispose();
  }

  void _handleAdditionalOptionsOverlayPressed() {}

  void _handlePlaybackStateUpdated() {}

  @override
  Widget build(BuildContext context) {
    List<ContextActionData> additionalActions = [];

    return Scaffold(
      body: Stack(
        children: [
          // Background
          ValueListenableBuilder<String>(
            valueListenable: _playerController.playerStateModel.albumArt,
            builder: (_, String albumArt, _) {
              return RepaintBoundary(
                child: ABlurImage(
                  backgroundBlurX: _BackgroundBlurAmount,
                  backgroundBlurY: _BackgroundBlurAmount,
                  backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                  imageUrl: albumArt,
                  imageWidth: double.infinity,
                  imageHeight: double.infinity,
                ),
              );
            },
          ),

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),
              child: ListenableBuilder(
                listenable: Listenable.merge([]),
                builder: (BuildContext context, Widget? child) {
                  List<MapEntry<QueueViewSection, dynamic>> userQueueSections = [];

                  return ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                    child: ListView.builder(
                      padding: const EdgeInsets.only(
                        left: StyleValues.Space200 + StyleValues.Space800,
                        right: StyleValues.Space200 + StyleValues.Space800,
                      ),
                      itemCount: userQueueSections.length,
                      scrollDirection: Axis.vertical,

                      itemBuilder: (_, index) {
                        final MapEntry<QueueViewSection, dynamic> item = userQueueSections[index];
                        switch (item.key) {
                          case QueueViewSection.Header:
                            {
                              return Align(
                                alignment: Alignment.centerLeft,

                                child: ValueListenableBuilder<Color?>(
                                  valueListenable: _playerController.albumContrastingColor,
                                  builder: (_, Color? displayColor, _) {
                                    return Text(
                                      "Playback Queue",
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w400,
                                        fontSize: FontValues.TextSize500,
                                        color: displayColor ?? ColorValues.SpotifyMainGray,
                                      ),
                                    );
                                  },
                                ),
                              );
                            }

                          case QueueViewSection.CurrentTrack:
                            {
                              return Container();
                            }
                          case QueueViewSection.Track:
                            {
                              final MapEntry<int, TrackLiteDef> trackData =
                                  userQueueSections[index].value as MapEntry<int, TrackLiteDef>;

                              return Container();
                            }

                          case QueueViewSection.Spacer:
                            {
                              final double spacerHeight = userQueueSections[index].value as double;
                              return SizedBox(width: double.infinity, height: spacerHeight);
                            }
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          if (_isAdditionalActionsOverlayVisible)
            MContextActionButtonList(
              onPressed: _handleAdditionalOptionsOverlayPressed,
              actions: additionalActions,
              positionX: _additionalActionsPositionX,
              positionY: _additionalActionsPositionY + StyleValues.Space700,
            ),
        ],
      ),
    );
  }
}

enum QueueViewSection { Header, CurrentTrack, Track, Spacer }
