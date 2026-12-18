import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../quran/presentation/screens/quran_screen.dart';
import '../../../settings/presentation/screens/qibla_screen.dart';
import '../../../tracker/presentation/controllers/prayer_tracker_controller.dart';
import '../controllers/prayer_controller.dart';
import 'package:intl/intl.dart' show DateFormat;

class AzanScreen extends StatelessWidget {
  final String prayerName;
  final String prayerTime;
  final Color prayerColor;

  const AzanScreen({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.prayerColor,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final daily =
        DailyPrayer.values.firstWhereOrNull((p) => p.nameFr == prayerName);
    final tracked = daily != null && daily.isObligatory;
    final tracker = Get.put(PrayerTrackerController(), permanent: true);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final time = daily == null
        ? null
        : Get.find<PrayerController>().today?.timeOf(daily);
    final upcoming = time != null && time.isAfter(now);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryDark,
              prayerColor.withOpacity(0.6),
              AppColors.primaryDark,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background mosque image overlay
            Positioned.fill(
              child: Opacity(
                opacity: 0.2,
                child: CustomPaint(
                  painter: _MosqueFullPainter(),
                ),
              ),
            ),
            // Circular glow
            Center(
              child: Container(
                width: size.width * 0.7,
                height: size.width * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      prayerColor.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Top controls
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded,
                                color: Colors.white, size: 20),
                          ),
                          onPressed: () => Get.back(),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Prayer info
                  Column(
                    children: [
                      Text(
                        prayerName.tr,
                        style: AppTextStyles.prayerName(color: AppColors.white)
                            .copyWith(fontSize: 24),
                      ).animate().fadeIn(duration: 500.ms),
                      const SizedBox(height: 8),
                      Text(
                        prayerTime,
                        style: AppTextStyles.prayerTime(color: AppColors.white),
                      )
                          .animate()
                          .scale(duration: 600.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mosque_rounded,
                                color: AppColors.gold, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              HijriUtils.getTodayHijri(),
                              style: AppTextStyles.bodySmall(
                                  color: AppColors.goldLight),
                            ),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                    ],
                  ),
                  const Spacer(),
                  // Azan text
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.gold.withOpacity(0.3), width: 1),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ\nأَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ',
                            style: AppTextStyles.arabicMedium(
                                color: AppColors.white),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                          ),
                          if (!AppLang.isArabic) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Allahu Akbar, Allahu Akbar\nAshadu an la ilaha illallah',
                              style: AppTextStyles.bodySmall(
                                  color: AppColors.white.withOpacity(0.7)),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ).animate(delay: 400.ms).fadeIn(duration: 500.ms),
                  const SizedBox(height: 24),
                  // Suivi de cette prière sur les 7 derniers jours (réel).
                  if (tracked)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Obx(() {
                        tracker.revision.value;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (var i = 6; i >= 0; i--)
                              Builder(builder: (_) {
                                final day = DateTime(
                                    today.year, today.month, today.day - i);
                                final isToday = i == 0;
                                return GestureDetector(
                                  onTap: isToday && upcoming
                                      ? null
                                      : () => tracker.toggle(day, daily),
                                  child: _DayChip(
                                    day: DateFormat.E(AppLang.code)
                                        .format(day)
                                        .replaceAll('.', ''),
                                    isActive: tracker.isPrayed(day, daily),
                                    isToday: isToday,
                                  ),
                                );
                              }),
                          ],
                        );
                      }),
                    ),
                  const SizedBox(height: 20),
                  // Marquer la prière d'aujourd'hui comme accomplie.
                  if (tracked)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: Obx(() {
                          final done = tracker.isPrayed(today, daily);
                          return ElevatedButton(
                            onPressed: upcoming && !done
                                ? null
                                : () => tracker.toggle(today, daily),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(
                                done
                                    ? 'Prière accomplie ✓'.tr
                                    : upcoming
                                        ? "Pas encore l'heure".tr
                                        : 'Marquer comme accomplie'.tr,
                                style: AppTextStyles.button()),
                          );
                        }),
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Quick links
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Get.to(() => const QuranScreen()),
                            icon: const Text('📖',
                                style: TextStyle(fontSize: 16)),
                            label: Text('Coran'.tr,
                                style: AppTextStyles.bodySmall(
                                    color: AppColors.white)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: Colors.white.withOpacity(0.3)),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Get.to(() => const QiblaScreen()),
                            icon: const Text('🧭',
                                style: TextStyle(fontSize: 16)),
                            label: Text('Qibla'.tr,
                                style: AppTextStyles.bodySmall(
                                    color: AppColors.white)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: Colors.white.withOpacity(0.3)),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String day;
  final bool isActive;
  final bool isToday;

  const _DayChip({
    required this.day,
    this.isActive = false,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(day,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            )),
        const SizedBox(height: 4),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? AppColors.primary
                : (isToday
                    ? Colors.white.withOpacity(0.15)
                    : Colors.transparent),
            border: isToday
                ? Border.all(color: AppColors.gold, width: 2)
                : Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : (isToday
                    ? const Icon(Icons.remove, color: Colors.white, size: 16)
                    : const Icon(Icons.remove,
                        color: Colors.transparent, size: 16)),
          ),
        ),
      ],
    );
  }
}

class _MosqueFullPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path();
    final w = size.width;
    final h = size.height;
    path.moveTo(0, h);
    path.lineTo(0, h * 0.75);
    path.lineTo(w * 0.06, h * 0.75);
    path.lineTo(w * 0.06, h * 0.45);
    path.quadraticBezierTo(w * 0.085, h * 0.25, w * 0.11, h * 0.45);
    path.lineTo(w * 0.11, h * 0.75);
    path.lineTo(w * 0.3, h * 0.75);
    path.lineTo(w * 0.3, h * 0.6);
    path.quadraticBezierTo(w * 0.36, h * 0.45, w * 0.42, h * 0.6);
    path.lineTo(w * 0.42, h * 0.75);
    path.lineTo(w * 0.44, h * 0.75);
    path.lineTo(w * 0.44, h * 0.6);
    path.quadraticBezierTo(w * 0.5, h * 0.3, w * 0.56, h * 0.6);
    path.lineTo(w * 0.56, h * 0.75);
    path.lineTo(w * 0.58, h * 0.75);
    path.lineTo(w * 0.58, h * 0.6);
    path.quadraticBezierTo(w * 0.64, h * 0.45, w * 0.70, h * 0.6);
    path.lineTo(w * 0.70, h * 0.75);
    path.lineTo(w * 0.89, h * 0.75);
    path.lineTo(w * 0.89, h * 0.45);
    path.quadraticBezierTo(w * 0.915, h * 0.25, w * 0.94, h * 0.45);
    path.lineTo(w * 0.94, h * 0.75);
    path.lineTo(w, h * 0.75);
    path.lineTo(w, h);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
