import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:noor_app/core/utils/prayer_time_utils.dart';
import 'package:noor_app/features/tracker/presentation/controllers/prayer_tracker_controller.dart';
import 'package:noor_app/shared/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PrayerTrackerController tracker;

  setUp(() async {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    await Get.putAsync(() => StorageService().init());
    tracker = PrayerTrackerController();
  });

  tearDown(Get.reset);

  Future<void> completeDay(DateTime day) async {
    for (final p in PrayerTrackerController.obligatory) {
      await tracker.toggle(day, p);
    }
  }

  test('cocher puis décocher une prière', () async {
    final day = DateTime(2026, 12, 18);
    await tracker.toggle(day, DailyPrayer.fajr);
    expect(tracker.isPrayed(day, DailyPrayer.fajr), isTrue);
    expect(tracker.prayedOn(day), {DailyPrayer.fajr});
    await tracker.toggle(day, DailyPrayer.fajr);
    expect(tracker.prayedOn(day), isEmpty);
  });

  test('le lever du soleil ne se suit pas', () async {
    final day = DateTime(2026, 12, 18);
    await tracker.toggle(day, DailyPrayer.sunrise);
    expect(tracker.prayedOn(day), isEmpty);
    expect(PrayerTrackerController.obligatory, hasLength(5));
  });

  test("série : aujourd'hui incomplet ne casse pas la série", () async {
    final now = DateTime(2026, 12, 18, 10);
    await completeDay(DateTime(2026, 12, 16));
    await completeDay(DateTime(2026, 12, 17));
    await tracker.toggle(DateTime(2026, 12, 18), DailyPrayer.fajr);
    expect(tracker.streak(now: now), 2);
    await tracker.toggle(DateTime(2026, 12, 18), DailyPrayer.fajr);
    await completeDay(DateTime(2026, 12, 18));
    expect(tracker.streak(now: now), 3);
  });

  test('série au passage à l\'heure d\'été (jour de 23 h)', () async {
    // 29 mars 2026 : passage à l'heure d'été en Europe.
    for (final d in [28, 29, 30]) {
      await completeDay(DateTime(2026, 3, d));
    }
    expect(tracker.streak(now: DateTime(2026, 3, 30, 12)), 3);
    expect(tracker.totalOver(3, now: DateTime(2026, 3, 30, 12)), 15);
  });
}
