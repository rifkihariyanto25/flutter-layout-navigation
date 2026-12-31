import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_result.dart';

/// Daftar hasil tes, terbaru di depan, disimpan di perangkat.
class ResultStore extends ChangeNotifier {
  ResultStore._(this._results);

  /// Gagal bila data tersimpan rusak, supaya tidak tertimpa daftar kosong.
  static Future<ResultStore> open() async {
    final saved = await _prefs.getString(_key);
    return ResultStore._([
      for (final item in jsonDecode(saved ?? '[]') as List)
        TestResult.fromJson(item as Map<String, dynamic>),
    ]);
  }

  static const _key = 'results';
  static SharedPreferencesAsync get _prefs => SharedPreferencesAsync();

  List<TestResult> _results;

  List<TestResult> get results => List.unmodifiable(_results);

  Future<void> add(TestResult result) => _save(_insert(_results, result));

  Future<void> replace(TestResult old, TestResult result) =>
      _save(_insert(_without(old), result));

  Future<void> remove(TestResult result) => _save(_without(result));

  List<TestResult> _without(TestResult result) => [
    for (final other in _results)
      if (!identical(other, result)) other,
  ];

  static List<TestResult> _insert(List<TestResult> list, TestResult result) {
    final index = list.indexWhere((other) => !other.date.isAfter(result.date));
    return [...list]..insert(index < 0 ? list.length : index, result);
  }

  // Tulis dulu, baru ubah daftar, supaya layar tidak menampilkan data yang gagal tersimpan
  Future<void> _save(List<TestResult> next) async {
    await _prefs.setString(_key, jsonEncode(next));
    _results = next;
    notifyListeners();
  }
}
