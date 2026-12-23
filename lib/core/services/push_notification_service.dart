import 'chat_push.dart';
import 'dart:async';
import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import '../../design_system.dart';
import '../../domain/usecases/register_device_token_usecase.dart';
import '../../domain/usecases/unregister_device_token_usecase.dart';

@lazySingleton
class PushNotificationService {
  final RegisterDeviceTokenUseCase _registerDeviceToken;
  final UnregisterDeviceTokenUseCase _unregisterDeviceToken;

  PushNotificationService(
    this._registerDeviceToken,
    this._unregisterDeviceToken,
  );

  static const String dailyVerseTopic = 'daily_verses';
  /// Monochrome silhouette in res/drawable-*: Android tints small icons, so a
  /// full-color launcher icon would render as a plain square.
  static const String _androidIcon = '@drawable/ic_notification';
  static const String _androidChannelId = 'iumec_general_channel';
  static const String _androidChannelName = 'Notificaciones IUMEC';
  static const String _androidChannelDescription =
      'Versículos diarios y recordatorios de servicio';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<Map<String, dynamic>> _openedNotificationController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _receivedController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onNotificationOpened =>
      _openedNotificationController.stream;

  /// Data of every push that arrives while the app is in the foreground, so
  /// screens can refresh what it announces without the member reloading.
  Stream<Map<String, dynamic>> get onMessageReceived =>
      _receivedController.stream;

  Map<String, dynamic>? _pendingNotificationData;
  Map<String, dynamic>? get pendingNotificationData => _pendingNotificationData;
  void clearPendingNotificationData() => _pendingNotificationData = null;

  bool _initialized = false;
  bool _supported = true;
  int? _currentMemberId;
  String? _currentToken;
  String? _cachedDeviceName;

  /// Asks for notification permission later (from onboarding) instead of
  /// at start-up. Set before [init].
  bool deferPermission = false;

  /// Asks for notification permission now and registers the device. Used by
  /// the onboarding once the person turns notifications on. Returns whether
  /// notifications ended up allowed.
  Future<bool> enableNotifications() async {
    if (!_supported) return false;
    final allowed = await _requestPermissions();
    if (!allowed) return false;
    await _syncToken();
    if (!kIsWeb) await _subscribeToDefaultTopics();
    return true;
  }

  Future<void> init({int? memberId}) async {
    _currentMemberId = memberId;
    if (_initialized) return;
    _initialized = true;

    try {
      _supported = await FirebaseMessaging.instance.isSupported();
    } catch (_) {
      _supported = false;
    }

    if (!_supported) {
      debugPrint(
        '[Push] FirebaseMessaging is not supported in this browser/device',
      );
      return;
    }

    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      debugPrint('[Push] onTokenRefresh token received');
      _currentToken = newToken;
      _sendTokenToBackend(newToken);
    });

    if (!kIsWeb) {
      await _initLocalNotifications();
    }
    if (!deferPermission) {
      await _requestPermissions();
      await _syncToken();
      if (!kIsWeb) {
        await _subscribeToDefaultTopics();
      }
    }

    FirebaseMessaging.onMessage.listen((message) {
      if (message.data.isNotEmpty) _receivedController.add(message.data);
      // The chat on screen already shows the message.
      if (!OpenChat.isShowing(message.data)) _showForegroundNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (message.data.isNotEmpty) {
        _pendingNotificationData = message.data;
        _openedNotificationController.add(message.data);
      }
    });

    try {
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null && initialMessage.data.isNotEmpty) {
        _pendingNotificationData = initialMessage.data;
        _openedNotificationController.add(initialMessage.data);
      }
    } catch (e) {
      debugPrint('[Push] getInitialMessage error: $e');
    }
  }

  Future<void> syncMemberId(int? memberId) async {
    final changed = _currentMemberId != memberId;
    _currentMemberId = memberId;
    if (!_supported) return;
    if (!changed && _currentToken != null) return;

    final token = _currentToken ?? await _safeGetToken();
    if (token != null) {
      _currentToken = token;
      await _sendTokenToBackend(token);
    } else {
      debugPrint('[Push] syncMemberId($memberId): token is still null');
    }
  }

  /// Undoes [enableNotifications] when the person turns them back off.
  Future<void> disableNotifications() async {
    if (!_supported) return;
    if (!kIsWeb) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(dailyVerseTopic);
      } catch (e) {
        debugPrint('[Push] topic unsubscription error: $e');
      }
    }
    await unregisterCurrentToken();
  }

  Future<void> unregisterCurrentToken() async {
    final token = _currentToken ?? await _safeGetToken();
    if (token == null) return;
    try {
      await _unregisterDeviceToken(token);
    } catch (e) {
      debugPrint('PushNotificationService: unregister error: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings(_androidIcon);
      const darwinSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload == null || payload.isEmpty) return;
          try {
            final decoded = jsonDecode(payload);
            if (decoded is Map<String, dynamic>) {
              _pendingNotificationData = decoded;
              _openedNotificationController.add(decoded);
            }
          } catch (_) {}
        },
      );

      const channel = AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: _androidChannelDescription,
        importance: Importance.high,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    } catch (e) {
      debugPrint('[Push] _initLocalNotifications error: $e');
    }
  }

  Future<bool> _requestPermissions() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('[Push] permission status: ${settings.authorizationStatus}');
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      debugPrint('[Push] requestPermission error: $e');
      return false;
    }
  }

  Future<void> _subscribeToDefaultTopics() async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic(dailyVerseTopic);
      debugPrint('[Push] subscribed to topic: $dailyVerseTopic');
    } catch (e) {
      debugPrint('[Push] topic subscription error: $e');
    }
  }

  Future<void> _syncToken() async {
    final token = await _safeGetToken();
    if (token == null) {
      debugPrint('[Push] _syncToken: token is null');
      return;
    }
    _currentToken = token;
    await _sendTokenToBackend(token);
  }

  Future<String?> _safeGetToken() async {
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('[Push] FCM token obtained: ${token != null}');
      return token;
    } catch (e) {
      debugPrint('[Push] getToken error: $e');
      return null;
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final deviceName = await _resolveDeviceName();
      debugPrint(
        '[Push] sending token to backend (memberId=$_currentMemberId, deviceName=$deviceName)',
      );
      await _registerDeviceToken(
        token: token,
        platform: _resolvePlatform(),
        memberId: _currentMemberId,
        deviceName: deviceName,
      );
      debugPrint('[Push] token registered in backend');
    } catch (e) {
      debugPrint('[Push] register error: $e');
    }
  }

  Future<String?> _resolveDeviceName() async {
    if (_cachedDeviceName != null) return _cachedDeviceName;
    try {
      final plugin = DeviceInfoPlugin();
      String? rawName;
      if (kIsWeb) {
        final info = await plugin.webBrowserInfo;
        rawName = info.browserName.name;
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await plugin.androidInfo;
        final brand = info.manufacturer.trim();
        final model = info.model.trim();
        rawName = model.toLowerCase().startsWith(brand.toLowerCase())
            ? model
            : '$brand $model'.trim();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final info = await plugin.iosInfo;
        rawName = info.name.isNotEmpty ? info.name : info.utsname.machine;
      }

      if (rawName != null && rawName.isNotEmpty) {
        _cachedDeviceName = rawName.length > 120
            ? rawName.substring(0, 120)
            : rawName;
      }
    } catch (e) {
      debugPrint('[Push] deviceInfo error: $e');
    }
    return _cachedDeviceName;
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (kIsWeb) return;
    final notification = message.notification;
    if (notification == null) return;

    // One notification per chat, as in WhatsApp: the same tag the server's
    // pushes carry, so this one replaces the last one of the chat.
    final chat = chatNotificationTag(message.data);
    final androidDetails = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: _androidChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: _androidIcon,
      color: LuminaFaithDesignSystem.primary,
      tag: chat,
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(threadIdentifier: chat),
    );

    await _localNotifications.show(
      id: chat == null ? notification.hashCode : 0,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
    );
  }

  /// Removes the notification of a chat once it is opened, as in WhatsApp.
  Future<void> clearChat(int conversationId) async {
    if (kIsWeb || !_supported) return;
    try {
      await _localNotifications.cancel(id: 0, tag: 'chat-$conversationId');
    } catch (e) {
      debugPrint('[Push] clearChat error: $e');
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: _androidIcon,
        color: LuminaFaithDesignSystem.primary,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );
      await _localNotifications.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('[Push] showLocalNotification error: $e');
    }
  }

  String _resolvePlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
      default:
        return 'android';
    }
  }
}
