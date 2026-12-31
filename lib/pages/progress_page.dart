import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../test_result.dart';
import '../widgets/empty_message.dart';
import '../widgets/paper.dart';
import '../widgets/score_chart.dart';
import '../widgets/section_scores.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perkembangan')),
      body: store.results.isEmpty
          ? const EmptyMessage(
              title: 'Belum ada grafik.',
              body: 'Grafik muncul setelah kamu mencatat tes.',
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                results.length == 1
                    ? 'Catat satu tes lagi untuk melihat perubahannya.'
                    : switch (results.first.total - results.last.total) {
                        > 0 && final change =>
                          'Naik $change poin sejak tes pertama.',
                        0 => 'Sama dengan tes pertama.',
                        final change =>
                          'Turun ${-change} poin sejak tes pertama.',
                      },
                style: text.titleLarge,
              ),
              const SizedBox(height: 16),
              ScoreChart(
                results: results.reversed.toList(),
                target: store.profile.target,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const SizedBox(height: 8),
              SectionScores(
                scores: averages,
                decimals: 1,
                highlighted: weakest.length == Section.values.length
                    ? const []
                    : weakest,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
