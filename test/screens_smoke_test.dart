import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:noor_app/core/i18n/app_lang.dart';
import 'package:noor_app/core/i18n/translations.dart';
import 'package:noor_app/features/azkar/presentation/screens/azkar_list_screen.dart';
import 'package:noor_app/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:noor_app/features/home/presentation/screens/home_screen.dart';
import 'package:noor_app/features/names/presentation/screens/names_of_allah_screen.dart';
import 'package:noor_app/features/prayer/presentation/controllers/prayer_controller.dart';
import 'package:noor_app/features/prayer/presentation/screens/prayer_screen.dart';
import 'package:noor_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:noor_app/features/tracker/presentation/screens/prayer_tracker_screen.dart';
import 'package:noor_app/shared/services/location_service.dart';
import 'package:noor_app/shared/services/notification_service.dart';
import 'package:noor_app/shared/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Services sans accès aux plugins natifs.
class _FakeLocation extends LocationService {
  @override
  Future<Map<String, dynamic>?> getCurrentLocation() async => null;
}

class _FakeNotifications extends NotificationService {
  int scheduled = 0;

  @override
  Future<void> schedulePrayerNotification({
    required int id,
    required String prayerName,
    required String prayerTime,
    required DateTime scheduledTime,
  }) async =>
      scheduled++;

  @override
  Future<void> cancelAllPrayerNotifications() async => scheduled = 0;

  @override
  Future<bool> hasPreciseAlarms() async => true;
}

Widget _wrap(Widget child, {String lang = 'fr'}) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => GetMaterialApp(
        translations: AppTranslations(),
        locale: AppLang.localeFor(lang),
        fallbackLocale: const Locale('fr', 'FR'),
        supportedLocales: AppLang.locales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    );

void main() {
  late _FakeNotifications notifications;

  setUp(() async {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({
      'latitude': 48.8566,
      'longitude': 2.3522,
      'city_name': 'Paris',
    });
    await initializeDateFormatting('fr');
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
    Get.locale = AppLang.localeFor('fr');
    await Get.putAsync(() => StorageService().init());
    Get.put<LocationService>(_FakeLocation());
    notifications = _FakeNotifications();
    Get.put<NotificationService>(notifications);
    Get.put(PrayerController());
  });

  tearDown(Get.reset);

  Future<void> pumpScreen(WidgetTester tester, Widget screen,
      {String lang = 'fr'}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Get.locale = AppLang.localeFor(lang);
    await tester.pumpWidget(_wrap(screen, lang: lang));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  testWidgets('accueil', (t) async {
    await pumpScreen(t, const HomeScreen());
    expect(find.text('Paris'), findsOneWidget);
    expect(find.textContaining('Prochaine prière'), findsOneWidget);
  });

  testWidgets('prière', (t) async {
    await pumpScreen(t, const PrayerScreen());
    expect(find.text('Fajr'), findsWidgets);
    // Plus aucune tuile factice.
    for (final dead in ['Mosquée', 'Galerie', 'Dua', 'Traqueur']) {
      expect(find.text(dead), findsNothing);
    }
    expect(find.text('Suivi'), findsOneWidget);
  });

  testWidgets('réglages', (t) async {
    await pumpScreen(t, const SettingsScreen());
    expect(find.text('Calcul de Asr'), findsOneWidget);
    expect(find.text('Ligue islamique mondiale'), findsOneWidget);
  });

  testWidgets('suivi des prières', (t) async {
    await pumpScreen(t, const PrayerTrackerScreen());
    expect(find.text('Suivi des prières'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
  });

  testWidgets('calendrier', (t) async {
    await pumpScreen(t, const CalendarScreen());
  });

  testWidgets('99 noms', (t) async {
    await t.runAsync(() async {
      await pumpScreen(t, const NamesOfAllahScreen());
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    expect(find.text('Ar-Rahman'), findsOneWidget);
  });

  testWidgets('azkar', (t) async {
    await t.runAsync(() async {
      await pumpScreen(t, const AzkarListScreen());
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    // Laisse se terminer les animations d'apparition (flutter_animate).
    await t.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Azkar du matin'), findsWidgets);
  });

  group('anglais', () {
    testWidgets('accueil', (t) async {
      await pumpScreen(t, const HomeScreen(), lang: 'en');
      expect(find.textContaining('Next prayer'), findsOneWidget);
      expect(find.textContaining('Prochaine prière'), findsNothing);
    });

    testWidgets('prière', (t) async {
      await pumpScreen(t, const PrayerScreen(), lang: 'en');
      expect(find.text('Sunrise'), findsWidgets);
      expect(find.text('Tracker'), findsOneWidget);
    });

    testWidgets('réglages', (t) async {
      await pumpScreen(t, const SettingsScreen(), lang: 'en');
      expect(find.text('Asr calculation'), findsOneWidget);
      expect(find.text('Muslim World League'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Language'), 300);
      expect(find.text('Language'), findsOneWidget);
    });

    testWidgets('azkar : traduction anglaise', (t) async {
      await t.runAsync(() async {
        await pumpScreen(t, const AzkarListScreen(), lang: 'en');
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Morning adhkar'), findsWidgets);
    });

    testWidgets('99 noms : sens en anglais', (t) async {
      await t.runAsync(() async {
        await pumpScreen(t, const NamesOfAllahScreen(), lang: 'en');
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pump();
      expect(find.text('The Entirely Merciful'), findsWidgets);
    });
  });

  group('arabe (droite à gauche)', () {
    testWidgets('accueil en RTL', (t) async {
      await pumpScreen(t, const HomeScreen(), lang: 'ar');
      final ctx = t.element(find.byType(HomeScreen));
      expect(Directionality.of(ctx), TextDirection.rtl);
      expect(find.textContaining('الصلاة القادمة'), findsOneWidget);
    });

    testWidgets('prière', (t) async {
      await pumpScreen(t, const PrayerScreen(), lang: 'ar');
      expect(find.text('الفجر'), findsWidgets);
      expect(find.text('Fajr'), findsNothing);
    });

    testWidgets('réglages', (t) async {
      await pumpScreen(t, const SettingsScreen(), lang: 'ar');
      expect(find.text('رابطة العالم الإسلامي'), findsOneWidget);
      await t.scrollUntilVisible(find.text('اللغة'), 300);
      expect(find.text('اللغة'), findsOneWidget);
    });

    testWidgets('suivi et calendrier', (t) async {
      await pumpScreen(t, const PrayerTrackerScreen(), lang: 'ar');
      expect(find.text('متابعة الصلوات'), findsOneWidget);
      await pumpScreen(t, const CalendarScreen(), lang: 'ar');
    });

    testWidgets('azkar : nom arabe des catégories, sans traduction', (t) async {
      await t.runAsync(() async {
        await pumpScreen(t, const AzkarListScreen(), lang: 'ar');
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Azkar du matin'), findsNothing);
      expect(find.text('Morning adhkar'), findsNothing);
    });
  });

  test('les adhans sont programmés sur 7 jours (5 prières par jour)', () async {
    await Get.find<PrayerController>().recompute();
    // Aujourd'hui seules les prières à venir sont programmées.
    expect(notifications.scheduled, inInclusiveRange(30, 35));
  });
}
