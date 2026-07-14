import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'app_navigation.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidInit),
      onDidReceiveNotificationResponse: (_) {
        selectedTabNotifier.value = ajustesTabIndex;
      },
    );
    _initialized = true;

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      selectedTabNotifier.value = ajustesTabIndex;
    }
  }

  Future<bool?> requestPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return androidPlugin?.requestNotificationsPermission();
  }

  Future<void> showReview(String message) async {
    await init();
    const androidDetails = AndroidNotificationDetails(
      'ruso_review_channel',
      'Repaso de ruso',
      channelDescription: 'Recordatorios periódicos de vocabulario y alfabeto ruso',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Repaso de ruso',
      message,
      const NotificationDetails(android: androidDetails),
    );
  }
}
