import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:noor_app/core/i18n/app_lang.dart';
import 'package:noor_app/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor_app/shared/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late QuranController controller;

  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  Map<String, dynamic> ayahJson(int surah, int n) => {
        'surah': surah,
        'n': n,
        'g': n,
        'juz': 1,
        'ar': 'ayah-$surah-$n',
        'fr': 'verset-$surah-$n',
      };

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('noor_quran_cache_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProvider, (call) async {
      if (call.method == 'getApplicationDocumentsDirectory') {
        return docs.path;
      }
      return null;
    });

    // Liste des sourates déjà en cache : pas d'appel réseau au démarrage.
    await File('${docs.path}/quran_surahs_v2.json').writeAsString(jsonEncode([
      {
        'number': 1,
        'name': 'Al-Fatiha',
        'nameAr': 'الفاتحة',
        'verses': 7,
        'type': 'Mecquoise',
      },
      {
        'number': 2,
        'name': 'Al-Baqara',
        'nameAr': 'البقرة',
        'verses': 286,
        'type': 'Médinoise',
      },
    ]));

    await File('${docs.path}/quran_v2_surah_1.json')
        .writeAsString(jsonEncode([ayahJson(1, 1), ayahJson(1, 2)]));
    await File('${docs.path}/quran_v2_surah_2.json')
        .writeAsString(jsonEncode([ayahJson(2, 1)]));

    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    Get.locale = AppLang.localeFor('fr');
    await Get.putAsync(() => StorageService().init());
    controller = QuranController();
    Get.put(controller);
  });

  tearDown(() async {
    Get.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProvider, null);
    if (await docs.exists()) {
      await docs.delete(recursive: true);
    }
  });

  test('une sourate déjà en cache termine le chargement', () async {
    await controller.fetchSurahAyahs(1);

    expect(controller.currentAyahs, hasLength(2));
    expect(controller.loadedSurahNumber.value, 1);
    expect(controller.ayahsError.value, isEmpty);
    expect(controller.isLoadingAyahs.value, isFalse,
        reason:
            'sinon l\'écran de sourate reste bloqué sur l\'indicateur de chargement');
  });

  test('rouvrir une sourate en cache après en avoir lu une autre', () async {
    await controller.fetchSurahAyahs(1);
    await controller.fetchSurahAyahs(2);
    expect(controller.loadedSurahNumber.value, 2);

    await controller.fetchSurahAyahs(1);

    expect(controller.loadedSurahNumber.value, 1);
    expect(controller.currentAyahs.first.surah, 1);
    expect(controller.isLoadingAyahs.value, isFalse);
  });
}
