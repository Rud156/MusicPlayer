import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idk_some_flutter_app/constants/color_values.dart';
import 'package:idk_some_flutter_app/constants/style_values.dart';
import 'package:idk_some_flutter_app/services/history_service.dart';
import 'package:idk_some_flutter_app/views/main_builder/app_routes.dart';
import 'package:idk_some_flutter_app/widgets/atoms/buttons/a_icon_only_button.dart';
import 'package:material_ui/material_ui.dart';

class MNavigatorBar extends StatefulWidget {
  final String? route;

  const MNavigatorBar({super.key, required this.route});

  @override
  State<MNavigatorBar> createState() => _MNavigatorBarState();
}

class _MNavigatorBarState extends State<MNavigatorBar> {
  // Constants
  static const List<String> _HomeRoutes = [
    AppRoutes.Home,
    AppRoutes.Track,
    AppRoutes.Artist,
    AppRoutes.Album,
    AppRoutes.Playlist,
  ];
  static const List<String> _SearchRoutes = [AppRoutes.Search];
  static const List<String> _LibraryRoutes = [AppRoutes.Library];

  Color _activeColor(bool isActive) => isActive ? ColorValues.SpotifyMainColor : ColorValues.OffWhite;

  bool _isActive(List<String> allowedRouteNames) {
    return allowedRouteNames.contains(widget.route);
  }

  @override
  Widget build(BuildContext context) {
    return widget.route == AppRoutes.Loader
        ? const SizedBox.shrink()
        : Column(
            spacing: StyleValues.Space200,
            children: [
              // Home Buttons
              AIconOnlyButton(
                icon: FaIcon(FontAwesomeIcons.solidHouse),
                iconColor: _activeColor(_isActive(_HomeRoutes)),
                onPressed: () => HistoryService().pushNamed(context, AppRoutes.Home),
              ),

              // Search Button
              AIconOnlyButton(
                icon: FaIcon(FontAwesomeIcons.magnifyingGlassChart),
                iconColor: _activeColor(_isActive(_SearchRoutes)),
                onPressed: () => HistoryService().pushNamed(context, AppRoutes.Search),
              ),

              // Library Button
              AIconOnlyButton(
                icon: FaIcon(FontAwesomeIcons.book),
                iconColor: _activeColor(_isActive(_LibraryRoutes)),
                onPressed: () => HistoryService().pushNamed(context, AppRoutes.Library),
              ),
            ],
          );
  }
}
