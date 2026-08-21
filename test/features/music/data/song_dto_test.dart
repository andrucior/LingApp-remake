import 'package:flutter_app/features/music/data/song_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a complete backend track payload including preview_url', () {
    final dto = SongDto.fromJson(<String, dynamic>{
      'name': 'Bésame Mucho',
      'artists': <String>['Consuelo Velázquez'],
      'album': 'Grandes Éxitos',
      'preview_url': 'https://example.com/preview.mp3',
    });

    expect(dto.name, 'Bésame Mucho');
    expect(dto.artists, <String>['Consuelo Velázquez']);
    expect(dto.album, 'Grandes Éxitos');
    expect(dto.previewUrl, 'https://example.com/preview.mp3');
  });

  test('maps the snake_case preview_url key to previewUrl', () {
    final dto = SongDto.fromJson(<String, dynamic>{
      'name': 'Oye Cómo Va',
      'artists': <String>[],
      'album': 'Live',
      'preview_url': 'https://example.com/oye.mp3',
    });

    expect(dto.previewUrl, 'https://example.com/oye.mp3');
  });

  test('leaves previewUrl null when the backend omits it', () {
    final dto = SongDto.fromJson(<String, dynamic>{
      'name': 'La Bamba',
      'artists': <String>['Ritchie Valens'],
      'album': 'Singles',
    });

    expect(dto.previewUrl, isNull);
  });

  test('defaults missing fields for partial payloads', () {
    final dto = SongDto.fromJson(<String, dynamic>{});

    expect(dto.name, '');
    expect(dto.artists, isEmpty);
    expect(dto.album, '');
    expect(dto.previewUrl, isNull);
  });
}
