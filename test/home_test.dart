import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/app_store.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/profile.dart';
import 'package:toefl_tracker/test_result.dart';

void main() {
  testWidgets('Beranda menampilkan selisih target dan hitung mundur', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = await AppStore.open();
    await tester.pumpWidget(ToeflApp(store: Future.value(store)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pasang target skor'));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal ujian'), findsOneWidget);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    await store.add(
      TestResult(
        date: DateTime(2026, 5, 17),
        scores: {for (final section in Section.values) section: 50},
      ),
    );
    final now = DateTime.now();
    Future<void> target(int score) async {
      await store.saveProfile(
        Profile(
          name: 'Rifki',
          target: score,
          examDate: DateTime(now.year, now.month, now.day + 10),
        ),
      );
      await tester.pumpAndSettle();
    }

    await target(550);
    expect(find.text('Halo, Rifki'), findsOneWidget);
    expect(find.text('10 hari lagi ujian'), findsOneWidget);
    expect(find.text('Kurang 50 poin lagi.'), findsOneWidget);
    await target(500);
    expect(find.text('Target tercapai.'), findsOneWidget);
    await target(480);
    expect(find.text('Target tercapai, lebih 20 poin.'), findsOneWidget);
  });
}
