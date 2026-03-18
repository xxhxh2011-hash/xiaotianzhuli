import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

/// 通知服务：本地通知 + 定时提醒（基于 flutter_local_notifications zonedSchedule）
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  NotificationService._();
  factory NotificationService() => _instance;

  final _plugin = FlutterLocalNotificationsPlugin();

  /// 初始化，在 main() 中调用
  Future<void> init() async {
    tz.initializeTimeZones();
    // 设置为中国时区，避免 tz.local 默认 UTC 导致提醒差8小时
    tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
  }

  /// 调度一条定时提醒
  Future<void> schedule({
    required int id,
    required String title,
    required DateTime scheduledAt,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'xiaotian_reminder',
      '小田助理提醒',
      channelDescription: '灵感任务定时提醒',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _plugin.zonedSchedule(
      id,
      title,
      '你有一条任务需要处理',
      tz.TZDateTime.from(scheduledAt, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// 取消一条提醒
  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }
}
