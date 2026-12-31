/// Bagian tes TOEFL ITP Level 1 dan rentang skornya menurut ETS.
enum Section {
  listening('Listening', 68),
  structure('Structure', 68),
  reading('Reading', 67);

  const Section(this.label, this.max);

  static const min = 31;

  final String label;
  final int max;

  bool accepts(int score) => score >= min && score <= max;
}

class TestResult {
  TestResult({required this.date, required this.scores}) {
    for (final section in Section.values) {
      final score = scores[section];
      if (score == null || !section.accepts(score)) {
        throw FormatException('Nilai ${section.label} tidak valid: $score');
      }
    }
  }

  factory TestResult.fromJson(Map<String, dynamic> json) => TestResult(
    date: DateTime.parse(json['date'] as String),
    scores: {
      for (final section in Section.values) section: json[section.name] as int,
    },
  );

  static const minTotal = 310;
  static const maxTotal = 677;

  final DateTime date;
  final Map<Section, int> scores;

  /// Rata-rata tiga bagian dikali sepuluh, dibulatkan.
  int get total => (scores.values.reduce((a, b) => a + b) * 10 / 3).round();

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String().substring(0, 10),
    for (final section in Section.values) section.name: scores[section],
  };
}

/// Rata-rata tiap bagian. [results] tidak boleh kosong.
Map<Section, double> averageScores(Iterable<TestResult> results) => {
  for (final section in Section.values)
    section:
        results.map((r) => r.scores[section]!).reduce((a, b) => a + b) /
        results.length,
};

/// Bagian dengan rata-rata terendah, bisa lebih dari satu bila seri.
List<Section> weakestSections(Map<Section, double> averages) {
  final lowest = averages.values.reduce((a, b) => a < b ? a : b);
  return [
    for (final entry in averages.entries)
      if (entry.value == lowest) entry.key,
  ];
}
