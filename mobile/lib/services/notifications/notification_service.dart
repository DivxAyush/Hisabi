import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../data/local/database.dart';
import '../../domain/models.dart';

class NotificationScheduleSummary {
  const NotificationScheduleSummary({
    required this.scheduledDays,
    required this.cancelledCount,
    required this.permissionGranted,
  });

  final int scheduledDays;
  final int cancelledCount;
  final bool permissionGranted;
}

class HisabiNotificationService {
  HisabiNotificationService(this.db, {FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final HisabiDatabase db;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _channelId = 'hisabi_owner_reminders';
  static const String _channelName = 'Hisabi Daily Reminders';

  Future<void> init({void Function(String? payload)? onTap}) async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (resp) => onTap?.call(resp.payload),
    );
    _initialized = true;
  }

  Future<bool> requestPermissionIfNeeded() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: false, sound: true) ?? false;
    }
    return true;
  }

  static int stableNotificationId(String shopId, String localDay) {
    return ('$shopId:$localDay').hashCode & 0x7FFFFFFF;
  }

  /// Recomputes rolling 7-day owner-only notification schedule from last committed snapshot.
  /// Never includes customer names/phones in lock-screen text when privateNotification is true.
  Future<NotificationScheduleSummary> syncSchedule({
    required String shopId,
    required ShopReminderSettingsModel settings,
    required LiveSnapshotModel snapshot,
    required ShopClock clock,
    bool skipOsCallsInTest = false,
  }) async {
    tz_data.initializeTimeZones();
    final existing = await (db.select(db.notificationSchedules)
          ..where((t) => t.shopId.equals(shopId)))
        .get();

    var cancelled = 0;
    if (!settings.enabled || snapshot.eligibleCustomers.isEmpty) {
      for (final row in existing) {
        if (!skipOsCallsInTest) {
          await _plugin.cancel(id: row.osNotificationId);
        }
        cancelled += 1;
      }
      await (db.delete(db.notificationSchedules)..where((t) => t.shopId.equals(shopId))).go();
      return NotificationScheduleSummary(
        scheduledDays: 0,
        cancelledCount: cancelled,
        permissionGranted: true,
      );
    }

    final today = clock.todayShopDay();
    final nowUtc = clock.nowUtc();
    final kolkataLoc = tz.getLocation(kShopTimezone);
    final hour = settings.timeMinutes ~/ 60;
    final minute = settings.timeMinutes % 60;

    final body = settings.privateNotification
        ? 'Hisabi · Aaj ka baaki check karein'
        : '${snapshot.eligibleCustomers.length} customers se ${formatPaiseInr(snapshot.eligibleCustomerBalancesPaise)} baaki hai';

    var scheduled = 0;
    for (var offset = 0; offset < 7; offset++) {
      final day = addCalendarDays(today, offset);
      final dt = parseBusinessDayUtcMidnight(day);
      final scheduledIst = tz.TZDateTime(kolkataLoc, dt.year, dt.month, dt.day, hour, minute);
      if (scheduledIst.toUtc().isBefore(nowUtc)) {
        continue; // Missed today's window -> show in-app list, never burst old alerts
      }
      final id = stableNotificationId(shopId, day);
      if (!skipOsCallsInTest) {
        await _plugin.zonedSchedule(
          id: id,
          title: 'Hisabi',
          body: body,
          scheduledDate: scheduledIst,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              visibility: NotificationVisibility.private,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'recovery:$shopId',
        );
      }

      await db.into(db.notificationSchedules).insertOnConflictUpdate(
            NotificationSchedulesCompanion.insert(
              shopId: shopId,
              localDay: day,
              osNotificationId: id,
              scheduledForUtc: scheduledIst.toUtc(),
              scheduleVersion: Value(settings.version),
            ),
          );
      scheduled += 1;
    }

    return NotificationScheduleSummary(
      scheduledDays: scheduled,
      cancelledCount: cancelled,
      permissionGranted: true,
    );
  }
}
