import 'package:flutter/widgets.dart';

import '../core/logging/app_logger.dart';

/// Runs the app after configuring framework-level diagnostics.
Future<void> bootstrap(Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.configure();
  runApp(app);
}
