// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SongDto _$SongDtoFromJson(Map<String, dynamic> json) => SongDto(
  name: json['name'] as String? ?? '',
  artists:
      (json['artists'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
  album: json['album'] as String? ?? '',
  previewUrl: json['preview_url'] as String?,
);

Map<String, dynamic> _$SongDtoToJson(SongDto instance) => <String, dynamic>{
  'name': instance.name,
  'artists': instance.artists,
  'album': instance.album,
  'preview_url': instance.previewUrl,
};
