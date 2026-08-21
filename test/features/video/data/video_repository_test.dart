import 'package:dio/dio.dart';
import 'package:flutter_app/core/config/app_config.dart';
import 'package:flutter_app/core/network/learning_api.dart';
import 'package:flutter_app/features/video/data/video_repository.dart';
import 'package:flutter_app/features/video/domain/video_search_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/fake_http_adapter.dart';

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late BackendVideoRepository repository;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://backend.test'));
    adapter = FakeHttpClientAdapter(
      (request) => FakeHttpClientAdapter.jsonResponse(<Object>[]),
    );
    dio.httpClientAdapter = adapter;
    repository = BackendVideoRepository(api: LearningApi(dio));
  });

  tearDown(() => dio.close());

  test('maps the backend payload into video search domain results', () async {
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

    final results = await repository.search('spanish lessons', 'es');

    expect(results, const <VideoSearchResult>[
      VideoSearchResult(
        id: 'vid-1',
        title: 'Greetings in Spanish',
        description: 'Lesson about greetings',
        thumbnailUrl: 'https://example.com/1.jpg',
      ),
      VideoSearchResult(
        id: 'vid-2',
        title: 'Numbers in Spanish',
        description: 'Lesson about numbers',
        thumbnailUrl: 'https://example.com/2.jpg',
      ),
    ]);
  });

  test('requests the configured result limit and forwarded filters', () async {
    await repository.search('greetings', 'en');

    final request = adapter.requests.single;
    expect(request.queryParameters['query'], 'greetings');
    expect(request.queryParameters['language'], 'en');
    expect(request.queryParameters['max_results'], AppConfig.searchResultLimit);
  });

  test('skips malformed entries that are not JSON objects', () async {
    adapter.handler = (request) => FakeHttpClientAdapter.jsonResponse(<Object?>[
      <String, dynamic>{
        'videoId': 'vid-1',
        'title': 'Greetings in Spanish',
        'description': 'Lesson about greetings',
        'thumbnail': 'https://example.com/1.jpg',
      },
      'not-a-video',
      null,
    ]);

    final results = await repository.search('greetings', 'es');

    expect(results, hasLength(1));
    expect(results.single.id, 'vid-1');
  });

  test('returns an empty list when the backend finds no videos', () async {
    final results = await repository.search('zzz-nothing', 'de');

    expect(results, isEmpty);
  });

  test('propagates backend failures to the caller', () async {
    adapter.handler = (request) => FakeHttpClientAdapter.jsonResponse(
      <String, dynamic>{'detail': 'backend exploded'},
      statusCode: 500,
    );

    await expectLater(
      repository.search('greetings', 'es'),
      throwsA(isA<DioException>()),
    );
  });
}
