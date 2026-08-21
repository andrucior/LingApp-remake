import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

import '../core/config/app_config.dart';
import '../core/logging/app_logger.dart';
import '../core/network/api_exception.dart';
import '../features/music/data/song_dto.dart';
import '../features/video/data/video_search_dto.dart';

/// Typed HTTP client for the language-learning backend.
///
/// The client owns its [Dio] instance and applies the shared configuration:
/// the backend base URL from [AppConfig], request timeouts, logging
/// interceptors, and transport failures translated into [ApiException].
///
/// Every public method corresponds to exactly one backend endpoint and
/// returns already-decoded data transfer objects (or primitives for
/// text-only endpoints), so callers never deal with raw JSON.
class ApiClient {
  /// Creates a client. Tests can inject a preconfigured [Dio] instance.
  ApiClient({Dio? dio})
    : _dio = dio ?? _createDio(),
      _logger = AppLogger.feature('api_client') {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logger.fine('${options.method} ${options.path}');
          handler.next(options);
        },
        onError: (error, handler) {
          _logger.warning(
            'Request failed: ${error.requestOptions.method} '
            '${error.requestOptions.path} '
            '(${error.response?.statusCode ?? 'no response'}).',
            error,
            error.stackTrace,
          );
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final Logger _logger;

  static Dio _createDio() => Dio(
    BaseOptions(
      baseUrl: AppConfig.backendUrl,
      connectTimeout: AppConfig.requestTimeout,
      receiveTimeout: AppConfig.requestTimeout,
      responseType: ResponseType.json,
    ),
  );

  /// Searches videos matching [query] in [language], capped at [maxResults].
  Future<List<VideoSearchDto>> searchVideos({
    required String query,
    required String language,
    required int maxResults,
  }) => _get('/search_videos', {
    'query': query,
    'language': language,
    'max_results': maxResults,
  }, _parseVideos);

  /// Searches Spotify tracks for [userId] matching [query] in [language].
  Future<List<SongDto>> searchTracks({
    required String userId,
    required String query,
    required String language,
  }) => _get('/search_tracks', {
    'user_id': userId,
    'query': query,
    'language': language,
  }, _parseTracks);

  /// Returns caption snippets for [videoId] in [language].
  ///
  /// Each snippet is a map with `text`, `start`, and `duration` entries. The
  /// backend may wrap them in a `snippets` member or return a bare list;
  /// both shapes are normalized here.
  Future<List<Map<String, dynamic>>> captions({
    required String videoId,
    required String language,
  }) => _get('/get_captions', {
    'video_id': videoId,
    'language': language,
  }, _parseCaptions);

  /// Returns the lyrics payload for [artist]/[song] in [language].
  ///
  /// The payload contains a `lyrics` list with one entry per line.
  Future<Map<String, dynamic>> lyrics({
    required String artist,
    required String song,
    required String language,
  }) => _get('/get_lyrics', {
    'artist': artist,
    'song': song,
    'language': language,
  }, _parseLyrics);

  /// Translates [word] from [sourceLanguage] into [targetLanguage].
  Future<String> translate({
    required String word,
    required String sourceLanguage,
    required String targetLanguage,
  }) => _get('/get_translation', {
    'word': word,
    'source': sourceLanguage,
    'target': targetLanguage,
  }, _parseTranslation);

  /// Closes the underlying [Dio] instance; the client is unusable afterwards.
  void close() => _dio.close();

  Future<T> _get<T>(
    String path,
    Map<String, dynamic> queryParameters,
    T Function(Object? data) parse,
  ) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
      );
      return parse(response.data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  ApiException _toApiException(DioException error) {
    final statusCode = error.response?.statusCode;
    final description = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        'The backend did not respond in time.',
      DioExceptionType.connectionError => 'Could not connect to the backend.',
      DioExceptionType.badCertificate =>
        'The backend certificate could not be verified.',
      DioExceptionType.badResponse =>
        statusCode == null
            ? 'The backend returned an invalid response.'
            : 'The backend responded with status code $statusCode.',
      DioExceptionType.cancel => 'The request was cancelled.',
      DioExceptionType.unknown => 'An unexpected network error occurred.',
    };
    return ApiException(description, statusCode: statusCode);
  }

  static List<VideoSearchDto> _parseVideos(Object? data) =>
      _decodeList(data, 'video search', VideoSearchDto.fromJson);

  static List<SongDto> _parseTracks(Object? data) =>
      _decodeList(data, 'track search', SongDto.fromJson);

  static List<T> _decodeList<T>(
    Object? data,
    String what,
    T Function(Map<String, dynamic> json) fromJson,
  ) => [
    for (final item in _expectList(data, what))
      fromJson(_decodeMap(item, '$what item')),
  ];

  static List<Map<String, dynamic>> _parseCaptions(Object? data) {
    final snippets = switch (data) {
      final List<dynamic> items => items,
      final Map<String, dynamic> payload => payload['snippets'],
      _ => throw const ApiException('Malformed captions response.'),
    };
    if (snippets is! List) {
      throw const ApiException('Malformed captions response.');
    }
    return [
      for (final snippet in snippets) _decodeMap(snippet, 'caption snippet'),
    ];
  }

  static Map<String, dynamic> _parseLyrics(Object? data) =>
      _decodeMap(data, 'lyrics response');

  static String _parseTranslation(Object? data) {
    if (data is! String) {
      throw const ApiException('Malformed translation response.');
    }
    return data;
  }

  static List<dynamic> _expectList(Object? data, String what) {
    if (data is! List) {
      throw ApiException('Malformed $what response.');
    }
    return data;
  }

  static Map<String, dynamic> _decodeMap(Object? data, String what) {
    if (data is! Map) {
      throw ApiException('Malformed $what.');
    }
    return Map<String, dynamic>.from(data);
  }
}
