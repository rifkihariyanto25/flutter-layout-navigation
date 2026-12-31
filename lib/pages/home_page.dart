import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan TOEFL')),
      body: const Center(child: Text('Belum ada hasil tes.')),
    );
  }
}
