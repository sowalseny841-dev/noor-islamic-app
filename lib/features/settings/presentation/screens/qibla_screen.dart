import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:get/get.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/prayer_time_utils.dart';
import '../../../../shared/services/storage_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late final double _qiblaAngle;
  late final bool _defaultLocation;
  late final String _city;
  bool _wasAligned = false;

  /// Certains appareils exposent une boussole qui n'émet jamais d'événement :
  /// passé ce délai sans mesure, on affiche l'angle sans boussole.
  static const Duration _sensorTimeout = Duration(seconds: 4);
  Timer? _sensorTimer;
  bool _sensorSilent = false;
  bool _gotHeading = false;

  /// Tolérance (en degrés) pour considérer le téléphone aligné sur la Qibla.
  static const double _tolerance = 5;

  @override
  void initState() {
    super.initState();
    final storage = Get.find<StorageService>();
    _qiblaAngle =
        PrayerTimeUtils.qiblaDirection(storage.latitude, storage.longitude);
    _defaultLocation = !storage.hasSavedLocation;
    _city = storage.cityName;
    _sensorTimer = Timer(_sensorTimeout, () {
      if (!_gotHeading && mounted) setState(() => _sensorSilent = true);
    });
  }

  @override
  void dispose() {
    _sensorTimer?.cancel();
    super.dispose();
  }

  /// Écart signé entre le cap du téléphone et la Qibla, dans [-180, 180].
  double _delta(double heading) {
    var d = (_qiblaAngle - heading) % 360;
    if (d > 180) d -= 360;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final white70 = AppColors.white.withValues(alpha: 0.8);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Get.back(),
                    ),
                    const Spacer(),
                    Column(
                      children: [
                        Text('Qibla'.tr,
                            style:
                                AppTextStyles.heading3(color: AppColors.white)),
                        if (!AppLang.isArabic)
                          Text('القبلة',
                              style: AppTextStyles.arabicSmall(
                                  color: AppColors.goldLight)),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              if (_defaultLocation)
                _InfoBanner(
                  icon: Icons.location_off_outlined,
                  text:
                      'Position non définie : direction calculée depuis @city. Définissez votre position dans les Réglages.'
                          .trParams({'city': _city}),
                ),
              const Spacer(),
              StreamBuilder<CompassEvent>(
                stream: FlutterCompass.events,
                builder: (ctx, snap) {
                  final heading = snap.data?.heading;
                  if (heading != null) _gotHeading = true;
                  if (FlutterCompass.events == null ||
                      (_sensorSilent && heading == null) ||
                      (snap.connectionState == ConnectionState.active &&
                          heading == null)) {
                    return _NoSensor(qiblaAngle: _qiblaAngle);
                  }
                  if (heading == null) {
                    return const CircularProgressIndicator(
                        color: AppColors.gold);
                  }
                  final delta = _delta(heading);
                  final aligned = delta.abs() <= _tolerance;
                  if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
                  _wasAligned = aligned;

                  return Column(
                    children: [
                      // Repère fixe : l'axe du téléphone.
                      Icon(Icons.arrow_drop_down_rounded,
                          size: 40,
                          color: aligned ? AppColors.gold : AppColors.white),
                      Transform.rotate(
                        // Le cadran tourne pour que « N » pointe vers le nord réel.
                        angle: -heading * math.pi / 180,
                        child: _CompassWidget(qiblaAngle: _qiblaAngle),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        aligned
                            ? 'Vous êtes face à la Qibla'.tr
                            : delta > 0
                                ? 'Tournez à droite de @deg°'
                                    .trParams({'deg': '${delta.abs().round()}'})
                                : 'Tournez à gauche de @deg°'.trParams(
                                    {'deg': '${delta.abs().round()}'}),
                        style: AppTextStyles.heading3(
                            color: aligned ? AppColors.gold : AppColors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Qibla : @deg° depuis le nord'
                            .trParams({'deg': _qiblaAngle.toStringAsFixed(1)}),
                        style: AppTextStyles.bodyMedium(color: white70),
                      ),
                    ],
                  );
                },
              ),
              const Spacer(),
              _InfoBanner(
                icon: Icons.info_outline_rounded,
                text:
                    'Tenez le téléphone à plat, loin des objets métalliques. Si la boussole semble fausse, calibrez-la en dessinant un « 8 » dans l\'air avec le téléphone.'
                        .tr,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoBanner({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: AppTextStyles.bodySmall(
                      color: AppColors.white.withValues(alpha: 0.85))),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoSensor extends StatelessWidget {
  final double qiblaAngle;

  const _NoSensor({required this.qiblaAngle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.explore_off_outlined,
              color: AppColors.gold, size: 56),
          const SizedBox(height: 16),
          Text('Boussole indisponible sur cet appareil'.tr,
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3(color: AppColors.white)),
          const SizedBox(height: 8),
          Text(
            'La Qibla se trouve à @deg° depuis le nord (dans le sens des aiguilles d\'une montre).'
                .trParams({'deg': qiblaAngle.toStringAsFixed(1)}),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(
                color: AppColors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}

class _CompassWidget extends StatelessWidget {
  final double qiblaAngle;

  const _CompassWidget({required this.qiblaAngle});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 270,
      child: CustomPaint(painter: _CompassPainter(qiblaAngle: qiblaAngle)),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final double qiblaAngle;

  _CompassPainter({required this.qiblaAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer circle
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 2, circlePaint);

    // Inner dashes
    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 36; i++) {
      final angle = i * math.pi / 18;
      final isMajor = i % 9 == 0;
      final inner = radius - (isMajor ? 20 : 10);
      final outer = radius - 4;
      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle),
            center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle),
            center.dy + outer * math.sin(angle)),
        dashPaint,
      );
    }

    // Flèche du nord
    final arrowPaint = Paint()
      ..color = const Color(0xFFE57373)
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(center.dx, center.dy - radius + 30);
    path.lineTo(center.dx - 8, center.dy - radius + 55);
    path.lineTo(center.dx, center.dy - radius + 45);
    path.lineTo(center.dx + 8, center.dy - radius + 55);
    path.close();
    canvas.drawPath(path, arrowPaint);

    // Direction labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final dirs = ['N', 'E', 'S', 'O'];
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 - math.pi / 2;
      final pos = Offset(
        center.dx + (radius - 35) * math.cos(angle) - 8,
        center.dy + (radius - 35) * math.sin(angle) - 10,
      );
      textPainter.text = TextSpan(
        text: dirs[i],
        style: TextStyle(
          color: i == 0
              ? const Color(0xFFE57373)
              : Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, pos);
    }

    // Aiguille de la Qibla (angle mesuré depuis le nord, sens horaire).
    final q = qiblaAngle * math.pi / 180 - math.pi / 2;
    final needle = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final tip = Offset(center.dx + (radius - 48) * math.cos(q),
        center.dy + (radius - 48) * math.sin(q));
    canvas.drawLine(center, tip, needle);
    canvas.drawCircle(center, 6, Paint()..color = AppColors.gold);
    final kaaba = TextPainter(
      text: const TextSpan(text: '🕋', style: TextStyle(fontSize: 26)),
      textDirection: TextDirection.ltr,
    )..layout();
    kaaba.paint(
        canvas,
        Offset(center.dx + (radius - 30) * math.cos(q) - kaaba.width / 2,
            center.dy + (radius - 30) * math.sin(q) - kaaba.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.qiblaAngle != qiblaAngle;
}
