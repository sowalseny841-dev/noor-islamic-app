import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../shared/services/storage_service.dart';

class TasbihItem {
  final int id;
  final String arabic;
  final String transliteration;
  final String translation;
  final String translationEn;
  final int targetCount;
  final String benefit;
  final String benefitEn;

  const TasbihItem({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.translationEn = '',
    required this.targetCount,
    required this.benefit,
    this.benefitEn = '',
  });

  String get localTranslation =>
      AppLang.content(fr: translation, en: translationEn);

  String get localTransliteration => AppLang.isArabic ? '' : transliteration;

  String get localBenefit => AppLang.content(fr: benefit, en: benefitEn);
}

class TasbihController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final RxInt count = 0.obs;
  final RxInt rounds = 1.obs;
  final RxInt selectedIndex = 0.obs;
  final RxList<TasbihItem> tasbihList = <TasbihItem>[].obs;
  final RxBool vibrateEnabled = true.obs;
  final RxBool soundEnabled = false.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    total.value = _storage.tasbihCount;
    _loadTasbih();
  }

  Future<void> _loadTasbih() async {
    isLoading.value = true;
    try {
      final data = await rootBundle.loadString('assets/json/tasbih.json');
      final json = jsonDecode(data);
      tasbihList.value = (json['tasbih_list'] as List)
          .map((item) => TasbihItem(
                id: item['id'],
                arabic: item['arabic'],
                transliteration: item['transliteration'],
                translation: item['translation'],
                translationEn: item['translation_en'] ?? '',
                targetCount: item['count'],
                benefit: item['benefit'],
                benefitEn: item['benefit_en'] ?? '',
              ))
          .toList();
    } catch (e) {
      Get.snackbar('Erreur'.tr, 'Impossible de charger les tasbih'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  TasbihItem? get currentTasbih =>
      tasbihList.isNotEmpty ? tasbihList[selectedIndex.value] : null;

  int get targetCount => currentTasbih?.targetCount ?? 33;

  /// Total cumulé de toutes les sessions (enregistré).
  final RxInt total = 0.obs;

  void increment() {
    if (count.value >= targetCount) {
      // Le tap qui suit un tour terminé compte comme le premier du tour suivant.
      count.value = 1;
      rounds.value++;
    } else {
      count.value++;
    }
    total.value++;
    _storage.setTasbihCount(total.value);
    if (count.value == targetCount) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void reset() {
    count.value = 0;
    rounds.value = 1;
  }

  void selectTasbih(int index) {
    selectedIndex.value = index;
    reset();
  }

  double get progress => targetCount > 0 ? count.value / targetCount : 0.0;
}
