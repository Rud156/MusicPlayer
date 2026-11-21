import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/album_controller.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_lite_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_favorite_button.dart';
import 'package:material_ui/material_ui.dart';

class MAlbumViewTrackItem extends StatefulWidget {
  final TrackLiteDef _track;
  final int _trackIndex;
  final AlbumController _albumController;
  final bool _isAlbumContext;

  const MAlbumViewTrackItem({
    super.key,
    required this._track,
    required this._trackIndex,
    required this._albumController,
    this._isAlbumContext = false,
  });

  @override
  State<MAlbumViewTrackItem> createState() => _MAlbumViewTrackItemState();
}

class _MAlbumViewTrackItemState extends State<MAlbumViewTrackItem> with TickerProviderStateMixin {
  // Constants
  static const int _MaxAdditionalArtists = 1;

  // Controllers
  late final PlayerController _playerController;
  late final AnimationController _favoriteAnimController;
  late final AnimationController _playPauseAnimController;

  // Play Button
  late final LayerLink _playButtonLayerLink;

  // Data
  bool _isHovered = false;
  bool _isFavorited = false;
  bool _isCurrentTrack = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();

    _playButtonLayerLink = LayerLink();
    _playerController = PlayerService().playerController;

    _isFavorited = widget._albumController.isTrackFavorited(widget._trackIndex);

    _favoriteAnimController = AnimationController(
      vsync: this,
      value: _isFavorited ? 0 : 1,
      duration: Duration(milliseconds: StyleValues.AnimDurationMedium),
    );
    _playPauseAnimController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: StyleValues.AnimDurationXLong * 2),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.isPlaying.addListener(_handlePlaybackUpdated);
      _playerController.playerStateModel.trackUri.addListener(_handlePlaybackUpdated);
      widget._albumController.albumFavoritesUpdated.addListener(_handleAlbumFavoritesUpdated);

      _handlePlaybackUpdated();
    });
  }

  @override
  void dispose() {
    _favoriteAnimController.dispose();
    _playPauseAnimController.dispose();

    _playerController.playerStateModel.isPlaying.removeListener(_handlePlaybackUpdated);
    _playerController.playerStateModel.trackUri.removeListener(_handlePlaybackUpdated);
    widget._albumController.albumFavoritesUpdated.removeListener(_handleAlbumFavoritesUpdated);

    super.dispose();
  }

  void _handleFavoritePressed() {
    widget._albumController.toggleTrackFavorite(widget._trackIndex);
  }

  void _handleAlbumFavoritesUpdated() {
    if (_isFavorited == widget._albumController.isTrackFavorited(widget._trackIndex)) {
      return;
    }

    setState(() {
      _isFavorited = widget._albumController.isTrackFavorited(widget._trackIndex);

      if (_isFavorited) {
        // This means we are going to favorite the track
        _favoriteAnimController.value = 1;
        _favoriteAnimController.reverse();
      } else {
        // This means we are going to un-favorite the track
        _favoriteAnimController.value = 0;
        _favoriteAnimController.forward();
      }
    });
  }

  void _handlePlaybackUpdated() {
    setState(() {
      _isCurrentTrack = _playerController.playerStateModel.trackUri.value == widget._track.uri;
      _isPlaying = _playerController.playerStateModel.isPlaying.value;

      if (_isCurrentTrack && _isPlaying) {
        _playPauseAnimController.repeat();
      } else {
        _playPauseAnimController.stop();
        _playPauseAnimController.value = 0;
      }
    });
  }

  void _handleAdditionalArtistsPressed() {}

  void _handleMouseEnter(_) {
    setState(() {
      _isHovered = true;
    });
  }

  void _handleMouseExit(_) {
    setState(() {
      _isHovered = false;
    });
  }

  void _handleDoubleTapped() {
    widget._albumController.playAlbumFromTrack(widget._track.uri);
  }

  @override
  Widget build(BuildContext context) {
    // We only need the first 2 artists...
    List<AUnderlineAnimatedText> artistTexts = [];
    for (int i = 0; i < widget._track.artists.length && i < _MaxAdditionalArtists; i++) {
      final ArtistLiteDef artistDetail = widget._track.artists[i];

      artistTexts.add(
        AUnderlineAnimatedText(
          text: artistDetail.name,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w400,
            fontSize: FontValues.TextSize_25,
            color: ColorValues.Grey,
          ),
          onPressed: () {
            context.goNamed(AppRoutes.Artist, pathParameters: {"id": artistDetail.id}, extra: artistDetail);
          },
        ),
      );
    }

    if (widget._track.artists.length > _MaxAdditionalArtists) {
      final int additionalArtistsCount = widget._track.artists.length - _MaxAdditionalArtists;

      artistTexts.add(
        AUnderlineAnimatedText(
          text: "+$additionalArtistsCount more",
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w400,
            fontSize: FontValues.TextSize_100,
            color: ColorValues.Grey,
          ),
          onPressed: _handleAdditionalArtistsPressed,
        ),
      );
    }

    bool showPlayIcon = true;
    final bool isAlbumContext = widget._albumController.isNowPlayingContextCurrentAlbum(
      widget._albumController.albumDef.value!.uri,
    );
    if (_isCurrentTrack && _isPlaying && isAlbumContext) {
      showPlayIcon = false;
    }

    return SizedBox(
      width: double.infinity,
      height: StyleValues.ListItemHeightSmall,

      child: GestureDetector(
        onDoubleTap: _handleDoubleTapped,

        child: MouseRegion(
          onEnter: _handleMouseEnter,
          onExit: _handleMouseExit,
          cursor: SystemMouseCursors.click,

          child: Stack(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                opacity: _isHovered ? 1.0 : 0.0,

                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                  child: SizedBox.expand(
                    child: ColoredBox(
                      color: ColorValues.SpotifyMainGray.withValues(alpha: ColorValues.DefaultHoverAlpha),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: StyleValues.Space200, right: StyleValues.Space200),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: StyleValues.Space300,

                        children: [
                          // Number
                          CompositedTransformTarget(
                            link: _playButtonLayerLink,

                            child: SizedBox(
                              width: StyleValues.GoogleFontIconSizeTiny,

                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                                opacity: !_isCurrentTrack && !_isHovered ? 1.0 : 0.0,

                                child: Text(
                                  widget._track.trackNumber.toString(),
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize_25,
                                    color: ColorValues.OffWhite,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Track Name, Artist Name
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              // Track Name
                              SizedBox(
                                width: StyleValues.Size700 - StyleValues.Space300,
                                height: StyleValues.Size50,
                                child: Text(
                                  widget._track.name,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize25,
                                    color: _isCurrentTrack ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                                  ),
                                ),
                              ),

                              // Artist Name
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                spacing: StyleValues.Space200,
                                children: artistTexts,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        spacing: StyleValues.Space200,

                        children: [
                          // Duration
                          Text(
                            widget._track.durationMs.durationMillisToString(),
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize25,
                              color: ColorValues.Grey,
                            ),
                          ),

                          // Favorites Button
                          MFavoriteButton(
                            favAnimController: _favoriteAnimController,
                            isFavorite: _isFavorited,
                            onPressed: _handleFavoritePressed,
                            iconSize: StyleValues.IconSizeXXSTiny,
                          ),

                          // Additional Actions
                          AIconOnlyButton(
                            iconColor: ColorValues.Grey,
                            icon: FaIcon(FontAwesomeIcons.ellipsis, color: ColorValues.Grey),
                            onPressed: () {},
                            iconSize: StyleValues.IconSizeXXSTiny,
                          ),
                        ],
                      ),
                    ),

                    CompositedTransformFollower(
                      link: _playButtonLayerLink,
                      followerAnchor: Alignment.center,
                      targetAnchor: Alignment.center,

                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                        opacity: _isCurrentTrack && !_isHovered ? 1.0 : 0.0,

                        child: RotationTransition(
                          turns: _playPauseAnimController,
                          alignment: Alignment.center,
                          child: SizedBox.square(
                            dimension: StyleValues.IconSizeTiny,
                            child: FaIcon(
                              FontAwesomeIcons.compactDisc,
                              color: widget._isAlbumContext ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                              size: StyleValues.IconSizeTiny,
                            ),
                          ),
                        ),
                      ),
                    ),

                    CompositedTransformFollower(
                      link: _playButtonLayerLink,
                      targetAnchor: Alignment.center,
                      followerAnchor: Alignment.center,

                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                        opacity: _isHovered ? 1.0 : 0.0,

                        child: FaIcon(
                          showPlayIcon ? FontAwesomeIcons.play : FontAwesomeIcons.pause,
                          color: ColorValues.OffWhite,
                          size: StyleValues.IconSizeTiny,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
