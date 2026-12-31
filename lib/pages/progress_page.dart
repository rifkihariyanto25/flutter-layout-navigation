import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../score_chart.dart';
import '../test_result.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perkembangan')),
      body: store.results.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Grafik muncul setelah kamu mencatat tes.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _content(context, store.results),
    );
  }

  Widget _content(BuildContext context, List<TestResult> results) {
    final text = Theme.of(context).textTheme;
    final recent = results.take(3);
    final averages = averageScores(recent);
    final weakest = weakestSections(averages);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        ScoreChart(
          results: results.reversed.toList(),
          target: store.profile.target,
        ),
        const SizedBox(height: 16),
        Text(
          results.length == 1
              ? 'Catat satu tes lagi untuk melihat perubahannya.'
              : switch (results.first.total - results.last.total) {
                  > 0 && final change => 'Naik $change poin sejak tes pertama.',
                  0 => 'Sama dengan tes pertama.',
                  final change => 'Turun ${-change} poin sejak tes pertama.',
                },
          style: text.titleMedium,
        ),
        const SizedBox(height: 32),
        Text(
          weakest.length == Section.values.length
              ? 'Ketiga bagian seimbang'
              : 'Latih dulu: ${weakest.map((s) => s.label).join(' dan ')}',
          style: text.titleLarge,
        ),
        Text(
          recent.length == 1
              ? 'Dilihat dari tes terakhir.'
              : 'Dilihat dari rata-rata ${recent.length} tes terakhir.',
        ),
        for (final MapEntry(key: section, value: average) in averages.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(section.label),
            trailing: Text(
              average.toStringAsFixed(1).replaceAll('.', ','),
              style: text.titleLarge,
            ),
          ),
      ],
    );
  }
}
