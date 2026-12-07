import 'package:material_ui/material_ui.dart';

class UserQueueView extends StatelessWidget {
  const UserQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Queue')),
      body: const Center(child: Text('User Queue View')),
    );
  }
}
