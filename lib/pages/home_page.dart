import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../widgets/paper.dart';
import '../widgets/score_sheet.dart';
import '../widgets/section_scores.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store, required this.onSetTarget});

  final AppStore store;
  final VoidCallback onSetTarget;

  @override
  Widget build(BuildContext context) {
    final latest = store.results.firstOrNull;
    final profile = store.profile;
    final target = profile.target;
    final days = profile.daysToExam(DateTime.now());
    final dates = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    final sheet = ScoreSheet(total: latest?.total);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (latest == null)
          const _Field(
            label: 'Skor terakhir',
            value: 'Belum ada',
            note: 'Catat tes pertamamu untuk mengisi lembar ini.',
          )
        else
          _Field(
            label: 'Tes terakhir',
            value: dates.formatShortDate(latest.date),
          ),
        if (target == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: onSetTarget,
              child: const Text('Pasang target'),
            ),
          )
        else
          _Field(
            label: 'Target',
            value: '$target',
            note: latest == null
                ? null
                : switch (target - latest.total) {
                    > 0 && final gap => 'Kurang $gap poin lagi.',
                    0 => 'Target tercapai.',
                    final gap => 'Target tercapai, lebih ${-gap} poin.',
                  },
          ),
        if (days != null && days >= 0)
          _Field(
            label: 'Ujian',
            value: days == 0 ? 'Hari ini' : '$days hari lagi',
            note: dates.formatShortDate(profile.examDate!),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          profile.name.isEmpty ? 'TOEFL Tracker' : 'Halo, ${profile.name}',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Paper(
            // Teks besar butuh lebar penuh, jadi rinciannya turun ke bawah lembar
            child: MediaQuery.textScalerOf(context).scale(14) > 20
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(alignment: Alignment.centerLeft, child: sheet),
                      const SizedBox(height: 24),
                      details,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sheet,
                      const SizedBox(width: 20),
                      Expanded(child: details),
                    ],
                  ),
          ),
          if (latest != null) ...[
            const SizedBox(height: 16),
            Paper(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nilai per bagian', style: text.titleMedium),
                  const SizedBox(height: 8),
                  SectionScores(scores: latest.scores),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Satu isian formulir: label, isi, garis bawah.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: text.bodySmall!.copyWith(color: theme.colorScheme.primary),
            ),
            Text(value, style: text.titleLarge),
            if (note case final note?) Text(note, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
