import 'package:flutter_test/flutter_test.dart';
import 'package:toefl_tracker/main.dart';

void main() {
  testWidgets('pindah tab, lalu tombol kembali membawa ke Beranda', (
    tester,
  ) async {
    await tester.pumpWidget(const ToeflApp());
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
