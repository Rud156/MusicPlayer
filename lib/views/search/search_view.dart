import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/controllers/search_controller.dart';
import 'package:idk_some_flutter_app/data/album/album_lite_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/playlist/playlist_lite_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:idk_some_flutter_app/widgets/molecules/search/m_search_album_item.dart';
import 'package:idk_some_flutter_app/widgets/molecules/search/m_search_artist_item.dart';
import 'package:idk_some_flutter_app/widgets/molecules/search/m_search_playlist_item.dart';
import 'package:idk_some_flutter_app/widgets/molecules/search/m_search_track_item.dart';
import 'package:material_ui/material_ui.dart';

class SearchView extends StatefulWidget {
  final String? searchQuery;

  const SearchView({super.key, this.searchQuery});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  // Constants
  static const double _BackgroundBlurAmount = 14.0;
  static const int _MaxItemsPerSection = 2;

  // Controllers
  late final PlayerController _playerController;
  late final SSearchController _searchController;
  late final TextEditingController _searchControllerText;

  // Search Focus Data
  late final FocusNode _searchFocusNode;
  bool _isSearchFocused = false;

  // Search Data
  bool _isTracksSelected = true;
  bool _isAlbumsSelected = true;
  bool _isArtistsSelected = true;
  bool _isPlaylistsSelected = true;

  // Additional Actions Overlay
  bool _isAdditionalActionsOverlayVisible = false;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;

  // Actions Overlay
  SearchAdditionalActionsType _additionalActionsType = SearchAdditionalActionsType.Track;
  TrackDef? _trackForAdditionalActions;
  AlbumLiteDef? _albumForAdditionalActions;
  List<ArtistLiteDef> _additionalArtistsForActions = [];

  @override
  void initState() {
    super.initState();

    _playerController = PlayerService().playerController;
    _searchController = SSearchController();
    _searchController.initialize();
    _searchControllerText = TextEditingController();

    _searchFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _searchFocusNode.addListener(_handleSearchFocusChanged);
      _searchFocusNode.requestFocus();

      if (widget.searchQuery != null) {
        _searchControllerText.text = widget.searchQuery!;
        _searchController.search(widget.searchQuery!, _getSearchFilters());
      }
    });
  }

  @override
  void dispose() {
    _searchController.deinitialize();

    _searchControllerText.dispose();
    _searchFocusNode.removeListener(_handleSearchFocusChanged);
    _searchFocusNode.dispose();

    super.dispose();
  }

  void _handleTracksPressed(bool value) {
    setState(() {
      _isTracksSelected = value;
    });
  }

  void _handleAlbumsPressed(bool value) {
    setState(() {
      _isAlbumsSelected = value;
    });
  }

  void _handleArtistsPressed(bool value) {
    setState(() {
      _isArtistsSelected = value;
    });
  }

  void _handlePlaylistsPressed(bool value) {
    setState(() {
      _isPlaylistsSelected = value;
    });
  }

  void _handleSearchCleared() {
    _searchControllerText.clear();
    _searchController.search("", []);
  }

  void _handleSearchFocusChanged() {
    setState(() {
      _isSearchFocused = _searchFocusNode.hasFocus;
    });
  }

  void _handleSearchSubmitted(String value) {
    final List<String> itemFilters = _getSearchFilters();
    _searchController.search(value, itemFilters);
  }

  void _handleAlbumAdditionalActionsPressed(AlbumLiteDef album, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = SearchAdditionalActionsType.Album;
      _albumForAdditionalActions = album;
    });
  }

  void _handleAdditionalArtistsPressed(List<ArtistLiteDef> additionalArtists, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = SearchAdditionalActionsType.AdditionalArtists;
      _additionalArtistsForActions = additionalArtists;
    });
  }

  void _handleTrackAdditionalActionsPressed(TrackDef track, Offset offset) {
    setState(() {
      _additionalActionsPositionX = offset.dx;
      _additionalActionsPositionY = offset.dy;

      _isAdditionalActionsOverlayVisible = true;
      _additionalActionsType = SearchAdditionalActionsType.Track;
      _trackForAdditionalActions = track;
    });
  }

  void _handleAdditionalOptionsOverlayPressed() {
    _closeAdditionalActionsOverlay();
  }

  void _closeAdditionalActionsOverlay() {
    setState(() {
      _isAdditionalActionsOverlayVisible = false;
    });
  }

  void _handleAddAlbumToPlaylistPressed() {
    // TODO: Implement this...
  }

  void _handleCopyAlbumLinkPressed() {
    if (_albumForAdditionalActions != null) {
      final String albumLink = _albumForAdditionalActions!.externalUrls[SpotifyItemTypesDef.Spotify]!;
      Clipboard.setData(ClipboardData(text: albumLink));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Album link copied to clipboard")));
    }
    _closeAdditionalActionsOverlay();
  }

  void _handleAddTrackToQueuePressed() {
    if (_trackForAdditionalActions == null) {
      return;
    }

    _playerController.addItemToQueue(trackUri: _trackForAdditionalActions!.uri);
    _closeAdditionalActionsOverlay();
  }

  void _handleAddTrackToPlaylistPressed() {
    // TODO: Implement this...
  }

  void _handleTrackGoToAlbumPressed() {
    if (_trackForAdditionalActions != null) {
      final albumId = _trackForAdditionalActions!.album.id;

      HistoryService().pushNamed(
        context,
        AppRoutes.Album,
        pathParameters: {"id": albumId},
        extra: _trackForAdditionalActions!.album,
      );
    }

    _closeAdditionalActionsOverlay();
  }

  void _handleCopyTrackLinkPressed() {
    if (_trackForAdditionalActions != null) {
      final String trackLink = _trackForAdditionalActions!.externalUrls[SpotifyItemTypesDef.Spotify]!;
      Clipboard.setData(ClipboardData(text: trackLink));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Track link copied to clipboard")));
    }

    _closeAdditionalActionsOverlay();
  }

  void _handleArtistNamePressed(ArtistLiteDef artist) {
    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

  List<String> _getSearchFilters() {
    List<String> itemFilters = [];

    if (_isTracksSelected) {
      itemFilters.add(SpotifyItemTypesDef.Track);
    }
    if (_isAlbumsSelected) {
      itemFilters.add(SpotifyItemTypesDef.Album);
    }
    if (_isArtistsSelected) {
      itemFilters.add(SpotifyItemTypesDef.Artist);
    }
    if (_isPlaylistsSelected) {
      itemFilters.add(SpotifyItemTypesDef.Playlist);
    }

    return itemFilters;
  }

  @override
  Widget build(BuildContext context) {
    List<ContextActionData> additionalActions = [];

    switch (_additionalActionsType) {
      case SearchAdditionalActionsType.Album:
        {
          additionalActions = [
            // Add To Playlist
            ContextActionData(
              actionText: "Add To Playlist",
              onPressed: _handleAddAlbumToPlaylistPressed,
              actionIcon: const Icon(
                Icons.playlist_add,
                size: StyleValues.GoogleFontIconSizeTiny,
                color: ColorValues.OffWhite,
              ),
            ),

            // Copy Album Link
            ContextActionData(
              actionText: "Copy Album Link",
              onPressed: _handleCopyAlbumLinkPressed,
              actionIcon: const Icon(Icons.link, size: StyleValues.GoogleFontIconSizeTiny, color: ColorValues.OffWhite),
            ),
          ];
        }
      case SearchAdditionalActionsType.Track:
        {
          if (_trackForAdditionalActions != null) {
            additionalActions = [
              ContextActionData(
                actionText: "Go to Album",
                onPressed: _handleTrackGoToAlbumPressed,
                actionIcon: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                  child: ACachedCusImage(
                    imageUrl: _trackForAdditionalActions!.album.images.getSmallestImage().url,
                    imageWidth: StyleValues.GoogleFontIconSizeTiny,
                    imageHeight: StyleValues.GoogleFontIconSizeTiny,
                    memCacheWidth: StyleValues.GoogleFontIconSizeTiny,
                    memCacheHeight: StyleValues.GoogleFontIconSizeTiny,
                  ),
                ),
              ),

              ContextActionData(
                actionText: "Add To Queue",
                onPressed: _handleAddTrackToQueuePressed,
                actionIcon: const Icon(
                  Icons.format_list_bulleted_add,
                  size: StyleValues.GoogleFontIconSizeTiny,
                  color: ColorValues.OffWhite,
                ),
              ),

              ContextActionData(
                actionText: "Add To Playlist",
                onPressed: _handleAddTrackToPlaylistPressed,
                actionIcon: const Icon(
                  Icons.playlist_add,
                  size: StyleValues.GoogleFontIconSizeTiny,
                  color: ColorValues.OffWhite,
                ),
              ),

              ContextActionData(
                actionText: "Copy Track Link",
                onPressed: _handleCopyTrackLinkPressed,
                actionIcon: const Icon(
                  Icons.link,
                  size: StyleValues.GoogleFontIconSizeTiny,
                  color: ColorValues.OffWhite,
                ),
              ),
            ];
          }
        }
      case SearchAdditionalActionsType.AdditionalArtists:
        {
          additionalActions = [];

          for (final ArtistLiteDef artist in _additionalArtistsForActions) {
            additionalActions.add(
              ContextActionData(
                actionText: artist.name,
                onPressed: () => _handleArtistNamePressed(artist),
                actionIcon: FaIcon(FontAwesomeIcons.music, size: StyleValues.IconSizeTiny, color: ColorValues.OffWhite),
              ),
            );
          }
        }
    }

    return Scaffold(
      body: Stack(
        children: [
          ValueListenableBuilder<String>(
            valueListenable: _playerController.playerStateModel.albumArt,
            builder: (_, String albumArtUrl, _) {
              return RepaintBoundary(
                child: ABlurImage(
                  backgroundBlurX: _BackgroundBlurAmount,
                  backgroundBlurY: _BackgroundBlurAmount,
                  backgroundOverlayColor: ColorValues.SpotifyMainGray.withValues(alpha: 0.3),
                  imageUrl: albumArtUrl,
                  imageWidth: double.infinity,
                  imageHeight: double.infinity,
                ),
              );
            },
          ),

          SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.only(top: StyleValues.Space200, bottom: StyleValues.Space200),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                spacing: StyleValues.Space400,

                children: [
                  ValueListenableBuilder<Color?>(
                    valueListenable: _playerController.albumPrimaryColor,

                    builder: (_, Color? albumColor, _) {
                      Color displayColor = albumColor ?? ColorValues.SpotifyMainColor;

                      return SizedBox(
                        width: double.infinity,
                        height: StyleValues.ButtonHeightDefault,

                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: StyleValues.Space200 + StyleValues.Space800,
                            right: StyleValues.Space200 + StyleValues.Space800,
                          ),

                          child: TextField(
                            focusNode: _searchFocusNode,
                            controller: _searchControllerText,
                            cursorColor: displayColor,
                            textInputAction: TextInputAction.search,
                            onSubmitted: _handleSearchSubmitted,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: FontValues.TextSize_25,
                              color: _isSearchFocused ? displayColor : ColorValues.SpotifyMainGray,
                            ),

                            decoration: InputDecoration(
                              suffixIcon: Padding(
                                padding: const EdgeInsets.all(StyleValues.Space100),

                                child: AIconOnlyButton(
                                  iconColor: _isSearchFocused ? displayColor : ColorValues.SpotifyMainGray,
                                  iconSize: StyleValues.IconSizeXXSTiny,
                                  icon: FaIcon(
                                    FontAwesomeIcons.xmark,
                                    color: _isSearchFocused ? displayColor : ColorValues.SpotifyMainGray,
                                  ),
                                  onPressed: _handleSearchCleared,
                                ),
                              ),
                              suffixIconColor: displayColor,

                              contentPadding: const EdgeInsets.all(StyleValues.Space200),
                              supportingTextPadding: const EdgeInsets.all(StyleValues.Space200),

                              hintText: "Search something...",
                              hintStyle: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize_25,
                                color: _isSearchFocused ? displayColor : ColorValues.SpotifyMainGray,
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                borderSide: BorderSide(color: displayColor, width: StyleValues.StrokeWidth),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                                borderSide: BorderSide(
                                  color: ColorValues.SpotifyMainGray,
                                  width: StyleValues.StrokeWidth,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  ValueListenableBuilder<Color?>(
                    valueListenable: _playerController.albumPrimaryColor,

                    builder: (_, Color? albumColor, _) {
                      Color displayColor = albumColor ?? ColorValues.SpotifyMainColor;

                      return Padding(
                        padding: const EdgeInsets.only(
                          left: StyleValues.Space200 + StyleValues.Space800,
                          right: StyleValues.Space200 + StyleValues.Space800,
                        ),

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          spacing: StyleValues.Space200,

                          children: [
                            // Tracks
                            Theme(
                              data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                              child: ChoiceChip(
                                mouseCursor: SystemMouseCursors.click,
                                side: BorderSide(
                                  color: _isTracksSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  width: StyleValues.StrokeWidth,
                                ),
                                selected: _isTracksSelected,
                                onSelected: _handleTracksPressed,

                                label: Text(
                                  "Tracks",
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize_25,
                                    color: _isTracksSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  ),
                                ),
                              ),
                            ),

                            // Artists
                            Theme(
                              data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                              child: ChoiceChip(
                                mouseCursor: SystemMouseCursors.click,
                                side: BorderSide(
                                  color: _isArtistsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  width: StyleValues.StrokeWidth,
                                ),
                                selected: _isArtistsSelected,
                                onSelected: _handleArtistsPressed,

                                label: Text(
                                  "Artists",
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize_25,
                                    color: _isArtistsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  ),
                                ),
                              ),
                            ),

                            // Albums
                            Theme(
                              data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                              child: ChoiceChip(
                                mouseCursor: SystemMouseCursors.click,
                                side: BorderSide(
                                  color: _isAlbumsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  width: StyleValues.StrokeWidth,
                                ),
                                selected: _isAlbumsSelected,
                                onSelected: _handleAlbumsPressed,

                                label: Text(
                                  "Albums",
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize_25,
                                    color: _isAlbumsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  ),
                                ),
                              ),
                            ),

                            // Playlists
                            Theme(
                              data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

                              child: ChoiceChip(
                                mouseCursor: SystemMouseCursors.click,
                                side: BorderSide(
                                  color: _isPlaylistsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  width: StyleValues.StrokeWidth,
                                ),
                                selected: _isPlaylistsSelected,
                                onSelected: _handlePlaylistsPressed,

                                label: Text(
                                  "Playlists",
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w400,
                                    fontSize: FontValues.TextSize_25,
                                    color: _isPlaylistsSelected ? displayColor : ColorValues.SpotifyMainGray,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  Expanded(
                    child: ListenableBuilder(
                      listenable: Listenable.merge([_searchController.searchData, _searchController.isSearching]),
                      builder: (BuildContext context, Widget? child) {
                        final List<MapEntry<SearchViewSection, dynamic>> searchViewSections = [];

                        if (_searchController.searchData.value != null) {
                          int mostSearchItems = 0;

                          // Add Tracks
                          if (_searchController.searchData.value!.tracks != null) {
                            mostSearchItems = _searchController.searchData.value!.tracks!.tracks.length;
                          }
                          // Add Albums
                          if (_searchController.searchData.value!.albums != null) {
                            if (_searchController.searchData.value!.albums!.albums.isNotEmpty &&
                                _searchController.searchData.value!.albums!.albums.length > mostSearchItems) {
                              mostSearchItems = _searchController.searchData.value!.albums!.albums.length;
                            }
                          }
                          // Add Artists
                          if (_searchController.searchData.value!.artists != null) {
                            if (_searchController.searchData.value!.artists!.artists.isNotEmpty &&
                                _searchController.searchData.value!.artists!.artists.length > mostSearchItems) {
                              mostSearchItems = _searchController.searchData.value!.artists!.artists.length;
                            }
                          }
                          // Add Playlists
                          if (_searchController.searchData.value!.playlists != null) {
                            if (_searchController.searchData.value!.playlists!.playlists.isNotEmpty &&
                                _searchController.searchData.value!.playlists!.playlists.length > mostSearchItems) {
                              mostSearchItems = _searchController.searchData.value!.playlists!.playlists.length;
                            }
                          }

                          for (int i = 0; i < mostSearchItems; i += _MaxItemsPerSection) {
                            if (_searchController.searchData.value!.tracks != null &&
                                i < _searchController.searchData.value!.tracks!.tracks.length) {
                              final int tracksLength = _searchController.searchData.value!.tracks!.tracks.length;

                              for (int j = i; j < i + _MaxItemsPerSection && j < tracksLength; j++) {
                                if (_searchController.searchData.value!.tracks!.tracks[j] != null) {
                                  searchViewSections.add(
                                    MapEntry(
                                      SearchViewSection.Track,
                                      _searchController.searchData.value!.tracks!.tracks[j],
                                    ),
                                  );
                                }
                              }
                            }

                            if (_searchController.searchData.value!.albums != null &&
                                i < _searchController.searchData.value!.albums!.albums.length) {
                              final int albumsLength = _searchController.searchData.value!.albums!.albums.length;

                              for (int j = i; j < i + _MaxItemsPerSection && j < albumsLength; j++) {
                                if (_searchController.searchData.value!.albums!.albums[j] != null) {
                                  searchViewSections.add(
                                    MapEntry(
                                      SearchViewSection.Album,
                                      _searchController.searchData.value!.albums!.albums[j],
                                    ),
                                  );
                                }
                              }
                            }

                            if (_searchController.searchData.value!.artists != null &&
                                i < _searchController.searchData.value!.artists!.artists.length) {
                              final int artistsLength = _searchController.searchData.value!.artists!.artists.length;

                              for (int j = i; j < i + _MaxItemsPerSection && j < artistsLength; j++) {
                                if (_searchController.searchData.value!.artists!.artists[j] != null) {
                                  searchViewSections.add(
                                    MapEntry(
                                      SearchViewSection.Artist,
                                      _searchController.searchData.value!.artists!.artists[j],
                                    ),
                                  );
                                }
                              }
                            }

                            if (_searchController.searchData.value!.playlists != null &&
                                i < _searchController.searchData.value!.playlists!.playlists.length) {
                              final int playlistsLength =
                                  _searchController.searchData.value!.playlists!.playlists.length;

                              for (int j = i; j < i + _MaxItemsPerSection && j < playlistsLength; j++) {
                                if (_searchController.searchData.value!.playlists!.playlists[j] != null) {
                                  searchViewSections.add(
                                    MapEntry(
                                      SearchViewSection.Playlist,
                                      _searchController.searchData.value!.playlists!.playlists[j],
                                    ),
                                  );
                                }
                              }
                            }
                          }
                        }

                        if (_searchController.isSearching.value) {
                          searchViewSections.add(MapEntry(SearchViewSection.Spacer, StyleValues.Space200));
                          searchViewSections.add(MapEntry(SearchViewSection.Loader, null));
                          searchViewSections.add(MapEntry(SearchViewSection.Spacer, StyleValues.Space200));
                        }

                        return ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false, physics: const BouncingScrollPhysics()),

                          child: ListView.builder(
                            itemCount: searchViewSections.length,
                            scrollDirection: Axis.vertical,
                            padding: const EdgeInsets.only(
                              left: StyleValues.Space200 + StyleValues.Space800,
                              right: StyleValues.Space200 + StyleValues.Space800,
                            ),

                            itemBuilder: (_, index) {
                              final MapEntry<SearchViewSection, dynamic> item = searchViewSections[index];

                              switch (item.key) {
                                case SearchViewSection.Track:
                                  {
                                    final TrackDef track = item.value;
                                    return MSearchTrackItem(
                                      key: ValueKey(track.id),
                                      track: track,
                                      searchController: _searchController,
                                      handleAdditionalActionsPressed: _handleTrackAdditionalActionsPressed,
                                      handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                                    );
                                  }
                                case SearchViewSection.Album:
                                  {
                                    final AlbumLiteDef album = item.value;
                                    return MSearchAlbumItem(
                                      key: ValueKey(album.id),
                                      albumLiteDef: album,
                                      searchController: _searchController,
                                      handleAdditionalActionsPressed: _handleAlbumAdditionalActionsPressed,
                                      handleAdditionalArtistsPressed: _handleAdditionalArtistsPressed,
                                    );
                                  }

                                case SearchViewSection.Artist:
                                  {
                                    final ArtistDef artist = item.value;
                                    return MSearchArtistItem(
                                      key: ValueKey(artist.id),
                                      artist: artist,
                                      searchController: _searchController,
                                    );
                                  }
                                case SearchViewSection.Playlist:
                                  {
                                    final PlaylistLiteDef playlist = item.value;
                                    return MSearchPlaylistItem(key: ValueKey(playlist.id), playlistLite: playlist);
                                  }

                                case SearchViewSection.Loader:
                                  {
                                    return Center(
                                      child: SizedBox.square(
                                        dimension: StyleValues.Size300,

                                        child: CircularProgressIndicator(
                                          color: ColorValues.SpotifyMainColor,
                                          backgroundColor: ColorValues.SpotifyMainGray,
                                          strokeWidth: StyleValues.LoaderStrokeWidth,
                                          semanticsLabel: "Loading Infinitely",
                                        ),
                                      ),
                                    );
                                  }

                                case SearchViewSection.Spacer:
                                  {
                                    final double spacerHeight = item.value as double;
                                    return SizedBox(width: double.infinity, height: spacerHeight);
                                  }
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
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

enum SearchViewSection { Track, Album, Artist, Playlist, Loader, Spacer }

enum SearchAdditionalActionsType { Track, Album, AdditionalArtists }
