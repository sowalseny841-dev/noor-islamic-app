import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/quran_text.dart';
import '../controllers/quran_controller.dart';

class QuranSurahScreen extends StatefulWidget {
  final Map<String, dynamic> surah;

  /// Verset vers lequel défiler à l'ouverture (signet, juz, reprise).
  final int initialAyah;

  const QuranSurahScreen(
      {super.key, required this.surah, this.initialAyah = 1});

  @override
  State<QuranSurahScreen> createState() => _QuranSurahScreenState();
}

class _QuranSurahScreenState extends State<QuranSurahScreen> {
  final QuranController controller = Get.find<QuranController>();
  final Map<int, GlobalKey> _ayahKeys = {};
  Worker? _playingWorker;

  int get _surahNumber => widget.surah['number'] as int;

  @override
  void initState() {
    super.initState();
    _load();
    // Suit le verset récité à l'écran.
    _playingWorker = ever<int>(controller.playingAyah, (ayah) {
      if (ayah > 0 && controller.playingSurah.value == _surahNumber) {
        _scrollTo(ayah);
      }
    });
  }

  @override
  void dispose() {
    _playingWorker?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await controller.fetchSurahAyahs(_surahNumber);
    // Reprise de lecture : on retient la sourate ouverte, sans écraser un
    // marque-page plus précis déjà posé dans cette même sourate.
    final ayahs = controller.currentAyahs;
    final last = controller.lastRead.value;
    if (ayahs.isNotEmpty &&
        (last == null || !last.startsWith('$_surahNumber:'))) {
      final start = widget.initialAyah.clamp(1, ayahs.length);
      await controller.markLastRead(ayahs[start - 1]);
    }
    if (widget.initialAyah > 1) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _scrollTo(widget.initialAyah));
    }
  }

  void _scrollTo(int ayah) {
    final ctx = _ayahKeys[ayah]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 400), alignment: 0.1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.white : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.surfaceDark : const Color(0xFFFFFBF0),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: fg, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Column(
          children: [
            Text(QuranController.nameOf(widget.surah),
                style: AppTextStyles.heading3(color: fg)),
            Text(
              QuranController.surahDetails(widget.surah),
              style: AppTextStyles.bodySmall(),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.text_fields_rounded, color: fg),
            tooltip: 'Affichage'.tr,
            onPressed: () => _showDisplayOptions(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingAyahs.value) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (controller.ayahsError.value.isNotEmpty ||
            controller.loadedSurahNumber.value != _surahNumber) {
          return _ErrorView(
            message: controller.ayahsError.value.isNotEmpty
                ? controller.ayahsError.value
                : 'Chargement impossible.'.tr,
            onRetry: _load,
          );
        }
        final ayahs = controller.currentAyahs;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _SurahHeader(surah: widget.surah, isDark: isDark),
              const SizedBox(height: 24),
              for (final ayah in ayahs)
                _AyahTile(
                  key: _ayahKeys.putIfAbsent(
                      ayah.numberInSurah, () => GlobalKey()),
                  ayah: ayah,
                  isDark: isDark,
                  controller: controller,
                ),
            ],
          ),
        );
      }),
      bottomNavigationBar:
          _AudioBar(controller: controller, surah: _surahNumber),
    );
  }

  void _showDisplayOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Obx(() => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Affichage'.tr, style: AppTextStyles.heading3()),
                  const SizedBox(height: 12),
                  if (controller.hasTranslation)
                    SwitchListTile(
                      title: Text('Traduction française (Hamidullah)'.tr),
                      value: controller.showTranslation.value,
                      activeColor: AppColors.primary,
                      onChanged: (_) => controller.toggleTranslation(),
                    ),
                  ListTile(
                    title: Text('Taille du texte arabe'.tr),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: controller.decreaseFontSize),
                        Text('${controller.fontSize.value.toInt()}'),
                        IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: controller.increaseFontSize),
                      ],
                    ),
                  ),
                  const Divider(),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child:
                        Text('Récitateur'.tr, style: AppTextStyles.bodyLarge()),
                  ),
                  for (final r in QuranController.reciters)
                    RadioListTile<String>(
                      dense: true,
                      title: Text(r.name),
                      value: r.edition,
                      groupValue: controller.selectedReciter.value,
                      activeColor: AppColors.primary,
                      onChanged: (v) => controller.selectReciter(v!),
                    ),
                ],
              )),
        ),
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  final Map<String, dynamic> surah;
  final bool isDark;

  const _SurahHeader({required this.surah, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final number = surah['number'] as int;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.5), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'سُورَةُ ${surah['nameAr'].toString().replaceFirst('سُورَةُ ', '')}',
            style: AppTextStyles.arabicLarge(
                color: isDark ? AppColors.gold : AppColors.primaryDark),
            textDirection: TextDirection.rtl,
          ),
        ),
        // Pas de basmala en tête d'At-Tawbah ; pour Al-Fatiha elle est le verset 1.
        if (QuranText.hasBasmalaHeader(number)) ...[
          const SizedBox(height: 12),
          Text(
            QuranText.basmala,
            style: AppTextStyles.arabicMedium(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight),
            textDirection: TextDirection.rtl,
          ),
        ],
      ],
    );
  }
}

class _AyahTile extends StatelessWidget {
  final Ayah ayah;
  final bool isDark;
  final QuranController controller;

  const _AyahTile({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isRecited = controller.playingSurah.value == ayah.surah &&
          controller.playingAyah.value == ayah.numberInSurah;
      final bookmarked = controller.bookmarks.contains(ayah.key);
      final isLastRead = controller.lastRead.value == ayah.key;

      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRecited
              ? AppColors.primary.withValues(alpha: 0.08)
              : (isDark ? AppColors.cardDark : const Color(0xFFFFFDF5)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isRecited
                  ? AppColors.primary
                  : AppColors.gold.withValues(alpha: 0.15),
              width: isRecited ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      '${ayah.numberInSurah}',
                      style: AppTextStyles.bodySmall(color: AppColors.gold)
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (isLastRead) ...[
                  const SizedBox(width: 8),
                  Text('Dernière lecture'.tr,
                      style: AppTextStyles.caption(color: AppColors.primary)),
                ],
                const Spacer(),
                IconButton(
                  tooltip: 'Écouter à partir de ce verset'.tr,
                  icon: const Icon(Icons.play_circle_outline_rounded,
                      color: AppColors.primary),
                  onPressed: () => controller.playSurah(ayah.surah,
                      fromAyah: ayah.numberInSurah),
                ),
                IconButton(
                  tooltip: bookmarked
                      ? 'Retirer le signet'.tr
                      : 'Ajouter un signet'.tr,
                  icon: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.primary),
                  onPressed: () => controller.toggleBookmark(ayah),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textSecondaryLight),
                  onSelected: (v) {
                    if (v == 'last') controller.markLastRead(ayah);
                    if (v == 'share') {
                      final parts = [
                        ayah.arabic,
                        if (ayah.translation.isNotEmpty) ayah.translation,
                        '— ${'Coran @key'.trParams({'key': ayah.key})}',
                      ];
                      Share.share(parts.join('\n\n'));
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                        value: 'last',
                        child: Text('Marquer comme dernière lecture'.tr)),
                    PopupMenuItem(value: 'share', child: Text('Partager'.tr)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ayah.arabic,
              style: AppTextStyles.quranVerse(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight)
                  .copyWith(fontSize: controller.fontSize.value, height: 2),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
            if (controller.showTranslation.value &&
                ayah.translation.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                ayah.translation,
                style: AppTextStyles.bodyMedium(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _AudioBar extends StatelessWidget {
  final QuranController controller;
  final int surah;

  const _AudioBar({required this.controller, required this.surah});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.white : AppColors.textPrimaryLight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -2))
        ],
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final active = controller.playingSurah.value == surah;
          return Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.reciter.name,
                        style: AppTextStyles.bodySmall(),
                        overflow: TextOverflow.ellipsis),
                    Text(
                      active && controller.playingAyah.value > 0
                          ? 'Verset @n'.trParams(
                              {'n': '${controller.playingAyah.value}'})
                          : 'Récitation'.tr,
                      style: AppTextStyles.caption(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.skip_previous_rounded, color: fg),
                onPressed: active ? controller.previousAyah : null,
              ),
              GestureDetector(
                onTap: () => controller.togglePlayPause(surah),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: controller.isAudioLoading.value
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          active && controller.isPlaying.value
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.skip_next_rounded, color: fg),
                onPressed: active ? controller.nextAyah : null,
              ),
              IconButton(
                icon: Icon(Icons.stop_rounded, color: fg),
                onPressed: active ? controller.stopAudio : null,
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 48, color: AppColors.textSecondaryLight),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: Text('Réessayer'.tr)),
          ],
        ),
      ),
    );
  }
}
