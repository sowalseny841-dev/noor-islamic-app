import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../quran/domain/quran_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class NameOfAllah {
  final int number;
  final String arabic;
  final String transliteration;
  final String translation;
  final String translationEn;

  const NameOfAllah(this.number, this.arabic, this.transliteration,
      this.translation, this.translationEn);

  /// Sens dans la langue de l'interface (vide en arabe).
  String get meaning => AppLang.content(fr: translation, en: translationEn);
}

class NamesOfAllahScreen extends StatefulWidget {
  const NamesOfAllahScreen({super.key});

  @override
  State<NamesOfAllahScreen> createState() => _NamesOfAllahScreenState();
}

class _NamesOfAllahScreenState extends State<NamesOfAllahScreen> {
  List<NameOfAllah> _names = [];
  String _source = '';
  String _sourceEn = '';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = jsonDecode(
        await rootBundle.loadString('assets/json/names_of_allah.json'));
    setState(() {
      _source = data['source'] as String? ?? '';
      _sourceEn = data['source_en'] as String? ?? '';
      _names = (data['names'] as List)
          .map((n) => NameOfAllah(
              n['number'] as int,
              n['arabic'] as String,
              n['transliteration'] as String,
              n['translation'] as String,
              n['translation_en'] as String? ?? ''))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.toLowerCase();
    final filtered = q.isEmpty
        ? _names
        : _names
            .where((n) =>
                n.transliteration.toLowerCase().contains(q) ||
                n.meaning.toLowerCase().contains(q) ||
                // Recherche en arabe sans tenir compte des voyelles.
                QuranText.normalize(n.arabic)
                    .contains(QuranText.normalize(_query)))
            .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text('Les 99 noms d\'Allah'.tr,
                style: AppTextStyles.heading3(color: AppColors.white)),
            Text('أسماء الله الحسنى',
                style: AppTextStyles.arabicSmall(color: AppColors.goldLight)),
          ],
        ),
      ),
      body: _names.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: 'Rechercher un nom'.tr,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (v) => setState(() => _query = v.trim()),
                ),
                const SizedBox(height: 12),
                for (final n in filtered)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.2)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        child: Text('${n.number}',
                            style: AppTextStyles.bodySmall(
                                color: AppColors.primary)),
                      ),
                      // En arabe, le nom arabe suffit (pas de translittération).
                      title: AppLang.isArabic
                          ? Text(n.arabic,
                              style: AppTextStyles.arabicMedium(
                                  color: AppColors.primary))
                          : Text(n.transliteration,
                              style: AppTextStyles.bodyLarge()),
                      subtitle: n.meaning.isEmpty
                          ? null
                          : Text(n.meaning, style: AppTextStyles.bodySmall()),
                      trailing: AppLang.isArabic
                          ? null
                          : Text(n.arabic,
                              textDirection: TextDirection.rtl,
                              style: AppTextStyles.arabicMedium(
                                  color: AppColors.primary)),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                    AppLang.pick(
                        fr: _source,
                        en: _sourceEn,
                        ar: 'قال النبي ﷺ: «إن لله تسعة وتسعين اسمًا، من أحصاها دخل الجنة» (البخاري 2736، مسلم 2677). وهذه القائمة رواية الترمذي (3507)، وفي ثبوت سردها خلاف بين العلماء.'),
                    style: AppTextStyles.caption()),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
