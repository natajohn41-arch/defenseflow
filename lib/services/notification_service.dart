// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:io' show Platform;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  
  NotificationService._internal();
  
  late FlutterLocalNotificationsPlugin _notificationsPlugin;
  bool _isInitialized = false;
  
  // Channel IDs
  static const String _channelDefenseReminders = 'defense_reminders';
  static const String _channelInstantNotifications = 'instant_notifications';
  static const String _channelSystemUpdates = 'system_updates';
  static const String _channelFileUploads = 'file_uploads';
  
  // Notification IDs
  static const int _idDefenseReminder = 1000;
  static const int _idInstantNotification = 2000;
  static const int _idSystemUpdate = 3000;
  static const int _idFileUpload = 4000;
  
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize timezone
      tz.initializeTimeZones();
      
      // Initialize notifications plugin
      _notificationsPlugin = FlutterLocalNotificationsPlugin();
      
      // Platform-specific initialization
      final initializationSettings = await _getInitializationSettings();
      
      // Initialize
      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTap,
        onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
      );
      
      // Create notification channels
      await _createNotificationChannels();
      
      _isInitialized = true;
      print('✅ NotificationService initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize NotificationService: $e');
      rethrow;
    }
  }
  
  Future<InitializationSettings> _getInitializationSettings() async {
    // Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      onDidReceiveLocalNotification: _onDidReceiveLocalNotification,
    );
    
    // Linux settings
    final LinuxInitializationSettings linuxSettings =
        LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );
    
    return const InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: DarwinInitializationSettings(),
      linux: linuxSettings,
    );
  }
  
  static void _onDidReceiveLocalNotification(
    int id,
    String? title,
    String? body,
    String? payload,
  ) {
    print('📱 Received local notification: $title - $body');
  }
  
  void _onNotificationTap(NotificationResponse response) {
    print('👆 Notification tapped: ${response.id}');
    print('📄 Payload: ${response.payload}');
    
    // Handle notification tap based on payload
    // You could use a navigation service or provider here
    _handleNotificationPayload(response.payload);
  }
  
  static void _onBackgroundNotificationTap(NotificationResponse response) {
    print('📱 Background notification tapped: ${response.id}');
    // Handle background notification tap
  }
  
  void _handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    
    // Parse payload and navigate accordingly
    // Example payload format: "defense:12345" or "student:67890"
    final parts = payload.split(':');
    if (parts.length != 2) return;
    
    final type = parts[0];
    final id = parts[1];
    
    switch (type) {
      case 'defense':
        // Navigate to defense details
        print('🔗 Navigate to defense: $id');
        break;
      case 'student':
        // Navigate to student details
        print('🔗 Navigate to student: $id');
        break;
      case 'room':
        // Navigate to room details
        print('🔗 Navigate to room: $id');
        break;
      case 'thesis':
        // Navigate to thesis details
        print('🔗 Navigate to thesis: $id');
        break;
    }
  }
  
  Future<void> _createNotificationChannels() async {
    // Defense reminders channel
    const AndroidNotificationChannel defenseChannel = AndroidNotificationChannel(
      _channelDefenseReminders,
      'Defense Reminders',
      description: 'Reminders for upcoming defenses and deadlines',
      importance: Importance.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'),
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
      showBadge: true,
    );
    
    // Instant notifications channel
    const AndroidNotificationChannel instantChannel = AndroidNotificationChannel(
      _channelInstantNotifications,
      'Instant Notifications',
      description: 'Instant notifications from the app',
      importance: Importance.defaultImportance,
      playSound: true,
      enableVibration: true,
    );
    
    // Create channels
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(defenseChannel);
    
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(instantChannel);
  }
  
  // Schedule defense reminder
  Future<void> scheduleDefenseReminder({
    required String defenseId,
    required String title,
    required String body,
    required DateTime scheduledDate,
    List<Duration> reminderTimes = const [
      Duration(days: 7),
      Duration(days: 1),
      Duration(hours: 2),
    ],
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      for (final reminderTime in reminderTimes) {
        final reminderDate = scheduledDate.subtract(reminderTime);
        
        // Only schedule if reminder is in the future
        if (reminderDate.isAfter(DateTime.now())) {
          final tz.TZDateTime scheduledDateTime = tz.TZDateTime.from(
            reminderDate,
            tz.local,
          );
          
          final notificationId = _generateDefenseReminderId(defenseId, reminderTime);
          
          await _notificationsPlugin.zonedSchedule(
            notificationId,
            title,
            body,
            scheduledDateTime,
            _getDefenseNotificationDetails(),
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            payload: payload ?? 'defense:$defenseId',
          );
          
          print('⏰ Scheduled defense reminder: $defenseId at $scheduledDateTime');
        }
      }
    } catch (e) {
      print('❌ Error scheduling defense reminder: $e');
      rethrow;
    }
  }
  
  int _generateDefenseReminderId(String defenseId, Duration reminderTime) {
    final baseId = int.tryParse(defenseId) ?? 0;
    final timeCode = reminderTime.inHours;
    return baseId * 1000 + timeCode;
  }
  
  // Show instant notification
  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
    NotificationType type = NotificationType.info,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      await _notificationsPlugin.show(
        _idInstantNotification++,
        title,
        body,
        _getInstantNotificationDetails(type),
        payload: payload,
      );
      
      print('🔔 Showed instant notification: $title');
    } catch (e) {
      print('❌ Error showing instant notification: $e');
    }
  }
  
  // Show upload notification
  Future<void> showUploadNotification({
    required String title,
    required String body,
    required int progress,
    bool isCompleted = false,
    bool isError = false,
    String? filePath,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      if (isCompleted || isError) {
        // Show final notification
        await _notificationsPlugin.show(
          _idFileUpload,
          title,
          body,
          _getFileUploadNotificationDetails(isError),
          payload: filePath,
        );
      } else {
        // Show progress notification
        await _notificationsPlugin.show(
          _idFileUpload,
          title,
          body,
          _getProgressNotificationDetails(progress),
          payload: filePath,
        );
      }
    } catch (e) {
      print('❌ Error showing upload notification: $e');
    }
  }
  
  // Get notification details
  NotificationDetails _getDefenseNotificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelDefenseReminders,
      'Defense Reminders',
      channelDescription: 'Reminders for upcoming defenses',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'),
      colorized: true,
      color: const Color(0xFF1E88E5),
      enableLights: true,
      ledColor: const Color(0xFF1E88E5),
      ledOnMs: 1000,
      ledOffMs: 500,
      showWhen: true,
      autoCancel: true,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      badgeNumber: 1,
    );
    
    return const NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }
  
  NotificationDetails _getInstantNotificationDetails(NotificationType type) {
    const androidDetails = AndroidNotificationDetails(
      _channelInstantNotifications,
      'Instant Notifications',
      channelDescription: 'Instant notifications',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      enableVibration: true,
      playSound: true,
      autoCancel: true,
      showWhen: true,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    return const NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }
  
  NotificationDetails _getFileUploadNotificationDetails(bool isError) {
    final androidDetails = AndroidNotificationDetails(
      _channelFileUploads,
      'File Uploads',
      channelDescription: 'File upload notifications',
      importance: isError ? Importance.high : Importance.defaultImportance,
      priority: isError ? Priority.high : Priority.defaultPriority,
      enableVibration: isError,
      playSound: isError,
      autoCancel: true,
      showWhen: true,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: true,
    );
    
    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }
  
  NotificationDetails _getProgressNotificationDetails(int progress) {
    final androidDetails = AndroidNotificationDetails(
      _channelFileUploads,
      'File Uploads',
      channelDescription: 'File upload progress',
      importance: Importance.low,
      priority: Priority.low,
      showProgress: true,
      maxProgress: 100,
      progress: progress,
      indeterminate: progress == 0,
      onlyAlertOnce: true,
      enableVibration: false,
      playSound: false,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );
    
    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }
  
  // Cancel notifications
  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) await initialize();
    
    try {
      await _notificationsPlugin.cancelAll();
      print('🗑️ Cancelled all notifications');
    } catch (e) {
      print('❌ Error cancelling all notifications: $e');
    }
  }
  
  Future<void> cancelDefenseReminders(String defenseId) async {
    if (!_isInitialized) await initialize();
    
    try {
      // Cancel all reminders for this defense
      for (final duration in const [
        Duration(days: 7),
        Duration(days: 1),
        Duration(hours: 2),
      ]) {
        final notificationId = _generateDefenseReminderId(defenseId, duration);
        await _notificationsPlugin.cancel(notificationId);
      }
      
      print('🗑️ Cancelled defense reminders for: $defenseId');
    } catch (e) {
      print('❌ Error cancelling defense reminders: $e');
    }
  }
  
  Future<void> cancelNotification(int id) async {
    if (!_isInitialized) await initialize();
    
    try {
      await _notificationsPlugin.cancel(id);
    } catch (e) {
      print('❌ Error cancelling notification: $e');
    }
  }
  
  // Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) await initialize();
    
    try {
      return await _notificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      print('❌ Error getting pending notifications: $e');
      return [];
    }
  }
  
  // Check notification permissions
  Future<bool> checkPermissions() async {
    if (!_isInitialized) await initialize();
    
    try {
      if (Platform.isIOS) {
        final result = await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
        return result ?? false;
      } else if (Platform.isAndroid) {
        return true; // Android permissions are granted at install time
      }
      return false;
    } catch (e) {
      print('❌ Error checking notification permissions: $e');
      return false;
    }
  }
  
  // Clean up
  Future<void> dispose() async {
    if (_isInitialized) {
      await cancelAllNotifications();
      _isInitialized = false;
    }
  }
}

// Notification types enum
enum NotificationType {
  info,
  success,
  warning,
  error,
}