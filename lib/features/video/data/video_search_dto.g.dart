// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_search_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VideoSearchDto _$VideoSearchDtoFromJson(Map<String, dynamic> json) =>
    VideoSearchDto(
      videoId: json['videoId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
    );

Map<String, dynamic> _$VideoSearchDtoToJson(VideoSearchDto instance) =>
    <String, dynamic>{
      'videoId': instance.videoId,
      'title': instance.title,
      'description': instance.description,
      'thumbnail': instance.thumbnail,
    };
