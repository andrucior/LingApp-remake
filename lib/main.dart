import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_app/auth_service.dart';

import 'app/app.dart';
import 'core/di/injection.dart';
import 'core/logging/app_logger.dart';
import 'firebase_options.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.configure();
  final logger = AppLogger.feature('bootstrap');

  try {
    await RustLib.init();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await configureDependencies();
    await locator.get<AuthService>().initialize();
    logger.info('Application initialized.');
  } catch (error, stackTrace) {
    logger.severe('Application initialization failed.', error, stackTrace);
    rethrow;
  }

  runApp(const LingApp());
}
