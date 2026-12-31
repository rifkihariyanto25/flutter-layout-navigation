import 'test_result.dart';

class Profile {
  const Profile({this.name = '', this.target, this.examDate});

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    name: json['name'] as String,
    target: json['target'] as int?,
    examDate: switch (json['examDate'] as String?) {
      final date? => DateTime.parse(date),
      null => null,
    },
  );

  final String name;
  final int? target;
  final DateTime? examDate;

  static bool acceptsTarget(int target) =>
      target >= TestResult.minTotal && target <= TestResult.maxTotal;

  /// Negatif bila tanggal ujian sudah lewat, null bila belum diisi.
  int? daysToExam(DateTime now) {
    final exam = examDate;
    if (exam == null) return null;
    // UTC, supaya pergantian jam musim panas tidak menggeser hitungan
    return DateTime.utc(
      exam.year,
      exam.month,
      exam.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'target': target,
    'examDate': examDate?.toIso8601String().substring(0, 10),
  };
}
