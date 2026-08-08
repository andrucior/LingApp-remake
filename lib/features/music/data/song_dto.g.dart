// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'song_dto.dart';

SongDto _$SongDtoFromJson(Map<String, dynamic> json) {
  return SongDto(
    name: json['name'] as String? ?? '',
    artists: (json['artists'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(),
    album: json['album'] as String? ?? '',
    previewUrl: json['preview_url'] as String?,
  );
}
