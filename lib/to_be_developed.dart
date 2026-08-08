import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_dimens.dart';
import 'core/widgets/glass_app_bar.dart';
import 'core/widgets/glass_card.dart';
import 'core/widgets/glass_scaffold.dart';
import 'l10n/app_localizations.dart';

class ToBeDevelopedScreen extends StatelessWidget {
  const ToBeDevelopedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(l10n.grammarRules),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.md),
          child: GlassCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(AppDimens.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.construction_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppDimens.md),
                Text(
                  l10n.underDevelopment,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

