import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/app_store.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  // Layar 320x568 dengan teks dua kali lipat: isi yang meluber menggagalkan tes
  for (final scale in [1.0, 2.0]) {
    testWidgets('mencatat tes di HP kecil, ukuran teks ${scale}x', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final store = await AppStore.open();
      await tester.pumpWidget(ToeflApp(store: Future.value(store)));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      Future<void> fill(String label, String score) async {
        final field = find.widgetWithText(TextFormField, label);
        await tester.scrollUntilVisible(
          field,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(field, score);
        await tester.pump();
      }

      Future<void> save() async {
        final button = find.text('Simpan');
        await tester.scrollUntilVisible(
          button,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await fill('Listening', '55');
      await fill('Structure', '50');
      await fill('Reading', '68');
      await save();
      expect(store.results, isEmpty);

      await fill('Reading', '53');
      await save();
      expect(store.results.single.total, 527);
      expect(find.bySemanticsLabel('Total skor 527'), findsOneWidget);
    });
  }
}
