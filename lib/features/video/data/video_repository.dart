import '../../../core/config/app_config.dart';
import '../../../core/network/learning_api.dart';
import '../domain/video_search_result.dart';
import 'video_search_dto.dart';

abstract interface class VideoRepository {
  Future<List<VideoSearchResult>> search(String query, String language);
}

class BackendVideoRepository implements VideoRepository {
  BackendVideoRepository({required LearningApi api}) : _api = api;

  final LearningApi _api;
  @override
  Future<List<VideoSearchResult>> search(String query, String language) async {
    final result = await _api.searchVideos(
        query: query,
        language: language,
        maxResults: AppConfig.searchResultLimit);
    return result
        .whereType<Map<String, dynamic>>()
        .map(VideoSearchDto.fromJson)
        .map(
          (dto) => VideoSearchResult(
            id: dto.videoId,
            title: dto.title,
            description: dto.description,
            thumbnailUrl: dto.thumbnail,
          ),
        )
        .toList(growable: false);
  }
}
