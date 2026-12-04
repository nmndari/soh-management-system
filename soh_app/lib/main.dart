import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/notification_api.dart';
import 'services/notification_service.dart';
import 'services/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = SessionStore();
  final api = ApiClient(session);
  final auth = AuthService(api, session);
  final notificationApi = NotificationApi(api);
  final notifications = NotificationService(notificationApi, session);

  // Мэдэгдлийн тохиргоо амжилтгүй болсон ч апп ажиллана
  try {
    await notifications.init();
  } catch (error) {
    debugPrint('[notifications] init алдаа: $error');
  }

  runApp(
    SohManagerApp(
      session: session,
      api: api,
      auth: auth,
      notificationApi: notificationApi,
      notifications: notifications,
    ),
  );
  session.restore();
}
