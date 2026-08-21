import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_exception.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ApiClient client;
  late _StubAdapter adapter;

  setUp(() {
    adapter = _StubAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://backend.test'));
    dio.httpClientAdapter = adapter;
    client = ApiClient(dio: dio);
  });

  test('searchVideos sends query parameters and decodes DTOs', () async {
    adapter.body = [
      {
        'videoId': 'abc123',
        'title': 'Spanish lesson',
        'description': 'Learn Spanish',
        'thumbnail': 'https://example.com/thumb.jpg',
      },
    ];

    final videos = await client.searchVideos(
      query: 'greetings',
      language: 'es',
      maxResults: 5,
    );

    expect(videos, hasLength(1));
    expect(videos.single.videoId, 'abc123');
    expect(videos.single.title, 'Spanish lesson');
    expect(adapter.lastOptions!.path, '/search_videos');
    expect(adapter.lastOptions!.queryParameters, {
      'query': 'greetings',
      'language': 'es',
      'max_results': 5,
    });
    expect(
      adapter.lastOptions!.uri.toString(),
      startsWith('http://backend.test'),
    );
  });

  test('searchTracks decodes snake_case fields into SongDto', () async {
    adapter.body = [
      {
        'name': 'Song name',
        'artists': ['Artist'],
        'album': 'Album',
        'preview_url': 'https://example.com/preview.mp3',
      },
    ];

    final tracks = await client.searchTracks(
      userId: 'user-1',
      query: 'song',
      language: 'en',
    );

    expect(tracks, hasLength(1));
    expect(tracks.single.name, 'Song name');
    expect(tracks.single.previewUrl, 'https://example.com/preview.mp3');
  });

  test('captions unwraps the snippets payload', () async {
    adapter.body = {
      'snippets': [
        {'text': 'Hola', 'start': 0, 'duration': 2},
      ],
    };

    final captions = await client.captions(videoId: 'abc123', language: 'es');

    expect(captions, hasLength(1));
    expect(captions.single['text'], 'Hola');
  });

  test('captions accepts a bare snippet list', () async {
    adapter.body = [
      {'text': 'Mundo', 'start': 2, 'duration': 3},
    ];

    final captions = await client.captions(videoId: 'abc123', language: 'es');

    expect(captions.single['text'], 'Mundo');
  });

  test('lyrics returns the decoded lyrics payload', () async {
    adapter.body = {
      'lyrics': ['First line', 'Second line'],
    };

    final lyrics = await client.lyrics(
      artist: 'Artist',
      song: 'Song',
      language: 'en',
    );

    expect(lyrics['lyrics'], ['First line', 'Second line']);
  });

  test('translate returns the text body', () async {
    adapter.body = 'hello';

    final translation = await client.translate(
      word: 'hola',
      sourceLanguage: 'es',
      targetLanguage: 'en',
    );

    expect(translation, 'hello');
  });

  test('malformed search payload raises ApiException', () async {
    adapter.body = {'unexpected': true};

    await expectLater(
      client.searchVideos(query: 'x', language: 'es', maxResults: 5),
      throwsA(isA<ApiException>()),
    );
  });

  test('HTTP error status is mapped to ApiException with statusCode', () async {
    adapter.statusCode = 500;
    adapter.body = {'detail': 'boom'};

    await expectLater(
      client.searchVideos(query: 'x', language: 'es', maxResults: 5),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 500)
            .having((e) => e.message, 'message', contains('500')),
      ),
    );
  });

  test('connection failures are mapped to ApiException', () async {
    adapter.throwsNetworkError = true;

    await expectLater(
      client.lyrics(artist: 'a', song: 's', language: 'en'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', isNull)
            .having((e) => e.message, 'message', contains('connect')),
      ),
    );
  });
}

class _StubAdapter implements HttpClientAdapter {
  Object? body;
  int statusCode = 200;
  bool throwsNetworkError = false;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    if (throwsNetworkError) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: 'offline',
      );
    }
    return ResponseBody.fromString(
      body is String ? body! as String : jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [
          body is String
              ? 'text/plain; charset=utf-8'
              : Headers.jsonContentType,
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
