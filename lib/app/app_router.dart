import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../auth_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/lesson/presentation/lesson_screen.dart';
import '../features/llm/presentation/chat_screen.dart';
import '../flashcard_review.dart';
import '../spotify_player.dart';
import '../spotify_search.dart';
import '../to_be_developed.dart';
import '../video_player.dart';
import '../video_search.dart';

final _authRefreshNotifier = _AuthRefreshNotifier(FirebaseAuth.instance);

/// Defines durable app destinations and authentication redirects.
final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  refreshListenable: _authRefreshNotifier,
  redirect: (context, state) {
    final isSignedIn = FirebaseAuth.instance.currentUser != null;
    final isOnAuthPage = state.matchedLocation == '/auth';

    if (!isSignedIn && !isOnAuthPage) return '/auth';
    if (isSignedIn && isOnAuthPage) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/home'),
    GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/flashcards',
      builder: (_, __) => const FlashcardReviewScreen(),
    ),
    GoRoute(
      path: '/videos',
      builder: (_, __) => const VideoSearchScreen(),
      routes: [
        GoRoute(
          path: 'player/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final lang = state.uri.queryParameters['lang'] ?? 'es';
            final targetLang = state.uri.queryParameters['targetLang'] ?? 'en';
            return VideoPlayerScreen(
              videoId: id,
              selectedLanguage: lang,
              targetLanguage: targetLang,
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/music',
      builder: (_, __) => const SongSearchScreen(),
      routes: [
        GoRoute(
          path: 'player',
          builder: (context, state) {
            final song = state.uri.queryParameters['song'] ?? '';
            final artist = state.uri.queryParameters['artist'] ?? '';
            final album = state.uri.queryParameters['album'] ?? '';
            final spotifyUrl = state.uri.queryParameters['spotifyUrl'] ?? '';
            final previewUrl = state.uri.queryParameters['previewUrl'];
            final lang = state.uri.queryParameters['lang'] ?? 'en';
            final targetLang = state.uri.queryParameters['targetLang'] ?? 'en';

            return SpotifyPlayerScreen(
              songName: song,
              artistName: artist,
              albumName: album,
              spotifyUrl: spotifyUrl,
              previewUrl: previewUrl,
              selectedLanguage: lang,
              targetLanguage: targetLang,
            );
          },
        ),
      ],
    ),
    GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
    GoRoute(
      path: '/lessons',
      builder: (context, state) {
        final topic = state.uri.queryParameters['topic'] ?? '';
        return LessonScreen(topic: topic);
      },
    ),
    GoRoute(path: '/grammar', builder: (_, __) => const ToBeDevelopedScreen()),
  ],
);

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(FirebaseAuth auth) {
    _subscription = auth.authStateChanges().listen((_) => notifyListeners());
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
