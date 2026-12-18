import 'dart:ui';
import 'package:get/get.dart';

/// Langues de l'application : français (référence), anglais et arabe.
class AppLang {
  static const supported = ['fr', 'en', 'ar'];

  static const locales = [Locale('fr', 'FR'), Locale('en'), Locale('ar')];

  /// Nom de chaque langue, écrit dans cette langue.
  static const nativeNames = {
    'fr': 'Français',
    'en': 'English',
    'ar': 'العربية',
  };

  /// Langue effective à partir du réglage ('system', 'fr', 'en' ou 'ar').
  static String resolve(String setting, {Locale? device}) {
    if (supported.contains(setting)) return setting;
    final code = (device ?? PlatformDispatcher.instance.locale).languageCode;
    return supported.contains(code) ? code : 'fr';
  }

  static Locale localeFor(String code) =>
      locales.firstWhere((l) => l.languageCode == code);

  /// Langue affichée actuellement.
  static String get code {
    final c = Get.locale?.languageCode;
    return supported.contains(c) ? c! : 'fr';
  }

  static bool get isArabic => code == 'ar';
  static bool get isEnglish => code == 'en';

  /// Traduction d'un contenu religieux selon la langue.
  /// En arabe, le texte original suffit : renvoie une chaîne vide (à masquer).
  static String content({required String fr, String? en}) {
    switch (code) {
      case 'ar':
        return '';
      case 'en':
        return (en == null || en.isEmpty) ? fr : en;
      default:
        return fr;
    }
  }

  /// Libellé à choisir parmi trois variantes déjà traduites (noms de catégories…).
  static String pick({required String fr, String? en, String? ar}) {
    switch (code) {
      case 'ar':
        return (ar == null || ar.isEmpty) ? fr : ar;
      case 'en':
        return (en == null || en.isEmpty) ? fr : en;
      default:
        return fr;
    }
  }
}
