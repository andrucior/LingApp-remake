import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/learning_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_http_adapter.dart';

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late LearningApi api;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://backend.test'));
    adapter = FakeHttpClientAdapter(
      (request) => FakeHttpClientAdapter.jsonResponse(<Object>[]),
    );
    dio.httpClientAdapter = adapter;
    api = LearningApi(dio);
  });

  tearDown(() => dio.close());

  test('searchVideos sends GET /search_videos with query parameters', () async {
    adapter.handler = (request) => FakeHttpClientAdapter.jsonResponse(<Object>[
      <String, dynamic>{
        'videoId': 'vid-1',
        'title': 'Greetings',
        'description': 'Lesson 1',
        'thumbnail': 'https://example.com/1.jpg',
      },
    ]);

    final result = await api.searchVideos(
      query: 'greetings',
      language: 'es',
      maxResults: 5,
    );

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/search_videos');
    expect(request.queryParameters, <String, dynamic>{
      'query': 'greetings',
      'language': 'es',
      'max_results': 5,
    });
    final videos = result as List<Object?>;
    expect(videos.single, isA<Map<String, dynamic>>());
    expect((videos.single as Map<String, dynamic>)['videoId'], 'vid-1');
  });

  test('searchTracks includes the authenticated user id', () async {
    await api.searchTracks(userId: 'user-1', query: 'boleros', language: 'es');

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/search_tracks');
    expect(request.queryParameters, <String, dynamic>{
      'user_id': 'user-1',
      'query': 'boleros',
      'language': 'es',
    });
  });

  test('captions requests the requested video and language', () async {
    await api.captions(videoId: 'vid-9', language: 'en');

    final request = adapter.requests.single;
    expect(request.path, '/get_captions');
    expect(request.queryParameters, <String, dynamic>{
      'video_id': 'vid-9',
      'language': 'en',
    });
  });

  test('lyrics requests artist, song and language', () async {
    await api.lyrics(artist: 'Shakira', song: 'Estoy Aqui', language: 'es');

    final request = adapter.requests.single;
    expect(request.path, '/get_lyrics');
    expect(request.queryParameters, <String, dynamic>{
      'artist': 'Shakira',
      'song': 'Estoy Aqui',
      'language': 'es',
    });
  });

  test('translate decodes a plain text response body', () async {
    adapter.handler = (request) => FakeHttpClientAdapter.plainResponse('Hola');

    final result = await api.translate(
      word: 'hello',
      sourceLanguage: 'en',
      targetLanguage: 'es',
    );

    final request = adapter.requests.single;
    expect(request.path, '/get_translation');
    expect(request.queryParameters, <String, dynamic>{
      'word': 'hello',
      'source': 'en',
      'target': 'es',
    });
    expect(result, 'Hola');
  });

  test('error responses surface as DioException with status code', () async {
    adapter.handler = (request) => FakeHttpClientAdapter.jsonResponse(
      <String, dynamic>{'detail': 'boom'},
      statusCode: 500,
    );

    await expectLater(
      api.searchVideos(query: 'x', language: 'es', maxResults: 1),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status code',
          500,
        ),
      ),
    );
  });
}
