import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/core/constants/daily_verses.dart';

dynamic _json(String path) => jsonDecode(File(path).readAsStringSync());

void main() {
  group('azkar.json', () {
    final data = _json('assets/json/azkar.json');
    final azkar = (data['azkar'] as List).cast<Map<String, dynamic>>();
    final categories =
        (data['categories'] as List).cast<Map<String, dynamic>>();

    test('chaque catégorie annonce le nombre réel d\'azkar et n\'est pas vide',
        () {
      for (final c in categories) {
        final n = azkar.where((a) => a['categoryId'] == c['id']).length;
        expect(n, greaterThan(0), reason: c['id']);
        expect(c['totalCount'], n, reason: c['id']);
      }
    });

    test('chaque zikr a un texte arabe, une traduction et une source', () {
      for (final a in azkar) {
        expect((a['arabic'] as String).trim(), isNotEmpty);
        expect((a['translation'] as String).trim(), isNotEmpty);
        expect((a['source'] as String).trim(), isNotEmpty,
            reason: 'id ${a['id']}');
        expect(a['repeatCount'] as int, greaterThan(0));
      }
    });

    test('identifiants uniques et catégories connues', () {
      final ids = azkar.map((a) => a['id']).toSet();
      expect(ids.length, azkar.length);
      final catIds = categories.map((c) => c['id']).toSet();
      for (final a in azkar) {
        expect(catIds, contains(a['categoryId']));
      }
    });

    test(
        'matin et soir contiennent Ayat al-Kursi et les trois sourates protectrices',
        () {
      for (final cat in ['morning', 'evening']) {
        final texts = azkar
            .where((a) => a['categoryId'] == cat)
            .map((a) => a['arabic'] as String);
        expect(texts.any((t) => t.contains('الْحَيُّ الْقَيُّومُ')), isTrue,
            reason: cat);
        expect(texts.any((t) => t.contains('قُلْ هُوَ اللَّهُ أَحَدٌ')), isTrue,
            reason: cat);
        expect(texts.any((t) => t.contains('بِرَبِّ الْفَلَقِ')), isTrue,
            reason: cat);
        expect(texts.any((t) => t.contains('بِرَبِّ النَّاسِ')), isTrue,
            reason: cat);
      }
    });
  });

  test('tasbih.json : chaque entrée cite sa source', () {
    final list = (_json('assets/json/tasbih.json')['tasbih_list'] as List)
        .cast<Map<String, dynamic>>();
    for (final t in list) {
      expect(t['benefit'] as String, matches(RegExp(r'\(.*\d+.*\)')),
          reason: t['transliteration']);
      expect(t['count'] as int, greaterThan(0));
    }
  });

  test('names_of_allah.json : 99 noms numérotés de 1 à 99', () {
    final names = (_json('assets/json/names_of_allah.json')['names'] as List)
        .cast<Map<String, dynamic>>();
    expect(names.length, 99);
    expect(names.map((n) => n['number']).toList(),
        List.generate(99, (i) => i + 1));
    expect(names.map((n) => n['arabic']).toSet().length, 99);
  });

  test('verset du jour : stable pour une date, varie d\'un jour à l\'autre',
      () {
    final d = DateTime(2026, 5, 1);
    expect(DailyVerses.forDate(d),
        same(DailyVerses.forDate(DateTime(2026, 5, 1, 23))));
    expect(DailyVerses.forDate(d),
        isNot(same(DailyVerses.forDate(DateTime(2026, 5, 2)))));
  });
}
