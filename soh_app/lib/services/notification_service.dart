import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/app_notification.dart';
import 'notification_api.dart';
import 'session_store.dart';

/// Утсан дээрх мэдэгдэл.
///
/// Нэвтэрсэн үед серверээс шинэ мэдэгдлийг ([pollInterval] тутам, апп идэвхжих бүрт)
/// шалгаж, оршин суугчийн тохиргоогоор зөвшөөрсөнийг системийн мэдэгдэл болгон
/// харуулна (Android/iOS-ийн default дуу). Гарах үед шалгалтыг зогсоож, харуулсан
/// мэдэгдлийг арилгана — дараагийн хэрэглэгчид өмнөхийн мэдэгдэл үлдэхгүй.
///
/// Firebase (FCM/APNs) залгасны дараа апп хаалттай үед ч хүрдэг болно; энэ класс
/// апп нээлттэй үеийн харуулалт, дарахад шилжих хэсгээ хадгална.
class NotificationService extends ChangeNotifier with WidgetsBindingObserver {
  NotificationService(
    this._api,
    this._session, {
    FlutterLocalNotificationsPlugin? plugin,
    FlutterSecureStorage? storage,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _storage = storage ?? const FlutterSecureStorage();

  /// Backend-ийн push мессежтэй (utils/pushMessage.js) ижил channel.
  static const channelId = 'soh_default';
  static const _channelName = 'СӨХ мэдэгдэл';
  static const _channelDescription =
      'Зарлал, хурал, санал асуулга, хүсэлтийн хариу';
  static const pollInterval = Duration(seconds: 30);
  static const _lastIdKeyPrefix = 'soh_last_notification_id_';

  final NotificationApi _api;
  final SessionStore _session;
  final FlutterLocalNotificationsPlugin _plugin;
  final FlutterSecureStorage _storage;

  /// Мэдэгдэл дээр дарахад дуудагдана (апп жагсаалтын дэлгэц нээнэ).
  VoidCallback? onOpenNotifications;

  Timer? _timer;
  bool _running = false;
  bool _polling = false;
  bool _openPending = false;
  int? _lastId;
  int _unreadCount = 0;

  int get unreadCount => _unreadCount;

  /// Нэвтэрсэн, демо биш үед ажиллана.
  bool get _shouldRun => _session.isAuthenticated && !_session.isMock;

  String get _lastIdKey => '$_lastIdKeyPrefix${_session.resident?.id ?? 'unknown'}';

  /// Апп асахад нэг удаа. Android channel үүсгэж, мэдэгдлээр нээгдсэн эсэхийг шалгана.
  Future<void> init() async {
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Зөвшөөрлийг нэвтэрсний дараа асууна (requestPermission)
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _open(),
    );

    // Системийн default дуутай channel (custom дуу тохируулахгүй)
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) _openPending = true;

    WidgetsBinding.instance.addObserver(this);
    _session.addListener(_onSessionChanged);
    _onSessionChanged();
  }

  /// Android 13+, iOS: мэдэгдэл харуулах зөвшөөрөл.
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final android =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (Platform.isIOS) {
      final ios =
          _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  /// Утасны тохиргоонд мэдэгдэл зөвшөөрөгдсөн эсэх (тохиргооны дэлгэцэд анхааруулахад).
  Future<bool> isPermissionGranted() async {
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    if (Platform.isIOS) {
      final options =
          await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.checkPermissions();
      return options?.isEnabled ?? false;
    }
    return false;
  }

  /// Жагсаалтын дэлгэцээс уншсан тоог шинэчлэх.
  void setUnreadCount(int value) {
    if (value == _unreadCount) return;
    _unreadCount = value;
    notifyListeners();
  }

  void _onSessionChanged() {
    if (_shouldRun && !_running) {
      _start();
    } else if (!_shouldRun && _running) {
      _stop();
    }
  }

  Future<void> _start() async {
    _running = true;
    await requestPermission();
    // Нэвтэрсэн хэрэглэгч өөрчлөгдсөн байж болзошгүй тул шинээр уншина
    _lastId = int.tryParse(await _storage.read(key: _lastIdKey) ?? '');
    await _poll();
    // Хүлээх хооронд гарсан бол timer үүсгэхгүй
    if (!_shouldRun) return;
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => _poll());
    if (_openPending) {
      _openPending = false;
      _open();
    }
  }

  /// Гарах үед: шалгалт зогсож, харуулсан мэдэгдлүүд арилна.
  Future<void> _stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _lastId = null;
    _unreadCount = 0;
    notifyListeners();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Апп руу буцаж ороход шууд шалгана
    if (state == AppLifecycleState.resumed && _running) _poll();
  }

  Future<void> _poll() async {
    if (_polling || !_shouldRun) return;
    _polling = true;
    try {
      // Анх удаа: хуучин мэдэгдлийг системийн мэдэгдэл болгохгүй, зөвхөн эхлэх цэг тогтооно
      if (_lastId == null) {
        final latest = await _api.list(limit: 1);
        _lastId = latest.items.isEmpty ? 0 : latest.items.first.id;
        await _storage.write(key: _lastIdKey, value: '$_lastId');
        setUnreadCount(latest.unreadCount);
        return;
      }

      final result = await _api.list(
        limit: 20,
        afterId: _lastId,
        alertOnly: true,
      );
      if (!_shouldRun) return; // хүлээх хооронд гарсан бол харуулахгүй

      // Хуучнаас шинэ рүү харуулна
      final fresh = [...result.items]..sort((a, b) => a.id.compareTo(b.id));
      for (final item in fresh) {
        await _show(item);
      }
      if (fresh.isNotEmpty) {
        _lastId = fresh.last.id;
        await _storage.write(key: _lastIdKey, value: '$_lastId');
      }
      setUnreadCount(result.unreadCount);
    } catch (error) {
      // Сүлжээ тасарсан г.м. — дараагийн удаа дахин оролдоно
      debugPrint('[notifications] шалгаж чадсангүй: $error');
    } finally {
      _polling = false;
    }
  }

  Future<void> _show(AppNotification item) => _plugin.show(
    item.id,
    item.title,
    item.message,
    const NotificationDetails(
      // sound заагаагүй = системийн default дуу
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
      ),
    ),
    payload: '${item.id}',
  );

  void _open() {
    final callback = onOpenNotifications;
    if (callback != null && _shouldRun) {
      callback();
    } else {
      // Нэвтрэлт сэргээгдэж дуусаагүй байж болно — нэвтэрсний дараа нээнэ
      _openPending = true;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }
}
