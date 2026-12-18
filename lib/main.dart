import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/i18n/app_lang.dart';
import 'core/i18n/translations.dart';
import 'core/utils/hijri_utils.dart';
import 'shared/services/storage_service.dart';
import 'shared/services/location_service.dart';
import 'shared/services/notification_service.dart';
import 'features/prayer/presentation/controllers/prayer_controller.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Polices embarquées (assets/google_fonts) : aucun téléchargement au
  // lancement, l'interface s'affiche correctement hors ligne.
  GoogleFonts.config.allowRuntimeFetching = false;
  // Licences des polices embarquées, affichées dans Réglages › Version.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Amiri', 'Scheherazade New', 'Noto Naskh Arabic'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      ['Poppins'],
      await rootBundle.loadString('assets/google_fonts/OFL.txt'),
    );
  });

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Données de format de date (sinon DateFormat(..., 'fr') lève une exception).
  await initializeDateFormatting('fr');
  await initializeDateFormatting('en');
  await initializeDateFormatting('ar');

  // Initialize services
  await Get.putAsync(() => StorageService().init());

  // Langue choisie, appliquée dès maintenant pour les textes créés avant
  // l'interface (canaux de notification).
  Get.addTranslations(AppTranslations().keys);
  Get.locale =
      AppLang.localeFor(AppLang.resolve(Get.find<StorageService>().language));
  try {
    await Get.putAsync(() => LocationService().init());
  } catch (_) {
    Get.put(LocationService());
  }
  try {
    await Get.putAsync(() => NotificationService().init());
  } catch (_) {
    Get.put(NotificationService());
  }

  final storage = Get.find<StorageService>();
  HijriDate.offset = storage.hijriOffset;
  await storage.resetAzkarIfNewDay();
  Get.put(PrayerController(), permanent: true);

  runApp(const NoorApp());
}
