import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/glass_app_bar.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/lesson.dart';
import 'lesson_cubit.dart';

/// Presents a generated lesson as lazily built sections of glass cards.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, this.topic = ''});

  /// Optional subject used when generating the lesson.
  final String topic;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final LessonCubit _cubit = locator.get<LessonCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.startGeneration(topic: widget.topic);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<LessonCubit, LessonState>(
        builder: (context, state) {
          return GlassScaffold(
            appBar: GlassAppBar(title: Text(l10n.lessonTitle)),
            body: switch (state.status) {
              LessonStatus.ready => _LessonContent(lesson: state.lesson!),
              LessonStatus.failure => _LessonError(state: state),
              _ => _LessonProgress(l10n: l10n),
            },
          );
        },
      ),
    );
  }
}

class _LessonProgress extends StatelessWidget {
  const _LessonProgress({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: AppDimens.md),
          Text(
            l10n.lessonGenerating,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _LessonError extends StatelessWidget {
  const _LessonError({required this.state});

  final LessonState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: AppDimens.iconLg + 12,
            ),
            const SizedBox(height: AppDimens.md),
            Text(
              l10n.lessonFailed,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: AppDimens.sm),
                child: Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            const SizedBox(height: AppDimens.lg),
            GlassButton(
              icon: Icons.refresh_rounded,
              onPressed: () => context.read<LessonCubit>().startGeneration(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonContent extends StatelessWidget {
  const _LessonContent({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final itemCount = lesson.sections.length + 1;

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.md),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _LessonHeader(lesson: lesson);
        }
        final section = lesson.sections[index - 1];
        return _SectionCard(section: section);
      },
    );
  }
}

class _LessonHeader extends StatelessWidget {
  const _LessonHeader({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lesson.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          if (lesson.topic.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.sm),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.sm + 4,
                  vertical: AppDimens.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                ),
                child: Text(
                  lesson.topic,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final LessonSection section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 22,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.cyanGlow],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Text(
                  section.heading,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          for (final paragraph in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.sm),
              child: Text(
                paragraph,
                style: textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (section.media != null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.md),
              child: _MediaBlock(media: section.media!),
            ),
        ],
      ),
    );
  }
}

class _MediaBlock extends StatelessWidget {
  const _MediaBlock({required this.media});

  final LessonMedia media;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await launchUrl(
        Uri.parse(media.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorOccurred)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (media.type) {
      LessonMediaType.image => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radius),
            child: Image.network(
              media.url,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppDimens.lg),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => Container(
                height: 160,
                color: AppColors.glassWhite,
                child: const Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
          if (media.caption != null) _MediaCaption(caption: media.caption!),
        ],
      ),
      _ => InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(AppDimens.radius),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.md),
          decoration: BoxDecoration(
            color: AppColors.glassWhite,
            borderRadius: BorderRadius.circular(AppDimens.radius),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              Icon(_icon, color: AppColors.primaryDark),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Text(
                  media.caption ?? media.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    };
  }

  IconData get _icon => switch (media.type) {
    LessonMediaType.audio => Icons.headphones_rounded,
    LessonMediaType.video => Icons.play_circle_outline_rounded,
    _ => Icons.link_rounded,
  };
}

class _MediaCaption extends StatelessWidget {
  const _MediaCaption({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.xs),
      child: Text(
        caption,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
