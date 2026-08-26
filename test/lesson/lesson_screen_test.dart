import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/di/injection.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_app/features/lesson/data/lesson_repository.dart';
import 'package:flutter_app/features/lesson/domain/lesson.dart';
import 'package:flutter_app/features/lesson/presentation/lesson_cubit.dart';
import 'package:flutter_app/features/lesson/presentation/lesson_screen.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeLessonRepository implements LessonRepository {
  /// Holds generation open so tests can observe the loading state.
  Completer<Lesson>? gate;
  Object? error;

  @override
  Future<Lesson> generateLesson({required String topic}) async {
    final pendingGate = gate;
    if (pendingGate != null) {
      return pendingGate.future;
    }
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return _sampleLesson(topic);
  }
}

Lesson _sampleLesson(String topic) => Lesson(
  topic: topic,
  title: 'Lesson: $topic',
  sections: const [
    LessonSection(
      heading: 'Overview',
      paragraphs: ['About the topic.', 'Second paragraph.'],
    ),
    LessonSection(heading: 'Practice', paragraphs: ['Do the exercises.']),
    LessonSection(
      heading: 'Resources',
      media: LessonMedia(
        type: LessonMediaType.link,
        url: 'https://example.com/drills',
        caption: 'Extra drills',
      ),
    ),
  ],
);

Future<void> _pumpLessonScreen(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/lessons',
    routes: [
      GoRoute(
        path: '/lessons',
        builder: (_, __) => const LessonScreen(topic: 'preterite'),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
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

void main() {
  late _FakeLessonRepository repository;

  setUp(() {
    repository = _FakeLessonRepository();
    locator.registerFactory<LessonCubit>(
      () => LessonCubit(repository: repository),
    );
  });

  tearDown(() async {
    await locator.reset();
  });

  testWidgets('renders lesson title, headings, and paragraphs lazily', (
    tester,
  ) async {
    await _pumpLessonScreen(tester);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Lesson: preterite'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('About the topic.'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Extra drills'), findsOneWidget);
  });

  testWidgets('shows progress while the lesson is generating', (tester) async {
    final gate = Completer<Lesson>();
    repository.gate = gate;

    await _pumpLessonScreen(tester);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ListView), findsNothing);

    gate.complete(_sampleLesson('preterite'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('shows a failure message and recovers on retry', (tester) async {
    repository.error = StateError('boom');

    await _pumpLessonScreen(tester);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Could not generate the lesson.'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.byType(ElevatedButton));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Could not generate the lesson.'), findsNothing);
    expect(find.text('Overview'), findsOneWidget);
  });
}
