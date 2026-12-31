// Membuat gambar untuk README:
// flutter test --update-goldens tool/screenshots_test.dart
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:toefl_tracker/app_store.dart';
import 'package:toefl_tracker/main.dart';
import 'package:toefl_tracker/profile.dart';
import 'package:toefl_tracker/test_result.dart';

Future<void> loadFonts() async {
  final families =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in families.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(loadFonts);

  for (final brightness in Brightness.values) {
    testWidgets('tangkapan layar ${brightness.name}', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final store = await AppStore.open();
      // Bayangan asli, bukan garis hitam pengganti dari kerangka tes
      debugDisableShadows = false;
      await tester.pumpWidget(ToeflApp(store: Future.value(store)));

      Future<void> shoot(String name) async {
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../docs/screenshots/$name-${brightness.name}.png'),
        );
      }

      await shoot('kosong');

      // Data contoh, bukan hasil tes sungguhan
      final today = DateUtils.dateOnly(DateTime.now());
      for (final (days, l, s, r) in [
        (150, 44, 41, 43),
        (118, 47, 42, 46),
        (80, 46, 45, 48),
        (41, 51, 46, 50),
        (6, 55, 48, 53),
      ]) {
        await store.add(
          TestResult(
            date: DateTime(today.year, today.month, today.day - days),
            scores: {
              Section.listening: l,
              Section.structure: s,
              Section.reading: r,
            },
          ),
        );
      }
      await store.saveProfile(
        Profile(
          name: 'Rifki',
          target: 550,
          examDate: DateTime(today.year, today.month, today.day + 24),
        ),
      );
      // Mulai ulang, supaya Profil memuat isian yang baru disimpan
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ToeflApp(store: Future.value(store)));
      await shoot('beranda');
      for (final tab in ['Riwayat', 'Grafik', 'Profil']) {
        await tester.tap(find.text(tab));
        await shoot(tab.toLowerCase());
      }
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catat tes'));
      await tester.pumpAndSettle();
      for (final (label, score) in [
        ('Listening', '56'),
        ('Structure', '52'),
        ('Reading', '54'),
      ]) {
        await tester.enterText(
          find.widgetWithText(TextFormField, label),
          score,
        );
      }
      await shoot('catat');
      debugDisableShadows = true;
    });
  }
}
