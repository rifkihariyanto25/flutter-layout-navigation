import 'package:material_ui/material_ui.dart';

import '../test_result.dart';

/// Nilai tiap bagian dengan batang pada rentang skornya.
class SectionScores extends StatelessWidget {
  const SectionScores({
    super.key,
    required this.scores,
    this.highlighted = const [],
    this.decimals = 0,
  });

  final Map<Section, num> scores;
  final List<Section> highlighted;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final MapEntry(key: section, value: score) in scores.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: MergeSemantics(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(section.label, style: text.bodyLarge),
                      ),
                      Text(
                        score.toStringAsFixed(decimals).replaceAll('.', ','),
                        style: text.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value:
                          (score - Section.min) / (section.max - Section.min),
                      minHeight: 8,
                      color: highlighted.contains(section)
                          ? colors.primary
                          : colors.onSurface,
                      backgroundColor: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
