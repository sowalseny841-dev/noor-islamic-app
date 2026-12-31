import 'dart:async';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../../shared/models/prayer_model.dart';
import '../../../../shared/services/location_service.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../shared/services/storage_service.dart';

class PrayerController extends GetxController {
  /// Nombre de jours pour lesquels les adhans sont programmés à l'avance,
  /// pour que les notifications continuent même si l'app n'est pas ouverte.
  static const int notificationDays = 7;

  final StorageService _storage = Get.find<StorageService>();
  final LocationService _location = Get.find<LocationService>();
  final NotificationService _notifications = Get.find<NotificationService>();

  final RxList<PrayerModel> prayers = <PrayerModel>[].obs;
  final RxString currentPrayerName = ''.obs;
  final RxString nextPrayerName = ''.obs;
  final RxString nextPrayerTime = ''.obs;
  final RxString nextPrayerCountdown = ''.obs;
  final RxString cityName = ''.obs;
  final RxBool isLoading = true.obs;
  final RxString currentTime = ''.obs;

  /// Vrai si la position GPS n'a jamais pu être obtenue (horaires par défaut).
  final RxBool usingDefaultLocation = false.obs;

  PrayerDay? _today;
  PrayerDay? _tomorrow;
  Timer? _timer;

  PrayerDay? get today => _today;

  @override
  void onInit() {
    super.onInit();
    cityName.value = _storage.cityName;
    usingDefaultLocation.value = !_storage.hasSavedLocation;
    // Affichage immédiat avec la dernière position connue, puis mise à jour GPS.
    _computeTimes();
    _refreshFromGps();
    _startTimer();
    AppLang.addListener(_onLanguageChanged);
  }

  /// Compte à rebours et textes des notifications dans la nouvelle langue.
  void _onLanguageChanged() {
    _tick();
    unawaited(recompute());
  }

  @override
  void onClose() {
    AppLang.removeListener(_onLanguageChanged);
    _timer?.cancel();
    super.onClose();
  }

  void _startTimer() {
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    currentTime.value = _format(now);
    // Changement de jour de prière : on recalcule les horaires (et on
    // prolonge les adhans). Minuit ne suffit pas : Isha peut être encore
    // à venir.
    if (_today != null && _needsPrayerDayRollover(now)) {
      _computeTimes();
      _scheduleNotificationsIfEnabled();
      return;
    }
    _updateCurrentPrayer();
  }

  Future<void> _refreshFromGps() async {
    isLoading.value = prayers.isEmpty;
    try {
      final loc = await _location.getCurrentLocation();
      if (loc != null) {
        await _storage.saveLocation(
          lat: loc['latitude'],
          lng: loc['longitude'],
          city: loc['city'],
        );
        cityName.value = loc['city'];
        usingDefaultLocation.value = false;
      }
    } catch (_) {
      // On garde la dernière position connue.
    }
    _computeTimes();
    isLoading.value = false;
    await _scheduleNotificationsIfEnabled();
  }

  PrayerDay _dayOn(DateTime date, PrayerSettings settings) =>
      PrayerTimeUtils.computeDay(
        latitude: _storage.latitude,
        longitude: _storage.longitude,
        date: date,
        settings: settings,
      );

  DateTime _activePrayerDate(DateTime now, PrayerSettings settings) {
    final yesterday = _dayOn(
      DateTime(now.year, now.month, now.day - 1),
      settings,
    );
    return PrayerTimeUtils.prayerDayDate(now: now, yesterday: yesterday);
  }

  bool _needsPrayerDayRollover(DateTime now) {
    if (_today == null) return true;
    final active = _activePrayerDate(now, _storage.prayerSettings);
    return !_isSameDay(_today!.date, active);
  }

  void _computeTimes() {
    final now = DateTime.now();
    final settings = _storage.prayerSettings;
    final prayerDate = _activePrayerDate(now, settings);
    _today = _dayOn(prayerDate, settings);
    _tomorrow = _dayOn(
      DateTime(prayerDate.year, prayerDate.month, prayerDate.day + 1),
      settings,
    );
    _updateCurrentPrayer();
  }

  void _updateCurrentPrayer() {
    if (_today == null || _tomorrow == null) return;
    final now = DateTime.now();
    final current = PrayerTimeUtils.currentPrayer(_today!, now);
    final next = PrayerTimeUtils.nextPrayer(_today!, _tomorrow!, now);

    currentPrayerName.value = current?.nameFr ?? '';
    nextPrayerName.value = next.prayer.nameFr;
    nextPrayerTime.value = _format(next.time);
    nextPrayerCountdown.value =
        PrayerTimeUtils.formatCountdown(next.time.difference(now));

    prayers.value = PrayerModel.fromPrayerTimes(
      fajr: _format(_today!.timeOf(DailyPrayer.fajr)),
      sunrise: _format(_today!.timeOf(DailyPrayer.sunrise)),
      dhuhr: _format(_today!.timeOf(DailyPrayer.dhuhr)),
      asr: _format(_today!.timeOf(DailyPrayer.asr)),
      maghrib: _format(_today!.timeOf(DailyPrayer.maghrib)),
      isha: _format(_today!.timeOf(DailyPrayer.isha)),
      activePrayer: current?.nameFr ?? '',
    );
  }

  /// Les reprogrammations sont mises en file : deux appels simultanés
  /// (GPS + changement de réglage) ne doivent pas s'entrelacer.
  Future<void> _scheduling = Future.value();

  Future<void> _scheduleNotificationsIfEnabled() {
    _scheduling = _scheduling.then((_) => _doSchedule());
    return _scheduling;
  }

  Future<void> _doSchedule() async {
    try {
      await _notifications.cancelAllPrayerNotifications();
      if (!_storage.notificationsEnabled) return;

      final now = DateTime.now();
      final settings = _storage.prayerSettings;
      // Partir du jour de prière actif, pas seulement de la date civile :
      // après minuit, l'Isha de la veille peut encore être à venir.
      final start = _activePrayerDate(now, settings);
      for (int d = 0; d < notificationDays; d++) {
        final day = _dayOn(
          DateTime(start.year, start.month, start.day + d),
          settings,
        );
        for (final p in DailyPrayer.values.where((p) => p.isObligatory)) {
          final time = day.timeOf(p);
          if (!time.isAfter(now)) continue;
          await _notifications.schedulePrayerNotification(
            // Identifiant stable : 1000 + jour * 10 + prière.
            id: 1000 + d * 10 + p.index,
            prayerName: p.label,
            prayerTime: _format(time),
            scheduledTime: time,
          );
        }
      }
    } catch (_) {
      // Les notifications ne doivent jamais empêcher l'affichage des horaires.
    }
  }

  /// À appeler après un changement de réglage (méthode, madhab, ajustements…).
  Future<void> recompute() async {
    cityName.value = _storage.cityName;
    usingDefaultLocation.value = !_storage.hasSavedLocation;
    _computeTimes();
    await _scheduleNotificationsIfEnabled();
  }

  Future<void> refreshLocation() => _refreshFromGps();

  String _format(DateTime t) =>
      PrayerTimeUtils.formatTime(t, use24h: _storage.use24hFormat);

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get fajrTime =>
      _today != null ? _format(_today!.timeOf(DailyPrayer.fajr)) : '--:--';
}
