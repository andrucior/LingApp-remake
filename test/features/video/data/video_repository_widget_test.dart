import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/core/network/learning_api.dart';
import 'package:flutter_app/features/video/data/video_repository.dart';
import 'package:flutter_app/features/video/domain/video_search_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/fake_http_adapter.dart';

/// Renders whatever the repository returns so the whole client layer
/// (HTTP mock -> retrofit API -> DTO -> repository) can be observed in the
/// widget tree.
class _RepositoryHarness extends StatelessWidget {
  const _RepositoryHarness({required this.repository});

  final VideoRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: FutureBuilder<List<VideoSearchResult>>(
          future: repository.search('greetings', 'es'),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }
            final results = snapshot.data!;
            if (results.isEmpty) {
              return const Text('NO RESULTS');
            }
            return ListView(
              children: <Widget>[
                for (final result in results)
                  ListTile(
                    key: ValueKey<String>(result.id),
                    title: Text(result.title),
                    subtitle: Text(result.description),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://backend.test'));
    adapter = FakeHttpClientAdapter(
      (request) => FakeHttpClientAdapter.jsonResponse(<Object>[]),
    );
    dio.httpClientAdapter = adapter;
  });

  tearDown(() => dio.close());

  testWidgets('renders videos fetched through the mocked client layer', (
    tester,
  ) async {
    adapter.handler = (request) => FakeHttpClientAdapter.jsonResponse(<Object>[
      <String, dynamic>{
        'videoId': 'vid-1',
        'title': 'Greetings in Spanish',
        'description': 'Lesson about greetings',
        'thumbnail': 'https://example.com/1.jpg',
      },
      <String, dynamic>{
        'videoId': 'vid-2',
        'title': 'Numbers in Spanish',
        'description': 'Lesson about numbers',
        'thumbnail': 'https://example.com/2.jpg',
      },
    ]);
    final repository = BackendVideoRepository(api: LearningApi(dio));

    await tester.pumpWidget(_RepositoryHarness(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Greetings in Spanish'), findsOneWidget);
    expect(find.text('Lesson about greetings'), findsOneWidget);
    expect(find.text('Numbers in Spanish'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('vid-1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('vid-2')), findsOneWidget);

    expect(adapter.requests.single.path, '/search_videos');
  });

  testWidgets('shows an empty state when the backend returns no videos', (
    tester,
  ) async {
    final repository = BackendVideoRepository(api: LearningApi(dio));

    await tester.pumpWidget(_RepositoryHarness(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('NO RESULTS'), findsOneWidget);
  });
}
