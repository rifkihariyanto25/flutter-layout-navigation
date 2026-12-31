import 'package:material_ui/material_ui.dart';

import '../result_store.dart';
import 'result_form_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.store});

  final ResultStore store;

  @override
  Widget build(BuildContext context) {
    final results = store.results;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat tes')),
      body: results.isEmpty
          ? const Center(child: Text('Riwayat masih kosong.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final result = results[index];
                return ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ResultFormPage(store: store, editing: result),
                    ),
                  ),
                  title: Text(
                    MaterialLocalizations.of(context)
                        .formatShortDate(result.date),
                  ),
                  subtitle: Text(
                    [
                      for (final entry in result.scores.entries)
                        '${entry.key.label} ${entry.value}',
                    ].join(', '),
                  ),
                  trailing: Text('${result.total}', style: text.titleLarge),
                );
              },
            ),
    );
  }
}
