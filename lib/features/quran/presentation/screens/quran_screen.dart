import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/quran_text.dart';
import '../controllers/quran_controller.dart';
import 'quran_surah_screen.dart';

/// Ouvre la sourate [surah] au verset [ayah], si la liste des sourates est chargée.
void openSurah(QuranController controller, int surah, {int ayah = 1}) {
  final info = controller.surahInfo(surah);
  if (info == null) {
    Get.snackbar(
        'Coran'.tr, 'La liste des sourates n\'est pas encore chargée.'.tr);
    return;
  }
  Get.to(() => QuranSurahScreen(surah: info, initialAyah: ayah));
}

(int, int)? _parseKey(String key) {
  final parts = key.split(':');
  if (parts.length != 2) return null;
  final s = int.tryParse(parts[0]);
  final a = int.tryParse(parts[1]);
  return (s == null || a == null) ? null : (s, a);
}

class QuranScreen extends StatelessWidget {
  final bool showBackButton;

  const QuranScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QuranController(), permanent: true);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (ctx, inner) => [
            SliverAppBar(
              expandedHeight: 170,
              pinned: true,
              automaticallyImplyLeading: false,
              leading: showBackButton
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Get.back(),
                    )
                  : null,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primaryDark, AppColors.primary],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('القرآن الكريم',
                            style: AppTextStyles.arabicLarge(
                                color: AppColors.gold)),
                        if (!AppLang.isArabic)
                          Text('Le Saint Coran'.tr,
                              style: AppTextStyles.heading2(
                                  color: AppColors.white)),
                        const SizedBox(height: 4),
                        Obx(() {
                          final key = controller.lastRead.value;
                          final parsed = key == null ? null : _parseKey(key);
                          if (parsed == null) return const SizedBox(height: 36);
                          return TextButton.icon(
                            onPressed: () => openSurah(controller, parsed.$1,
                                ayah: parsed.$2),
                            icon: const Icon(Icons.play_arrow_rounded,
                                color: AppColors.goldLight, size: 18),
                            label: Text(
                              'Reprendre : @surah, verset @ayah'.trParams({
                                'surah': controller.surahName(parsed.$1),
                                'ayah': '${parsed.$2}',
                              }),
                              style: AppTextStyles.bodySmall(
                                  color: AppColors.goldLight),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              backgroundColor: AppColors.primary,
              bottom: TabBar(
                indicatorColor: AppColors.gold,
                indicatorWeight: 3,
                labelColor: AppColors.gold,
                unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
                labelStyle: AppTextStyles.bodyMedium(color: AppColors.gold),
                tabs: [
                  Tab(text: 'Sourates'.tr),
                  Tab(text: 'Juz'.tr),
                  Tab(text: 'Signets'.tr),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _SurahTab(controller: controller),
              _JuzTab(controller: controller),
              _BookmarksTab(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahTab extends StatelessWidget {
  final QuranController controller;

  const _SurahTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingSurahs.value) {
        return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
      }
      if (controller.surahs.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    size: 48, color: AppColors.textSecondaryLight),
                const SizedBox(height: 12),
                Text(
                  controller.surahsError.value.isNotEmpty
                      ? controller.surahsError.value
                      : 'Liste des sourates indisponible.'.tr,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                    onPressed: controller.retrySurahs,
                    child: Text('Réessayer'.tr)),
              ],
            ),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: controller.surahs.length,
        itemBuilder: (ctx, i) {
          final s = controller.surahs[i];
          return _SurahTile(
            surah: s,
            onTap: () => Get.to(() => QuranSurahScreen(surah: s)),
          );
        },
      );
    });
  }
}

class _SurahTile extends StatelessWidget {
  final Map<String, dynamic> surah;
  final VoidCallback onTap;

  const _SurahTile({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            '${surah['number']}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      title:
          Text(QuranController.nameOf(surah), style: AppTextStyles.bodyLarge()),
      subtitle: Text(
        QuranController.surahDetails(surah),
        style: AppTextStyles.bodySmall(),
      ),
      trailing: AppLang.isArabic
          ? null
          : Text(
              surah['nameAr'],
              style: AppTextStyles.arabicSmall(color: AppColors.primary),
              textDirection: TextDirection.rtl,
            ),
    );
  }
}

class _JuzTab extends StatelessWidget {
  final QuranController controller;

  const _JuzTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Dépendance réactive : les noms de sourates arrivent après chargement.
      final loaded = controller.surahs.isNotEmpty;
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: QuranText.juzStarts.length,
        itemBuilder: (ctx, i) {
          final (surah, ayah) = QuranText.juzStarts[i];
          final name = loaded
              ? controller.surahName(surah)
              : 'Sourate @n'.trParams({'n': '$surah'});
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.dividerLight),
            ),
            child: ListTile(
              onTap: () => openSurah(controller, surah, ayah: ayah),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text('${i + 1}',
                      style: AppTextStyles.bodyLarge(color: AppColors.primary)),
                ),
              ),
              title: Text('Juz @n'.trParams({'n': '${i + 1}'}),
                  style: AppTextStyles.bodyLarge()),
              subtitle: Text(
                  'Commence à @surah, verset @ayah'
                      .trParams({'surah': name, 'ayah': '$ayah'}),
                  style: AppTextStyles.bodySmall()),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondaryLight),
            ),
          );
        },
      );
    });
  }
}

class _BookmarksTab extends StatelessWidget {
  final QuranController controller;

  const _BookmarksTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.bookmarks.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔖', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text('Aucun signet'.tr, style: AppTextStyles.heading3()),
              const SizedBox(height: 8),
              Text('Touchez l\'icône signet à côté d\'un verset'.tr,
                  style: AppTextStyles.bodyMedium()),
            ],
          ),
        );
      }
      final loaded = controller.surahs.isNotEmpty;
      return ListView.builder(
        itemCount: controller.bookmarks.length,
        itemBuilder: (ctx, i) {
          final key = controller.bookmarks[i];
          final parsed = _parseKey(key);
          if (parsed == null) return const SizedBox.shrink();
          final name = loaded
              ? controller.surahName(parsed.$1)
              : 'Sourate @n'.trParams({'n': '${parsed.$1}'});
          return ListTile(
            leading:
                const Icon(Icons.bookmark_rounded, color: AppColors.primary),
            title: Text('@surah, verset @ayah'
                .trParams({'surah': name, 'ayah': '${parsed.$2}'})),
            subtitle: Text('Coran @key'.trParams({'key': key}),
                style: AppTextStyles.caption()),
            onTap: () => openSurah(controller, parsed.$1, ayah: parsed.$2),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => controller.removeBookmark(key),
            ),
          );
        },
      );
    });
  }
}
