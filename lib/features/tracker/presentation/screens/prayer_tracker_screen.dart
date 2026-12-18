import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../prayer/presentation/controllers/prayer_controller.dart';
import '../controllers/prayer_tracker_controller.dart';

/// Suivi des prières : aujourd'hui, série en cours et 14 derniers jours.
class PrayerTrackerScreen extends StatelessWidget {
  const PrayerTrackerScreen({super.key});

  static const int historyDays = 14;

  @override
  Widget build(BuildContext context) {
    final tracker = Get.put(PrayerTrackerController(), permanent: true);
    final prayer = Get.find<PrayerController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : AppColors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text('Suivi des prières'.tr),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: Obx(() {
        tracker.revision.value;
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final done = tracker.prayedOn(today);
        final streak = tracker.streak();
        final week = tracker.totalOver(7);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _Stat(
                    value: '${done.length}/5',
                    label: "Aujourd'hui".tr,
                    color: cardColor),
                const SizedBox(width: 10),
                _Stat(
                    value: '$streak',
                    label:
                        streak > 1 ? 'Jours de suite'.tr : 'Jour de suite'.tr,
                    color: cardColor),
                const SizedBox(width: 10),
                _Stat(
                    value: '$week/35',
                    label: '7 derniers jours'.tr,
                    color: cardColor),
              ],
            ),
            const SizedBox(height: 20),
            Text("Aujourd'hui".tr, style: AppTextStyles.heading3()),
            const SizedBox(height: 8),
            for (final p in PrayerTrackerController.obligatory)
              _TodayTile(
                prayer: p,
                done: done.contains(p),
                time: prayer.today?.timeOf(p),
                onTap: () => tracker.toggle(today, p),
                color: cardColor,
              ),
            const SizedBox(height: 20),
            Text('@n derniers jours'.trParams({'n': '$historyDays'}),
                style: AppTextStyles.heading3()),
            const SizedBox(height: 4),
            Text('Touchez un rond pour corriger un oubli.'.tr,
                style: AppTextStyles.bodySmall(
                    color: AppColors.textSecondaryLight)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: SizedBox()),
                      for (final p in PrayerTrackerController.obligatory)
                        SizedBox(
                          width: 44,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(p.label,
                                maxLines: 1, style: AppTextStyles.caption()),
                          ),
                        ),
                    ],
                  ),
                  for (var i = 1; i <= historyDays; i++)
                    _HistoryRow(
                      day: DateTime(today.year, today.month, today.day - i),
                      tracker: tracker,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ce suivi reste uniquement sur votre téléphone.'.tr,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(color: AppColors.textSecondaryLight),
            ),
          ],
        );
      }),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value,
                style: AppTextStyles.heading2(color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    AppTextStyles.caption(color: AppColors.textSecondaryLight)),
          ],
        ),
      ),
    );
  }
}

class _TodayTile extends StatelessWidget {
  final DailyPrayer prayer;
  final bool done;
  final DateTime? time;
  final VoidCallback onTap;
  final Color color;

  const _TodayTile({
    required this.prayer,
    required this.done,
    required this.time,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = time != null && time!.isAfter(DateTime.now());
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: CheckboxListTile(
        value: done,
        // Une prière dont l'heure n'est pas encore venue ne peut être cochée.
        onChanged: upcoming && !done ? null : (_) => onTap(),
        activeColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(prayer.label, style: AppTextStyles.bodyLarge()),
        subtitle: Text(
          time == null
              ? prayer.nameAr
              : upcoming
                  ? 'À @time · pas encore l\'heure'
                      .trParams({'time': DateFormat.Hm().format(time!)})
                  : 'À @time'.trParams({'time': DateFormat.Hm().format(time!)}),
          style: AppTextStyles.bodySmall(color: AppColors.textSecondaryLight),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final DateTime day;
  final PrayerTrackerController tracker;

  const _HistoryRow({required this.day, required this.tracker});

  @override
  Widget build(BuildContext context) {
    final done = tracker.prayedOn(day);
    return Row(
      children: [
        Expanded(
          child: Text(
            DateFormat('EEE d MMM', AppLang.code).format(day),
            style: AppTextStyles.bodySmall(),
          ),
        ),
        for (final p in PrayerTrackerController.obligatory)
          SizedBox(
            width: 44,
            height: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: '@prayer — @state'.trParams({
                'prayer': p.label,
                'state': done.contains(p) ? 'accomplie'.tr : 'non cochée'.tr,
              }),
              onPressed: () => tracker.toggle(day, p),
              icon: Icon(
                done.contains(p)
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: done.contains(p)
                    ? AppColors.primary
                    : AppColors.textSecondaryLight.withValues(alpha: 0.5),
                size: 22,
              ),
            ),
          ),
      ],
    );
  }
}
