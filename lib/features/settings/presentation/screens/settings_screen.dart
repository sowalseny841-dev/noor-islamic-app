import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../../shared/services/location_service.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../shared/services/storage_service.dart';
import '../../../prayer/presentation/controllers/prayer_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storage = Get.find<StorageService>();
  final PrayerController _prayer = Get.find<PrayerController>();

  static const _storeUrl =
      'https://play.google.com/store/apps/details?id=com.noor.app';

  Future<void> _applyPrayerChange(Future<void> Function() change) async {
    await change();
    await _prayer.recompute();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final adjustments = DailyPrayer.values
        .where((p) => _storage.prayerAdjustment(p) != 0)
        .map((p) {
      final m = _storage.prayerAdjustment(p);
      return '${p.nameFr} ${m > 0 ? '+' : ''}$m';
    }).join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text('Réglages',
            style: AppTextStyles.heading3(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionHeader(title: 'Prière'),
          Obx(() => _SettingsTile(
                icon: Icons.location_on_outlined,
                title: 'Localisation',
                subtitle: _prayer.usingDefaultLocation.value
                    ? '${_prayer.cityName.value} — position par défaut, à définir'
                    : _prayer.cityName.value,
                onTap: _showLocationPicker,
              )),
          _SettingsTile(
            icon: Icons.calculate_outlined,
            title: 'Méthode de calcul',
            subtitle:
                PrayerTimeUtils.methodById(_storage.calculationMethod).label,
            onTap: _showMethodPicker,
          ),
          _SettingsTile(
            icon: Icons.wb_sunny_outlined,
            title: 'Calcul de Asr',
            subtitle: _storage.madhab == 'hanafi'
                ? 'Hanafite (ombre ×2)'
                : 'Majorité : chaféite, malikite, hanbalite (ombre ×1)',
            onTap: _showMadhabPicker,
          ),
          _SettingsTile(
            icon: Icons.tune_rounded,
            title: 'Ajustements manuels',
            subtitle: adjustments.isEmpty
                ? 'Aligner les horaires sur votre mosquée'
                : '$adjustments min',
            onTap: _showAdjustments,
          ),
          _SettingsTile(
            icon: Icons.public_rounded,
            title: 'Hautes latitudes',
            subtitle: _highLatLabel(_storage.highLatitudeRule),
            onTap: _showHighLatitudePicker,
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications d\'adhan',
            subtitle: 'Programmées pour les 7 prochains jours',
            trailing: Switch(
              value: _storage.notificationsEnabled,
              onChanged: (val) => _applyPrayerChange(
                  () => _storage.setNotificationsEnabled(val)),
              activeColor: AppColors.primary,
            ),
            onTap: () => _applyPrayerChange(() => _storage
                .setNotificationsEnabled(!_storage.notificationsEnabled)),
          ),
          if (_storage.notificationsEnabled)
            FutureBuilder<bool>(
              future: Get.find<NotificationService>().hasPreciseAlarms(),
              builder: (ctx, snap) {
                if (snap.data != false) return const SizedBox.shrink();
                return _SettingsTile(
                  icon: Icons.alarm_off_rounded,
                  title: 'Autoriser les alarmes exactes',
                  subtitle:
                      'Sinon, Android peut retarder l\'adhan de plusieurs minutes',
                  onTap: () async {
                    await Get.find<NotificationService>()
                        .requestPreciseAlarms();
                    await _prayer.recompute();
                    if (mounted) setState(() {});
                  },
                );
              },
            ),
          _SettingsTile(
            icon: Icons.schedule_rounded,
            title: 'Format 24 heures',
            trailing: Switch(
              value: _storage.use24hFormat,
              onChanged: (val) =>
                  _applyPrayerChange(() => _storage.setUse24hFormat(val)),
              activeColor: AppColors.primary,
            ),
            onTap: () => _applyPrayerChange(
                () => _storage.setUse24hFormat(!_storage.use24hFormat)),
          ),
          const _SectionHeader(title: 'Calendrier'),
          _SettingsTile(
            icon: Icons.nightlight_outlined,
            title: 'Décalage hégirien',
            subtitle:
                '${_offsetLabel(_storage.hijriOffset)} · aujourd\'hui : ${HijriUtils.getTodayHijri()}',
            onTap: _showHijriOffsetPicker,
          ),
          _SettingsTile(
            icon: Icons.event_note_outlined,
            title: 'Commémorations discutées',
            subtitle: 'Mawlid, 27 Rajab, mi-Sha\'ban',
            trailing: Switch(
              value: _storage.showDebatedEvents,
              onChanged: (val) async {
                await _storage.setShowDebatedEvents(val);
                setState(() {});
              },
              activeColor: AppColors.primary,
            ),
            onTap: () async {
              await _storage.setShowDebatedEvents(!_storage.showDebatedEvents);
              setState(() {});
            },
          ),
          const _SectionHeader(title: 'Apparence'),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Thème',
            subtitle: _themeLabel(_storage.themeMode),
            onTap: _showThemePicker,
          ),
          const _SectionHeader(title: 'À propos'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'Version',
            subtitle: '${AppConstants.appVersion} · licences et crédits',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Noor',
              applicationVersion: AppConstants.appVersion,
            ),
          ),
          _SettingsTile(
            icon: Icons.star_outline_rounded,
            title: 'Évaluer l\'application',
            onTap: () => launchUrl(Uri.parse(_storeUrl),
                mode: LaunchMode.externalApplication),
          ),
          _SettingsTile(
            icon: Icons.share_outlined,
            title: 'Partager l\'application',
            onTap: () => Share.share(
                'Noor — horaires de prière, Coran, azkar et Qibla : $_storeUrl'),
          ),
        ],
      ),
    );
  }

  // ---------- Libellés ----------

  String _themeLabel(String mode) {
    switch (mode) {
      case 'light':
        return 'Clair';
      case 'dark':
        return 'Sombre';
      default:
        return 'Système';
    }
  }

  String _highLatLabel(String rule) {
    switch (rule) {
      case 'seventh':
        return 'Septième de la nuit';
      case 'angle':
        return 'Angle du crépuscule';
      default:
        return 'Milieu de la nuit (par défaut)';
    }
  }

  String _offsetLabel(int offset) {
    if (offset == 0) return 'Aucun';
    return '${offset > 0 ? '+' : ''}$offset jour${offset.abs() > 1 ? 's' : ''}';
  }

  // ---------- Sélecteurs ----------

  Future<T?> _sheet<T>(String title, List<Widget> children, {String? footer}) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                Text(title, style: AppTextStyles.heading3()),
                const SizedBox(height: 8),
                ...children,
                if (footer != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Text(footer, style: AppTextStyles.caption()),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _check(bool selected) => selected
      ? const Icon(Icons.check_rounded, color: AppColors.primary)
      : const SizedBox(width: 24);

  void _showMethodPicker() {
    final current = PrayerTimeUtils.methodById(_storage.calculationMethod).id;
    _sheet(
        'Méthode de calcul',
        [
          for (final m in PrayerTimeUtils.methods)
            ListTile(
              title: Text(m.label),
              subtitle: Text(m.description, style: AppTextStyles.caption()),
              trailing: _check(current == m.id),
              onTap: () {
                Navigator.pop(context);
                _applyPrayerChange(() => _storage.setCalculationMethod(m.id));
              },
            ),
        ],
        footer:
            'Choisissez la méthode utilisée par les mosquées de votre région.');
  }

  void _showMadhabPicker() {
    _sheet(
        'Calcul de Asr',
        [
          for (final e in const {
            'shafi': 'Majorité (chaféite, malikite, hanbalite)',
            'hanafi': 'Hanafite',
          }.entries)
            ListTile(
              title: Text(e.value),
              trailing: _check(_storage.madhab == e.key),
              onTap: () {
                Navigator.pop(context);
                _applyPrayerChange(() => _storage.setMadhab(e.key));
              },
            ),
        ],
        footer:
            'L\'avis hanafite place Asr plus tard (ombre égale à deux fois la hauteur de l\'objet).');
  }

  void _showHighLatitudePicker() {
    _sheet(
        'Hautes latitudes',
        [
          for (final rule in const ['middle', 'seventh', 'angle'])
            ListTile(
              title: Text(_highLatLabel(rule)),
              trailing: _check(_storage.highLatitudeRule == rule),
              onTap: () {
                Navigator.pop(context);
                _applyPrayerChange(() => _storage.setHighLatitudeRule(rule));
              },
            ),
        ],
        footer:
            'Utile au-delà d\'environ 48° de latitude (nord de la France, Belgique, Canada…), quand le crépuscule ne disparaît pas en été.');
  }

  void _showHijriOffsetPicker() {
    _sheet(
        'Décalage hégirien',
        [
          for (final o in const [-2, -1, 0, 1, 2])
            ListTile(
              title: Text(_offsetLabel(o)),
              trailing: _check(_storage.hijriOffset == o),
              onTap: () async {
                Navigator.pop(context);
                await _storage.setHijriOffset(o);
                HijriDate.offset = o;
                setState(() {});
              },
            ),
        ],
        footer:
            'Le début des mois dépend de l\'observation du croissant, qui diffère selon les pays. Ajustez pour suivre l\'annonce de votre pays.');
  }

  void _showAdjustments() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text('Ajustements (minutes)', style: AppTextStyles.heading3()),
              const SizedBox(height: 8),
              for (final p in DailyPrayer.values)
                ListTile(
                  title: Text(p.nameFr),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () async {
                          await _storage.setPrayerAdjustment(
                              p,
                              (_storage.prayerAdjustment(p) - 1)
                                  .clamp(-30, 30));
                          setSheet(() {});
                        },
                      ),
                      SizedBox(
                        width: 36,
                        child: Text('${_storage.prayerAdjustment(p)}',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyLarge()),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          await _storage.setPrayerAdjustment(
                              p,
                              (_storage.prayerAdjustment(p) + 1)
                                  .clamp(-30, 30));
                          setSheet(() {});
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ).whenComplete(() => _applyPrayerChange(() async {}));
  }

  void _showLocationPicker() {
    _sheet('Localisation', [
      ListTile(
        leading:
            const Icon(Icons.my_location_rounded, color: AppColors.primary),
        title: const Text('Utiliser ma position GPS'),
        onTap: () async {
          Navigator.pop(context);
          await _prayer.refreshLocation();
          if (!mounted) return;
          if (_prayer.usingDefaultLocation.value) {
            Get.snackbar('Position indisponible',
                'Activez la localisation ou saisissez votre ville.');
          }
          setState(() {});
        },
      ),
      ListTile(
        leading: const Icon(Icons.edit_location_alt_outlined,
            color: AppColors.primary),
        title: const Text('Saisir une ville'),
        onTap: () {
          Navigator.pop(context);
          _askCity();
        },
      ),
    ]);
  }

  Future<void> _askCity() async {
    final controller = TextEditingController();
    final city = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Votre ville'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(hintText: 'Ex. : Conakry, Lyon, Dakar'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Valider')),
        ],
      ),
    );
    if (city == null || city.trim().isEmpty) return;
    final result = await Get.find<LocationService>().searchCity(city);
    if (result == null) {
      Get.snackbar(
          'Ville introuvable', 'Vérifiez l\'orthographe ou votre connexion.');
      return;
    }
    await _applyPrayerChange(() => _storage.saveLocation(
          lat: result['latitude'],
          lng: result['longitude'],
          city: result['city'],
        ));
  }

  void _showThemePicker() {
    _sheet('Choisir un thème', [
      for (final t in const ['system', 'light', 'dark'])
        ListTile(
          leading: Icon(
            t == 'light'
                ? Icons.wb_sunny_rounded
                : t == 'dark'
                    ? Icons.nights_stay_rounded
                    : Icons.settings_suggest_rounded,
            color: AppColors.primary,
          ),
          title: Text(_themeLabel(t)),
          trailing: _check(_storage.themeMode == t),
          onTap: () async {
            Navigator.pop(context);
            await _storage.setThemeMode(t);
            Get.changeThemeMode(t == 'light'
                ? ThemeMode.light
                : t == 'dark'
                    ? ThemeMode.dark
                    : ThemeMode.system);
            setState(() {});
          },
        ),
    ]);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(
          title.toUpperCase(),
          style: AppTextStyles.caption(color: AppColors.primary)
              .copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w600),
        ),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
      ),
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: AppTextStyles.bodyLarge()),
        subtitle: subtitle != null
            ? Text(subtitle!, style: AppTextStyles.bodySmall())
            : null,
        trailing: trailing ??
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondaryLight),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
