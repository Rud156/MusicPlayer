import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/artist_controller.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/album/album_type.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/color_utils.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/molecules/album/m_artist_album_item.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_outline_button.dart';
import 'package:material_ui/material_ui.dart';

class ArtistView extends StatefulWidget {
  final String artistId;
  final ArtistDef? artistDef;
  final ArtistLiteDef? artistLiteDef;

  const ArtistView({super.key, required this.artistId, this.artistDef, this.artistLiteDef});

  @override
  State<ArtistView> createState() => _ArtistViewState();
}

class _ArtistViewState extends State<ArtistView> with SingleTickerProviderStateMixin {
  // Constants
  static const double _BackgroundBlurAmount = 14;

  // Controllers
  late final ArtistController _artistController;
  late final PlayerController _playerController;
  late final AnimationController _isPlayingAnimController;

  // Data
  Color _artistPrimaryColor = ColorValues.SpotifyMainGray;
  bool _isDisplayingCategories = false;
  bool _isLatestAlbumHovering = false;

  // Playing Data
  bool _isArtistContext = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();

    _artistController = ArtistController();
    _artistController.initialize();

    _playerController = PlayerService().playerController;

    _isPlayingAnimController = AnimationController(
      vsync: this,
      value: 1,
      duration: Duration(milliseconds: StyleValues.AnimDurationShort),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _artistController.artistDef.addListener(_handleArtistDefUpdated);
      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);
      _playerController.playerStateModel.isPlaying.addListener(_handleTrackUriUpdated);

      if (widget.artistDef == null) {
        _artistController.fetchArtistDetails(widget.artistId);
      } else {
        _artistController.artistDef.value = widget.artistDef;
      }

      _artistController.fetchArtistFavorite(widget.artistDef?.uri ?? widget.artistLiteDef?.uri ?? "");
      _artistController.fetchArtistAlbums(widget.artistId);

      _handleArtistDefUpdated();
      _handleTrackUriUpdated();
    });
  }

  @override
  void dispose() {
    _artistController.artistDef.removeListener(_handleArtistDefUpdated);
    _artistController.deinitialize();

    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    _playerController.playerStateModel.isPlaying.removeListener(_handleTrackUriUpdated);
    _isPlayingAnimController.dispose();

    super.dispose();
  }

  void _handleArtistAlbumFilterChanged(bool value) {
    setState(() {
      _isDisplayingCategories = value;
    });
  }

  void _handlePlayPausedButtonPressed() {
    _artistController.togglePlayPauseArtist();
  }

  void _handleFollowArtistPressed() {
    _artistController.toggleFollowArtist();
  }

  void _handleCopyArtistLinkPressed() {
    final String externalUrl = _artistController.artistDef.value!.externalUrls[SpotifyItemTypesDef.Spotify]!;
    Clipboard.setData(ClipboardData(text: externalUrl));
  }

  void _handleAlbumPressed(AlbumLiteDef album) {
    HistoryService().pushNamed(context, AppRoutes.Album, pathParameters: {"id": album.id}, extra: album);
  }

  void _handleLatestAlbumMouseEntered() {
    setState(() {
      _isLatestAlbumHovering = true;
    });
  }

  void _handleLatestAlbumMouseExited() {
    setState(() {
      _isLatestAlbumHovering = false;
    });
  }

  void _handleLoadMorePressed() {
    _artistController.resumeFetchingArtistAlbums();
  }

  void _handleTrackUriUpdated() {
    setState(() {
      _isArtistContext = _playerController.isArtistContext(widget.artistDef?.uri ?? widget.artistLiteDef?.uri ?? "");

      if (_isArtistContext) {
        _isPlaying = _playerController.playerStateModel.isPlaying.value;
      } else {
        _isPlaying = false;
      }

      if (_isPlaying) {
        _isPlayingAnimController.forward();
      } else {
        _isPlayingAnimController.reverse();
      }
    });
  }

  void _handleArtistDefUpdated() {
    _setupArtistColors();
  }

  void _setupArtistColors() async {
    if (_artistController.artistDef.value == null) {
      return;
    }

    final ColorScheme albumColorScheme = await ColorUtils.getColorSchemeFromImage(
      _artistController.artistDef.value!.images.getBestImage().url,
    );

    setState(() {
      _artistPrimaryColor = albumColorScheme.primaryContainer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          ValueListenableBuilder<ArtistDef?>(
            valueListenable: _artistController.artistDef,
            builder: (_, ArtistDef? artist, _) {
              return RepaintBoundary(
                child: ABlurImage(
                  backgroundBlurX: _BackgroundBlurAmount,
                  backgroundBlurY: _BackgroundBlurAmount,
                  backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                  imageUrl: artist == null
                      ? AssetValues.DefaultUnknownNetworkImage64
                      : artist.images.getBestImage().url,
                  imageWidth: double.infinity,
                  imageHeight: double.infinity,
                ),
              );
            },
          ),

          ListenableBuilder(
            listenable: Listenable.merge([
              _artistController.artistDef,
              _artistController.artistAlbumsUpdated,
              _artistController.isFollowingArtist,
            ]),

            builder: (BuildContext context, Widget? child) {
              String artistImage = AssetValues.DefaultUnknownNetworkImage64;
              if (_artistController.artistDef.value != null) {
                artistImage = _artistController.artistDef.value!.images.getBestImage().url;
              }

              final String artistName = widget.artistDef?.name ?? widget.artistLiteDef?.name ?? "";

              List<MapEntry<ArtistViewSection, dynamic>> artistViewSections = [];
              artistViewSections.add(MapEntry(ArtistViewSection.Header, null));
              artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));

              // Check for Latest Album
              if (_artistController.artistAlbums.isNotEmpty) {
                final AlbumLiteDef latestAlbum = _artistController.artistAlbums.first;
                final DateTime now = DateTime.now();

                if (now.difference(latestAlbum.releaseDate) <= ArtistController.LatestAlbumThreshold) {
                  artistViewSections.add(MapEntry(ArtistViewSection.LatestAlbum, latestAlbum));
                }
              }

              // Add Filters
              artistViewSections.add(MapEntry(ArtistViewSection.Filters, null));

              // Based on the Filters will the rest of the content change...
              if (_isDisplayingCategories) {
                // Display individual categories of albums (Singles, Albums, Compilations)...
                List<AlbumLiteDef> singleAlbums = _artistController.artistAlbums
                    .where((album) => album.albumType == AlbumType.Single)
                    .toList();
                List<AlbumLiteDef> albumAlbums = _artistController.artistAlbums
                    .where((album) => album.albumType == AlbumType.Album)
                    .toList();
                List<AlbumLiteDef> compilationAlbums = _artistController.artistAlbums
                    .where((album) => album.albumType == AlbumType.Compilation)
                    .toList();

                if (singleAlbums.isNotEmpty) {
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryHeader, "Singles and EPs"));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space100));
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryAlbums, singleAlbums));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                }
                if (albumAlbums.isNotEmpty) {
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryHeader, "Albums"));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space100));
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryAlbums, albumAlbums));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                }
                if (compilationAlbums.isNotEmpty) {
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryHeader, "Compilations"));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space100));
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryAlbums, compilationAlbums));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                }
              } else {
                // Make year separated album map here...
                Map<int, List<AlbumLiteDef>> yearSeparatedAlbums = {};

                for (var album in _artistController.artistAlbums) {
                  final int year = album.releaseDate.year;

                  if (!yearSeparatedAlbums.containsKey(year)) {
                    yearSeparatedAlbums[year] = [];
                  }

                  yearSeparatedAlbums[year]!.add(album);
                }

                for (var entry in yearSeparatedAlbums.entries) {
                  final int year = entry.key;
                  final List<AlbumLiteDef> albums = entry.value;

                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryHeader, year.toString()));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space100));
                  artistViewSections.add(MapEntry(ArtistViewSection.CategoryAlbums, albums));
                  artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                }
              }

              if (_artistController.artistAlbumNextPageUrl.isNotEmpty &&
                  !_artistController.isFetchingArtistAlbums.value) {
                artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                artistViewSections.add(MapEntry(ArtistViewSection.LoadMore, null));
              }

              if (_artistController.isFetchingArtistAlbums.value) {
                artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
                artistViewSections.add(MapEntry(ArtistViewSection.Loader, null));
                artistViewSections.add(MapEntry(ArtistViewSection.Spacer, StyleValues.Space200));
              }

              return Stack(
                children: [
                  SizedBox.expand(
                    child: Padding(
                      padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),

                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context)
                            .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.only(
                                left: StyleValues.Space200 + StyleValues.Space800,
                                right: StyleValues.Space200 + StyleValues.Space800,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate((context, index) {
                                  final MapEntry<ArtistViewSection, dynamic> item = artistViewSections[index];

                                  switch (item.key) {
                                    case ArtistViewSection.Header:
                                      {
                                        return SliverToBoxAdapter(
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: StyleValues.Size500 + StyleValues.Space300,

                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              mainAxisSize: MainAxisSize.min,
                                              spacing: StyleValues.Space400,

                                              children: [
                                                // Artist Art
                                                ClipRRect(
                                                  borderRadius: BorderRadius.all(
                                                    Radius.circular(StyleValues.BorderRadiusCircle),
                                                  ),
                                                  child: ACachedCusImage(
                                                    imageWidth: StyleValues.Size500,
                                                    imageHeight: StyleValues.Size500,
                                                    imageUrl: artistImage,
                                                    memCacheWidth: StyleValues.Size500,
                                                    memCacheHeight: StyleValues.Size500,
                                                  ),
                                                ),

                                                // Artist Name, Controls
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                  mainAxisSize: MainAxisSize.min,
                                                  spacing: StyleValues.Space200,

                                                  children: [
                                                    // Artist Name
                                                    SizedBox(
                                                      width: StyleValues.Size800,
                                                      child: Text(
                                                        artistName,
                                                        overflow: TextOverflow.ellipsis,
                                                        maxLines: 2,
                                                        style: GoogleFonts.nunito(
                                                          fontWeight: FontWeight.w700,
                                                          fontSize: FontValues.TextSize100,
                                                          color: ColorValues.OffWhite,
                                                        ),
                                                      ),
                                                    ),

                                                    // Controls
                                                    Row(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,

                                                      children: [
                                                        // Play Button
                                                        Container(
                                                          width: StyleValues.Size100 + StyleValues.Space200,
                                                          height: StyleValues.Size100 + StyleValues.Space200,
                                                          decoration: BoxDecoration(
                                                            border: Border.all(
                                                              color: _isArtistContext
                                                                  ? ColorValues.SpotifyMainColor
                                                                  : ColorValues.OffWhite,
                                                              width: StyleValues.StrokeWidth,
                                                            ),
                                                            shape: BoxShape.circle,
                                                          ),
                                                          child: AIconOnlyButton(
                                                            onPressed: _handlePlayPausedButtonPressed,
                                                            iconColor: _isArtistContext
                                                                ? ColorValues.SpotifyMainColor
                                                                : ColorValues.OffWhite,
                                                            icon: AnimatedIcon(
                                                              icon: AnimatedIcons.play_pause,
                                                              progress: _isPlayingAnimController,
                                                              color: _isArtistContext
                                                                  ? ColorValues.SpotifyMainColor
                                                                  : ColorValues.OffWhite,
                                                            ),
                                                          ),
                                                        ),

                                                        // Add To Library
                                                        Padding(
                                                          padding: const EdgeInsets.only(left: StyleValues.Space200),
                                                          child: AIconOnlyButton(
                                                            iconSize: StyleValues.GoogleFontIconSizeTiny,
                                                            onPressed: _handleFollowArtistPressed,
                                                            iconColor: _isArtistContext
                                                                ? ColorValues.SpotifyMainColor
                                                                : ColorValues.OffWhite,

                                                            icon: ValueListenableBuilder<bool>(
                                                              valueListenable: _artistController.isFollowingArtist,
                                                              builder:
                                                                  (
                                                                    BuildContext context,
                                                                    bool isFollowingArtist,
                                                                    Widget? child,
                                                                  ) {
                                                                    return Icon(
                                                                      isFollowingArtist
                                                                          ? Icons.check_circle
                                                                          : Icons.add_circle,
                                                                      color: isFollowingArtist
                                                                          ? ColorValues.SpotifyMainColor
                                                                          : ColorValues.OffWhite,
                                                                    );
                                                                  },
                                                            ),
                                                          ),
                                                        ),

                                                        // Share
                                                        AIconOnlyButton(
                                                          icon: FaIcon(
                                                            FontAwesomeIcons.link,
                                                            color: ColorValues.OffWhite,
                                                          ),
                                                          onPressed: _handleCopyArtistLinkPressed,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    case ArtistViewSection.LatestAlbum:
                                      {
                                        return SliverToBoxAdapter(
                                          child: GestureDetector(
                                            onTap: () => _handleAlbumPressed(item.value as AlbumLiteDef),

                                            child: MouseRegion(
                                              onEnter: (_) => _handleLatestAlbumMouseEntered(),
                                              onExit: (_) => _handleLatestAlbumMouseExited(),
                                              cursor: SystemMouseCursors.click,

                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
                                                curve: Curves.easeInOut,
                                                padding: EdgeInsets.all(StyleValues.Space200),
                                                decoration: BoxDecoration(
                                                  color: ColorValues.SpotifyMainGray.withValues(
                                                    alpha: _isLatestAlbumHovering ? ColorValues.DefaultHoverAlpha : 0,
                                                  ),
                                                  borderRadius: BorderRadius.all(
                                                    Radius.circular(StyleValues.BorderRadiusDefault),
                                                  ),
                                                ),

                                                child: Column(
                                                  spacing: StyleValues.Space200,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,

                                                  children: [
                                                    Text(
                                                      "Latest Release!",
                                                      style: GoogleFonts.nunito(
                                                        fontWeight: FontWeight.w300,
                                                        fontSize: FontValues.TextSize25,
                                                        color: ColorValues.OffWhite,
                                                      ),
                                                    ),

                                                    Row(
                                                      spacing: StyleValues.Space400,
                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,

                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: BorderRadius.all(
                                                            Radius.circular(StyleValues.BorderRadiusDefault),
                                                          ),
                                                          child: ACachedCusImage(
                                                            imageWidth: StyleValues.Size350,
                                                            imageHeight: StyleValues.Size350,
                                                            imageUrl: (item.value as AlbumLiteDef).images
                                                                .getBestImage()
                                                                .url,
                                                            memCacheWidth: StyleValues.Size350,
                                                            memCacheHeight: StyleValues.Size350,
                                                          ),
                                                        ),

                                                        Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                          mainAxisSize: MainAxisSize.min,
                                                          spacing: StyleValues.Space200,

                                                          children: [
                                                            // Album Name
                                                            SizedBox(
                                                              width: StyleValues.Size800,
                                                              child: Text(
                                                                (item.value as AlbumLiteDef).name,
                                                                overflow: TextOverflow.ellipsis,
                                                                maxLines: 2,
                                                                style: GoogleFonts.nunito(
                                                                  fontWeight: FontWeight.w600,
                                                                  fontSize: FontValues.TextSize50,
                                                                  color: ColorValues.OffWhite,
                                                                ),
                                                              ),
                                                            ),

                                                            Text(
                                                              "Release Date: ${(item.value as AlbumLiteDef).releaseDate.toDateString()}",
                                                              style: GoogleFonts.nunito(
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: FontValues.TextSize_25,
                                                                color: ColorValues.Grey,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    case ArtistViewSection.Filters:
                                      {
                                        return SliverToBoxAdapter(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: StyleValues.Space200,
                                              bottom: StyleValues.Space200,
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              mainAxisSize: MainAxisSize.min,
                                              spacing: StyleValues.Space200,

                                              children: [
                                                Theme(
                                                  data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                                                  child: ChoiceChip(
                                                    mouseCursor: SystemMouseCursors.click,
                                                    side: BorderSide(
                                                      color: !_isDisplayingCategories
                                                          ? _artistPrimaryColor
                                                          : ColorValues.SpotifyGray_2,
                                                      width: StyleValues.StrokeWidth,
                                                    ),
                                                    selected: !_isDisplayingCategories,
                                                    onSelected: (_) => _handleArtistAlbumFilterChanged(false),

                                                    label: Text(
                                                      "Year",
                                                      style: GoogleFonts.nunito(
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: FontValues.TextSize_25,
                                                        color: !_isDisplayingCategories
                                                            ? _artistPrimaryColor
                                                            : ColorValues.SpotifyGray_2,
                                                      ),
                                                    ),
                                                  ),
                                                ),

                                                Theme(
                                                  data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                                                  child: ChoiceChip(
                                                    mouseCursor: SystemMouseCursors.click,
                                                    side: BorderSide(
                                                      color: _isDisplayingCategories
                                                          ? _artistPrimaryColor
                                                          : ColorValues.SpotifyGray_2,
                                                      width: StyleValues.StrokeWidth,
                                                    ),
                                                    selected: _isDisplayingCategories,
                                                    onSelected: (_) => _handleArtistAlbumFilterChanged(true),

                                                    label: Text(
                                                      "Category",
                                                      style: GoogleFonts.nunito(
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: FontValues.TextSize_25,
                                                        color: _isDisplayingCategories
                                                            ? _artistPrimaryColor
                                                            : ColorValues.SpotifyGray_2,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    case ArtistViewSection.CategoryHeader:
                                      {
                                        return SliverToBoxAdapter(
                                          key: ValueKey(item.value as String),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: ColorValues.SpotifyMainGray.withValues(
                                                alpha: ColorValues.DefaultHoverAlpha,
                                              ),
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(StyleValues.BorderRadiusDefault),
                                              ),
                                            ),

                                            child: Padding(
                                              padding: const EdgeInsets.all(StyleValues.Space200),

                                              child: Row(
                                                spacing: StyleValues.Space200,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.max,

                                                children: [
                                                  FaIcon(
                                                    FontAwesomeIcons.compactDisc,
                                                    color: ColorValues.OffWhite,
                                                    size: StyleValues.IconSizeTiny,
                                                  ),

                                                  Text(
                                                    item.value as String,
                                                    style: GoogleFonts.nunito(
                                                      fontWeight: FontWeight.w400,
                                                      fontSize: FontValues.TextSize_25,
                                                      color: ColorValues.OffWhite,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    case ArtistViewSection.CategoryAlbums:
                                      {
                                        return SliverGrid(
                                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3,
                                            childAspectRatio: 0.85,
                                          ),
                                          delegate: SliverChildBuilderDelegate((context, index) {
                                            final albums = item.value as List<AlbumLiteDef>;
                                            return MArtistAlbumItem(
                                              key: ValueKey(albums[index].id),
                                              album: albums[index],
                                            );
                                          }, childCount: (item.value as List<AlbumLiteDef>).length),
                                        );
                                      }
                                    case ArtistViewSection.Spacer:
                                      {
                                        return SliverToBoxAdapter(child: SizedBox(height: item.value as double));
                                      }
                                    case ArtistViewSection.Loader:
                                      {
                                        return SliverToBoxAdapter(
                                          child: Center(
                                            child: SizedBox.square(
                                              dimension: StyleValues.Size300,

                                              child: CircularProgressIndicator(
                                                color: ColorValues.SpotifyMainColor,
                                                backgroundColor: ColorValues.SpotifyMainGray,
                                                strokeWidth: StyleValues.LoaderStrokeWidth,
                                                semanticsLabel: "Loading Infinitely",
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    case ArtistViewSection.LoadMore:
                                      {
                                        return SliverToBoxAdapter(
                                          child: MOutlineButton(onPressed: _handleLoadMorePressed, text: "Load More"),
                                        );
                                      }
                                  }
                                }, childCount: artistViewSections.length),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

enum ArtistViewSection { Header, LatestAlbum, Filters, CategoryHeader, CategoryAlbums, Spacer, Loader, LoadMore }
