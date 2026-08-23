import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../features/flashcards/data/flashcard_repository.dart';
import '../features/flashcards/presentation/flashcard_provider.dart';
import '../features/lessons/presentation/lesson_provider.dart';
import '../l10n/app_localizations.dart';
import 'app_router.dart';

/// Configures application-wide theme, localization, and navigation.
class LingApp extends StatelessWidget {
  /// Creates the application root.
  const LingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<FlashcardProvider>(
          create: (_) =>
              FlashcardProvider(repository: locator.get<FlashcardRepository>()),
        ),
        ChangeNotifierProvider<LessonProvider>(create: (_) => LessonProvider()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'LingApp',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light,
        routerConfig: appRouter,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
