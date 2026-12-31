import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/result_store.dart';
import 'package:toefl_tracker/test_result.dart';

void main() {
  testWidgets('mengubah, menghapus, dan membatalkan hapus', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = await ResultStore.open();
    await store.add(
      TestResult(
        date: DateTime(2026, 5, 17),
        scores: {for (final section in Section.values) section: 50},
      ),
    );
    await tester.pumpWidget(ToeflApp(store: Future.value(store)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('17 Mei 2026'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Listening'),
      '60',
    );
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(store.results.single.total, 533);
    expect(store.results.single.date, DateTime(2026, 5, 17));

    await tester.tap(find.text('17 Mei 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(store.results, isEmpty);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('17 Mei 2026'), findsOneWidget);
    expect((await ResultStore.open()).results.single.total, 533);
  });
}
