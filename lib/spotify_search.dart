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
import 'features/music/presentation/music_search_bloc.dart';
import 'l10n/app_localizations.dart';

class SongSearchScreen extends StatelessWidget {
  const SongSearchScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => locator.get<MusicSearchBloc>(),
        child: const _SongSearchView(),
      );
}

class _SongSearchView extends StatefulWidget {
  const _SongSearchView();

  @override
  State<_SongSearchView> createState() => _SongSearchViewState();
}

class _SongSearchViewState extends State<_SongSearchView> {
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
      context.read<MusicSearchBloc>().add(
            MusicSearchSubmitted(trimmed, _language),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(l10n.searchSongs),
        actions: [
          BlocBuilder<MusicSearchBloc, MusicSearchState>(
            builder: (context, state) => IconButton(
              icon: Icon(
                state.authenticated
                    ? Icons.logout_rounded
                    : Icons.login_rounded,
                color: AppColors.primary,
              ),
              onPressed: state.authenticating
                  ? null
                  : () => context.read<MusicSearchBloc>().add(
                        state.authenticated
                            ? const MusicLogoutRequested()
                            : const MusicLoginRequested(),
                      ),
              tooltip: state.authenticated ? l10n.logout : l10n.login,
            ),
          ),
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
        child: BlocBuilder<MusicSearchBloc, MusicSearchState>(
          builder: (context, state) => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: GlassTextField(
                      controller: _controller,
                      labelText: l10n.searchSongs,
                      prefixIcon: const Icon(
                        Icons.music_note_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  GlassButton(
                    onPressed: state.authenticated &&
                            state.status != MusicSearchStatus.loading
                        ? () => _submit(_controller.text)
                        : null,
                    child: state.status == MusicSearchStatus.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.search),
                  ),
                ],
              ),
              if (!state.authenticated)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimens.md),
                  child: Text(
                    l10n.login,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              if (state.status == MusicSearchStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimens.md),
                  child: Text(
                    l10n.errorOccurred,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: AppDimens.md),
              Expanded(
                child: ListView.separated(
                  itemCount: state.songs.length,
                  separatorBuilder: (_, __) => const SizedBox(
                    height: AppDimens.sm,
                  ),
                  itemBuilder: (_, index) {
                    final song = state.songs[index];
                    return GlassCard(
                      borderRadius: 20,
                      onTap: () => context.push(
                        Uri(
                          path: '/music/player',
                          queryParameters: {
                            'song': song.name,
                            'artist': song.artists.join(', '),
                            'album': song.album,
                            'spotifyUrl': song.previewUrl ?? '',
                            if (song.previewUrl != null)
                              'previewUrl': song.previewUrl!,
                            'lang': _language,
                          },
                        ).toString(),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(
                                alpha: 0.15,
                              ),
                            ),
                            child: Icon(
                              song.previewUrl == null
                                  ? Icons.music_note_rounded
                                  : Icons.play_arrow_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppDimens.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.name,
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
                                  '${song.artists.join(', ')} • ${song.album}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
