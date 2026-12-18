import '../../core/i18n/app_lang.dart';

class AzkarCategory {
  final String id;
  final String name;
  final String nameEn;
  final String nameAr;
  final String icon;
  final int totalCount;
  final int readCount;

  const AzkarCategory({
    required this.id,
    required this.name,
    this.nameEn = '',
    required this.nameAr,
    required this.icon,
    required this.totalCount,
    this.readCount = 0,
  });

  /// Nom de la catégorie dans la langue de l'interface.
  String get label => AppLang.pick(fr: name, en: nameEn, ar: nameAr);

  AzkarCategory copyWith({int? readCount}) => AzkarCategory(
        id: id,
        name: name,
        nameEn: nameEn,
        nameAr: nameAr,
        icon: icon,
        totalCount: totalCount,
        readCount: readCount ?? this.readCount,
      );
}

class AzkarItem {
  final int id;
  final String categoryId;
  final String arabic;
  final String transliteration;
  final String translation;
  final String translationEn;
  final String source;
  final String sourceEn;
  final String sourceAr;
  final int repeatCount;
  final String? benefit;
  final String? benefitEn;
  bool isDone;
  int currentCount;

  AzkarItem({
    required this.id,
    required this.categoryId,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.translationEn = '',
    required this.source,
    this.sourceEn = '',
    this.sourceAr = '',
    required this.repeatCount,
    this.benefit,
    this.benefitEn,
    this.isDone = false,
    this.currentCount = 0,
  });

  factory AzkarItem.fromJson(Map<String, dynamic> j, {int currentCount = 0}) {
    final repeat = j['repeatCount'] as int;
    return AzkarItem(
      id: j['id'],
      categoryId: j['categoryId'],
      arabic: j['arabic'],
      transliteration: j['transliteration'] ?? '',
      translation: j['translation'] ?? '',
      translationEn: j['translation_en'] ?? '',
      source: j['source'] ?? '',
      sourceEn: j['source_en'] ?? '',
      sourceAr: j['source_ar'] ?? '',
      repeatCount: repeat,
      benefit: j['benefit'],
      benefitEn: j['benefit_en'],
      currentCount: currentCount,
      isDone: currentCount >= repeat,
    );
  }

  bool get isCompleted => currentCount >= repeatCount;

  /// Traduction du sens (vide en arabe : le texte arabe suffit).
  String get localTranslation =>
      AppLang.content(fr: translation, en: translationEn);

  /// Translittération (masquée en arabe).
  String get localTransliteration => AppLang.isArabic ? '' : transliteration;

  String get localSource =>
      AppLang.pick(fr: source, en: sourceEn, ar: sourceAr);

  /// Mérite, dans la langue de l'interface (null si absent ou non traduit).
  String? get localBenefit {
    if (benefit == null) return null;
    if (AppLang.isArabic) return null;
    if (AppLang.isEnglish) return benefitEn ?? benefit;
    return benefit;
  }

  AzkarItem withCount(int count) {
    final c = count.clamp(0, repeatCount);
    return AzkarItem(
      id: id,
      categoryId: categoryId,
      arabic: arabic,
      transliteration: transliteration,
      translation: translation,
      translationEn: translationEn,
      source: source,
      sourceEn: sourceEn,
      sourceAr: sourceAr,
      repeatCount: repeatCount,
      benefit: benefit,
      benefitEn: benefitEn,
      isDone: c >= repeatCount,
      currentCount: c,
    );
  }

  AzkarItem increment() => withCount(currentCount + 1);
}
