import 'package:get/get.dart';

/// Date hégirienne calculée par l'algorithme tabulaire (arithmétique).
///
/// Le calendrier réel dépend de l'observation du croissant, qui varie selon
/// les pays : [HijriDate.offset] permet à l'utilisateur de décaler la date de
/// −2 à +2 jours pour s'aligner sur les annonces locales.
class HijriDate {
  final int hYear;
  final int hMonth;
  final int hDay;

  /// Décalage réglé par l'utilisateur (en jours), appliqué à toutes les conversions.
  static int offset = 0;

  const HijriDate(
      {required this.hYear, required this.hMonth, required this.hDay});

  factory HijriDate.now() => HijriDate.fromGregorian(DateTime.now());

  factory HijriDate.fromDate(DateTime date) => HijriDate.fromGregorian(date);

  factory HijriDate.fromGregorian(DateTime date) {
    final jd = _gregorianToJD(date.year, date.month, date.day) + offset;
    return _jdToHijri(jd);
  }

  /// Date grégorienne correspondant à cette date hégirienne (décalage inclus).
  DateTime toGregorian() {
    final jd = ((11 * hYear + 3) / 30).floor() +
        354 * hYear +
        30 * hMonth -
        ((hMonth - 1) / 2).floor() +
        hDay +
        1948440 -
        385 -
        offset;
    return _jdToGregorian(jd);
  }

  static int _gregorianToJD(int y, int m, int d) {
    if (m <= 2) {
      y--;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524;
  }

  static DateTime _jdToGregorian(int jd) {
    final a = jd + 32044;
    final b = ((4 * a + 3) / 146097).floor();
    final c = a - ((146097 * b) / 4).floor();
    final d = ((4 * c + 3) / 1461).floor();
    final e = c - ((1461 * d) / 4).floor();
    final m = ((5 * e + 2) / 153).floor();
    final day = e - ((153 * m + 2) / 5).floor() + 1;
    final month = m + 3 - 12 * (m / 10).floor();
    final year = 100 * b + d - 4800 + (m / 10).floor();
    return DateTime(year, month, day);
  }

  static HijriDate _jdToHijri(int jd) {
    int l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).floor();
    l = l - 10631 * n + 354;
    final j = ((10985 - l) / 5316).floor() * ((50 * l) / 17719).floor() +
        (l / 5670).floor() * ((43 * l) / 15238).floor();
    l = l -
        ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
        (j / 16).floor() * ((15238 * j) / 43).floor() +
        29;
    final year = 30 * n + j - 30;
    final month = ((24 * l) / 709).floor();
    final day = l - ((709 * month) / 24).floor();
    return HijriDate(hYear: year, hMonth: month, hDay: day);
  }

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.hYear == hYear &&
      other.hMonth == hMonth &&
      other.hDay == hDay;

  @override
  int get hashCode => Object.hash(hYear, hMonth, hDay);

  @override
  String toString() => '$hDay/$hMonth/$hYear';
}

/// Événement du calendrier islamique.
class IslamicEvent {
  final int hDay;
  final int hMonth;
  final String emoji;
  final String nameFr;
  final String nameAr;
  final String description;

  /// Vrai pour les commémorations dont la célébration est discutée entre
  /// savants (l'utilisateur peut les masquer dans les réglages).
  final bool debated;

  const IslamicEvent({
    required this.hDay,
    required this.hMonth,
    required this.emoji,
    required this.nameFr,
    required this.nameAr,
    required this.description,
    this.debated = false,
  });

  /// Nom et description dans la langue de l'interface.
  String get name => nameFr.tr;
  String get descriptionTr => description.tr;
}

class HijriUtils {
  static const List<IslamicEvent> events = [
    IslamicEvent(
      hDay: 1,
      hMonth: 1,
      emoji: '🌙',
      nameFr: 'Nouvel an hégirien',
      nameAr: 'رأس السنة الهجرية',
      description: 'Début de l\'année hégirienne.',
    ),
    IslamicEvent(
      hDay: 10,
      hMonth: 1,
      emoji: '🕌',
      nameFr: 'Jour de Achoura',
      nameAr: 'يوم عاشوراء',
      description:
          'Jeûne recommandé, avec le 9 (Muslim 1134). Il expie les péchés de l\'année passée (Muslim 1162).',
    ),
    IslamicEvent(
      hDay: 12,
      hMonth: 3,
      emoji: '💚',
      nameFr: 'Mawlid (date commémorée)',
      nameAr: 'المولد النبوي',
      description:
          'Date retenue par beaucoup pour la naissance du Prophète ﷺ. Sa célébration est discutée entre savants.',
      debated: true,
    ),
    IslamicEvent(
      hDay: 27,
      hMonth: 7,
      emoji: '✨',
      nameFr: 'Isra et Mi\'raj (date commémorée)',
      nameAr: 'الإسراء والمعراج',
      description:
          'Date retenue par certains pour le Voyage nocturne ; la date exacte n\'est pas établie et sa célébration est discutée.',
      debated: true,
    ),
    IslamicEvent(
      hDay: 15,
      hMonth: 8,
      emoji: '🌟',
      nameFr: 'Mi-Sha\'ban',
      nameAr: 'ليلة النصف من شعبان',
      description:
          'Nuit dont les mérites et la pratique sont discutés entre savants.',
      debated: true,
    ),
    IslamicEvent(
      hDay: 1,
      hMonth: 9,
      emoji: '🌙',
      nameFr: 'Début du Ramadan',
      nameAr: 'بداية رمضان',
      description: 'Début du jeûne, selon l\'observation du croissant.',
    ),
    IslamicEvent(
      hDay: 21,
      hMonth: 9,
      emoji: '✨',
      nameFr: 'Dix dernières nuits',
      nameAr: 'العشر الأواخر',
      description:
          'La Nuit du Destin (Laylat al-Qadr) est à rechercher dans les nuits impaires des dix dernières nuits (Al-Boukhârî 2017).',
    ),
    IslamicEvent(
      hDay: 1,
      hMonth: 10,
      emoji: '🎉',
      nameFr: 'Aïd al-Fitr',
      nameAr: 'عيد الفطر',
      description:
          'Fête de la rupture du jeûne. Zakat al-Fitr à verser avant la prière.',
    ),
    IslamicEvent(
      hDay: 1,
      hMonth: 12,
      emoji: '🕋',
      nameFr: 'Dix premiers jours de Dhul-Hijja',
      nameAr: 'عشر ذي الحجة',
      description:
          'Les meilleurs jours de l\'année pour les bonnes œuvres (Al-Boukhârî 969).',
    ),
    IslamicEvent(
      hDay: 9,
      hMonth: 12,
      emoji: '🤲',
      nameFr: 'Jour de Arafat',
      nameAr: 'يوم عرفة',
      description:
          'Jeûne recommandé pour qui n\'est pas au Hajj : il expie deux années (Muslim 1162).',
    ),
    IslamicEvent(
      hDay: 10,
      hMonth: 12,
      emoji: '🐑',
      nameFr: 'Aïd al-Adha',
      nameAr: 'عيد الأضحى',
      description: 'Fête du sacrifice.',
    ),
  ];

  static String getTodayHijri() {
    final h = HijriDate.now();
    return '@day @month @year H'.trParams({
      'day': '${h.hDay}',
      'month': getMonthName(h.hMonth),
      'year': '${h.hYear}',
    });
  }

  static String getHijriDate(DateTime date) {
    final h = HijriDate.fromGregorian(date);
    return '${h.hDay} ${getMonthName(h.hMonth)} ${h.hYear}';
  }

  static String getHijriMonthYear() {
    final h = HijriDate.now();
    return '@month @year H'
        .trParams({'month': getMonthName(h.hMonth), 'year': '${h.hYear}'});
  }

  static String getMonthName(int month) {
    const months = [
      'Muharram',
      'Safar',
      'Rabi\' al-Awwal',
      'Rabi\' ath-Thani',
      'Joumada al-Oula',
      'Joumada ath-Thania',
      'Rajab',
      'Sha\'ban',
      'Ramadan',
      'Shawwal',
      'Dhul-Qi\'da',
      'Dhul-Hijja',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1].tr;
  }

  static String getMonthNameAr(int month) {
    const months = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الآخر',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  /// Événements de l'année hégirienne [hijriYear] avec leur date grégorienne estimée.
  static List<({IslamicEvent event, DateTime gregorian})> eventsForYear(
    int hijriYear, {
    bool includeDebated = true,
  }) {
    return events
        .where((e) => includeDebated || !e.debated)
        .map((e) => (
              event: e,
              gregorian:
                  HijriDate(hYear: hijriYear, hMonth: e.hMonth, hDay: e.hDay)
                      .toGregorian(),
            ))
        .toList();
  }

  /// Prochains événements à partir d'aujourd'hui (sur l'année en cours et la suivante).
  static List<({IslamicEvent event, DateTime gregorian})> upcomingEvents({
    bool includeDebated = true,
  }) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final year = HijriDate.now().hYear;
    return [
      ...eventsForYear(year, includeDebated: includeDebated),
      ...eventsForYear(year + 1, includeDebated: includeDebated),
    ].where((e) => !e.gregorian.isBefore(todayDate)).take(12).toList();
  }
}
