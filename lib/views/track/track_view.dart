import 'package:idk_some_flutter_app/data/track/track_def.dart';
import 'package:material_ui/material_ui.dart';

class TrackView extends StatefulWidget {
  final String trackId;
  final TrackDef trackDef;

  const TrackView({super.key, required this.trackId, required this.trackDef});

  @override
  State<TrackView> createState() => _TrackViewState();
}

class _TrackViewState extends State<TrackView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Track View: ${widget.trackDef.id}')));
  }
}
