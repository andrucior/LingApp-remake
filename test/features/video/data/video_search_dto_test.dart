import 'package:flutter_app/features/video/data/video_search_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a complete backend video payload', () {
    final dto = VideoSearchDto.fromJson(<String, dynamic>{
      'videoId': 'vid-1',
      'title': 'Greetings in Spanish',
      'description': 'Lesson about greetings',
      'thumbnail': 'https://example.com/thumb.jpg',
    });

    expect(dto.videoId, 'vid-1');
    expect(dto.title, 'Greetings in Spanish');
    expect(dto.description, 'Lesson about greetings');
    expect(dto.thumbnail, 'https://example.com/thumb.jpg');
  });

  test('falls back to empty strings for missing fields', () {
    final dto = VideoSearchDto.fromJson(<String, dynamic>{});

    expect(dto.videoId, '');
    expect(dto.title, '');
    expect(dto.description, '');
    expect(dto.thumbnail, '');
  });

  test('treats explicit null values as empty strings', () {
    final dto = VideoSearchDto.fromJson(<String, dynamic>{
      'videoId': null,
      'title': null,
      'description': null,
      'thumbnail': null,
    });

    expect(dto.videoId, '');
    expect(dto.title, '');
    expect(dto.description, '');
    expect(dto.thumbnail, '');
  });
}
