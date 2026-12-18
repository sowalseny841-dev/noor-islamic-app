/// Sélection de versets pour la carte « Verset du jour » de l'accueil.
/// Traductions d'après Muhammad Hamidullah.
class DailyVerse {
  final String arabic;
  final String translation;
  final String reference;

  const DailyVerse(this.arabic, this.translation, this.reference);
}

class DailyVerses {
  static const List<DailyVerse> all = [
    DailyVerse(
        'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
        'À côté de la difficulté est, certes, une facilité ! À côté de la difficulté, oui, une facilité !',
        'Ash-Sharh (94:5-6)'),
    DailyVerse(
        'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
        'Souvenez-vous de Moi donc, Je vous récompenserai. Remerciez-Moi et ne soyez pas ingrats envers Moi.',
        'Al-Baqara (2:152)'),
    DailyVerse(
        'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
        "N'est-ce point par l'évocation d'Allah que se tranquillisent les cœurs ?",
        "Ar-Ra'd (13:28)"),
    DailyVerse(
        'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
        "Allah n'impose à aucune âme une charge supérieure à sa capacité.",
        'Al-Baqara (2:286)'),
    DailyVerse(
        'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
        "Et quand Mes serviteurs t'interrogent sur Moi, alors Je suis tout proche : Je réponds à l'appel de celui qui Me prie quand il Me prie.",
        'Al-Baqara (2:186)'),
    DailyVerse(
        'وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
        "Et quiconque place sa confiance en Allah, Il lui suffit.",
        'At-Talaq (65:3)'),
    DailyVerse(
        'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنْفُسِهِمْ لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ',
        "Dis : « Ô Mes serviteurs qui avez commis des excès à votre propre détriment, ne désespérez pas de la miséricorde d'Allah. »",
        'Az-Zumar (39:53)'),
    DailyVerse(
        'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
        "Et cherchez secours dans l'endurance et la prière.",
        'Al-Baqara (2:45)'),
    DailyVerse(
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        "Seigneur ! Accorde-nous belle part ici-bas, et belle part aussi dans l'au-delà ; et protège-nous du châtiment du Feu !",
        'Al-Baqara (2:201)'),
    DailyVerse(
        'إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنْكَرِ',
        'En vérité la prière préserve de la turpitude et du blâmable.',
        "Al-'Ankabut (29:45)"),
    DailyVerse('وَهُوَ مَعَكُمْ أَيْنَ مَا كُنْتُمْ',
        'Et Il est avec vous où que vous soyez.', 'Al-Hadid (57:4)'),
    DailyVerse('رَبِّ زِدْنِي عِلْمًا',
        'Ô mon Seigneur, accroît mes connaissances !', 'Ta-Ha (20:114)'),
  ];

  /// Verset du jour, stable pour une date donnée.
  static DailyVerse forDate(DateTime date) {
    final dayIndex =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
    return all[dayIndex % all.length];
  }
}
