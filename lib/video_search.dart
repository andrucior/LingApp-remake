import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_dimens.dart';
import 'core/widgets/glass_app_bar.dart';
import 'core/widgets/glass_button.dart';
import 'core/widgets/glass_card.dart';
import 'core/widgets/glass_scaffold.dart';
import 'core/widgets/glass_text_field.dart';
import 'features/video/presentation/video_search_bloc.dart';
import 'l10n/app_localizations.dart';

class VideoSearchScreen extends StatelessWidget {
  const VideoSearchScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => locator.get<VideoSearchBloc>(),
        child: const _VideoSearchView(),
      );
}

class _VideoSearchView extends StatefulWidget {
  const _VideoSearchView();

  @override
  State<_VideoSearchView> createState() => _VideoSearchViewState();
}

class _VideoSearchViewState extends State<_VideoSearchView> {
  final _controller = TextEditingController();
  String _language = 'es';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String query) {
    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      context.read<VideoSearchBloc>().add(
            VideoSearchSubmitted(trimmed, _language),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(l10n.searchVideos),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language_rounded),
            onSelected: (value) => setState(() => _language = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'es', child: Text('Español')),
              PopupMenuItem(value: 'fr', child: Text('Français')),
              PopupMenuItem(value: 'it', child: Text('Italiano')),
              PopupMenuItem(value: 'de', child: Text('Deutsch')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: GlassTextField(
                    controller: _controller,
                    labelText: l10n.enterSearchQuery,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.sm),
                GlassButton(
                  onPressed: () => _submit(_controller.text),
                  child: Text(l10n.search),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.md),
            Expanded(
              child: BlocBuilder<VideoSearchBloc, VideoSearchState>(
                builder: (context, state) {
                  if (state.status == VideoSearchStatus.loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  if (state.status == VideoSearchStatus.failure) {
                    return Center(
                      child: Text(
                        l10n.errorOccurred,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    );
                  }
                  if (state.results.isEmpty) {
                    return const Center(
                      child: Icon(
                        Icons.video_library_outlined,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: state.results.length,
                    separatorBuilder: (_, __) => const SizedBox(
                      height: AppDimens.sm,
                    ),
                    itemBuilder: (_, index) {
                      final video = state.results[index];
                      return GlassCard(
                        borderRadius: 20,
                        onTap: () => context.push(
                          '/videos/player/${video.id}?lang=$_language',
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: video.thumbnailUrl.isEmpty
                                  ? Container(
                                      width: 80,
                                      height: 60,
                                      color: AppColors.primary.withValues(
                                        alpha: 0.15,
                                      ),
                                      child: const Icon(
                                        Icons.video_library,
                                        color: AppColors.primary,
                                      ),
                                    )
                                  : Image.network(
                                      video.thumbnailUrl,
                                      width: 80,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            const SizedBox(width: AppDimens.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    video.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    video.description,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
