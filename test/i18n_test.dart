import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/core/constants/daily_verses.dart';
import 'package:noor_app/core/i18n/app_lang.dart';
import 'package:noor_app/core/i18n/translations.dart';
import 'package:noor_app/core/utils/hijri_utils.dart';
import 'package:noor_app/core/utils/prayer_time_utils.dart';

/// Littéraux suivis de `.tr` ou `.trParams` dans le code de l'application.
Set<String> _usedKeys() {
  final lit = RegExp(
      r"""'((?:[^'\\\n]|\\.)*)'\s*\.(?:tr|trParams)\b|"((?:[^"\\\n]|\\.)*)"\s*\.(?:tr|trParams)\b""");
  final keys = <String>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (f.path.endsWith('translations.dart')) continue;
    for (final m in lit.allMatches(f.readAsStringSync())) {
      final raw = m.group(1) ?? m.group(2)!;
      expect(raw.contains(r'${'), isFalse,
          reason: 'interpolation dans une clé traduite (${f.path}) : $raw');
      keys.add(raw.replaceAllMapped(RegExp(r'\\(.)'), (e) {
        final c = e.group(1)!;
        return c == 'n' ? '\n' : c;
      }));
    }
  }
  return keys;
}

/// Clés construites à l'exécution (noms de prières, mois, fêtes…).
List<String> _dynamicKeys() => [
      for (final p in DailyPrayer.values) p.nameFr,
      for (final m in PrayerTimeUtils.methods) ...[m.label, m.description],
      for (final e in HijriUtils.events) ...[e.nameFr, e.description],
      'Mecquoise',
      'Médinoise',
    ];

Set<String> _params(String s) =>
    RegExp(r'@[a-z]+').allMatches(s).map((m) => m.group(0)!).toSet();

void main() {
  const en = AppTranslations.en;
  const ar = AppTranslations.ar;

  test('chaque texte traduit de l\'interface existe en anglais et en arabe',
      () {
    final keys = {..._usedKeys(), ..._dynamicKeys()};
    expect(keys.length, greaterThan(150));
    final missingEn = keys.where((k) => !en.containsKey(k)).toList();
    final missingAr = keys.where((k) => !ar.containsKey(k)).toList();
    expect(missingEn, isEmpty, reason: 'manquant en anglais');
    expect(missingAr, isEmpty, reason: 'manquant en arabe');
  });

  test('les mois hégiriens sont traduits', () {
    final src = File('lib/core/utils/hijri_utils.dart').readAsStringSync();
    final block = RegExp(r'const months = \[([\s\S]*?)\];').firstMatch(src)!;
    final months = RegExp(r"'((?:[^'\\]|\\.)*)'")
        .allMatches(block.group(1)!)
        .map((m) => m.group(1)!.replaceAll(r"\'", "'"))
        .toList();
    expect(months, hasLength(12));
    for (final m in months) {
      expect(en, contains(m));
      expect(ar, contains(m));
    }
  });

  test('les paramètres @… sont conservés dans chaque traduction', () {
    for (final k in en.keys) {
      expect(_params(en[k]!), _params(k), reason: 'en : $k');
      expect(_params(ar[k]!), _params(k), reason: 'ar : $k');
    }
    expect(ar.keys.toSet(), en.keys.toSet());
  });

  test('aucune traduction arabe vide', () {
    for (final e in ar.entries) {
      expect(e.value.trim(), isNotEmpty, reason: e.key);
    }
  });

  group('AppLang.resolve', () {
    test('choix explicite', () {
      expect(AppLang.resolve('ar'), 'ar');
      expect(AppLang.resolve('en'), 'en');
    });

    test('langue du téléphone, sinon français', () {
      expect(AppLang.resolve('system', device: const Locale('ar', 'SA')), 'ar');
      expect(AppLang.resolve('system', device: const Locale('en', 'GB')), 'en');
      expect(AppLang.resolve('system', device: const Locale('de')), 'fr');
    });
  });

  group('contenu religieux en anglais', () {
    dynamic json(String p) => jsonDecode(File(p).readAsStringSync());

    test('azkar : traduction, mérite, source et catégories', () {
      final d = json('assets/json/azkar.json');
      for (final c in d['categories'] as List) {
        expect((c['name_en'] as String?)?.trim(), isNotEmpty, reason: c['id']);
      }
      for (final a in d['azkar'] as List) {
        final id = 'id ${a['id']}';
        expect((a['translation_en'] as String?)?.trim(), isNotEmpty,
            reason: id);
        expect((a['source_en'] as String?)?.trim(), isNotEmpty, reason: id);
        expect((a['source_ar'] as String?)?.trim(), isNotEmpty, reason: id);
        expect(a['source_ar'], isNot(matches(RegExp('[A-Za-z]'))), reason: id);
        if (a['benefit'] != null) {
          expect((a['benefit_en'] as String?)?.trim(), isNotEmpty, reason: id);
        }
      }
    });

    test('tasbih', () {
      final d = json('assets/json/tasbih.json');
      for (final t in d['tasbih_list'] as List) {
        expect((t['translation_en'] as String?)?.trim(), isNotEmpty);
        expect((t['benefit_en'] as String?)?.trim(), isNotEmpty);
      }
    });

    test('99 noms', () {
      final names = json('assets/json/names_of_allah.json')['names'] as List;
      expect(names, hasLength(99));
      for (final n in names) {
        expect((n['translation_en'] as String?)?.trim(), isNotEmpty,
            reason: '${n['number']}');
      }
    });

    test('versets du jour', () {
      for (final v in DailyVerses.all) {
        expect(v.referenceAr, isNot(matches(RegExp('[A-Za-z]'))),
            reason: v.reference);
        expect(v.translationEn.trim(), isNotEmpty, reason: v.reference);
      }
    });
  });
}
