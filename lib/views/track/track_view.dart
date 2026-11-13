import 'package:material_ui/material_ui.dart';

class TrackView extends StatefulWidget {
  final String trackId;

  const TrackView({super.key, required this.trackId});

  @override
  State<TrackView> createState() => _TrackViewState();
}

class _TrackViewState extends State<TrackView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Track View: ${widget.trackId}')));
  }
}
