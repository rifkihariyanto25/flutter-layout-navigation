import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../theme.dart';
import '../widgets/empty_message.dart';
import '../widgets/paper.dart';
import 'result_form_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final results = store.results;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat tes')),
      body: results.isEmpty
          ? const EmptyMessage(
              title: 'Riwayat masih kosong.',
              body: 'Setiap tes yang kamu catat akan tersusun di sini.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: results.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final result = results[index];
                return Paper(
                  padding: 0,
                  child: ListTile(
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
                      style: text.titleMedium,
                    ),
                    subtitle: Text(
                      [
                        for (final entry in result.scores.entries)
                          '${entry.key.label} ${entry.value}',
                      ].join(', '),
                    ),
                    trailing: Text(
                      '${result.total}',
                      style: text.titleLarge!.merge(scoreStyle),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
