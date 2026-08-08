import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'learning_api.g.dart';

/// Declarative contract for the language-learning backend.
///
/// Regenerate after changing this file with:
/// `dart run build_runner build --delete-conflicting-outputs`
@RestApi()
abstract class LearningApi {
  factory LearningApi(Dio dio, {String? baseUrl}) = _LearningApi;

  @GET('/search_videos')
  Future<List<dynamic>> searchVideos({
    @Query('query') required String query,
    @Query('language') required String language,
    @Query('max_results') required int maxResults,
  });

  @GET('/search_tracks')
  Future<List<dynamic>> searchTracks({
    @Query('user_id') required String userId,
    @Query('query') required String query,
    @Query('language') required String language,
  });

  @GET('/get_captions')
  Future<dynamic> captions({
    @Query('video_id') required String videoId,
    @Query('language') required String language,
  });

  @GET('/get_lyrics')
  Future<dynamic> lyrics({
    @Query('artist') required String artist,
    @Query('song') required String song,
    @Query('language') required String language,
  });

  @GET('/get_translation')
  Future<String> translate({
    @Query('word') required String word,
    @Query('source') required String sourceLanguage,
    @Query('target') required String targetLanguage,
  });
}
