import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/result_store.dart';

void main() {
  testWidgets('pindah tab, lalu tombol kembali membawa ke Beranda', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(ToeflApp(store: ResultStore.open()));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada hasil tes.'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat masih kosong.'), findsOneWidget);
    expect(find.text('Belum ada hasil tes.'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada hasil tes.'), findsOneWidget);
  });
}
