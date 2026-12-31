import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/app_store.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/profile.dart';
import 'package:toefl_tracker/test_result.dart';

TestResult result(DateTime date, int listening, int structure, int reading) =>
    TestResult(
      date: date,
      scores: {
        Section.listening: listening,
        Section.structure: structure,
        Section.reading: reading,
      },
    );

void main() {
  test('bagian terlemah bisa seri', () {
    List<Section> weakest(int l, int s, int r) =>
        weakestSections(averageScores([result(DateTime(2026), l, s, r)]));
    expect(weakest(50, 45, 48), [Section.structure]);
    expect(weakest(45, 45, 48), [Section.listening, Section.structure]);
  });

  testWidgets('grafik dan saran muncul di HP kecil dengan teks besar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = await AppStore.open();
    await tester.pumpWidget(ToeflApp(store: Future.value(store)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grafik'));
    await tester.pumpAndSettle();
    expect(
      find.text('Grafik muncul setelah kamu mencatat tes.'),
      findsOneWidget,
    );

    await store.saveProfile(const Profile(target: 677));
    await store.add(result(DateTime(2026, 1, 5), 31, 31, 31));
    await tester.pumpAndSettle();
    expect(
      find.text('Catat satu tes lagi untuk melihat perubahannya.'),
      findsOneWidget,
    );

    await store.add(result(DateTime(2026, 5, 17), 50, 40, 45));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(
        'Grafik total skor. 5 Jan 2026: 310, 17 Mei 2026: 450. Target 677.',
      ),
      findsOneWidget,
    );
    expect(find.text('Naik 140 poin sejak tes pertama.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Latih dulu: Structure'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
  });
}
