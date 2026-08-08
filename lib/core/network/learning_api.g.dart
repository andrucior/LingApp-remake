// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'learning_api.dart';

class _LearningApi implements LearningApi {
  _LearningApi(this._dio, {this.baseUrl});

  final Dio _dio;
  String? baseUrl;

  @override
  Future<List<dynamic>> searchVideos({required String query, required String language, required int maxResults}) =>
      _getList('/search_videos', {'query': query, 'language': language, 'max_results': maxResults});

  @override
  Future<List<dynamic>> searchTracks({required String userId, required String query, required String language}) =>
      _getList('/search_tracks', {'user_id': userId, 'query': query, 'language': language});

  @override
  Future<dynamic> captions({required String videoId, required String language}) =>
      _get('/get_captions', {'video_id': videoId, 'language': language});

  @override
  Future<dynamic> lyrics({required String artist, required String song, required String language}) =>
      _get('/get_lyrics', {'artist': artist, 'song': song, 'language': language});

  @override
  Future<String> translate({required String word, required String sourceLanguage, required String targetLanguage}) async {
    final result = await _dio.get<String>('/get_translation', queryParameters: {'word': word, 'source': sourceLanguage, 'target': targetLanguage}, options: Options(responseType: ResponseType.plain));
    return result.data ?? '';
  }

  Future<dynamic> _get(String path, Map<String, dynamic> query) async =>
      (await _dio.get<dynamic>(path, queryParameters: query)).data;

  Future<List<dynamic>> _getList(String path, Map<String, dynamic> query) async =>
      (await _dio.get<List<dynamic>>(path, queryParameters: query)).data ?? const [];
}
