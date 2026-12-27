import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:idk_some_flutter_app/controllers/artist_controller.dart';
import 'package:idk_some_flutter_app/data/artist/artist_def.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/spotify_item_types_def.dart';
import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/services/toast_service.dart';
import 'package:idk_some_flutter_app/utils/list_utils.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_blur_image.dart';
import 'package:idk_some_flutter_app/widgets/atoms/images/a_cached_cus_image.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_context_action_button_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/font_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/controllers/player_controller.dart';
import 'package:idk_some_flutter_app/data/player/device_def.dart';
import 'package:idk_some_flutter_app/data/player/player_state_def.dart';
import 'package:idk_some_flutter_app/services/player_service.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';
import 'package:idk_some_flutter_app/utils/color_utils.dart';
import 'package:idk_some_flutter_app/utils/math_utils.dart';
import 'package:idk_some_flutter_app/utils/player_utils.dart';
import 'package:idk_some_flutter_app/utils/string_utils.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:idk_some_flutter_app/widgets/atoms/labels/a_underline_animated_text.dart';
import 'package:idk_some_flutter_app/widgets/molecules/buttons/m_favorite_button.dart';
import 'package:palette_generator_master/palette_generator_master.dart';

class MPlayer extends StatefulWidget {
  const MPlayer({super.key});

  @override
  State<MPlayer> createState() => _MPlayerState();
}

class _MPlayerState extends State<MPlayer> with TickerProviderStateMixin {
  // Constants
  static const int _VolumeOverlayHideDelay = 3 * ClockUtils.MillisecondsInSecond;
  static const double _VolumeOverlayScrollMultiplier = 0.1;
  static const int _MaxDeviceNameLength = 30;

  static const double _BackgroundBlurAmount = 14;

  static const int _MaxTrackNameLength = 30;
  static const int _MaxArtistNameLength = 30;
  static const int _MaxAlbumNameLength = 20;

  // Controllers
  late final ArtistController _artistController;
  late final PlayerController _playerController;

  // Anim Controllers
  late final AnimationController _isPlayingAnimController;
  late final AnimationController _favoriteAnimController;

  // Services
  late final PlayerService _playerService;

  // Volume Hover Display
  Timer? _volumeDebounceTimer;
  VolumeDebounceState _volumeDebounceState = VolumeDebounceState.Debouncing;
  Timer? _volumeOverlayHideTimer;
  late final LayerLink _volumeOverlayLink;
  bool _volumeOverlayVisible = false;

  // Additional Artists Data
  late final LayerLink _additionalArtistCountLink;
  bool _additionalActionsOverlayVisible = false;
  PlayerAdditionalActionsType _additionalActionsType = PlayerAdditionalActionsType.AdditionalArtists;
  double _additionalActionsPositionX = 0;
  double _additionalActionsPositionY = 0;

  // Data
  bool _isArtistHovered = false;
  Color _albumPrimaryColor = ColorValues.SpotifyMainGray;
  Color _albumContrastingColor = ColorValues.OffWhite;

  @override
  void initState() {
    super.initState();

    _playerService = PlayerService();
    _playerController = _playerService.playerController;

    _artistController = ArtistController();
    _artistController.initialize();

    _isPlayingAnimController = AnimationController(
      vsync: this,
      value: _playerController.playerStateModel.isPlaying.value ? 1 : 0,
      duration: const Duration(milliseconds: StyleValues.AnimDurationShort),
    );
    _favoriteAnimController = AnimationController(
      vsync: this,
      value: _playerController.playerStateModel.isFavorite.value ? 0 : 1,
      duration: const Duration(milliseconds: StyleValues.AnimDurationMedium),
    );

    _volumeOverlayLink = LayerLink();
    _additionalArtistCountLink = LayerLink();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _playerController.playerStateModel.trackUri.addListener(_handleTrackUriUpdated);
      _playerController.playerStateModel.isFavorite.addListener(_handleIsFavoriteUpdated);
      _playerController.playerStateModel.isPlaying.addListener(_handlePlayPauseUpdated);
      _playerController.playerStateModel.albumArt.addListener(_handleAlbumArtUpdated);
      _playerController.playerStateModel.availableDevicesUpdated.addListener(_handleAvailableDevicesUpdated);

      _handleIsFavoriteUpdated();
      _handlePlayPauseUpdated();
      _handleAlbumArtUpdated();
      _handleTrackUriUpdated();
    });
  }

  @override
  void dispose() {
    _isPlayingAnimController.dispose();
    _favoriteAnimController.dispose();

    _artistController.deinitialize();

    _playerController.playerStateModel.trackUri.removeListener(_handleTrackUriUpdated);
    _playerController.playerStateModel.isFavorite.removeListener(_handleIsFavoriteUpdated);
    _playerController.playerStateModel.isPlaying.removeListener(_handlePlayPauseUpdated);
    _playerController.playerStateModel.albumArt.removeListener(_handleAlbumArtUpdated);
    _playerController.playerStateModel.availableDevicesUpdated.removeListener(_handleAvailableDevicesUpdated);

    _volumeDebounceTimer?.cancel();
    _volumeDebounceTimer = null;
    _volumeOverlayHideTimer?.cancel();
    _volumeOverlayHideTimer = null;

    super.dispose();
  }

  void _handleTrackUriUpdated() {
    if (_playerController.playerStateModel.playerStateDef != null) {
      // Reset the request queue...
      _artistController.cancelRequests();

      final List<ArtistLiteDef> artists = _playerController.playerStateModel.playerStateDef!.track!.artists;
      _artistController.fetchArtistDetails(artists[0].id);

      _artistController.additionalArtists = [];
      _artistController.additionalArtistsCount.value = 0;

      if (artists.length > 1) {
        List<String> artistIds = [];
        for (int i = 1; i < artists.length; i++) {
          artistIds.add(artists[i].id);
        }

        _artistController.fetchMultipleArtists(artistIds);
      }
    }
  }

  void _handleFavoriteButtonPressed() {
    _playerController.toggleFavorite();
  }

  void _handleIsFavoriteUpdated() {
    if (_playerController.playerStateModel.isFavorite.value) {
      // This means we are going to favorite the track
      _favoriteAnimController.value = 1;
      _favoriteAnimController.reverse();
    } else {
      // This means we are going to un-favorite the track
      _favoriteAnimController.value = 0;
      _favoriteAnimController.forward();
    }
  }

  void _handlePlayPauseButtonPressed() {
    _playerController.togglePlayback();
  }

  void _handlePlayPauseUpdated() {
    if (_playerController.playerStateModel.isPlaying.value) {
      _isPlayingAnimController.forward();
    } else {
      _isPlayingAnimController.reverse();
    }
  }

  void _handleTrackPositionChanged(double value) {
    _playerController.playerStateModel.trackProgress.value = value.ceil();
  }

  void _handleTrackPositionChangeEnd(double value) {
    _playerController.seekToPosition(value);
  }

  void _handleVolumeIconEntered(PointerEnterEvent event) {
    // Basic logic is like this...
    // When the user hovers over the Volume Icon we show the overlay
    // When the user leaves the icon we start the Timer to hide the overlay
    // If the user hovers over the Overlay kill the Timer
    // Start it again if the user leaves the Overlay or the Volume Icon
    if (!_volumeOverlayVisible) {
      _toggleVolumeOverlay(true);
    } else if (_volumeOverlayHideTimer != null) {
      _volumeOverlayHideTimer!.cancel();
      _volumeOverlayHideTimer = null;
    }
  }

  void _handleVolumeIconExited(PointerExitEvent event) {
    _volumeOverlayHideTimer?.cancel();
    _volumeOverlayHideTimer = Timer(const Duration(milliseconds: _VolumeOverlayHideDelay), () {
      _toggleVolumeOverlay(false);
    });
  }

  void _toggleVolumeOverlay(bool show) {
    if (show) {
      setState(() {
        _volumeOverlayVisible = true;
      });

      _volumeDebounceState = VolumeDebounceState.RequestSent;
      _volumeDebounceTimer = Timer.periodic(
        const Duration(milliseconds: StyleValues.AnimDurationLong),
        _handleVolumeDebounce,
      );
    } else {
      setState(() {
        _volumeOverlayVisible = false;
      });

      _volumeDebounceTimer?.cancel();
      _volumeDebounceTimer = null;
    }
  }

  void _handleVolumeDebounce(_) {
    switch (_volumeDebounceState) {
      case VolumeDebounceState.Debouncing:
        _volumeDebounceState = VolumeDebounceState.Idle;
        break;
      case VolumeDebounceState.Idle:
        _playerController.setVolume(_playerController.playerStateModel.volumePercent.value.toDouble());
        _volumeDebounceState = VolumeDebounceState.RequestSent;
        break;
      case VolumeDebounceState.RequestSent:
        // Do nothing here...
        break;
    }
  }

  void _handleVolumePressed() {
    _playerController.toggleMute();
  }

  void _handleVolumeChange(double value) {
    _playerController.playerStateModel.volumePercent.value = value.toInt();
  }

  void _handleVolumeChangeEnd(double value) {
    _playerController.setVolume(value);
  }

  void _handleVolumeScrolledEvent(PointerScrollEvent event) {
    final double newValue =
        _playerController.playerStateModel.volumePercent.value - event.scrollDelta.dy * _VolumeOverlayScrollMultiplier;
    _playerController.playerStateModel.volumePercent.value = newValue
        .clamp(DeviceDef.MinVolume, DeviceDef.MaxVolume)
        .toInt();

    _volumeDebounceState = VolumeDebounceState.Debouncing;
  }

  void _handleArtistNameEntered() {
    setState(() {
      _isArtistHovered = true;
    });
  }

  void _handleArtistNameExited() {
    setState(() {
      _isArtistHovered = false;
    });
  }

  void _handleShufflePressed() {
    _playerController.toggleShuffle();
  }

  void _handleSkipToNextPressed() {
    _playerController.skipToNextTrack();
  }

  void _handleSkipToPreviousPressed() {
    _playerController.checkAndSkipToPreviousTrack();
  }

  void _handleRepeatPressed(List<RepeatState> allowedRepeatStates) {
    if (allowedRepeatStates.length <= 1) {
      return;
    }

    _playerController.incrementRepeat(allowedRepeatStates);
  }

  void _handleArtistNamePressed(ArtistDef? artist) {
    if (artist == null) {
      return;
    }

    HistoryService().pushNamed(context, AppRoutes.Artist, pathParameters: {"id": artist.id}, extra: artist);
  }

  void _handleAlbumNamePressed() {
    if (_playerController.playerStateModel.playerStateDef == null) {
      return;
    }

    HistoryService().pushNamed(
      context,
      AppRoutes.Album,
      pathParameters: {"id": _playerController.playerStateModel.playerStateDef!.track!.album.id},
      extra: _playerController.playerStateModel.playerStateDef!.track!.album,
    );
  }

  void _handleAlbumArtUpdated() async {
    final PaletteGeneratorMaster albumColorPalette = await ColorUtils.getPaletteFromImage(
      _playerController.playerStateModel.albumArt.value,
    );

    _playerController.albumPrimaryColor.value = albumColorPalette.getLightColor();
    _playerController.albumContrastingColor.value = ColorUtils.getContrastingTextColor(
      _playerController.albumPrimaryColor.value!,
    );

    if (mounted) {
      setState(() {
        _albumPrimaryColor = _playerController.albumPrimaryColor.value!;
        _albumContrastingColor = _playerController.albumContrastingColor.value!;
      });
    }
  }

  void _handleAdditionalArtistsPressed(BuildContext context) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return;
    }

    final Offset position = renderBox.localToGlobal(Offset.zero);
    setState(() {
      final int additionalArtistsCount = _artistController.additionalArtistsCount.value;
      if (additionalArtistsCount <= 0) {
        _additionalActionsOverlayVisible = false;
      } else {
        _additionalActionsOverlayVisible = true;
      }

      _additionalActionsType = PlayerAdditionalActionsType.AdditionalArtists;
      _additionalActionsPositionX = position.dx;
      _additionalActionsPositionY = position.dy;
    });
  }

  void _handleDevicesPressed(BuildContext context) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return;
    }

    final Offset position = renderBox.localToGlobal(Offset.zero);
    setState(() {
      _additionalActionsOverlayVisible = true;
      _additionalActionsType = PlayerAdditionalActionsType.Devices;
      _additionalActionsPositionX = position.dx;
      _additionalActionsPositionY = position.dy;
    });

    _playerController.fetchAvailableDevices();
  }

  void _closeAdditionalActionsOverlay() {
    setState(() {
      _additionalActionsOverlayVisible = false;
    });
  }

  KeyEventResult _handleKeyEvent(_, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space) {
        _playerController.togglePlayback();

        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  void _handleAvailableDevicesUpdated() {
    if (_playerController.playerStateModel.availableDevices.isEmpty) {
      setState(() {
        _additionalActionsOverlayVisible = false;
      });
    } else {
      // Reset it to force a redraw...
      if (_additionalActionsOverlayVisible) {
        setState(() {
          _additionalActionsOverlayVisible = true;
        });
      }
    }
  }

  void _handleDevicePressed(DeviceDef device) {
    _playerController.transferPlayback(device.id, device.type);
    _playerController.playerStateModel.playerStateDef!.device = device;

    _closeAdditionalActionsOverlay();
  }

  void _handleQueueButtonPressed() {
    if (_playerController.playerStateModel.playerStateDef == null || _playerController.playerStateModel.queue.isEmpty) {
      ToastService().queueToast(
        ToastData(type: ToastType.Error, title: "Queue is Empty")..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
      );
      return;
    }

    HistoryService().pushNamed(context, AppRoutes.UserQueue);
  }

  void _handleSoloistPressed() {
    _playerController.transferPlayback(SpotifyItemTypesDef.AppName, DeviceType.Speaker);
    _closeAdditionalActionsOverlay();
  }

  void _handleCopyLinkButtonPressed() {
    if (_playerController.playerStateModel.playerStateDef == null) {
      return;
    }

    final TrackDef track = _playerController.playerStateModel.playerStateDef!.track!;
    final String trackLink = track.externalUrls[SpotifyItemTypesDef.Spotify]!;

    Clipboard.setData(ClipboardData(text: trackLink));
    ToastService().queueToast(
      ToastData(type: ToastType.Success, title: "Track link copied to clipboard")
        ..toastDuration = 5 * ClockUtils.MillisecondsInSecond,
    );
  }

  @override
  Widget build(BuildContext context) {
    List<ContextActionData> additionalContextActions = [];

    bool canSkipPrevious = true;
    bool canSkipNext = true;
    bool canTransferPlayback = true;
    bool canShuffle = true;
    bool canSeek = true;
    List<RepeatState> repeatStates = RepeatState.values.toList();

    if (_playerController.playerStateModel.playerStateDef != null) {
      bool? isSkipPreviousNotAllowed =
          _playerController.playerStateModel.playerStateDef!.disallowedActions.skipPrevious;
      bool? isSkipNextNotAllowed = _playerController.playerStateModel.playerStateDef!.disallowedActions.skipNext;
      bool? isTransferPlaybackNotAllowed =
          _playerController.playerStateModel.playerStateDef!.disallowedActions.transferPlayback;
      bool? isShuffleNotAllowed = _playerController.playerStateModel.playerStateDef!.disallowedActions.shuffle;
      bool? isSeekNotAllowed = _playerController.playerStateModel.playerStateDef!.disallowedActions.seek;

      bool? isRepeatContextNotAllowed =
          _playerController.playerStateModel.playerStateDef!.disallowedActions.repeatContext;
      bool? isRepeatTrackNotAllowed = _playerController.playerStateModel.playerStateDef!.disallowedActions.repeatTrack;

      canSkipPrevious = isSkipPreviousNotAllowed == null || !isSkipPreviousNotAllowed;
      canSkipNext = isSkipNextNotAllowed == null || !isSkipNextNotAllowed;
      canTransferPlayback = isTransferPlaybackNotAllowed == null || !isTransferPlaybackNotAllowed;
      canShuffle = isShuffleNotAllowed == null || !isShuffleNotAllowed;
      canSeek = isSeekNotAllowed == null || !isSeekNotAllowed;

      if (isRepeatContextNotAllowed != null && isRepeatContextNotAllowed) {
        repeatStates.remove(RepeatState.Context);
      }
      if (isRepeatTrackNotAllowed != null && isRepeatTrackNotAllowed) {
        repeatStates.remove(RepeatState.Track);
      }
    }

    switch (_additionalActionsType) {
      case PlayerAdditionalActionsType.AdditionalArtists:
        {
          additionalContextActions = [];

          for (final ArtistDef artist in _artistController.additionalArtists) {
            additionalContextActions.add(
              ContextActionData(
                actionText: artist.name,
                onPressed: () => _handleArtistNamePressed(artist),
                actionIcon: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusCircle)),
                  child: RepaintBoundary(
                    child: ACachedCusImage(
                      imageUrl: artist.images.getSmallestImage().url,
                      imageWidth: StyleValues.GoogleFontIconSizeTiny,
                      imageHeight: StyleValues.GoogleFontIconSizeTiny,
                      memCacheWidth: StyleValues.GoogleFontIconSizeTiny,
                      memCacheHeight: StyleValues.GoogleFontIconSizeTiny,
                    ),
                  ),
                ),
              ),
            );
          }
        }
      case PlayerAdditionalActionsType.Devices:
        {
          additionalContextActions = [];
          final String currentDeviceId = _playerController.playerStateModel.playerStateDef?.device.id ?? "";
          final bool isPlayingLocally = _playerController.isPlayingLocally.value;

          for (final DeviceDef device in _playerController.playerStateModel.availableDevices) {
            final bool isSoloistSdk = device.name == SpotifyItemTypesDef.AppName;
            Color deviceColor = ColorValues.OffWhite;
            if (isPlayingLocally) {
              if (isSoloistSdk) {
                deviceColor = ColorValues.SpotifyMainColor;
              } else {
                deviceColor = ColorValues.OffWhite;
              }
            } else {
              deviceColor = device.id == currentDeviceId ? ColorValues.SpotifyMainColor : ColorValues.OffWhite;
            }

            additionalContextActions.add(
              ContextActionData(
                actionText: device.name.truncate(_MaxDeviceNameLength),
                onPressed: () => isSoloistSdk ? _handleSoloistPressed() : _handleDevicePressed(device),
                actionIcon: Icon(PlayerUtils.resolveDeviceIcon(device.type), color: deviceColor),
                textColor: deviceColor,
              ),
            );
          }
        }
    }

    return Focus(
      autofocus: true,
      onKeyEvent: _handleKeyEvent,

      child: SizedBox.expand(
        child: Stack(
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

            Center(
              child: Padding(
                padding: EdgeInsets.all(StyleValues.Space400),
                child: Column(
                  spacing: StyleValues.Space400,
                  children: [
                    // Album Art
                    MouseRegion(
                      cursor: SystemMouseCursors.click,

                      child: GestureDetector(
                        onTap: _handleAlbumNamePressed,
                        child: SizedBox.square(
                          dimension: StyleValues.Size700,
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                            child: ValueListenableBuilder<String>(
                              valueListenable: _playerController.playerStateModel.albumArt,
                              builder: (_, String albumArtUrl, _) {
                                return RepaintBoundary(
                                  child: ACachedCusImage(
                                    imageUrl: albumArtUrl,
                                    imageWidth: StyleValues.Size700,
                                    imageHeight: StyleValues.Size700,
                                    memCacheWidth: StyleValues.Size700,
                                    memCacheHeight: StyleValues.Size700,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Track Name
                    ValueListenableBuilder<String>(
                      valueListenable: _playerController.playerStateModel.trackName,
                      builder: (_, String trackName, _) {
                        return AUnderlineAnimatedText(
                          onPressed: _handleAlbumNamePressed,
                          text: trackName.truncate(_MaxTrackNameLength),
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700,
                            fontSize: FontValues.TextSize100,
                            color: ColorValues.OffWhite,
                          ),
                        );
                      },
                    ),

                    // Artist Image, Album Name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      spacing: StyleValues.Space400,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: StyleValues.Space200,

                          children: [
                            // Artist Image
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              onEnter: (_) => _handleArtistNameEntered(),
                              onExit: (_) => _handleArtistNameExited(),

                              child: GestureDetector(
                                onTap: () => _handleArtistNamePressed(_artistController.artistDef.value),

                                child: ValueListenableBuilder<ArtistDef?>(
                                  valueListenable: _artistController.artistDef,
                                  builder: (_, ArtistDef? artist, _) {
                                    return artist == null
                                        ? SizedBox.shrink()
                                        : ClipRRect(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(StyleValues.BorderRadiusCircle),
                                            ),
                                            child: RepaintBoundary(
                                              child: ACachedCusImage(
                                                imageUrl: artist.images.getSmallestImage().url,
                                                imageWidth: StyleValues.GoogleFontIconSizeTiny,
                                                imageHeight: StyleValues.GoogleFontIconSizeTiny,
                                                memCacheWidth: StyleValues.GoogleFontIconSizeTiny,
                                                memCacheHeight: StyleValues.GoogleFontIconSizeTiny,
                                              ),
                                            ),
                                          );
                                  },
                                ),
                              ),
                            ),

                            // Artist Name
                            CompositedTransformTarget(
                              link: _additionalArtistCountLink,

                              child: ValueListenableBuilder<String>(
                                valueListenable: _playerController.playerStateModel.artistName,
                                builder: (_, String artistName, _) {
                                  return MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    onEnter: (_) => _handleArtistNameEntered(),
                                    onExit: (_) => _handleArtistNameExited(),

                                    child: GestureDetector(
                                      onTap: () => _handleArtistNamePressed(_artistController.artistDef.value),

                                      child: AUnderlineAnimatedText(
                                        isHovered: _isArtistHovered,
                                        onPressed: () => _handleArtistNamePressed(_artistController.artistDef.value),
                                        text: artistName.truncate(_MaxArtistNameLength),
                                        style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.w400,
                                          fontSize: FontValues.TextSize50,
                                          color: ColorValues.OffWhite,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),

                        // Album Name
                        Container(
                          padding: const EdgeInsets.all(StyleValues.Space100),
                          decoration: BoxDecoration(
                            color: _albumPrimaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(StyleValues.BorderRadiusDefault)),
                          ),
                          child: ValueListenableBuilder<String>(
                            valueListenable: _playerController.playerStateModel.albumName,
                            builder: (_, String albumName, _) {
                              return AUnderlineAnimatedText(
                                onPressed: _handleAlbumNamePressed,
                                text: albumName.truncate(_MaxAlbumNameLength),
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w400,
                                  fontSize: FontValues.TextSize25,
                                  color: _albumContrastingColor,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    // Current Time, Seek Bar, Total Time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Current Time
                        ValueListenableBuilder<int>(
                          valueListenable: _playerController.playerStateModel.trackProgress,
                          builder: (_, int trackProgress, _) {
                            return Text(
                              trackProgress.durationMillisToString(),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize25,
                                color: ColorValues.OffWhite,
                              ),
                            );
                          },
                        ),

                        // Seek Bar
                        SizedBox(
                          width: StyleValues.SizeColumn3,
                          height: StyleValues.IconSizeTiny,
                          child: Opacity(
                            opacity: canSeek ? StyleValues.ItemDefaultOpacity : StyleValues.ItemRestrictedOpacity,

                            child: SliderTheme(
                              data: SliderThemeData(
                                // Colors
                                thumbColor: _albumPrimaryColor,
                                activeTrackColor: _albumPrimaryColor,
                                inactiveTrackColor: ColorValues.SpotifyMainGray,

                                // Size
                                thumbShape: RoundSliderThumbShape(
                                  enabledThumbRadius: StyleValues.PlayerSliderThumbSize,
                                ),
                              ),
                              child: ValueListenableBuilder<int>(
                                valueListenable: _playerController.playerStateModel.trackProgress,
                                builder: (_, int value, _) {
                                  return Slider(
                                    value: value.toDouble(),
                                    min: 0,
                                    max: _playerController.playerStateModel.trackLengthMs.value.toDouble(),
                                    onChanged: (double changeValue) {
                                      if (canSeek) {
                                        _handleTrackPositionChanged(changeValue);
                                      }
                                    },
                                    onChangeEnd: (double changeValue) {
                                      if (canSeek) {
                                        _handleTrackPositionChangeEnd(changeValue);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        // Total Time
                        ValueListenableBuilder<int>(
                          valueListenable: _playerController.playerStateModel.trackLengthMs,
                          builder: (_, int trackLengthMs, _) {
                            return Text(
                              trackLengthMs.durationMillisToString(),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize25,
                                color: ColorValues.OffWhite,
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    // Shuffle, Seek Left, Play/Pause, Seek Right, Repeat
                    Row(
                      spacing: StyleValues.Space200,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Shuffle Button
                        Opacity(
                          opacity: canShuffle ? StyleValues.ItemDefaultOpacity : StyleValues.ItemRestrictedOpacity,

                          child: ValueListenableBuilder<bool>(
                            valueListenable: _playerController.playerStateModel.isShuffleActive,
                            builder: (_, bool isShuffleActive, _) {
                              return AIconOnlyButton(
                                icon: const FaIcon(FontAwesomeIcons.shuffle),
                                onPressed: () {
                                  if (canShuffle) {
                                    _handleShufflePressed();
                                  }
                                },
                                iconColor: isShuffleActive ? ColorValues.SpotifyMainColor : ColorValues.OffWhite,
                              );
                            },
                          ),
                        ),

                        // Seek Left Button
                        Opacity(
                          opacity: canSkipPrevious ? StyleValues.ItemDefaultOpacity : StyleValues.ItemRestrictedOpacity,

                          child: AIconOnlyButton(
                            icon: FaIcon(FontAwesomeIcons.caretLeft),
                            iconSize: StyleValues.IconSizeSmall,
                            onPressed: () {
                              if (canSkipPrevious) {
                                _handleSkipToPreviousPressed();
                              }
                            },
                          ),
                        ),

                        // Play/Pause Button
                        Container(
                          width: StyleValues.Size250,
                          height: StyleValues.Size250,
                          decoration: BoxDecoration(
                            border: Border.all(color: ColorValues.OffWhite, width: StyleValues.StrokeWidth),
                            shape: BoxShape.circle,
                          ),
                          child: AIconOnlyButton(
                            onPressed: _handlePlayPauseButtonPressed,
                            iconSize: StyleValues.IconSizeDefault,
                            icon: AnimatedIcon(icon: AnimatedIcons.play_pause, progress: _isPlayingAnimController),
                          ),
                        ),

                        // Seek Right Button
                        Opacity(
                          opacity: canSkipNext ? StyleValues.ItemDefaultOpacity : StyleValues.ItemRestrictedOpacity,

                          child: AIconOnlyButton(
                            icon: FaIcon(FontAwesomeIcons.caretRight),
                            iconSize: StyleValues.IconSizeSmall,
                            onPressed: () {
                              if (canSkipNext) {
                                _handleSkipToNextPressed();
                              }
                            },
                          ),
                        ),

                        // Repeat Button
                        Opacity(
                          opacity: repeatStates.length > 1
                              ? StyleValues.ItemDefaultOpacity
                              : StyleValues.ItemRestrictedOpacity,

                          child: AIconOnlyButton(
                            iconSize: StyleValues.GoogleFontIconSizeTiny,
                            icon: ValueListenableBuilder<RepeatState>(
                              valueListenable: _playerController.playerStateModel.repeatState,
                              builder: (_, RepeatState repeatState, _) {
                                return Icon(
                                  PlayerUtils.resolveRepeatIcon(repeatState),
                                  color: PlayerUtils.resolveRepeatColor(repeatState),
                                  fontWeight: FontWeight.w900,
                                );
                              },
                            ),
                            onPressed: () {
                              _handleRepeatPressed(repeatStates);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Additional Artist Count Overlay
            CompositedTransformFollower(
              link: _additionalArtistCountLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topRight,
              followerAnchor: Alignment.bottomLeft,
              offset: const Offset(0, StyleValues.Space200),

              child: ValueListenableBuilder<int>(
                valueListenable: _playerController.playerStateModel.additionalArtistCount,
                builder: (_, int additionalArtistCount, _) {
                  return additionalArtistCount > 1
                      ? Builder(
                          builder: (BuildContext animatedUnderlineContext) {
                            return AUnderlineAnimatedText(
                              text: "+${additionalArtistCount - 1}",
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                fontSize: FontValues.TextSize_100,
                                color: ColorValues.OffWhite,
                              ),
                              onPressed: () => _handleAdditionalArtistsPressed(animatedUnderlineContext),
                            );
                          },
                        )
                      : SizedBox.shrink();
                },
              ),
            ),

            // Volume Button
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsetsGeometry.only(left: StyleValues.Space200, bottom: StyleValues.Space200),
                child: CompositedTransformTarget(
                  link: _volumeOverlayLink,
                  child: Listener(
                    onPointerSignal: (PointerSignalEvent event) {
                      if (event is PointerScrollEvent) {
                        _handleVolumeScrolledEvent(event);
                      }
                    },
                    child: AIconOnlyButton(
                      icon: ValueListenableBuilder<int>(
                        valueListenable: _playerController.playerStateModel.volumePercent,
                        builder: (_, int volumePercent, _) {
                          return FaIcon(PlayerUtils.resolveVolumeIcon(volumePercent));
                        },
                      ),
                      onEnter: _handleVolumeIconEntered,
                      onExit: _handleVolumeIconExited,
                      onPressed: _handleVolumePressed,
                    ),
                  ),
                ),
              ),
            ),

            // Device Button, Favorite Button
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: StyleValues.Space200, bottom: StyleValues.Space200),
                child: Row(
                  spacing: StyleValues.Space200,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Share Button
                    AIconOnlyButton(
                      iconSize: StyleValues.GoogleFontIconSizeTiny,
                      iconColor: ColorValues.OffWhite,
                      icon: Icon(Icons.link, color: ColorValues.OffWhite),
                      onPressed: _handleCopyLinkButtonPressed,
                    ),

                    // Device Button
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        _playerController.playerStateModel.deviceType,
                        _playerController.isPlayingLocally,
                      ]),
                      builder: (BuildContext context, _) {
                        return Opacity(
                          opacity: canTransferPlayback
                              ? StyleValues.ItemDefaultOpacity
                              : StyleValues.ItemRestrictedOpacity,

                          child: AIconOnlyButton(
                            iconSize: StyleValues.IconSizeTiny + StyleValues.Space100,
                            icon: Icon(
                              PlayerUtils.resolveDeviceIcon(_playerController.playerStateModel.deviceType.value),
                              color: _playerController.isPlayingLocally.value
                                  ? ColorValues.SpotifyMainColor
                                  : ColorValues.OffWhite,
                            ),
                            onPressed: () {
                              if (canTransferPlayback) {
                                _handleDevicesPressed(context);
                              }
                            },
                          ),
                        );
                      },
                    ),

                    // Queue Button
                    AIconOnlyButton(
                      iconSize: StyleValues.GoogleFontIconSizeTiny,
                      iconColor: ColorValues.OffWhite,
                      icon: Icon(Icons.queue_music, color: ColorValues.OffWhite),
                      onPressed: _handleQueueButtonPressed,
                    ),

                    // Favorite Button
                    ValueListenableBuilder<bool>(
                      valueListenable: _playerController.playerStateModel.isFavorite,
                      builder: (_, bool isFavorite, _) {
                        return MFavoriteButton(
                          isFavorite: _playerController.playerStateModel.isFavorite.value,
                          favAnimController: _favoriteAnimController,
                          onPressed: _handleFavoriteButtonPressed,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Volume Slider
            CompositedTransformFollower(
              link: _volumeOverlayLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.centerRight,
              followerAnchor: Alignment.centerLeft,
              offset: const Offset(-StyleValues.Space300, 0),

              child: IgnorePointer(
                ignoring: !_volumeOverlayVisible,

                child: AnimatedOpacity(
                  opacity: _volumeOverlayVisible ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: StyleValues.AnimDurationShort),

                  child: Listener(
                    onPointerSignal: (PointerSignalEvent event) {
                      if (event is PointerScrollEvent) {
                        _handleVolumeScrolledEvent(event);
                      }
                    },
                    child: MouseRegion(
                      onEnter: _handleVolumeIconEntered,
                      onExit: _handleVolumeIconExited,
                      cursor: SystemMouseCursors.click,

                      child: SizedBox(
                        width: StyleValues.Size600,
                        height: StyleValues.IconSizeTiny,
                        child: SliderTheme(
                          data: SliderThemeData(
                            // Colors
                            thumbColor: ColorValues.SpotifyMainColor,
                            activeTrackColor: ColorValues.SpotifyMainColor,
                            inactiveTrackColor: ColorValues.SpotifyMainGray,

                            // Size
                            thumbShape: RoundSliderThumbShape(enabledThumbRadius: StyleValues.PlayerSliderThumbSize),
                          ),
                          child: ValueListenableBuilder<int>(
                            valueListenable: _playerController.playerStateModel.volumePercent,
                            builder: (_, int volumePercent, _) {
                              return Slider(
                                value: volumePercent.toDouble(),
                                min: DeviceDef.MinVolume.toDouble(),
                                max: DeviceDef.MaxVolume.toDouble(),
                                onChanged: _handleVolumeChange,
                                onChangeEnd: _handleVolumeChangeEnd,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Additional Artists
            if (_additionalActionsOverlayVisible)
              MContextActionButtonList(
                onPressed: _closeAdditionalActionsOverlay,

                actions: additionalContextActions,
                positionX: _additionalActionsPositionX - StyleValues.Space200,
                positionY: _additionalActionsPositionY + StyleValues.Space500,
              ),
          ],
        ),
      ),
    );
  }
}

enum VolumeDebounceState { Debouncing, Idle, RequestSent }

enum PlayerAdditionalActionsType { AdditionalArtists, Devices }
