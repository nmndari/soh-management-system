import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/session_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final session = SessionStore();
  final api = ApiClient(session);
  final auth = AuthService(api, session);

  runApp(SohManagerApp(session: session, api: api, auth: auth));
  session.restore();
}
