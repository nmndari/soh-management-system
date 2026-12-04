import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notifications_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/complaint_service.dart';
import 'services/notification_api.dart';
import 'services/notification_service.dart';
import 'services/poll_service.dart';
import 'services/session_store.dart';
import 'theme/app_theme.dart';

class SohManagerApp extends StatefulWidget {
  const SohManagerApp({
    required this.session,
    required this.api,
    required this.auth,
    required this.notificationApi,
    required this.notifications,
    super.key,
  });

  final SessionStore session;
  final ApiClient api;
  final AuthService auth;
  final NotificationApi notificationApi;
  final NotificationService notifications;

  @override
  State<SohManagerApp> createState() => _SohManagerAppState();
}

class _SohManagerAppState extends State<SohManagerApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Системийн мэдэгдэл дээр дарахад мэдэгдлийн жагсаалт нээгдэнэ
    widget.notifications.onOpenNotifications = _openNotifications;
  }

  void _openNotifications() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute<void>(
        builder:
            (_) => NotificationsScreen(
              api: widget.notificationApi,
              notifications: widget.notifications,
              complaints: ComplaintService(widget.api),
              polls: PollService(widget.api),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return MaterialApp(
      title: 'СӨХ Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorKey: _navigatorKey,
      home: AnimatedBuilder(
        animation: session,
        builder: (context, _) {
          if (session.isRestoring) return const _StartupScreen();
          if (session.isAuthenticated) {
            return DashboardScreen(
              session: session,
              api: widget.api,
              auth: widget.auth,
              notifications: widget.notifications,
              onOpenNotifications: _openNotifications,
            );
          }
          return LoginScreen(auth: widget.auth);
        },
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BrandMark(size: 62),
            SizedBox(height: 22),
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: BorderRadius.circular(size * .26),
      ),
      child: Icon(
        Icons.apartment_rounded,
        color: Colors.white,
        size: size * .53,
      ),
    );
  }
}
