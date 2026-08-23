import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/app_colors.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_app/core/theme/app_theme_dark.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppThemeDark', () {
    test('uses a dark brightness and Claude-inspired grey background', () {
      final theme = AppThemeDark.theme;

      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppThemeDark.background);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF262624));
    });

    test('derives its color scheme via ColorScheme.fromSeed', () {
      final expected = ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surface: AppThemeDark.surface,
        onSurface: AppThemeDark.textPrimary,
        brightness: Brightness.dark,
      );

      expect(AppThemeDark.theme.colorScheme.primary, expected.primary);
      expect(AppThemeDark.theme.colorScheme.surface, AppThemeDark.surface);
      expect(AppThemeDark.theme.colorScheme.onSurface, AppThemeDark.textPrimary);
    });

    test('stays consistent with the light theme structure', () {
      final light = AppTheme.light;
      final dark = AppTheme.dark;

      expect(dark.useMaterial3, light.useMaterial3);
      expect(
        dark.appBarTheme.backgroundColor,
        light.appBarTheme.backgroundColor,
      );
      expect(
        dark.textTheme.bodyLarge?.fontFamily,
        light.textTheme.bodyLarge?.fontFamily,
      );
    });

    test('styles inputs and cards like the light theme structure', () {
      final theme = AppThemeDark.theme;
      final inputTheme = theme.inputDecorationTheme;

      expect(inputTheme.filled, isTrue);
      expect(inputTheme.fillColor, AppThemeDark.inputFill);
      expect(theme.cardTheme.elevation, 0);
    });
  });
}
