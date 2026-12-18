import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/prayer_time_utils.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  bool get isOnboardingDone =>
      _prefs.getBool(AppConstants.keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone() =>
      _prefs.setBool(AppConstants.keyOnboardingDone, true);

  String get themeMode =>
      _prefs.getString(AppConstants.keyThemeMode) ?? 'system';
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(AppConstants.keyThemeMode, mode);

  /// 'system' (langue du téléphone), 'fr', 'en' ou 'ar'.
  String get language => _prefs.getString(AppConstants.keyLanguage) ?? 'system';
  Future<void> setLanguage(String lang) =>
      _prefs.setString(AppConstants.keyLanguage, lang);

  double get latitude =>
      _prefs.getDouble('latitude') ?? AppConstants.defaultLatitude;
  double get longitude =>
      _prefs.getDouble('longitude') ?? AppConstants.defaultLongitude;
  String get cityName =>
      _prefs.getString('city_name') ?? AppConstants.defaultCity;

  bool get hasSavedLocation => _prefs.containsKey('latitude');

  Future<void> saveLocation({
    required double lat,
    required double lng,
    required String city,
  }) async {
    await _prefs.setDouble('latitude', lat);
    await _prefs.setDouble('longitude', lng);
    await _prefs.setString('city_name', city);
  }

  String get calculationMethod =>
      _prefs.getString(AppConstants.keyCalculationMethod) ??
      AppConstants.defaultCalculationMethod;
  Future<void> setCalculationMethod(String method) =>
      _prefs.setString(AppConstants.keyCalculationMethod, method);

  /// École juridique pour le calcul de Asr : 'shafi' (majorité) ou 'hanafi'.
  String get madhab => _prefs.getString('madhab') ?? 'shafi';
  Future<void> setMadhab(String value) => _prefs.setString('madhab', value);

  /// Règle des hautes latitudes : 'middle', 'seventh' ou 'angle'.
  String get highLatitudeRule =>
      _prefs.getString('high_latitude_rule') ?? 'middle';
  Future<void> setHighLatitudeRule(String value) =>
      _prefs.setString('high_latitude_rule', value);

  /// Ajustement manuel (en minutes) d'une prière, pour s'aligner sur la mosquée locale.
  int prayerAdjustment(DailyPrayer p) =>
      _prefs.getInt('adjustment_${p.name}') ?? 0;
  Future<void> setPrayerAdjustment(DailyPrayer p, int minutes) =>
      _prefs.setInt('adjustment_${p.name}', minutes);

  PrayerSettings get prayerSettings => PrayerSettings(
        method: calculationMethod,
        madhab: madhab,
        highLatitudeRule: highLatitudeRule,
        adjustments: {
          for (final p in DailyPrayer.values) p: prayerAdjustment(p),
        },
      );

  bool get use24hFormat => _prefs.getBool('use_24h_format') ?? true;
  Future<void> setUse24hFormat(bool value) =>
      _prefs.setBool('use_24h_format', value);

  /// Décalage de la date hégirienne (−2 à +2 jours) selon l'observation locale du croissant.
  int get hijriOffset => _prefs.getInt('hijri_offset') ?? 0;
  Future<void> setHijriOffset(int days) =>
      _prefs.setInt('hijri_offset', days.clamp(-2, 2));

  /// Afficher les commémorations dont la pratique est discutée (Mawlid, 27 Rajab, 15 Sha'ban).
  bool get showDebatedEvents => _prefs.getBool('show_debated_events') ?? true;
  Future<void> setShowDebatedEvents(bool value) =>
      _prefs.setBool('show_debated_events', value);

  bool get notificationsEnabled =>
      _prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
  Future<void> setNotificationsEnabled(bool val) =>
      _prefs.setBool(AppConstants.keyNotificationsEnabled, val);

  int get lastQuranPage => _prefs.getInt(AppConstants.keyLastQuranPage) ?? 1;
  Future<void> setLastQuranPage(int page) =>
      _prefs.setInt(AppConstants.keyLastQuranPage, page);

  /// Signets au format « sourate:verset » (ex. « 2:255 »).
  /// Les anciens signets (simple numéro, ambigu entre sourates) sont ignorés.
  List<String> get quranBookmarks {
    final list = _prefs.getStringList(AppConstants.keyQuranBookmarks) ?? [];
    return list.where((e) => e.contains(':')).toList();
  }

  Future<void> toggleQuranBookmark(String key) async {
    final bookmarks = quranBookmarks;
    if (bookmarks.contains(key)) {
      bookmarks.remove(key);
    } else {
      bookmarks.add(key);
    }
    await _prefs.setStringList(AppConstants.keyQuranBookmarks, bookmarks);
  }

  String get quranReciter => _prefs.getString('quran_reciter') ?? 'ar.alafasy';
  Future<void> setQuranReciter(String edition) =>
      _prefs.setString('quran_reciter', edition);

  /// Dernière lecture du Coran (« sourate:verset »).
  String? get lastRead => _prefs.getString('quran_last_read');
  Future<void> setLastRead(String key) =>
      _prefs.setString('quran_last_read', key);

  Map<String, int> get azkarProgress {
    final keys =
        _prefs.getKeys().where((k) => k.startsWith('azkar_progress_')).toList();
    final map = <String, int>{};
    for (final k in keys) {
      map[k.replaceFirst('azkar_progress_', '')] = _prefs.getInt(k) ?? 0;
    }
    return map;
  }

  Future<void> setAzkarProgress(String categoryId, int count) =>
      _prefs.setInt('azkar_progress_$categoryId', count);

  int get tasbihCount => _prefs.getInt('tasbih_count') ?? 0;
  Future<void> setTasbihCount(int val) => _prefs.setInt('tasbih_count', val);

  /// Remet à zéro la progression des azkar quand la journée a changé.
  Future<void> resetAzkarIfNewDay() async {
    final today = DateTime.now();
    final key =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    if (_prefs.getString('azkar_last_reset_day') == key) return;
    await resetDailyProgress();
    await _prefs.setString('azkar_last_reset_day', key);
  }

  Future<void> resetDailyProgress() async {
    final keys =
        _prefs.getKeys().where((k) => k.startsWith('azkar_progress_')).toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }

  // --- Suivi des prières (reste sur l'appareil) ---

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Prières obligatoires marquées comme accomplies ce jour-là.
  Set<DailyPrayer> prayedOn(DateTime day) {
    final names = _prefs.getStringList('prayed_${dayKey(day)}') ?? const [];
    return {
      for (final p in DailyPrayer.values)
        if (p.isObligatory && names.contains(p.name)) p,
    };
  }

  Future<void> setPrayedOn(DateTime day, Set<DailyPrayer> prayers) {
    final key = 'prayed_${dayKey(day)}';
    if (prayers.isEmpty) return _prefs.remove(key);
    return _prefs.setStringList(key, [for (final p in prayers) p.name]);
  }
}
