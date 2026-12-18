/// Sélection de versets pour la carte « Verset du jour » de l'accueil.
/// Traductions : Muhammad Hamidullah (fr) et Sahih International (en).
class DailyVerse {
  final String arabic;
  final String translation;
  final String reference;
  final String translationEn;

  const DailyVerse(this.arabic, this.translation, this.reference,
      [this.translationEn = '']);

  static const _surahAr = {
    "Al-'Ankabut": 'العنكبوت',
    'Al-Baqara': 'البقرة',
    'Al-Hadid': 'الحديد',
    "Ar-Ra'd": 'الرعد',
    'Ash-Sharh': 'الشرح',
    'At-Talaq': 'الطلاق',
    'Az-Zumar': 'الزمر',
    'Ta-Ha': 'طه',
  };

  /// Référence en arabe, p. ex. « البقرة: 152 » pour « Al-Baqara (2:152) ».
  String get referenceAr {
    final m = RegExp(r'^(.+) \((\d+):([\d-]+)\)$').firstMatch(reference);
    final name = m == null ? null : _surahAr[m.group(1)];
    return name == null ? reference : '$name: ${m!.group(3)}';
  }
}

class DailyVerses {
  static const List<DailyVerse> all = [
    DailyVerse(
        'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
        'À côté de la difficulté est, certes, une facilité ! À côté de la difficulté, oui, une facilité !',
        'Ash-Sharh (94:5-6)',
        "For indeed, with hardship [will be] ease. Indeed, with hardship [will be] ease."),
    DailyVerse(
        'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
        'Souvenez-vous de Moi donc, Je vous récompenserai. Remerciez-Moi et ne soyez pas ingrats envers Moi.',
        'Al-Baqara (2:152)',
        "So remember Me; I will remember you. And be grateful to Me and do not deny Me."),
    DailyVerse(
        'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
        "N'est-ce point par l'évocation d'Allah que se tranquillisent les cœurs ?",
        "Ar-Ra'd (13:28)",
        "Unquestionably, by the remembrance of Allah hearts are assured."),
    DailyVerse(
        'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
        "Allah n'impose à aucune âme une charge supérieure à sa capacité.",
        'Al-Baqara (2:286)',
        "Allah does not charge a soul except [with that within] its capacity."),
    DailyVerse(
        'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
        "Et quand Mes serviteurs t'interrogent sur Moi, alors Je suis tout proche : Je réponds à l'appel de celui qui Me prie quand il Me prie.",
        'Al-Baqara (2:186)',
        "And when My servants ask you concerning Me - indeed I am near. I respond to the invocation of the supplicant when he calls upon Me."),
    DailyVerse(
        'وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
        "Et quiconque place sa confiance en Allah, Il lui suffit.",
        'At-Talaq (65:3)',
        "And whoever relies upon Allah - then He is sufficient for him."),
    DailyVerse(
        'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنْفُسِهِمْ لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ',
        "Dis : « Ô Mes serviteurs qui avez commis des excès à votre propre détriment, ne désespérez pas de la miséricorde d'Allah. »",
        'Az-Zumar (39:53)',
        "Say, \"O My servants who have transgressed against themselves [by sinning], do not despair of the mercy of Allah.\""),
    DailyVerse(
        'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
        "Et cherchez secours dans l'endurance et la prière.",
        'Al-Baqara (2:45)',
        "And seek help through patience and prayer."),
    DailyVerse(
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        "Seigneur ! Accorde-nous belle part ici-bas, et belle part aussi dans l'au-delà ; et protège-nous du châtiment du Feu !",
        'Al-Baqara (2:201)',
        "Our Lord, give us in this world [that which is] good and in the Hereafter [that which is] good and protect us from the punishment of the Fire."),
    DailyVerse(
        'إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنْكَرِ',
        'En vérité la prière préserve de la turpitude et du blâmable.',
        "Al-'Ankabut (29:45)",
        "Indeed, prayer prohibits immorality and wrongdoing."),
    DailyVerse(
        'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنْتُمْ',
        'Et Il est avec vous où que vous soyez.',
        'Al-Hadid (57:4)',
        "And He is with you wherever you are."),
    DailyVerse(
        'رَبِّ زِدْنِي عِلْمًا',
        'Ô mon Seigneur, accroît mes connaissances !',
        'Ta-Ha (20:114)',
        "My Lord, increase me in knowledge."),
  ];

  /// Verset du jour, stable pour une date donnée.
  static DailyVerse forDate(DateTime date) {
    final dayIndex =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
    return all[dayIndex % all.length];
  }
}
