import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';

class NotificationService extends GetxService {
  static const String prayerChannelKey = 'prayer_channel';
  static const String azkarChannelKey = 'azkar_channel';

  Future<NotificationService> init() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: prayerChannelKey,
          channelName: 'Rappels de prière'.tr,
          channelDescription: 'Notifications pour les horaires de prière'.tr,
          defaultColor: AppColors.primary,
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: azkarChannelKey,
          channelName: 'Azkar quotidiens'.tr,
          channelDescription: 'Rappels pour les azkar du matin et du soir'.tr,
          defaultColor: AppColors.primary,
          importance: NotificationImportance.Default,
          channelShowBadge: true,
        ),
      ],
    );

    await AwesomeNotifications().isNotificationAllowed().then((allowed) async {
      if (!allowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });

    return this;
  }

  /// Vrai si les alarmes exactes sont autorisées (refusées par défaut sur
  /// Android 14+ : sans elles, l'adhan peut arriver avec du retard).
  Future<bool> hasPreciseAlarms() async {
    try {
      final allowed = await AwesomeNotifications().checkPermissionList(
        channelKey: prayerChannelKey,
        permissions: const [NotificationPermission.PreciseAlarms],
      );
      return allowed.contains(NotificationPermission.PreciseAlarms);
    } catch (_) {
      return true;
    }
  }

  /// Ouvre l'écran système permettant d'autoriser les alarmes exactes.
  Future<void> requestPreciseAlarms() async {
    try {
      await AwesomeNotifications().requestPermissionToSendNotifications(
        channelKey: prayerChannelKey,
        permissions: const [NotificationPermission.PreciseAlarms],
      );
    } catch (_) {}
  }

  Future<void> schedulePrayerNotification({
    required int id,
    required String prayerName,
    required String prayerTime,
    required DateTime scheduledTime,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: prayerChannelKey,
        title: '🕌 $prayerName',
        body: "C'est l'heure de la prière de @prayer (@time)"
            .trParams({'prayer': prayerName, 'time': prayerTime}),
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
        color: AppColors.primary,
        wakeUpScreen: true,
      ),
      // preciseAlarm + allowWhileIdle : sinon Android peut retarder
      // la notification de plusieurs minutes en mode économie d'énergie.
      schedule: NotificationCalendar.fromDate(
        date: scheduledTime,
        preciseAlarm: true,
        allowWhileIdle: true,
      ),
    );
  }

  Future<void> scheduleAzkarReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: azkarChannelKey,
        title: title,
        body: body,
        color: AppColors.primary,
      ),
      schedule: NotificationCalendar(
        hour: hour,
        minute: minute,
        second: 0,
        repeats: true,
      ),
    );
  }

  Future<void> cancelAllPrayerNotifications() async {
    await AwesomeNotifications().cancelSchedulesByChannelKey(prayerChannelKey);
  }

  Future<void> cancelAll() async {
    await AwesomeNotifications().cancelAll();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: azkarChannelKey,
        title: title,
        body: body,
        color: AppColors.primary,
      ),
    );
  }
}
