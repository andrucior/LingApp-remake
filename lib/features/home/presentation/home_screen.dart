import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/auth_service.dart';
import 'package:gif_view/gif_view.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/glass_app_bar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_scaffold.dart';
import '../../../l10n/app_localizations.dart';

/// Displays the authenticated user's feature dashboard.
class HomeScreen extends StatelessWidget {
  /// Creates the dashboard.
  const HomeScreen({super.key});

  static final _logger = AppLogger.feature('home');

  Future<void> _logout() async {
    try {
      await Future.wait([
        FirebaseAuth.instance.signOut(),
        locator.get<AuthService>().logout(),
      ]);
      _logger.info('User signed out.');
    } catch (error, stackTrace) {
      _logger.warning('Sign out failed.', error, stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GifView.asset(
                  'assets/2576ab3a50ccdae861fc5abcfa20a1dc.gif',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Text(
              l10n.home,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimens.sm),
            child: IconButton.filledTonal(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.6),
                foregroundColor: AppColors.error,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: AppDimens.md,
          mainAxisSpacing: AppDimens.md,
          children: [
            _HomeTile(
              icon: Icons.flash_on_rounded,
              label: l10n.reviewFlashcards,
              gradientColors: const [
                AppColors.accent,
                AppColors.primary,
              ],
              onTap: () => context.push('/flashcards'),
            ),
            _HomeTile(
              icon: Icons.lightbulb_rounded,
              label: l10n.grammarRules,
              gradientColors: const [
                AppColors.magenta,
                AppColors.indigo,
              ],
              onTap: () => context.push('/grammar'),
            ),
            _HomeTile(
              icon: Icons.video_library_rounded,
              label: l10n.browseVideos,
              gradientColors: const [
                AppColors.indigo,
                AppColors.secondary,
              ],
              onTap: () => context.push('/videos'),
            ),
            _HomeTile(
              icon: Icons.library_music_rounded,
              label: l10n.spotify,
              gradientColors: const [
                AppColors.skyBlue,
                AppColors.cyanGlow,
              ],
              onTap: () => context.push('/music'),
            ),
            _HomeTile(
              icon: Icons.chat_bubble_rounded,
              label: 'LLM Chat',
              gradientColors: const [
                AppColors.primary,
                AppColors.magenta,
              ],
              onTap: () => context.push('/chat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.label,
    required this.gradientColors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      borderRadius: 24,
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.first.withValues(alpha: 0.20),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
