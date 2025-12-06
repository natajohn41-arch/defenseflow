import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationHelper {
  // Singleton instance
  static final NotificationHelper _instance = NotificationHelper._internal();
  factory NotificationHelper() => _instance;
  NotificationHelper._internal();

  // Notification plugin
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Configuration
  static bool _isInitialized = false;
  static final Map<String, NotificationChannel> _channels = {};

  // Initialize notifications
  static Future<void> initialize({
    String? defaultIcon,
    bool requestPermissions = true,
  }) async {
    if (_isInitialized) return;

    // Initialize timezones
    tz.initializeTimeZones();

    // Android configuration
    final androidSettings = AndroidInitializationSettings(
      defaultIcon ?? '@mipmap/ic_launcher',
    );

    // iOS configuration
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: true,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    // Combined settings
    final initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    // Initialize plugin
    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );

    // Create default channels
    await _createDefaultChannels();

    _isInitialized = true;
  }

  // Create notification channels
  static Future<void> _createDefaultChannels() async {
    // Defense channel
    await createChannel(
      id: 'defense_channel',
      name: 'Soutenances',
      description: 'Notifications pour les soutenances',
      importance: Importance.max,
      priority: Priority.high,
    );

    // Reminder channel
    await createChannel(
      id: 'reminder_channel',
      name: 'Rappels',
      description: 'Rappels et notifications importantes',
      importance: Importance.high,
      priority: Priority.defaultPriority,
    );

    // General channel
    await createChannel(
      id: 'general_channel',
      name: 'Général',
      description: 'Notifications générales',
      importance: Importance.defaultImportance,
      priority: Priority.low,
    );
  }

  // Create custom channel
  static Future<void> createChannel({
    required String id,
    required String name,
    String? description,
    Importance importance = Importance.defaultImportance,
    Priority priority = Priority.defaultPriority,
    bool enableVibration = true,
    bool enableSound = true,
    String? sound,
    bool playSound = true,
    bool enableLights = true,
    String? ledColor,
    bool enableBadge = true,
  }) async {
    final channel = NotificationChannel(
      id,
      name,
      description: description,
      importance: importance,
      priority: priority,
      enableVibration: enableVibration,
      enableSound: enableSound,
      playSound: playSound,
      sound: sound != null ? RawResourceAndroidNotificationSound(sound) : null,
      ledColor: ledColor != null ? _parseLedColor(ledColor) : null,
      showBadge: enableBadge,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    _channels[id] = channel;
  }

  // Schedule defense notification
  static Future<void> scheduleDefenseNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    Duration? advanceDuration,
    String? channelId,
    Map<String, dynamic>? payload,
    String? largeIcon,
    String? bigPicture,
    bool showWhen = true,
    bool autoCancel = true,
    List<NotificationAction>? actions,
  }) async {
    final scheduledTime = advanceDuration != null
        ? scheduledDate.subtract(advanceDuration)
        : scheduledDate;

    final tzScheduledTime = tz.TZDateTime.from(
      scheduledTime,
      tz.local,
    );

    // Android details
    final androidDetails = AndroidNotificationDetails(
      channelId ?? 'defense_channel',
      _channels[channelId ?? 'defense_channel']?.name ?? 'Soutenances',
      channelDescription: _channels[channelId ?? 'defense_channel']?.description,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: showWhen,
      autoCancel: autoCancel,
      largeIcon: largeIcon != null ? FilePathAndroidBitmap(largeIcon) : null,
      styleInformation: bigPicture != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(bigPicture),
              largeIcon: largeIcon != null
                  ? FilePathAndroidBitmap(largeIcon)
                  : null,
            )
          : null,
      actions: actions
          ?.whereType<AndroidNotificationAction>()
          .toList(growable: false),
    );

    // iOS details
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    // Notification details
    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    // Schedule notification
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tzScheduledTime,
      notificationDetails,
      payload: payload != null ? _encodePayload(payload) : null,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Show instant notification
  static Future<void> showNotification({
    required String title,
    required String body,
    String? channelId,
    Map<String, dynamic>? payload,
    String? largeIcon,
    String? bigPicture,
    int id = 0,
    bool showWhen = true,
    bool autoCancel = true,
    List<NotificationAction>? actions,
  }) async {
    // Android details
    final androidDetails = AndroidNotificationDetails(
      channelId ?? 'general_channel',
      _channels[channelId ?? 'general_channel']?.name ?? 'Général',
      channelDescription: _channels[channelId ?? 'general_channel']?.description,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: showWhen,
      autoCancel: autoCancel,
      largeIcon: largeIcon != null ? FilePathAndroidBitmap(largeIcon) : null,
      styleInformation: bigPicture != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(bigPicture),
              largeIcon: largeIcon != null
                  ? FilePathAndroidBitmap(largeIcon)
                  : null,
            )
          : null,
      actions: actions
          ?.whereType<AndroidNotificationAction>()
          .toList(growable: false),
    );

    // iOS details
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    // Notification details
    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    // Show notification
    await _notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload != null ? _encodePayload(payload) : null,
    );
  }

  // Cancel notification
  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  // Cancel notifications by tag
  static Future<void> cancelNotificationsByTag(String tag) async {
    final pending = await getPendingNotifications();
    for (final notification in pending) {
      if (notification.payload != null) {
        final payload = _decodePayload(notification.payload!);
        if (payload['tag'] == tag) {
          await cancelNotification(notification.id);
        }
      }
    }
  }

  // Schedule defense reminder (7 days before)
  static Future<void> scheduleDefenseReminder({
    required int defenseId,
    required String studentName,
    required String thesisTitle,
    required DateTime defenseDate,
    required String room,
    Map<String, dynamic>? additionalData,
  }) async {
    final notificationId = defenseId;

    // Notification 7 days before
    await scheduleDefenseNotification(
      id: notificationId * 10,
      title: 'Rappel de soutenance',
      body: 'La soutenance de $studentName (${thesisTitle.substring(0, 30)}...) est prévue dans 7 jours',
      scheduledDate: defenseDate,
      advanceDuration: const Duration(days: 7),
      channelId: 'reminder_channel',
      payload: {
        'type': 'defense_reminder_7d',
        'defenseId': defenseId,
        'studentName': studentName,
        'thesisTitle': thesisTitle,
        'defenseDate': defenseDate.toIso8601String(),
        'room': room,
        ...?additionalData,
      },
    );

    // Notification 1 day before
    await scheduleDefenseNotification(
      id: notificationId * 10 + 1,
      title: 'Rappel de soutenance - Demain',
      body: 'La soutenance de $studentName est prévue demain',
      scheduledDate: defenseDate,
      advanceDuration: const Duration(days: 1),
      channelId: 'reminder_channel',
      payload: {
        'type': 'defense_reminder_1d',
        'defenseId': defenseId,
        'studentName': studentName,
        'thesisTitle': thesisTitle,
        'defenseDate': defenseDate.toIso8601String(),
        'room': room,
        ...?additionalData,
      },
    );

    // Notification 1 hour before
    await scheduleDefenseNotification(
      id: notificationId * 10 + 2,
      title: 'Soutenance dans 1 heure',
      body: 'La soutenance de $studentName commence dans 1 heure (Salle: $room)',
      scheduledDate: defenseDate,
      advanceDuration: const Duration(hours: 1),
      channelId: 'defense_channel',
      payload: {
        'type': 'defense_reminder_1h',
        'defenseId': defenseId,
        'studentName': studentName,
        'thesisTitle': thesisTitle,
        'defenseDate': defenseDate.toIso8601String(),
        'room': room,
        ...?additionalData,
      },
    );
  }

  // Helper methods
  static LedColor? _parseLedColor(String color) {
    final colors = {
      'red': LedColors.red,
      'blue': LedColors.blue,
      'green': LedColors.green,
      'yellow': LedColors.yellow,
      'cyan': LedColors.cyan,
      'magenta': LedColors.magenta,
      'white': LedColors.white,
    };
    return colors[color.toLowerCase()];
  }

  static String _encodePayload(Map<String, dynamic> payload) {
    return payload.entries
        .map((entry) => '${entry.key}=${entry.value}')
        .join('&');
  }

  static Map<String, String> _decodePayload(String payload) {
    final result = <String, String>{};
    final pairs = payload.split('&');
    for (final pair in pairs) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        result[parts[0]] = parts[1];
      }
    }
    return result;
  }

  // Notification response handlers
  static void _onNotificationResponse(NotificationResponse response) {
    // Handle notification tap in foreground
    if (response.payload != null) {
      final payload = _decodePayload(response.payload!);
      _handleNotificationPayload(payload);
    }
  }

  static Future<void> _onBackgroundNotificationResponse(
      NotificationResponse response) async {
    // Handle notification tap in background
    if (response.payload != null) {
      final payload = _decodePayload(response.payload!);
      _handleNotificationPayload(payload);
    }
  }

  static void _handleNotificationPayload(Map<String, String> payload) {
    final type = payload['type'];
    
    switch (type) {
      case 'defense_reminder_7d':
      case 'defense_reminder_1d':
      case 'defense_reminder_1h':
        final defenseId = int.tryParse(payload['defenseId'] ?? '');
        final studentName = payload['studentName'];
        final thesisTitle = payload['thesisTitle'];
        final defenseDate = DateTime.tryParse(payload['defenseDate'] ?? '');
        final room = payload['room'];
        
        // Handle defense reminder tap
        // You would typically navigate to the defense details screen here
        break;
    }
  }
}

// Notification action types
abstract class NotificationAction {
  String get id;
  String get title;
}

class AndroidNotificationAction extends NotificationAction {
  @override
  final String id;
  @override
  final String title;
  final String? icon;
  final bool showsUserInterface;
  final bool cancelNotification;

  AndroidNotificationAction({
    required this.id,
    required this.title,
    this.icon,
    this.showsUserInterface = true,
    this.cancelNotification = true,
  });
}

class DarwinNotificationAction extends NotificationAction {
  @override
  final String id;
  @override
  final String title;
  final String? subtitle;
  final String? icon;
  final bool destructive;
  final bool authenticationRequired;
  final bool foreground;

  DarwinNotificationAction({
    required this.id,
    required this.title,
    this.subtitle,
    this.icon,
    this.destructive = false,
    this.authenticationRequired = false,
    this.foreground = false,
  });
}