import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/app_store.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/profile.dart';

void main() {
  test('hitung mundur memakai hari kalender', () {
    final profile = Profile(examDate: DateTime(2026, 5, 17));
    expect(profile.daysToExam(DateTime(2026, 5, 16, 23, 59)), 1);
    expect(profile.daysToExam(DateTime(2026, 5, 17, 23, 59)), 0);
    expect(profile.daysToExam(DateTime(2026, 5, 18)), -1);
    expect(const Profile().daysToExam(DateTime(2026)), isNull);
  });

  testWidgets('profil tersimpan, target di luar rentang ditolak', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = await AppStore.open();
    await tester.pumpWidget(ToeflApp(store: Future.value(store)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Nama'), 'Rifki');
    final target = find.widgetWithText(TextFormField, 'Target skor');
    await tester.enterText(target, '700');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(store.profile.name, '');

    await tester.enterText(target, '550');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    final saved = (await AppStore.open()).profile;
    expect((saved.name, saved.target, saved.examDate), ('Rifki', 550, null));
  });
}
