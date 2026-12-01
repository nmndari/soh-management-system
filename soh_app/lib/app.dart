import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/session_store.dart';
import 'theme/app_theme.dart';

class SohManagerApp extends StatelessWidget {
  const SohManagerApp({
    required this.session,
    required this.api,
    required this.auth,
    super.key,
  });

  final SessionStore session;
  final ApiClient api;
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'СӨХ Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedBuilder(
        animation: session,
        builder: (context, _) {
          if (session.isRestoring) return const _StartupScreen();
          if (session.isAuthenticated) {
            return DashboardScreen(session: session, api: api, auth: auth);
          }
          return LoginScreen(auth: auth);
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
