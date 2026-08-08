import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_dimens.dart';
import 'core/widgets/glass_app_bar.dart';
import 'core/widgets/glass_button.dart';
import 'core/widgets/glass_card.dart';
import 'core/widgets/glass_scaffold.dart';
import 'core/widgets/glass_text_field.dart';
import 'features/flashcards/presentation/flashcard_bloc.dart';
import 'l10n/app_localizations.dart';

class FlashcardReviewScreen extends StatelessWidget {
  const FlashcardReviewScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) =>
            locator.get<FlashcardBloc>()..add(const FlashcardsRequested()),
        child: const _FlashcardReviewView(),
      );
}

class _FlashcardReviewView extends StatefulWidget {
  const _FlashcardReviewView();

  @override
  State<_FlashcardReviewView> createState() => _FlashcardReviewViewState();
}

class _FlashcardReviewViewState extends State<_FlashcardReviewView> {
  bool _isFlipped = false;

  void _addCard() {
    final caption = TextEditingController();
    final translation = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.addFlashcard,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.md),
              GlassTextField(
                controller: caption,
                labelText: l10n.caption,
              ),
              const SizedBox(height: AppDimens.sm),
              GlassTextField(
                controller: translation,
                labelText: l10n.translation,
              ),
              const SizedBox(height: AppDimens.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text(
                      l10n.cancel,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  GlassButton(
                    onPressed: () {
                      if (caption.text.trim().isEmpty ||
                          translation.text.trim().isEmpty) {
                        return;
                      }
                      context.read<FlashcardBloc>().add(
                            FlashcardAdded(
                              caption.text.trim(),
                              translation.text.trim(),
                            ),
                          );
                      Navigator.pop(dialogContext);
                    },
                    child: Text(l10n.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      caption.dispose();
      translation.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(l10n.reviewFlashcards),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCard,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addFlashcard),
      ),
      body: BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (context, state) {
          if (state.status == FlashcardStatus.loading ||
              state.status == FlashcardStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.status == FlashcardStatus.failure) {
            return Center(
              child: GlassButton(
                onPressed: () => context
                    .read<FlashcardBloc>()
                    .add(const FlashcardsRequested()),
                child: Text(l10n.retry),
              ),
            );
          }
          if (state.cards.isEmpty) {
            return Center(
              child: Text(
                l10n.noFlashcards,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }
          if (state.isComplete) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.lg),
                child: GlassCard(
                  padding: const EdgeInsets.all(AppDimens.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        size: 56,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: AppDimens.md),
                      Text(
                        l10n.reviewComplete,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final card = state.cards[state.index];

          return Padding(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.fromSize(
                  size:
                      Size.fromHeight(MediaQuery.of(context).size.height * 0.7),
                  child: GestureDetector(
                    onTap: () => setState(() => _isFlipped = !_isFlipped),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        final rotate =
                            Tween(begin: 1.0, end: 0.0).animate(animation);
                        return AnimatedBuilder(
                          animation: rotate,
                          child: child,
                          builder: (context, child) {
                            final isUnder =
                                (ValueKey(_isFlipped) != child?.key);
                            var tilt =
                                ((animation.value - 0.5).abs() - 0.5) * 0.001;
                            tilt *= isUnder ? -1.0 : 1.0;
                            final value =
                                isUnder ? min(rotate.value, 0.5) : rotate.value;

                            final opacity = Curves.easeIn.transform(
                              ((value - 0.5).abs() * 2).clamp(0.0, 1.0),
                            );

                            return Transform(
                              transform: Matrix4.rotationX(value * pi)
                                ..setEntry(3, 0, tilt),
                              alignment: Alignment.center,
                              child: Opacity(
                                opacity: opacity,
                                child: child,
                              ),
                            );
                          },
                        );
                      },
                      child: GlassCard(
                        key: ValueKey(_isFlipped),
                        borderRadius: 32,
                        padding: const EdgeInsets.all(AppDimens.lg),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isFlipped ? l10n.translation : l10n.caption,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: AppDimens.md),
                              Text(
                                _isFlipped ? card.translation : card.caption,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GlassButton(
                      isPrimary: false,
                      icon: Icons.refresh_rounded,
                      onPressed: () {
                        setState(() => _isFlipped = false);
                        context
                            .read<FlashcardBloc>()
                            .add(const FlashcardAdvanced());
                      },
                      child: Text(l10n.reviewAgain),
                    ),
                    GlassButton(
                      icon: Icons.check_circle_outline_rounded,
                      onPressed: () {
                        setState(() => _isFlipped = false);
                        context
                            .read<FlashcardBloc>()
                            .add(const FlashcardAdvanced());
                      },
                      child: Text(l10n.iKnowThisWord),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
