import 'package:flutter_app/core/theme/app_colors.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('light input decoration theme keeps labels visible and readable', () {
    final decorationTheme = AppTheme.light.inputDecorationTheme;

    expect(decorationTheme.labelStyle?.color, AppColors.textSecondary);
    expect(
      decorationTheme.floatingLabelStyle?.color,
      AppColors.primary,
    );
    expect(decorationTheme.hintStyle?.color, AppColors.textSecondary);
  });
}
