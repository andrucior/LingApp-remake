import 'package:flutter_app/features/video/domain/video_search_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps a backend video response to a domain model', () {
    final result = VideoSearchResult.fromJson({
      'videoId': 'abc123',
      'title': 'Spanish lesson',
      'description': 'Learn Spanish',
      'thumbnail': 'https://example.com/thumbnail.jpg',
    });

    expect(result.id, 'abc123');
    expect(result.title, 'Spanish lesson');
  });
}
