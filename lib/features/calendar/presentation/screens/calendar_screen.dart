import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../shared/services/storage_service.dart';
import '../../../prayer/presentation/controllers/prayer_controller.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  bool _showIslamicFirst = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayer = Get.find<PrayerController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildHeader(isDark),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildCalendarCard(isDark),
                  const SizedBox(height: 16),
                  _buildTabBar(isDark),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPrayerTimesTab(prayer),
                        _buildHolidaysTab(isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDateConverter(isDark),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return SliverAppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Colors.white, size: 20),
        onPressed: () => Get.back(),
      ),
      title: Column(
        children: [
          Text('Calendrier'.tr,
              style: AppTextStyles.heading3(color: AppColors.white)),
          Text('التقويم الإسلامي',
              style: AppTextStyles.arabicSmall(color: AppColors.goldLight)),
        ],
      ),
      centerTitle: true,
      backgroundColor: AppColors.primary,
      actions: [
        IconButton(
          icon: const Icon(Icons.swap_vert_rounded, color: Colors.white),
          onPressed: () =>
              setState(() => _showIslamicFirst = !_showIslamicFirst),
          tooltip: 'Inverser l\'affichage'.tr,
        ),
      ],
    );
  }

  Widget _buildCalendarCard(bool isDark) {
    final now = DateTime.now();
    final daysInMonth =
        DateUtils.getDaysInMonth(_selectedDate.year, _selectedDate.month);
    final firstDayOfMonth =
        DateTime(_selectedDate.year, _selectedDate.month, 1);
    final firstWeekday = firstDayOfMonth.weekday % 7;
    final hijriMonth = HijriDate.fromGregorian(
        DateTime(_selectedDate.year, _selectedDate.month));
    // Un mois grégorien chevauche presque toujours deux mois hégiriens.
    final hijriEnd = HijriDate.fromGregorian(
        DateTime(_selectedDate.year, _selectedDate.month, daysInMonth));
    final hijriLabel = hijriMonth.hMonth == hijriEnd.hMonth
        ? '${HijriUtils.getMonthNameAr(hijriMonth.hMonth)} ${hijriMonth.hYear}'
        : hijriMonth.hYear == hijriEnd.hYear
            ? '${HijriUtils.getMonthNameAr(hijriMonth.hMonth)} – '
                '${HijriUtils.getMonthNameAr(hijriEnd.hMonth)} ${hijriEnd.hYear}'
            : '${HijriUtils.getMonthNameAr(hijriMonth.hMonth)} ${hijriMonth.hYear} – '
                '${HijriUtils.getMonthNameAr(hijriEnd.hMonth)} ${hijriEnd.hYear}';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() {
                    _selectedDate =
                        DateTime(_selectedDate.year, _selectedDate.month - 1);
                  }),
                ),
                Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          DateFormat('MMMM yyyy', AppLang.code)
                              .format(_selectedDate),
                          style: AppTextStyles.heading3(),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down_rounded,
                            color: AppColors.primary),
                      ],
                    ),
                    Text(
                      hijriLabel,
                      style: AppTextStyles.bodySmall(color: AppColors.primary),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => setState(() {
                        _selectedDate = DateTime(
                            _selectedDate.year, _selectedDate.month + 1);
                      }),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Text(
                        'Islamique'.tr,
                        style: AppTextStyles.caption(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Day headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Semaine commençant le dimanche (2026-12-20 est un dimanche).
                for (var i = 0; i < 7; i++)
                  DateFormat.E(AppLang.code).format(DateTime(2026, 12, 20 + i))
              ]
                  .map((d) => SizedBox(
                        width: 36,
                        child: Text(d,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption()),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),
          // Days grid
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: firstWeekday + daysInMonth,
              itemBuilder: (_, i) {
                if (i < firstWeekday) return const SizedBox.shrink();
                final day = i - firstWeekday + 1;
                final date =
                    DateTime(_selectedDate.year, _selectedDate.month, day);
                final hijri = HijriDate.fromGregorian(date);
                final isToday = date.day == now.day &&
                    date.month == now.month &&
                    date.year == now.year;
                final isSelected = date.day == _selectedDate.day &&
                    date.month == _selectedDate.month;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.primary
                          : (isToday
                              ? AppColors.primary.withOpacity(0.12)
                              : null),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isToday || isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? AppColors.primary : null),
                          ),
                        ),
                        Text(
                          '${hijri.hDay}',
                          style: TextStyle(
                            fontSize: 9,
                            color: isSelected
                                ? Colors.white.withOpacity(0.7)
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondaryLight,
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: 'Horaires des prières'.tr),
          Tab(text: 'Fêtes islamiques'.tr),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesTab(PrayerController prayer) {
    return Obx(() {
      if (prayer.prayers.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView.builder(
        itemCount: prayer.prayers.length,
        itemBuilder: (_, i) {
          final p = prayer.prayers[i];
          return ListTile(
            leading: Icon(p.icon, color: p.color, size: 22),
            title: Text(p.name.tr, style: AppTextStyles.bodyLarge()),
            trailing: Text(p.time,
                style: AppTextStyles.bodyMedium(color: p.color)
                    .copyWith(fontWeight: FontWeight.w600)),
          );
        },
      );
    });
  }

  Widget _buildHolidaysTab(bool isDark) {
    final storage = Get.find<StorageService>();
    final events =
        HijriUtils.upcomingEvents(includeDebated: storage.showDebatedEvents);
    return ListView.builder(
      itemCount: events.length + 1,
      itemBuilder: (_, i) {
        if (i == events.length) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Dates estimées par le calcul. Le début des mois dépend de l\'observation du croissant : suivez les annonces de votre pays. Le décalage hégirien est réglable dans les Réglages.'
                  .tr,
              style: AppTextStyles.caption(),
            ),
          );
        }
        final e = events[i].event;
        final greg = events[i].gregorian;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.15)),
          ),
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                  child: Text(e.emoji, style: const TextStyle(fontSize: 22))),
            ),
            title: Text(e.name, style: AppTextStyles.bodyLarge()),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!AppLang.isArabic)
                  Text(e.nameAr,
                      style:
                          AppTextStyles.arabicSmall(color: AppColors.primary),
                      textDirection: TextDirection.rtl),
                Text(
                  '${DateFormat('EEEE d MMMM yyyy', AppLang.code).format(greg)} · '
                  '${e.hDay} ${HijriUtils.getMonthName(e.hMonth)}',
                  style: AppTextStyles.caption(),
                ),
                const SizedBox(height: 2),
                Text(e.descriptionTr,
                    style: AppTextStyles.caption(
                        color: AppColors.textSecondaryLight)),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildDateConverter(bool isDark) {
    final hijri = HijriDate.fromGregorian(_selectedDate);
    final gregorianStr =
        DateFormat('d MMMM yyyy', AppLang.code).format(_selectedDate);
    final islamicStr =
        '${hijri.hDay} ${HijriUtils.getMonthNameAr(hijri.hMonth)} ${hijri.hYear}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Date'.tr, style: AppTextStyles.heading3()),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.dividerLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Calendrier grégorien'.tr,
                          style: AppTextStyles.caption()),
                      const SizedBox(height: 4),
                      Text(gregorianStr, style: AppTextStyles.bodyLarge()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.dividerLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Calendrier islamique'.tr,
                          style: AppTextStyles.caption()),
                      const SizedBox(height: 4),
                      Text(islamicStr,
                          style: AppTextStyles.arabicSmall(
                              color: AppColors.primary),
                          textDirection: TextDirection.rtl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 400.ms);
  }
}
