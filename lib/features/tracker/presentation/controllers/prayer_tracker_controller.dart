import 'package:get/get.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../../shared/services/storage_service.dart';

/// Suivi des cinq prières obligatoires, jour par jour, stocké sur l'appareil.
class PrayerTrackerController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  /// Incrémenté à chaque changement, pour rafraîchir les `Obx`.
  final RxInt revision = 0.obs;

  static final List<DailyPrayer> obligatory =
      DailyPrayer.values.where((p) => p.isObligatory).toList();

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Jour calendaire précédent (sans `Duration`, faussé par les changements d'heure).
  static DateTime previousDay(DateTime d) =>
      DateTime(d.year, d.month, d.day - 1);

  Set<DailyPrayer> prayedOn(DateTime day) {
    revision.value; // dépendance réactive
    return _storage.prayedOn(day);
  }

  bool isPrayed(DateTime day, DailyPrayer prayer) =>
      prayedOn(day).contains(prayer);

  Future<void> toggle(DateTime day, DailyPrayer prayer) async {
    if (!prayer.isObligatory) return;
    final set = {..._storage.prayedOn(day)};
    if (!set.remove(prayer)) set.add(prayer);
    await _storage.setPrayedOn(day, set);
    revision.value++;
  }

  /// Jours consécutifs avec les cinq prières, jusqu'à aujourd'hui.
  /// Aujourd'hui, encore incomplet, n'interrompt pas la série.
  int streak({DateTime? now}) {
    var day = _day(now ?? DateTime.now());
    if (prayedOn(day).length < obligatory.length) {
      day = previousDay(day);
    }
    var count = 0;
    while (count < 3650 && prayedOn(day).length == obligatory.length) {
      count++;
      day = previousDay(day);
    }
    return count;
  }

  /// Nombre de prières accomplies sur les [days] derniers jours (aujourd'hui inclus).
  int totalOver(int days, {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    var total = 0;
    for (var i = 0; i < days; i++) {
      total +=
          prayedOn(DateTime(today.year, today.month, today.day - i)).length;
    }
    return total;
  }
}
