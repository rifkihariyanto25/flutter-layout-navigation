import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/result_store.dart';
import 'package:toefl_tracker/test_result.dart';

TestResult result(String date, int listening, int structure, int reading) =>
    TestResult(
      date: DateTime.parse(date),
      scores: {
        Section.listening: listening,
        Section.structure: structure,
        Section.reading: reading,
      },
    );

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  test('total mengikuti rentang TOEFL ITP', () {
    expect(result('2026-01-01', 31, 31, 31).total, 310);
    expect(result('2026-01-01', 68, 68, 67).total, 677);
    expect(result('2026-01-01', 55, 50, 53).total, 527);
  });

  test('nilai di luar rentang ditolak', () {
    expect(() => result('2026-01-01', 30, 50, 50), throwsFormatException);
    expect(() => result('2026-01-01', 50, 69, 50), throwsFormatException);
    expect(() => result('2026-01-01', 50, 50, 68), throwsFormatException);
  });

  test(
    'catatan urut dari terbaru dan tetap ada setelah dibuka ulang',
    () async {
      final store = await ResultStore.open();
      final march = result('2026-03-01', 50, 50, 50);
      await store.add(march);
      await store.add(result('2026-05-01', 55, 50, 53));
      await store.add(result('2026-01-01', 40, 40, 40));
      await store.replace(march, result('2026-06-01', 60, 60, 60));
      await store.remove(store.results.last);

      final reopened = await ResultStore.open();
      expect([for (final r in reopened.results) r.total], [600, 527]);
      expect(reopened.results.first.date, DateTime(2026, 6));
    },
  );

  test('data rusak tidak ditimpa', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('results', '[{"date":"2026-01-01"}]');
    await expectLater(ResultStore.open(), throwsA(anything));
    expect(await prefs.getString('results'), '[{"date":"2026-01-01"}]');
  });
}
