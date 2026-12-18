/// Outils de texte coranique indépendants de l'interface (testables).
class QuranText {
  /// Basmala affichée en en-tête des sourates (sauf At-Tawbah).
  static const String basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  /// Sourate 9 (At-Tawbah) : pas de basmala.
  static bool hasBasmalaHeader(int surah) => surah != 1 && surah != 9;

  static final RegExp _marks =
      RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');

  /// Supprime voyelles, signes de récitation et tatweel, et normalise l'alif
  /// wasla, pour comparer des mots quelle que soit l'orthographe.
  static String normalize(String word) =>
      word.replaceAll(_marks, '').replaceAll('\u0671', '\u0627');

  static const List<String> _basmalaWords = ['بسم', 'الله', 'الرحمن', 'الرحيم'];

  /// L'édition uthmani d'AlQuran.cloud préfixe le verset 1 de chaque sourate
  /// (hors Al-Fatiha) par la basmala. On la retire pour l'afficher une seule
  /// fois en en-tête. Al-Fatiha (où la basmala est le verset 1) n'est pas
  /// modifiée.
  static String stripLeadingBasmala(String text, int surah, int ayah) {
    if (ayah != 1 || surah == 1) return text;
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.length <= _basmalaWords.length) return text;
    for (var i = 0; i < _basmalaWords.length; i++) {
      if (normalize(words[i]) != _basmalaWords[i]) return text;
    }
    return words.skip(_basmalaWords.length).join(' ');
  }

  /// Début de chaque juz (sourate, verset), découpage standard.
  static const List<(int, int)> juzStarts = [
    (1, 1),
    (2, 142),
    (2, 253),
    (3, 93),
    (4, 24),
    (4, 148),
    (5, 82),
    (6, 111),
    (7, 88),
    (8, 41),
    (9, 93),
    (11, 6),
    (12, 53),
    (15, 1),
    (17, 1),
    (18, 75),
    (21, 1),
    (23, 1),
    (25, 21),
    (27, 56),
    (29, 46),
    (33, 31),
    (36, 28),
    (39, 32),
    (41, 47),
    (46, 1),
    (51, 31),
    (58, 1),
    (67, 1),
    (78, 1),
  ];
}
