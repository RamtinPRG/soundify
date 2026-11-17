import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soundify')),
      body: const Center(
        child: Text('به Soundify خوش آمدید!', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
