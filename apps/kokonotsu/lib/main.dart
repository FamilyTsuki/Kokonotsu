import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const KokonotsuApp());
}

class KokonotsuApp extends StatelessWidget {
  const KokonotsuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kokonotsu',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kokonotsu')),
      body: const Center(child: Text('Aucun projet pour le moment.')),
    );
  }
}
