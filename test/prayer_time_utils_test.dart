import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/core/utils/prayer_time_utils.dart';

void main() {
  const paris = (lat: 48.8566, lng: 2.3522);
  const conakry = (lat: 9.5370, lng: -13.6773);
  final date = DateTime(2026, 3, 10);

  PrayerDay day(PrayerSettings s,
          {double lat = 48.8566, double lng = 2.3522}) =>
      PrayerTimeUtils.computeDay(
          latitude: lat, longitude: lng, date: date, settings: s);

  group('computeDay', () {
    test('renvoie des heures locales (et non UTC), dans l\'ordre du jour', () {
      final d = day(const PrayerSettings());
      final times = DailyPrayer.values.map(d.timeOf).toList();
      for (final t in times) {
        expect(t.isUtc, isFalse);
      }
      for (var i = 1; i < times.length; i++) {
        expect(times[i].isAfter(times[i - 1]), isTrue,
            reason:
                '${DailyPrayer.values[i]} doit suivre ${DailyPrayer.values[i - 1]}');
      }
    });

    test('Dhuhr à Paris est proche du midi solaire (≈ 11h55-12h15 UTC)', () {
      final dhuhr =
          day(const PrayerSettings()).timeOf(DailyPrayer.dhuhr).toUtc();
      final minutes = dhuhr.hour * 60 + dhuhr.minute;
      expect(minutes, inInclusiveRange(11 * 60 + 50, 12 * 60 + 20));
    });

    test('Asr hanafite est plus tardif que Asr de la majorité', () {
      final shafi =
          day(const PrayerSettings(madhab: 'shafi')).timeOf(DailyPrayer.asr);
      final hanafi =
          day(const PrayerSettings(madhab: 'hanafi')).timeOf(DailyPrayer.asr);
      expect(hanafi.isAfter(shafi), isTrue);
    });

    test(
        'UOIF (12°) donne un Fajr plus tardif que la Ligue islamique mondiale (18°)',
        () {
      final mwl = day(const PrayerSettings(method: 'MuslimWorldLeague'))
          .timeOf(DailyPrayer.fajr);
      final uoif =
          day(const PrayerSettings(method: 'UOIF')).timeOf(DailyPrayer.fajr);
      expect(uoif.difference(mwl).inMinutes, greaterThan(20));
    });

    test('l\'ancienne valeur « France » est lue comme UOIF', () {
      final legacy =
          day(const PrayerSettings(method: 'France')).timeOf(DailyPrayer.fajr);
      final uoif =
          day(const PrayerSettings(method: 'UOIF')).timeOf(DailyPrayer.fajr);
      expect(legacy, uoif);
    });

    test('Umm al-Qura : Isha 90 minutes après Maghrib', () {
      final d = day(const PrayerSettings(method: 'UmmAlQura'),
          lat: conakry.lat, lng: conakry.lng);
      expect(
          d
              .timeOf(DailyPrayer.isha)
              .difference(d.timeOf(DailyPrayer.maghrib))
              .inMinutes,
          90);
    });

    test('les ajustements manuels décalent la prière', () {
      final base = day(const PrayerSettings()).timeOf(DailyPrayer.maghrib);
      final adjusted =
          day(const PrayerSettings(adjustments: {DailyPrayer.maghrib: 3}))
              .timeOf(DailyPrayer.maghrib);
      expect(adjusted.difference(base).inMinutes, 3);
    });
  });

  group('prière courante / suivante', () {
    final today = PrayerTimeUtils.computeDay(
        latitude: paris.lat, longitude: paris.lng, date: date);
    final tomorrow = PrayerTimeUtils.computeDay(
        latitude: paris.lat,
        longitude: paris.lng,
        date: DateTime(date.year, date.month, date.day + 1));

    test('après Isha, la prochaine prière est le Fajr du lendemain', () {
      final now =
          today.timeOf(DailyPrayer.isha).add(const Duration(minutes: 30));
      final next = PrayerTimeUtils.nextPrayer(today, tomorrow, now);
      expect(next.prayer, DailyPrayer.fajr);
      expect(next.time, tomorrow.timeOf(DailyPrayer.fajr));
      expect(PrayerTimeUtils.currentPrayer(today, now), DailyPrayer.isha);
    });

    test('avant le Fajr, aucune prière en cours', () {
      final now =
          today.timeOf(DailyPrayer.fajr).subtract(const Duration(minutes: 5));
      expect(PrayerTimeUtils.currentPrayer(today, now), isNull);
      expect(PrayerTimeUtils.nextPrayer(today, tomorrow, now).prayer,
          DailyPrayer.fajr);
    });

    test('entre le lever du soleil et Dhuhr, aucune prière en cours', () {
      final now =
          today.timeOf(DailyPrayer.sunrise).add(const Duration(minutes: 5));
      expect(PrayerTimeUtils.currentPrayer(today, now), isNull);
      expect(PrayerTimeUtils.nextPrayer(today, tomorrow, now).prayer,
          DailyPrayer.dhuhr);
    });
  });

  group('Qibla', () {
    test('Paris ≈ 119°', () {
      expect(PrayerTimeUtils.qiblaDirection(paris.lat, paris.lng),
          closeTo(119.2, 1));
    });
    test('Conakry ≈ 70.3° (nord-est)', () {
      expect(PrayerTimeUtils.qiblaDirection(conakry.lat, conakry.lng),
          closeTo(70.3, 0.5));
    });
  });

  test('formatCountdown', () {
    expect(
        PrayerTimeUtils.formatCountdown(const Duration(hours: 2, minutes: 5)),
        '2 h 05 min');
    expect(
        PrayerTimeUtils.formatCountdown(const Duration(minutes: 7)), '7 min');
    expect(PrayerTimeUtils.formatCountdown(const Duration(seconds: 20)),
        '< 1 min');
  });
}
