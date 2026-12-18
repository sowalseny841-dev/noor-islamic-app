import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/features/quran/domain/quran_text.dart';

void main() {
  const uthmaniBasmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  test('retire la basmala préfixée au verset 1 (Al-Baqara)', () {
    expect(
        QuranText.stripLeadingBasmala('$uthmaniBasmala الٓمٓ', 2, 1), 'الٓمٓ');
  });

  test('fonctionne aussi avec une orthographe sans alif wasla', () {
    expect(
      QuranText.stripLeadingBasmala(
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ قُلْ هُوَ اللَّهُ أَحَدٌ',
          112,
          1),
      'قُلْ هُوَ اللَّهُ أَحَدٌ',
    );
  });

  test('Al-Fatiha garde la basmala comme verset 1', () {
    expect(QuranText.stripLeadingBasmala(uthmaniBasmala, 1, 1), uthmaniBasmala);
  });

  test('ne touche ni aux autres versets ni à At-Tawbah', () {
    const v = 'بَرَآءَةٌ مِّنَ ٱللَّهِ وَرَسُولِهِۦٓ';
    expect(QuranText.stripLeadingBasmala(v, 9, 1), v);
    expect(QuranText.stripLeadingBasmala('$uthmaniBasmala x', 2, 2),
        '$uthmaniBasmala x');
  });

  test('en-tête de basmala : ni Al-Fatiha ni At-Tawbah', () {
    expect(QuranText.hasBasmalaHeader(1), isFalse);
    expect(QuranText.hasBasmalaHeader(9), isFalse);
    expect(QuranText.hasBasmalaHeader(2), isTrue);
  });

  test('30 juz, dans l\'ordre', () {
    expect(QuranText.juzStarts.length, 30);
    for (var i = 1; i < 30; i++) {
      final (s0, a0) = QuranText.juzStarts[i - 1];
      final (s1, a1) = QuranText.juzStarts[i];
      expect(s1 > s0 || (s1 == s0 && a1 > a0), isTrue);
    }
  });
}
