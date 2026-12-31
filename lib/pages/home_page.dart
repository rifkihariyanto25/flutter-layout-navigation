import 'package:material_ui/material_ui.dart';

import '../result_store.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final ResultStore store;

  @override
  Widget build(BuildContext context) {
    final latest = store.results.firstOrNull;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan TOEFL')),
      body: latest == null
          ? const Center(child: Text('Belum ada hasil tes.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text('Skor terakhir', style: text.titleMedium),
                Text('${latest.total}', style: text.displayLarge),
                Text(
                  MaterialLocalizations.of(context).formatFullDate(latest.date),
                ),
                const SizedBox(height: 16),
                for (final MapEntry(key: section, value: score)
                    in latest.scores.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(section.label),
                    trailing: Text('$score', style: text.titleLarge),
                  ),
              ],
            ),
    );
  }
}
