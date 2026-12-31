import 'package:material_ui/material_ui.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat tes')),
      body: const Center(child: Text('Riwayat masih kosong.')),
    );
  }
}
