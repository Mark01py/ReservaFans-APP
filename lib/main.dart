import 'package:flutter/material.dart';

import 'app.dart';
import 'state/auth_state.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.inicializar();

  final auth = AuthState();
  await auth.init();

  runApp(ReservaFansApp(auth: auth));
}
