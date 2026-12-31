import 'package:material_ui/material_ui.dart';

import '../app_store.dart';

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
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          profile.name.isEmpty ? 'Catatan TOEFL' : 'Halo, ${profile.name}',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (days != null && days >= 0)
            Card(
              margin: const EdgeInsets.only(bottom: 24),
              child: ListTile(
                leading: const Icon(Icons.event),
                title: Text(
                  days == 0 ? 'Ujianmu hari ini' : '$days hari lagi ujian',
                ),
                subtitle: Text(
                  MaterialLocalizations.of(context)
                      .formatFullDate(profile.examDate!),
                ),
              ),
            ),
          if (latest == null)
            const Text('Belum ada hasil tes.')
          else ...[
            Text('Skor terakhir', style: text.titleMedium),
            Text('${latest.total}', style: text.displayLarge),
            Text(MaterialLocalizations.of(context).formatFullDate(latest.date)),
          ],
          const SizedBox(height: 16),
          if (target == null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: onSetTarget,
                child: const Text('Pasang target skor'),
              ),
            )
          else ...[
            Text('Target $target', style: text.titleLarge),
            if (latest != null)
              Text(switch (target - latest.total) {
                > 0 && final gap => 'Kurang $gap poin lagi.',
                0 => 'Target tercapai.',
                final gap => 'Target tercapai, lebih ${-gap} poin.',
              }),
          ],
          if (latest != null) ...[
            const SizedBox(height: 16),
            for (final MapEntry(key: section, value: score)
                in latest.scores.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(section.label),
                trailing: Text('$score', style: text.titleLarge),
              ),
          ],
        ],
      ),
    );
  }
}
