import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Windows configuration
    // Note: Windows support is limited in basic implementation but package includes windows.

    // iOS configuration
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          // windows: const WindowsInitializationSettings(),
        );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Handle notification tap
      },
    );
  }

  int _generateNotificationId(String id) {
    // Ensure ID fits in 32-bit integer and leaves room for * 100 suffix
    // Max 32-bit is 2,147,483,647.
    // We strictly limit base ID to 1,000,000 to be super safe.
    return (id.hashCode & 0x7FFFFFFF) % 1000000;
  }

  Future<void> scheduleEventReminders({
    required String eventId,
    required String title,
    required DateTime date,
    List<int> reminderDays = const [7, 3, 1],
    bool isGiftPurchased = false,
  }) async {
    final int safeId = _generateNotificationId(eventId);
    for (final days in reminderDays) {
      final reminderDate = date.subtract(Duration(days: days));
      if (reminderDate.isAfter(DateTime.now())) {
        String body = 'Only $days days left until $title!';
        if (days <= 3 && !isGiftPurchased) {
          body = 'URGENT: Gift needed for $title! Only $days days left.';
        } else {
          body = '$body Have you bought a gift?';
        }

        await _scheduleNotification(
          safeId * 100 + days,
          days <= 3 && !isGiftPurchased
              ? 'Urgent Event Reminder'
              : 'Upcoming Event: $title',
          body,
          reminderDate,
        );
      }
    }

    // Schedule on the day
    if (date.isAfter(DateTime.now())) {
      await _scheduleNotification(
        safeId * 100 + 0,
        'Today is $title!',
        'Wish them the best! View your plans in the app.',
        date.add(const Duration(hours: 9)),
      );
    }
  }

  Future<void> _scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledDate,
  ) async {
    // Double check valid 32-bit integer range just in case
    if (id > 2147483647 || id < -2147483648) {
      print("Skipping notification with invalid ID: $id");
      return;
    }

    try {
      // Use inexact mode — prevents ANRs caused by burst-scheduling many exact
      // alarms at once (e.g. during CSV import). Day-ahead reminders don't need
      // millisecond precision; the OS can deliver them within a window.
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'event_reminders',
            'Event Reminders',
            channelDescription: 'Reminders for upcoming events',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexact,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } catch (e) {
      print("Warning: Failed to schedule alarm: $e");
    }
  }

  Future<void> cancelEventReminders(String eventId) async {
    final int safeId = _generateNotificationId(eventId);
    // FIX: Cancel all 4 notification slots in parallel — each cancel() is a
    // platform channel invoke, so sequential awaits multiplied the latency.
    await Future.wait([
      flutterLocalNotificationsPlugin.cancel(safeId * 100 + 7),
      flutterLocalNotificationsPlugin.cancel(safeId * 100 + 3),
      flutterLocalNotificationsPlugin.cancel(safeId * 100 + 1),
      flutterLocalNotificationsPlugin.cancel(safeId * 100 + 0),
    ]);
  }

  Future<void> scheduleBirthdayNotification({
    required int id,
    required String contactName,
    required DateTime birthday,
  }) async {
    // Schedule for 9 AM on the birthday
    // Using simple approach: if birthday is passed this year, schedule for next year

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      birthday.month,
      birthday.day,
      9,
      0,
    ); // 9 AM

    if (scheduledDate.isBefore(now)) {
      scheduledDate = DateTime(
        now.year + 1,
        birthday.month,
        birthday.day,
        9,
        0,
      );
    }

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        'Birthday Reminder! 🎂',
        "It's $contactName's birthday today! Don't forget to send a gift.",
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'birthday_channel',
            'Birthdays',
            channelDescription: 'Reminders for contact birthdays',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexact,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } catch (e) {
      print("Warning: Failed to schedule birthday exact alarm: $e");
    }
  }
}
