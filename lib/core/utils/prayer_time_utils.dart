import 'package:adhan_dart/adhan_dart.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Une méthode de calcul proposée à l'utilisateur.
class CalculationMethodOption {
  final String id;
  final String label;
  final String description;

  const CalculationMethodOption(this.id, this.label, this.description);
}

/// Les prières obligatoires (et le lever du soleil) dans l'ordre du jour.
enum DailyPrayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension DailyPrayerX on DailyPrayer {
  bool get isObligatory => this != DailyPrayer.sunrise;

  String get nameFr => const {
        DailyPrayer.fajr: 'Fajr',
        DailyPrayer.sunrise: 'Lever du soleil',
        DailyPrayer.dhuhr: 'Dhuhr',
        DailyPrayer.asr: 'Asr',
        DailyPrayer.maghrib: 'Maghrib',
        DailyPrayer.isha: 'Isha',
      }[this]!;

  /// Nom dans la langue de l'interface (français, anglais ou arabe).
  String get label => nameFr.tr;

  String get nameAr => const {
        DailyPrayer.fajr: 'الفجر',
        DailyPrayer.sunrise: 'الشروق',
        DailyPrayer.dhuhr: 'الظهر',
        DailyPrayer.asr: 'العصر',
        DailyPrayer.maghrib: 'المغرب',
        DailyPrayer.isha: 'العشاء',
      }[this]!;

  Prayer get adhanPrayer => const {
        DailyPrayer.fajr: Prayer.fajr,
        DailyPrayer.sunrise: Prayer.sunrise,
        DailyPrayer.dhuhr: Prayer.dhuhr,
        DailyPrayer.asr: Prayer.asr,
        DailyPrayer.maghrib: Prayer.maghrib,
        DailyPrayer.isha: Prayer.isha,
      }[this]!;
}

/// Paramètres de calcul choisis par l'utilisateur.
class PrayerSettings {
  final String method;
  final String madhab; // 'shafi' | 'hanafi'
  final String highLatitudeRule; // 'middle' | 'seventh' | 'angle'
  final Map<DailyPrayer, int> adjustments; // en minutes

  const PrayerSettings({
    this.method = 'MuslimWorldLeague',
    this.madhab = 'shafi',
    this.highLatitudeRule = 'middle',
    this.adjustments = const {},
  });
}

/// Horaires d'une journée, **en heure locale de l'appareil**.
class PrayerDay {
  final DateTime date;
  final Map<DailyPrayer, DateTime> times;

  const PrayerDay(this.date, this.times);

  DateTime timeOf(DailyPrayer p) => times[p]!;
}

/// Prochaine échéance (prière ou lever du soleil).
class UpcomingPrayer {
  final DailyPrayer prayer;
  final DateTime time;

  const UpcomingPrayer(this.prayer, this.time);
}

class PrayerTimeUtils {
  static const List<CalculationMethodOption> methods = [
    CalculationMethodOption('MuslimWorldLeague', 'Ligue islamique mondiale',
        'Fajr 18° · Isha 17° — Afrique, Europe, Extrême-Orient'),
    CalculationMethodOption(
        'UOIF', 'UOIF / Musulmans de France', 'Fajr 12° · Isha 12° — France'),
    CalculationMethodOption('Egyptian', 'Autorité égyptienne',
        'Fajr 19.5° · Isha 17.5° — Afrique, Levant'),
    CalculationMethodOption('Morocco', 'Ministère marocain des Habous',
        'Fajr 19° · Isha 17° — Maroc'),
    CalculationMethodOption('UmmAlQura', 'Umm al-Qura (La Mecque)',
        'Fajr 18.5° · Isha 90 min après Maghrib — Arabie saoudite'),
    CalculationMethodOption(
        'Dubai', 'Dubaï', 'Fajr 18.2° · Isha 18.2° — Émirats'),
    CalculationMethodOption(
        'Qatar', 'Qatar', 'Fajr 18° · Isha 90 min après Maghrib'),
    CalculationMethodOption('Kuwait', 'Koweït', 'Fajr 18° · Isha 17.5°'),
    CalculationMethodOption(
        'Turkiye', 'Diyanet (Turquie)', 'Fajr 18° · Isha 17°'),
    CalculationMethodOption('Karachi', 'Université de Karachi',
        'Fajr 18° · Isha 18° — Pakistan, Inde, Bangladesh'),
    CalculationMethodOption(
        'NorthAmerica', 'ISNA (Amérique du Nord)', 'Fajr 15° · Isha 15°'),
    CalculationMethodOption('MoonsightingCommittee', 'Moonsighting Committee',
        'Fajr 18° · Isha 18° avec corrections saisonnières'),
    CalculationMethodOption(
        'Singapore', 'Singapour / Malaisie / Indonésie', 'Fajr 20° · Isha 18°'),
  ];

  static CalculationMethodOption methodById(String id) =>
      methods.firstWhere((m) => m.id == _normalizeMethod(id),
          orElse: () => methods.first);

  /// Anciennes valeurs enregistrées avant la v2.1.
  static String _normalizeMethod(String id) {
    switch (id) {
      case 'France':
        return 'UOIF';
      case 'Egypt':
        return 'Egyptian';
      default:
        return id;
    }
  }

  static CalculationParameters buildParameters(PrayerSettings settings) {
    final CalculationParameters params;
    switch (_normalizeMethod(settings.method)) {
      case 'UOIF':
        params = CalculationParameters(
            method: CalculationMethod.other, fajrAngle: 12, ishaAngle: 12);
        break;
      case 'Egyptian':
        params = CalculationMethodParameters.egyptian();
        break;
      case 'Morocco':
        params = CalculationMethodParameters.morocco();
        break;
      case 'UmmAlQura':
        params = CalculationMethodParameters.ummAlQura();
        break;
      case 'Dubai':
        params = CalculationMethodParameters.dubai();
        break;
      case 'Qatar':
        params = CalculationMethodParameters.qatar();
        break;
      case 'Kuwait':
        params = CalculationMethodParameters.kuwait();
        break;
      case 'Turkiye':
        params = CalculationMethodParameters.turkiye();
        break;
      case 'Karachi':
        params = CalculationMethodParameters.karachi();
        break;
      case 'NorthAmerica':
        params = CalculationMethodParameters.northAmerica();
        break;
      case 'MoonsightingCommittee':
        params = CalculationMethodParameters.moonsightingCommittee();
        break;
      case 'Singapore':
        params = CalculationMethodParameters.singapore();
        break;
      case 'MuslimWorldLeague':
      default:
        params = CalculationMethodParameters.muslimWorldLeague();
    }

    // On modifie l'objet en place : `copyWith` d'adhan_dart perd ishaInterval.
    params.madhab = settings.madhab == 'hanafi' ? Madhab.hanafi : Madhab.shafi;
    params.highLatitudeRule = switch (settings.highLatitudeRule) {
      'seventh' => HighLatitudeRule.seventhOfTheNight,
      'angle' => HighLatitudeRule.twilightAngle,
      _ => HighLatitudeRule.middleOfTheNight,
    };
    params.adjustments = {
      for (final p in DailyPrayer.values)
        p.adhanPrayer: settings.adjustments[p] ?? 0,
    };
    return params;
  }

  /// Calcule les horaires du jour [date] (heure locale).
  ///
  /// adhan_dart renvoie des DateTime en UTC : on les convertit en heure locale
  /// pour l'affichage et la programmation des notifications.
  static PrayerDay computeDay({
    required double latitude,
    required double longitude,
    required DateTime date,
    PrayerSettings settings = const PrayerSettings(),
  }) {
    final pt = PrayerTimes(
      coordinates: Coordinates(latitude, longitude),
      // Midi UTC du jour demandé : évite tout glissement de date.
      date: DateTime.utc(date.year, date.month, date.day, 12),
      calculationParameters: buildParameters(settings),
      precision: false,
    );
    return PrayerDay(DateTime(date.year, date.month, date.day), {
      for (final p in DailyPrayer.values)
        p: pt.timeForPrayer(p.adhanPrayer).toLocal(),
    });
  }

  /// Jour de prière encore actif à [now].
  ///
  /// En été, Isha (et parfois Maghrib) tombe après minuit. Jusqu'à cette Isha,
  /// on est encore dans la nuit de la veille : basculer à minuit ferait
  /// disparaître Isha de l'horaire et annulerait l'adhan déjà programmé.
  static DateTime prayerDayDate({
    required DateTime now,
    required PrayerDay yesterday,
  }) {
    final isha = yesterday.timeOf(DailyPrayer.isha);
    if (now.isBefore(isha) &&
        isha.year == now.year &&
        isha.month == now.month &&
        isha.day == now.day) {
      return DateTime(
          yesterday.date.year, yesterday.date.month, yesterday.date.day);
    }
    return DateTime(now.year, now.month, now.day);
  }

  /// Prière en cours (null avant le Fajr ou entre le lever du soleil et Dhuhr).
  static DailyPrayer? currentPrayer(PrayerDay day, DateTime now) {
    DailyPrayer? current;
    for (final p in DailyPrayer.values) {
      if (!now.isBefore(day.timeOf(p))) current = p;
    }
    if (current == DailyPrayer.sunrise) return null;
    return current;
  }

  /// Prochaine échéance. Après Isha, renvoie le Fajr de [tomorrow].
  static UpcomingPrayer nextPrayer(
      PrayerDay today, PrayerDay tomorrow, DateTime now) {
    for (final p in DailyPrayer.values) {
      final t = today.timeOf(p);
      if (t.isAfter(now)) return UpcomingPrayer(p, t);
    }
    return UpcomingPrayer(DailyPrayer.fajr, tomorrow.timeOf(DailyPrayer.fajr));
  }

  static String formatCountdown(Duration diff) {
    if (diff.isNegative) return '@minutes min'.trParams({'minutes': '0'});
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) {
      return '@hours h @minutes min'.trParams({
        'hours': '$hours',
        'minutes': minutes.toString().padLeft(2, '0'),
      });
    }
    if (diff.inMinutes > 0) {
      return '@minutes min'.trParams({'minutes': '$minutes'});
    }
    return '< 1 min'.tr;
  }

  static String formatTime(DateTime? time, {bool use24h = true}) {
    if (time == null) return '--:--';
    final local = time.toLocal();
    return use24h
        ? DateFormat('HH:mm').format(local)
        : DateFormat('h:mm a').format(local);
  }

  /// Direction de la Qibla en degrés depuis le nord géographique.
  static double qiblaDirection(double latitude, double longitude) =>
      Qibla.qibla(Coordinates(latitude, longitude));
}
